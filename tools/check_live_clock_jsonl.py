#!/usr/bin/env python3
"""Validate the clock-only live JSONL (not a cm-match-trace-v1 substitute)."""
import json, sys

path = "research/experiments/g1-stpauli-clock-trace.jsonl"
lines = [json.loads(l) for l in open(path) if l.strip()]
assert lines[0]["format"] == "cm-live-clock-v1", "format"
rows = lines[1:]
assert len(rows) == 13, f"rows={len(rows)}"
for i, r in enumerate(rows):
    assert r["seq"] == i
    assert r["minute"] == 33 + i, r
    assert r["unit"] == r["minute"] * 11, r
    assert r["rng"] is None and r["unported"], r
print(f"PASS rows={len(rows)} minutes=33..45 units=363..495")
