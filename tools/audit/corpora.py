#!/usr/bin/env python3
"""Pack and restore audit regression corpora between build/ and tests/corpora/*.tar.zst.

All build/* paths referenced by tools/audit/checks.json are packed into
self-contained .tar.zst archives (< 45 MiB each, safely under GitHub's 50/100 MiB
file limits) with a manifest in tests/corpora/manifest.json.
"""
from __future__ import annotations

import argparse
import hashlib
import io
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tarfile
import tempfile

ROOT = Path(__file__).resolve().parents[2]
CHECKS_MANIFEST = ROOT / "tools/audit/checks.json"
CORPORA_DIR = ROOT / "tests/corpora"
CORPORA_MANIFEST = CORPORA_DIR / "manifest.json"
MAX_ARCHIVE_BYTES = 45 * 1024 * 1024  # 45 MiB soft cap per archive


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(8 * 1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def collect_referenced_build_paths() -> list[str]:
    cfg = json.loads(CHECKS_MANIFEST.read_text())
    refs: set[str] = set()

    def walk(obj: object) -> None:
        if isinstance(obj, str):
            if obj.startswith("build/"):
                refs.add(obj)
        elif isinstance(obj, list):
            for x in obj:
                walk(x)
        elif isinstance(obj, dict):
            for v in obj.values():
                walk(v)

    walk(cfg)
    return sorted(refs)


def _compress_tar_zst(files: list[str], out_path: Path, level: int = 12) -> int:
    zstd_bin = shutil.which("zstd")
    if not zstd_bin:
        raise RuntimeError("zstd binary is required for packing corpora (brew install zstd / apt install zstd)")
    with tempfile.NamedTemporaryFile("w", delete=False) as tf:
        for rel in files:
            tf.write(rel + "\n")
        list_path = tf.name
    try:
        out_path.parent.mkdir(parents=True, exist_ok=True)
        tar_p = subprocess.Popen(
            ["tar", "-cf", "-", "-T", list_path],
            cwd=ROOT,
            stdout=subprocess.PIPE,
        )
        zstd_p = subprocess.Popen(
            [zstd_bin, f"-{level}", "-T0", "-q", "-f", "-o", str(out_path)],
            stdin=tar_p.stdout,
        )
        assert tar_p.stdout is not None
        tar_p.stdout.close()
        rc_z = zstd_p.wait()
        rc_t = tar_p.wait()
        if rc_t != 0 or rc_z != 0:
            raise RuntimeError(f"pack failed (tar={rc_t}, zstd={rc_z})")
        return out_path.stat().st_size
    finally:
        os.unlink(list_path)


def _extract_tar_zst(archive_path: Path) -> None:
    zstd_bin = shutil.which("zstd")
    if zstd_bin:
        zstd_p = subprocess.Popen(
            [zstd_bin, "-d", "-c", "-q", str(archive_path)],
            stdout=subprocess.PIPE,
        )
        tar_p = subprocess.Popen(
            ["tar", "-xf", "-"],
            cwd=ROOT,
            stdin=zstd_p.stdout,
        )
        assert zstd_p.stdout is not None
        zstd_p.stdout.close()
        rc_t = tar_p.wait()
        rc_z = zstd_p.wait()
        if rc_z != 0 or rc_t != 0:
            raise RuntimeError(f"extract failed for {archive_path.name} (zstd={rc_z}, tar={rc_t})")
        return

    # Pure-Python fallback (Python 3.14+ stdlib compression.zstd)
    try:
        from compression import zstd as py_zstd  # type: ignore
    except ImportError as exc:
        raise RuntimeError(
            f"Cannot extract {archive_path.name}: neither `zstd` CLI nor Python 3.14+ compression.zstd is available"
        ) from exc

    raw = py_zstd.decompress(archive_path.read_bytes())
    with tarfile.open(fileobj=io.BytesIO(raw), mode="r:") as tf:
        tf.extractall(path=ROOT)


def pack_corpora(level: int = 12) -> int:
    refs = collect_referenced_build_paths()
    missing = [p for p in refs if not (ROOT / p).is_file()]
    if missing:
        print(f"ERROR: {len(missing)} referenced build/* files are missing (e.g. {missing[0]})", file=sys.stderr)
        return 1

    CORPORA_DIR.mkdir(parents=True, exist_ok=True)
    for old in CORPORA_DIR.glob("corpora-*.tar.zst"):
        old.unlink()

    # Pack into sequential bundles, splitting adaptively so every .tar.zst stays < MAX_ARCHIVE_BYTES.
    # First compress everything into a single probe? No — chunk by uncompressed size (~1.2 GiB) then
    # bisect any chunk whose compressed size exceeds MAX_ARCHIVE_BYTES.
    TARGET_RAW_CHUNK = 900 * 1024 * 1024
    initial_chunks: list[list[str]] = []
    cur: list[str] = []
    cur_raw = 0
    for rel in refs:
        sz = (ROOT / rel).stat().st_size
        if cur and cur_raw + sz > TARGET_RAW_CHUNK:
            initial_chunks.append(cur)
            cur = []
            cur_raw = 0
        cur.append(rel)
        cur_raw += sz
    if cur:
        initial_chunks.append(cur)

    # Refine any chunk whose compressed size exceeds MAX_ARCHIVE_BYTES
    final_archives: list[dict] = []
    queue: list[list[str]] = list(initial_chunks)
    part_idx = 1
    while queue:
        batch = queue.pop(0)
        out_name = f"corpora-{part_idx:02d}.tar.zst"
        out_path = CORPORA_DIR / out_name
        comp_sz = _compress_tar_zst(batch, out_path, level=level)
        if comp_sz > MAX_ARCHIVE_BYTES and len(batch) > 1:
            out_path.unlink()
            mid = len(batch) // 2
            queue.insert(0, batch[mid:])
            queue.insert(0, batch[:mid])
            continue
        raw_sz = sum((ROOT / rel).stat().st_size for rel in batch)
        final_archives.append({
            "archive": out_name,
            "sha256": sha256_file(out_path),
            "compressed_bytes": comp_sz,
            "uncompressed_bytes": raw_sz,
            "file_count": len(batch),
            "files": batch,
        })
        print(
            f"  packed {out_name}: {len(batch):4d} files | "
            f"{raw_sz / 1048576:7.1f} MiB -> {comp_sz / 1048576:5.2f} MiB"
        )
        part_idx += 1

    manifest_data = {
        "format": "tar.zst",
        "total_files": len(refs),
        "total_uncompressed_bytes": sum(a["uncompressed_bytes"] for a in final_archives),
        "total_compressed_bytes": sum(a["compressed_bytes"] for a in final_archives),
        "archives": final_archives,
    }
    CORPORA_MANIFEST.write_text(json.dumps(manifest_data, indent=2) + "\n")
    print(
        f"DONE: {len(refs)} files packed into {len(final_archives)} archives "
        f"({manifest_data['total_uncompressed_bytes'] / 1073741824:.2f} GiB -> "
        f"{manifest_data['total_compressed_bytes'] / 1048576:.1f} MiB)"
    )
    return 0


def restore_missing(needed_paths: list[str] | None = None, force: bool = False, quiet: bool = False) -> int:
    if not CORPORA_MANIFEST.is_file():
        if not quiet:
            print(f"No corpora manifest at {CORPORA_MANIFEST}", file=sys.stderr)
        return 0

    data = json.loads(CORPORA_MANIFEST.read_text())
    needed_set = set(needed_paths) if needed_paths is not None else None

    archives_to_extract: list[dict] = []
    for arc in data.get("archives", []):
        arc_files = arc.get("files", [])
        if needed_set is not None:
            relevant = [p for p in arc_files if p in needed_set]
        else:
            relevant = arc_files
        if not relevant:
            continue
        if force or any(not (ROOT / p).is_file() for p in relevant):
            archives_to_extract.append(arc)

    if not archives_to_extract:
        return 0

    for arc in archives_to_extract:
        arc_path = CORPORA_DIR / arc["archive"]
        if not arc_path.is_file():
            raise FileNotFoundError(f"Missing corpora archive: {arc_path}")
        if not quiet:
            print(f"Restoring {arc['file_count']} audit corpora from {arc['archive']}...")
        _extract_tar_zst(arc_path)
    return len(archives_to_extract)


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    sub = ap.add_subparsers(dest="cmd", required=True)
    p_pack = sub.add_parser("pack", help="Pack build/* audit corpora into tests/corpora/*.tar.zst")
    p_pack.add_argument("--level", type=int, default=12, help="zstd compression level (default: 12)")
    p_res = sub.add_parser("restore", help="Restore missing build/* audit corpora from tests/corpora/")
    p_res.add_argument("--force", action="store_true", help="Re-extract all archives even if files exist")
    args = ap.parse_args()

    if args.cmd == "pack":
        return pack_corpora(level=args.level)
    if args.cmd == "restore":
        n = restore_missing(force=args.force)
        print(f"Restored {n} archive(s).")
        return 0
    return 2


if __name__ == "__main__":
    raise SystemExit(main())
