#!/usr/bin/env python3
"""Build and run the regression checks declared in tools/audit/checks.json.

The runner never edits expectations. A failing check is recorded with its
stdout/stderr, corpus hash and command, so a red run leaves an artefact too.
"""
from __future__ import annotations

import argparse
from concurrent.futures import ThreadPoolExecutor, as_completed
import hashlib
import json
import os
from pathlib import Path
import platform
import re
import shutil
import subprocess
import sys
import time
from datetime import datetime, timezone

ROOT = Path(__file__).resolve().parents[2]
MANIFEST = ROOT / "tools/audit/checks.json"
ODIN = os.environ.get("ODIN") or shutil.which("odin") or "/opt/homebrew/bin/odin"
BIN_DIR = ROOT / "build/audit-bin"
if sys.platform == "darwin":
    STACK_FLAGS = ["-extra-linker-flags:-Wl,-stack_size,0x4000000"]
elif sys.platform == "win32":
    STACK_FLAGS = ["-extra-linker-flags:/STACK:0x4000000"]
else:
    STACK_FLAGS = ["-extra-linker-flags:-Wl,-z,stack-size=0x4000000"]
LOAD_RE = re.compile(rb'#load\s*\(\s*"([^"]+)"')


def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(8 * 1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def hash_odin_file(h: hashlib._Hash, path: Path) -> bool:
    data = path.read_bytes()
    h.update(str(path.relative_to(ROOT)).encode() + b"\0")
    h.update(hashlib.sha256(data).digest())
    if b"#load" in data:
        matches = LOAD_RE.findall(data)
        if not matches:
            return False
        for raw_rel in matches:
            rel = raw_rel.decode("utf-8", errors="strict")
            embedded = (path.parent / rel).resolve()
            if not embedded.is_file():
                return False
            h.update(b"#load:" + rel.encode() + b"\0")
            h.update(bytes.fromhex(sha256(embedded)))
    return True


def compute_src_digest() -> bytes | None:
    """Hash all src/**/*.odin files and their #load(...) assets once per run."""
    h = hashlib.sha256()
    for path in sorted((ROOT / "src").rglob("*.odin")):
        if not hash_odin_file(h, path):
            return None
    return h.digest()


def build_fingerprint(checker: Path, optimization: str, src_digest: bytes | None) -> str | None:
    """Reuse identical builds within this run, including verified #load(...) assets."""
    if src_digest is None:
        return None
    h = hashlib.sha256((str(checker) + optimization + repr(STACK_FLAGS)).encode())
    h.update(src_digest)
    for path in sorted(checker.rglob("*.odin")):
        if not hash_odin_file(h, path):
            return None
    return h.hexdigest()


def run(cmd: list[str], timeout: int) -> tuple[int, str, str, float]:
    started = time.monotonic()
    try:
        p = subprocess.run(cmd, cwd=ROOT, text=True, capture_output=True, timeout=timeout)
        return p.returncode, p.stdout, p.stderr, time.monotonic() - started
    except subprocess.TimeoutExpired as e:
        out = e.stdout or ""
        err = e.stderr or ""
        if isinstance(out, bytes):
            out = out.decode(errors="replace")
        if isinstance(err, bytes):
            err = err.decode(errors="replace")
        return 124, out, err + f"\nTIMEOUT after {timeout}s", time.monotonic() - started


def is_standalone(c: dict) -> bool:
    """Return True if a check has no dependency on local game/ or build/ files."""
    all_paths = ([c["corpus"]] if c.get("corpus") else []) + list(c.get("args", [])) + list(c.get("inputs", []))
    if any(str(p).startswith(("build/", "game/")) for p in all_paths):
        return False
    checker = ROOT / c["checker"]
    if checker.is_dir():
        for f in checker.rglob("*.odin"):
            text = f.read_text(errors="ignore")
            if "game/" in text or "build/" in text:
                return False
    elif checker.is_file():
        text = checker.read_text(errors="ignore")
        if "game/" in text or "build/" in text:
            return False
    return True


def select(checks: list[dict], profile: str, only: set[str], standalone: bool = False) -> list[dict]:
    if only:
        selected = [c for c in checks if c["id"] in only]
    elif profile == "all":
        selected = checks
    else:
        selected = [c for c in checks if c.get("profile", "core") == profile]
    if standalone:
        selected = [c for c in selected if is_standalone(c)]
    return selected


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--profile", choices=("core", "all", "known-red"), default="core")
    ap.add_argument("--only", action="append", default=[], metavar="ID")
    ap.add_argument("--standalone", action="store_true", help="run only self-contained checks that do not require game/ or build/ artifacts")
    ap.add_argument("--list", action="store_true")
    ap.add_argument("--no-build", action="store_true")
    ap.add_argument("--rebuild", action="store_true", help="ignore content-addressed binary cache")
    ap.add_argument("--timeout", type=int, default=300)
    ap.add_argument("--out", type=Path, default=None)
    ap.add_argument("--hash", action="store_true", help="hash each corpus (slower, fuller report)")
    ap.add_argument("--jobs", type=int, default=min(8, os.cpu_count() or 4), help="parallel build & test workers")
    args = ap.parse_args()

    manifest = json.loads(MANIFEST.read_text())
    checks = select(manifest["checks"], args.profile, set(args.only), standalone=args.standalone)
    if args.list:
        for c in checks:
            print(f'{c["id"]:40s} {c.get("profile", "core"):10s} {c["checker"]}')
        return 0
    if not checks:
        print("no checks selected", file=sys.stderr)
        return 2

    exe = ROOT / "game/cm0102.exe"
    exe_sha = sha256(exe) if exe.exists() else ""
    target = manifest.get("target_sha256", "")
    if not args.standalone and target and exe_sha != target:
        print(f"FATAL: game EXE hash {exe_sha} != manifest {target}", file=sys.stderr)
        return 2

    # Auto-restore any missing build/* audit corpora from tests/corpora/*.tar.zst
    if not args.standalone:
        needed_build_paths: set[str] = set()
        for c in checks:
            for key in ("corpus", "checker"):
                v = c.get(key)
                if isinstance(v, str) and v.startswith("build/"):
                    needed_build_paths.add(v)
            for key in ("args", "inputs"):
                for v in c.get(key, []):
                    if isinstance(v, str) and v.startswith("build/"):
                        needed_build_paths.add(v)
        missing_paths = [p for p in needed_build_paths if not (ROOT / p).is_file()]
        if missing_paths:
            sys.path.insert(0, str(Path(__file__).resolve().parent))
            import corpora as _corpora
            _corpora.restore_missing(missing_paths)

    BIN_DIR.mkdir(parents=True, exist_ok=True)
    workers = max(1, args.jobs)
    src_digest = compute_src_digest()

    # Phase 1: Validate inputs & collect unique checker builds
    prepared: list[tuple[int, dict, dict, Path, Path | None, str | None]] = []
    results: list[dict | None] = [None] * len(checks)
    unique_builds: dict[str, tuple[Path, str, Path]] = {}  # key -> (checker, opt, target_bin)

    for idx, c in enumerate(checks):
        cid = c["id"]
        checker = ROOT / c["checker"]
        corpus = ROOT / c["corpus"] if c.get("corpus") else None
        row: dict = {
            "id": cid,
            "checker": c["checker"],
            "corpus": c.get("corpus"),
            "args": c.get("args", []),
            "expect": c["expect"],
            "known_red": bool(c.get("known_red")),
            "report": c.get("report"),
            "reason": c.get("reason"),
        }
        known_red = row["known_red"]
        if not checker.exists():
            row.update(status="skipped_known_red_artifact" if known_red else "missing_checker", exit=None, stdout="", stderr="")
            results[idx] = row
            print(f'{"SKIP" if known_red else "FAIL":10s} {cid:40s} missing checker {checker}')
            continue
        if corpus is not None and not corpus.exists():
            row.update(status="skipped_known_red_artifact" if known_red else "missing_corpus", exit=None, stdout="", stderr="")
            results[idx] = row
            print(f'{"SKIP" if known_red else "FAIL":10s} {cid:40s} missing corpus {corpus}')
            continue
        missing_inputs = [p for p in c.get("inputs", []) if not (ROOT / p).is_file()]
        if missing_inputs:
            row.update(status="missing_corpus", exit=None, stdout="", stderr="Missing inputs: " + ", ".join(missing_inputs))
            results[idx] = row
            print(f'FAIL {cid:40s} {row["stderr"]}')
            continue

        fp: str | None = None
        if not c.get("binary"):
            opt = c.get("optimization", "speed")
            fp = build_fingerprint(checker, opt, src_digest)
            key = fp if fp is not None else f"uncached:{idx}"
            if key not in unique_builds:
                suffix = ".exe" if sys.platform == "win32" else ""
                out_bin = BIN_DIR / ((f"fp-{fp[:16]}" if fp is not None else cid) + suffix)
                unique_builds[key] = (checker, opt, out_bin)
        prepared.append((idx, c, row, checker, corpus, fp))

    # Build all unique checkers in parallel (reusing identical builds within this run)
    build_results: dict[str, tuple[int, str, str, float, Path, list[str], str]] = {}

    def do_build(key: str, checker: Path, opt: str, out_bin: Path) -> tuple[str, int, str, str, float, Path, list[str], str]:
        cmd = [ODIN, "build", str(checker), "-o:" + opt, "-out:" + str(out_bin), *STACK_FLAGS]
        is_fp_cached = not key.startswith("uncached:") and not args.rebuild and out_bin.is_file()
        if (args.no_build or is_fp_cached) and out_bin.is_file():
            return key, 0, "", "", 0.0, out_bin, cmd, sha256(out_bin)
        code, out, err, secs = run(cmd, args.timeout)
        bsha = sha256(out_bin) if code == 0 and out_bin.is_file() else ""
        return key, code, out, err, secs, out_bin, cmd, bsha

    if unique_builds:
        with ThreadPoolExecutor(max_workers=workers) as pool:
            futs = [pool.submit(do_build, k, ch, opt, ob) for k, (ch, opt, ob) in unique_builds.items()]
            for fut in as_completed(futs):
                key, code, out, err, secs, out_bin, cmd, bsha = fut.result()
                build_results[key] = (code, out, err, secs, out_bin, cmd, bsha)

    # Phase 2: Execute all checks in parallel while preserving manifest order in report
    def do_check(item: tuple[int, dict, dict, Path, Path | None, str | None]) -> tuple[int, dict, str]:
        idx, c, row, checker, corpus, fp = item
        cid = c["id"]
        expected = c["expect"]
        known_red = row["known_red"]

        if c.get("binary"):
            run_cmd = [sys.executable, str(checker)] if checker.suffix == ".py" else [str(checker)]
        else:
            key = fp if fp is not None else f"uncached:{idx}"
            code, out, err, secs, out_bin, bcmd, bsha = build_results[key]
            if code != 0 or not out_bin.is_file():
                build_error = err or out or f"Build exited {code} without diagnostics"
                row["build"] = {"command": bcmd, "exit": code, "stdout": out, "stderr": err, "seconds": round(secs, 3)}
                row.update(status="build_failed", exit=None, stdout="", stderr=build_error)
                return idx, row, f'FAIL {cid:40s} build failed'
            row["build"] = {
                "command": bcmd,
                "exit": 0,
                "seconds": round(secs, 3),
                "source_fingerprint": fp,
                "binary_sha256": bsha,
            }
            run_cmd = [str(out_bin)]

        cmd = [*run_cmd, *([str(corpus)] if corpus is not None else []), *[str(a) for a in c.get("args", [])]]
        code, out, err, secs = run(cmd, args.timeout)
        matched = code == 0 and re.search(expected, out, re.MULTILINE | re.DOTALL) is not None
        if matched:
            status = "pass"
        elif (known_red and code == c.get("failure_exit") and
              re.search(c.get("failure_expect", r"(?!)"), out + "\n" + err) is not None):
            status = "known_red"
        else:
            status = "fail"
        row.update(
            status=status,
            exit=code,
            stdout=out,
            stderr=err,
            seconds=round(secs, 3),
            command=cmd,
            matched=matched,
        )
        if args.hash and corpus is not None:
            row["corpus_sha256"] = sha256(corpus)
        if args.hash:
            row["inputs_sha256"] = {p: sha256(ROOT / p) for p in c.get("inputs", [])}
            if not c.get("binary"):
                row["sources_sha256"] = {
                    str(p.relative_to(ROOT)): sha256(p)
                    for p in sorted(checker.glob("*.odin"))
                }
        mark = {"pass": "PASS", "known_red": "KNOWN-RED", "fail": "FAIL"}[status]
        first = (out.strip().splitlines() or [""])[0][:120]
        return idx, row, f'{mark:10s} {cid:40s} {secs:7.2f}s  {first}'

    with ThreadPoolExecutor(max_workers=workers) as pool:
        futs = [pool.submit(do_check, item) for item in prepared]
        for fut in as_completed(futs):
            idx, row, line = fut.result()
            results[idx] = row
            print(line, flush=True)

    final_results = [r for r in results if r is not None]
    stamp = datetime.now(timezone.utc).strftime("%Y%m%d-%H%M%S")
    out_path = args.out or ROOT / f"research/experiments/regression-{stamp}.json"
    summary = {s: sum(1 for r in final_results if r["status"] == s) for s in ("pass", "known_red", "fail", "missing_checker", "missing_corpus", "build_failed", "skipped_known_red_artifact")}
    report = {
        "format": "cm-regression-v1",
        "date": datetime.now(timezone.utc).isoformat(),
        "profile": args.profile,
        "only": args.only,
        "target_sha256": target,
        "exe_sha256": exe_sha,
        "manifest": str(MANIFEST.relative_to(ROOT)),
        "manifest_sha256": sha256(MANIFEST),
        "odin": subprocess.run([ODIN, "version"], text=True, capture_output=True).stdout.strip(),
        "python": sys.version.split()[0],
        "platform": platform.platform(),
        "hostname": platform.node(),
        "summary": summary,
        "results": final_results,
    }
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(report, indent=2) + "\n")
    print(f"\nsummary: {summary}")
    try:
        print(f"report: {out_path.relative_to(ROOT)}")
    except ValueError:
        print(f"report: {out_path}")
    unexpected = summary["fail"] + summary["missing_checker"] + summary["missing_corpus"] + summary["build_failed"]
    return 1 if unexpected else 0


if __name__ == "__main__":
    sys.exit(main())
