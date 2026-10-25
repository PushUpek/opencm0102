#!/usr/bin/env python3
"""Apply the reviewed Ghidra annotation plan through GhidraMCP.

The plan is research/ghidra-engine-annotations.json. The script is idempotent:
it reads the current function name from Ghidra, renames only when needed, sets
the plate comment and adds tags. It saves the project at the end unless
--no-save is given.
"""
from __future__ import annotations

import argparse
import json
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
PLAN = ROOT / "research/ghidra-engine-annotations.json"
BASE = "http://127.0.0.1:8089"


def call(path: str, payload: dict | None = None, method: str = "POST", timeout: int = 60) -> dict:
    url = BASE + path
    data = None
    headers = {}
    if payload is not None:
        data = json.dumps(payload).encode()
        headers["Content-Type"] = "application/json"
    req = urllib.request.Request(url, data=data, headers=headers, method=method)
    try:
        with urllib.request.urlopen(req, timeout=timeout) as r:
            return json.loads(r.read().decode())
    except urllib.error.HTTPError as e:
        body = e.read().decode(errors="replace")
        raise RuntimeError(f"{path}: HTTP {e.code}: {body[:300]}") from None


def get_function(address: str) -> dict:
    q = urllib.parse.urlencode({"function": address})
    return call("/get_functions?" + q, None, "GET", 30)


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--dry-run", action="store_true")
    ap.add_argument("--only", action="append", default=[], metavar="ADDRESS")
    ap.add_argument("--force", action="store_true", help="reapply even if status is success")
    ap.add_argument("--no-save", action="store_true")
    ap.add_argument("--delay", type=float, default=0.05)
    args = ap.parse_args()

    plan = json.loads(PLAN.read_text())
    entries = [e for e in plan["entries"] if not args.only or e["address"] in args.only]
    done = skipped = failed = 0
    for e in entries:
        if e.get("status") == "success" and not args.force:
            skipped += 1
            continue
        addr, desired = e["address"], e["name"]
        try:
            current = get_function(addr)
        except Exception as err:
            e["status"] = "error"; e["error"] = str(err); failed += 1
            print(f"FAIL {addr} lookup: {err}")
            continue
        current_name = current.get("name", "")
        if current.get("entry_point", "").lower() != addr.lower():
            e["status"] = "error"; e["error"] = f"not a function entry: {current.get('entry_point')}"
            failed += 1
            print(f"FAIL {addr} not a function entry")
            continue
        if args.dry_run:
            print(f"DRY  {addr} {current_name} -> {desired}")
            continue
        try:
            if current_name != desired:
                r = call("/rename_function", {"old_name": current_name, "new_name": desired})
                e.setdefault("warnings", []).extend(r.get("warnings", []))
                if r.get("status") != "success":
                    raise RuntimeError(f"rename: {r}")
            r = call("/set_comment", {"address": addr, "comment": e["comment"], "type": "plate"})
            e.setdefault("warnings", []).extend(r.get("warnings", []))
            if r.get("status") != "success":
                raise RuntimeError(f"comment: {r}")
            r = call("/add_function_tag", {"function": desired, "tags": ",".join(e["tags"]), "tag_comments": {}})
            if not r.get("added") and not r.get("already_present"):
                raise RuntimeError(f"tag: {r}")
            e["status"] = "success"
            e["applied_at"] = time.strftime("%Y-%m-%dT%H:%M:%S%z")
            done += 1
            print(f"OK   {addr} {current_name} -> {desired}")
        except Exception as err:
            e["status"] = "error"; e["error"] = str(err); failed += 1
            print(f"FAIL {addr}: {err}")
        PLAN.write_text(json.dumps(plan, indent=2) + "\n")
        time.sleep(args.delay)

    if not args.dry_run and not args.no_save:
        save = call("/save_all_programs", None, "GET", 120)
        print(f"save: {save}")
    print(f"summary: applied={done} skipped={skipped} failed={failed} dry_run={args.dry_run}")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
