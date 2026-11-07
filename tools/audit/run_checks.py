#!/usr/bin/env python3
"""Build and run the regression checks declared in tools/audit/checks.json.

The runner never edits expectations. A failing check is recorded with its
stdout/stderr, corpus hash and command, so a red run leaves an artefact too.
"""
from __future__ import annotations

import argparse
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
ODIN = "/opt/homebrew/bin/odin"
BIN_DIR = ROOT / "build/audit-bin"
STACK_FLAGS = ["-extra-linker-flags:-Wl,-stack_size,0x4000000"]


def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(8 * 1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def build_fingerprint(checker: Path, optimization: str) -> str | None:
    """Reuse identical builds within this run; never reuse embedded-file builds."""
    sources = sorted(set((ROOT / 'src').rglob('*.odin')) | set(checker.rglob('*.odin')))
    h = hashlib.sha256((str(checker) + optimization + repr(STACK_FLAGS)).encode())
    for path in sources:
        data = path.read_bytes()
        if b'#load' in data:
            return None
        h.update(str(path.relative_to(ROOT)).encode() + b'\0')
        h.update(hashlib.sha256(data).digest())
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


def select(checks: list[dict], profile: str, only: set[str]) -> list[dict]:
    if only:
        return [c for c in checks if c["id"] in only]
    if profile == "all":
        return checks
    return [c for c in checks if c.get("profile", "core") == profile]


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--profile", choices=("core", "all", "known-red"), default="core")
    ap.add_argument("--only", action="append", default=[], metavar="ID")
    ap.add_argument("--list", action="store_true")
    ap.add_argument("--no-build", action="store_true")
    ap.add_argument("--timeout", type=int, default=300)
    ap.add_argument("--out", type=Path, default=None)
    ap.add_argument("--hash", action="store_true", help="hash each corpus (slower, fuller report)")
    args = ap.parse_args()

    manifest = json.loads(MANIFEST.read_text())
    checks = select(manifest["checks"], args.profile, set(args.only))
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
    if target and exe_sha != target:
        print(f"FATAL: game EXE hash {exe_sha} != manifest {target}", file=sys.stderr)
        return 2

    BIN_DIR.mkdir(parents=True, exist_ok=True)
    results: list[dict] = []
    compiled: dict[str, tuple[Path, str]] = {}
    for c in checks:
        cid = c["id"]
        checker = ROOT / c["checker"]
        corpus = ROOT / c["corpus"] if c.get("corpus") else None
        expected = c["expect"]
        known_red = bool(c.get("known_red"))
        row: dict = {
            "id": cid,
            "checker": c["checker"],
            "corpus": c.get("corpus"),
            "args": c.get("args", []),
            "expect": expected,
            "known_red": known_red,
            "report": c.get("report"),
            "reason": c.get("reason"),
        }
        if not checker.exists():
            row.update(status="skipped_known_red_artifact" if known_red else "missing_checker", exit=None, stdout="", stderr="")
            results.append(row)
            print(f'{"SKIP" if known_red else "FAIL":10s} {cid:40s} missing checker {checker}')
            continue
        if corpus is not None and not corpus.exists():
            row.update(status="skipped_known_red_artifact" if known_red else "missing_corpus", exit=None, stdout="", stderr="")
            results.append(row)
            print(f'{"SKIP" if known_red else "FAIL":10s} {cid:40s} missing corpus {corpus}')
            continue

        missing_inputs = [p for p in c.get("inputs", []) if not (ROOT / p).is_file()]
        if missing_inputs:
            row.update(status="missing_corpus", exit=None, stdout="", stderr="Missing inputs: " + ", ".join(missing_inputs))
            results.append(row)
            print(f'FAIL {cid:40s} {row["stderr"]}')
            continue

        bin_path = BIN_DIR / cid
        build_error = None
        if not c.get("binary"):
            if not (args.no_build and bin_path.exists()):
                cmd = [ODIN, "build", str(checker), "-o:" + c.get("optimization", "speed"), "-out:" + str(bin_path), *STACK_FLAGS]
                fingerprint = build_fingerprint(checker, c.get("optimization", "speed"))
                cached = compiled.get(fingerprint)
                if cached and cached[0].is_file() and sha256(cached[0]) == cached[1]:
                    shutil.copy2(cached[0], bin_path)
                    code, out, err = 0, "", ""
                    row["build"] = {"reused_from": str(cached[0].relative_to(ROOT)),
                                    "source_fingerprint": fingerprint, "binary_sha256": cached[1]}
                else:
                    code, out, err, secs = run(cmd, args.timeout)
                    row["build"] = {"command": cmd, "exit": code, "stdout": out, "stderr": err, "seconds": round(secs, 3)}
                    if code == 0 and bin_path.is_file() and fingerprint is not None:
                        compiled[fingerprint] = (bin_path, sha256(bin_path))
                if code != 0:
                    build_error = err or out or f"Build exited {code} without diagnostics"
            if build_error is None and not bin_path.exists():
                build_error = f"no binary at {bin_path}"
        if build_error:
            row.update(status="build_failed", exit=None, stdout="", stderr=build_error)
            results.append(row)
            print(f'FAIL {cid:40s} build failed')
            continue

        run_bin = str(checker) if c.get("binary") else str(bin_path)
        cmd = [run_bin, *([str(corpus)] if corpus is not None else []), *[str(a) for a in c.get("args", [])]]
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
        results.append(row)
        mark = {"pass": "PASS", "known_red": "KNOWN-RED", "fail": "FAIL"}[status]
        first = (out.strip().splitlines() or [""])[0][:120]
        print(f'{mark:10s} {cid:40s} {secs:7.2f}s  {first}')

    stamp = datetime.now(timezone.utc).strftime("%Y%m%d-%H%M%S")
    out_path = args.out or ROOT / f"research/experiments/regression-{stamp}.json"
    summary = {s: sum(1 for r in results if r["status"] == s) for s in ("pass", "known_red", "fail", "missing_checker", "missing_corpus", "build_failed", "skipped_known_red_artifact")}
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
        "results": results,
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
