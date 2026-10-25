#!/usr/bin/env python3
"""Compare two cm-match-trace-v1 JSONL traces and report the first difference.

Exit codes: 0 equal, 3 different, 2 format/usage error.
"""
from __future__ import annotations

import argparse
import copy
import json
import sys
import tempfile
from pathlib import Path

HEADER_FIELDS = ("format", "exe_sha256", "scenario_sha256", "seed", "initial_rng", "start_clock", "start_period")
ROW_FIELDS = ("seq", "unit", "minute", "period", "kind", "actor", "action", "event", "rng", "delta", "unported")


class TraceError(Exception):
    pass


def load(path: Path):
    header = None
    rows = []
    with path.open() as f:
        for lineno, line in enumerate(f, 1):
            line = line.strip()
            if not line:
                continue
            try:
                obj = json.loads(line)
            except json.JSONDecodeError as e:
                raise TraceError(f"{path}:{lineno}: invalid JSON: {e}") from None
            if header is None:
                if obj.get("format") != "cm-match-trace-v1":
                    raise TraceError(f"{path}:{lineno}: not cm-match-trace-v1")
                for key in HEADER_FIELDS:
                    if key not in obj:
                        raise TraceError(f"{path}: header missing {key}")
                header = obj
            else:
                for key in ROW_FIELDS:
                    if key not in obj:
                        raise TraceError(f"{path}:{lineno}: row missing {key}")
                if obj["seq"] != len(rows):
                    raise TraceError(f"{path}:{lineno}: seq {obj['seq']} != {len(rows)}")
                rows.append(obj)
    if header is None:
        raise TraceError(f"{path}: empty trace")
    return header, rows


def truncate(rows, until_unported):
    if not until_unported:
        return rows
    out = []
    for row in rows:
        out.append(row)
        if row.get("unported"):
            break
    return out


def diff_value(path, expected, actual, diffs, limit):
    if len(diffs) >= limit:
        return
    if isinstance(expected, dict) and isinstance(actual, dict):
        keys = sorted(set(expected) | set(actual))
        for key in keys:
            if key not in expected:
                diffs.append((path + "." + key, "<missing>", actual[key]))
            elif key not in actual:
                diffs.append((path + "." + key, expected[key], "<missing>"))
            else:
                diff_value(path + "." + key, expected[key], actual[key], diffs, limit)
        return
    if expected != actual:
        diffs.append((path, expected, actual))


def compare(a_path: Path, b_path: Path, until_unported=False, limit=10):
    ha, ra = load(a_path)
    hb, rb = load(b_path)
    diffs = []
    for key in HEADER_FIELDS:
        diff_value("header." + key, ha.get(key), hb.get(key), diffs, limit)
    ra = truncate(ra, until_unported)
    rb = truncate(rb, until_unported)
    n = min(len(ra), len(rb))
    for i in range(n):
        if ra[i] == rb[i]:
            continue
        for key in ROW_FIELDS:
            diff_value(f"rows[{i}].{key}", ra[i].get(key), rb[i].get(key), diffs, limit)
        if len(diffs) >= limit:
            break
    if len(ra) != len(rb) and len(diffs) < limit:
        shorter, longer = ("a", "b") if len(ra) < len(rb) else ("b", "a")
        diffs.append((f"rows[{n}]", f"<end {shorter}>", f"<{len(ra) if shorter == 'a' else len(rb)} rows>"))
    return ha, hb, len(ra), len(rb), diffs


def write_trace(path: Path, header, rows):
    with path.open("w") as f:
        f.write(json.dumps(header, separators=(",", ":")) + "\n")
        for row in rows:
            f.write(json.dumps(row, separators=(",", ":")) + "\n")


def base_trace():
    header = {
        "format": "cm-match-trace-v1",
        "exe_sha256": "0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86",
        "scenario_sha256": "scenario",
        "seed": 0,
        "initial_rng": {"crt": 1, "index": 2, "bias": 3},
        "start_clock": 0,
        "start_period": 1,
        "source": "port",
    }
    def rng(): return {"crt": 1, "index": 2, "bias": 3}
    rows = [
        {"seq": 0, "unit": 0, "minute": 0, "period": 1, "kind": "init", "actor": None, "action": None,
         "event": None, "rng": rng(), "delta": {}, "unported": None},
        {"seq": 1, "unit": 1, "minute": 0, "period": 1, "kind": "decision", "actor": 7,
         "action": {"exit_id": 1, "winner": 22, "score": 184}, "event": None, "rng": rng(),
         "delta": {"clock": 1, "possession": "0x20004c2e"}, "unported": None},
        {"seq": 2, "unit": 1, "minute": 0, "period": 1, "kind": "boundary", "actor": None, "action": None,
         "event": None, "rng": rng(), "delta": {},
         "unported": {"address": "006cfe10", "reason": "action execution not ported"}},
    ]
    return header, rows


def selftest():
    header, rows = base_trace()
    mutations = {
        "unit": lambda r: r[1].__setitem__("unit", 2),
        "score": lambda r: r[1]["delta"].__setitem__("score_home", 1),
        "possession": lambda r: r[1]["delta"].__setitem__("possession", "0xdead"),
        "rng": lambda r: r[1]["rng"].__setitem__("crt", 99),
        "order": lambda r: (r.__setitem__(slice(1, 3), [r[2], r[1]]),
                            [row.__setitem__("seq", i) for i, row in enumerate(r)]),
        "unported": lambda r: r[2]["unported"].__setitem__("address", "006cd770"),
    }
    with tempfile.TemporaryDirectory() as td:
        base = Path(td) / "base.jsonl"
        write_trace(base, header, rows)
        h, r = load(base)
        if (h, r) != (header, rows):
            print("SELFTEST FAIL load", file=sys.stderr)
            return 1
        same = Path(td) / "same.jsonl"
        write_trace(same, header, rows)
        *_, diffs = compare(base, same)
        if diffs:
            print("SELFTEST FAIL identical trace differs", diffs, file=sys.stderr)
            return 1
        for name, mutate in mutations.items():
            mutated = copy.deepcopy(rows)
            mutate(mutated)
            path = Path(td) / f"{name}.jsonl"
            write_trace(path, header, mutated)
            *_, diffs = compare(base, path, until_unported=False, limit=5)
            if not diffs:
                print(f"SELFTEST FAIL mutation {name} not detected", file=sys.stderr)
                return 1
            print(f"mutation {name}: {diffs[0][0]} expected={diffs[0][1]!r} actual={diffs[0][2]!r}")
    print("selftest: identical=OK mutations=6/6")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("a", nargs="?")
    ap.add_argument("b", nargs="?")
    ap.add_argument("--strict", action="store_true", help="compare every row (default)")
    ap.add_argument("--until-first-unported", action="store_true")
    ap.add_argument("--limit", type=int, default=10)
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--selftest", action="store_true")
    args = ap.parse_args()
    if args.selftest:
        return selftest()
    if not args.a or not args.b:
        ap.error("two traces are required (or --selftest)")
    a, b = Path(args.a), Path(args.b)
    try:
        ha, hb, na, nb, diffs = compare(a, b, args.until_first_unported, args.limit)
    except TraceError as e:
        print(f"FORMAT ERROR: {e}", file=sys.stderr)
        return 2
    except FileNotFoundError as e:
        print(f"MISSING: {e}", file=sys.stderr)
        return 2
    result = {
        "a": str(a), "b": str(b), "rows_a": na, "rows_b": nb,
        "equal": not diffs, "diffs": [{"path": p, "a": x, "b": y} for p, x, y in diffs],
    }
    if args.json:
        print(json.dumps(result, indent=2))
    else:
        if diffs:
            print(f"FIRST DIFFERENCE ({len(diffs)} shown):")
            for p, x, y in diffs:
                print(f"  {p}: a={x!r} b={y!r}")
        else:
            print(f"equal: rows_a={na} rows_b={nb} (until_first_unported={args.until_first_unported})")
    return 0 if not diffs else 3


if __name__ == "__main__":
    sys.exit(main())
