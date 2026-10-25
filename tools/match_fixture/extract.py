#!/usr/bin/env python3
"""Extract one decision-case snapshot from a decision-follow corpus.

The binary fixture is written under build/ (gitignored); the manifest under
tests/fixtures/ records hashes and provenance. The snapshot is a real match
state captured from the original, not a pre-kickoff replay claim.
"""
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path
import struct

ROOT = Path(__file__).resolve().parents[2]
U32 = struct.Struct("<I")
I32 = struct.Struct("<i")
MAGIC = b"CMM1"
VERSION = 1
HEADER_LEN = 96
FRAME_LEN = 768
ARENA_LEN = 1_048_576
BASE = 0x20000000
PLAYERS = 0x4796
STRIDE = 446
REC_BASE = 0x20014000
REC_STRIDE = 110


def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(8 * 1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def u32(b: bytes, at: int) -> int:
    return U32.unpack_from(b, at)[0]


def case_bounds(raw: bytes, index: int):
    pos = 3344
    for k in range(index):
        result = pos + 32 + ARENA_LEN + FRAME_LEN
        em = result + 56 + FRAME_LEN + 892 + 17848 + 32
        pos = em + 86806 + u32(raw, result + 28) * 44
    row = pos
    inp = row + 32
    before = inp + ARENA_LEN
    result = before + FRAME_LEN
    em = result + 56 + FRAME_LEN + 892 + 17848 + 32
    end = em + 86806 + u32(raw, result + 28) * 44
    return row, inp, before, result, em, end


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--corpus", default="build/decision-follow-original.bin")
    ap.add_argument("--case", type=int, default=0)
    ap.add_argument("--out", default="build/fixtures/match-snapshot-v1.bin")
    ap.add_argument("--manifest", default="tests/fixtures/match-snapshot-v1.json")
    args = ap.parse_args()
    corpus = ROOT / args.corpus
    raw = corpus.read_bytes()
    row, inp, before, result, em, end = case_bounds(raw, args.case)
    row_b = raw[row:row + 32]
    input_b = raw[inp:inp + ARENA_LEN]
    frame_b = raw[before:before + FRAME_LEN]
    precision = u32(row_b, 8)
    cached = I32.unpack_from(row_b, 16)[0] - 1
    subject_ptr = u32(input_b, 0xF582)
    subject_off = subject_ptr - BASE
    if subject_ptr == 0 or subject_off < PLAYERS or (subject_off - PLAYERS) % STRIDE or (subject_off - PLAYERS) // STRIDE >= 40:
        raise SystemExit(f"invalid subject pointer {subject_ptr:#x}")
    subject = (subject_off - PLAYERS) // STRIDE
    header = bytearray(HEADER_LEN)
    struct.pack_into("<I", header, 4, precision)
    struct.pack_into("<I", header, 8, input_b[subject_off + 0x102])
    struct.pack_into("<I", header, 12, input_b[subject_off + 0x103])
    struct.pack_into("<I", header, 16, 0xFFFFFFFF)
    struct.pack_into("<I", header, 20, frame_b[0x8C] | frame_b[0x54] << 8 | frame_b[0x94] << 16 | frame_b[0x98] << 24)
    header[28:40] = row_b[20:32]

    out = ROOT / args.out
    out.parent.mkdir(parents=True, exist_ok=True)
    blob = bytearray()
    blob += MAGIC
    blob += struct.pack("<IIIIIiI", VERSION, HEADER_LEN, FRAME_LEN, ARENA_LEN, u32(row_b, 4), cached, subject)
    blob += header
    blob += frame_b
    blob += input_b
    out.write_bytes(blob)

    manifest = {
        "format": "cm-match-fixture-v1",
        "created": "2026-10-25",
        "source": {
            "corpus": args.corpus,
            "corpus_sha256": sha256(corpus),
            "case": args.case,
            "row_offset": row,
            "input_offset": inp,
            "frame_offset": before,
        },
        "fixture": {
            "path": args.out,
            "bytes": len(blob),
            "sha256": sha256(out),
            "magic": MAGIC.decode(),
            "version": VERSION,
            "header_len": HEADER_LEN,
            "frame_len": FRAME_LEN,
            "arena_len": ARENA_LEN,
        },
        "fields": {
            "subject": subject,
            "subject_pointer": f"0x{subject_ptr:08x}",
            "precision": precision,
            "cached": cached,
            "clock": struct.unpack_from("<h", input_b, 0x8ED0)[0],
            "period": struct.unpack_from("<h", input_b, 0x8ED4)[0],
            "score": [input_b[0xF5BD], input_b[0xF5F3]],
            "possession": f"0x{u32(input_b, 0xF582):08x}",
            "random": {"crt": u32(header, 28), "index": u32(header, 32), "bias": u32(header, 36)},
        },
        "notes": [
            "Decision-case snapshot from the original match, not a pre-kickoff replay.",
            "The arena uses fixture base 0x20000000 and the validated full-fixture layout.",
            "Binary fixture stays out of git; regenerate with tools/match_fixture/extract.py.",
        ],
    }
    man = ROOT / args.manifest
    man.parent.mkdir(parents=True, exist_ok=True)
    man.write_text(json.dumps(manifest, indent=2) + "\n")
    print(json.dumps({"fixture": args.out, "sha256": manifest["fixture"]["sha256"], "cached": cached, "subject": subject}, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
