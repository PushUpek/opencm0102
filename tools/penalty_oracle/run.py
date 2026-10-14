#!/usr/bin/env python3
"""Build and run the isolated x86 oracle, then compare the Odin implementation."""
import argparse
from datetime import datetime
import hashlib
import json
from pathlib import Path
import subprocess
from zoneinfo import ZoneInfo

ROOT = Path(__file__).resolve().parents[2]
TARGET = "0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86"
WINE = "/Applications/CrossOver.app/Contents/SharedSupport/CrossOver/bin/wine"
CC = "/opt/homebrew/bin/i686-w64-mingw32-gcc"
ODIN = "/opt/homebrew/bin/odin"


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def run(args):
    result = subprocess.run(args, cwd=ROOT, text=True, capture_output=True)
    if result.returncode:
        raise RuntimeError(f"Command failed: {args[0]}\n{result.stdout}\n{result.stderr}")
    return result.stdout.strip(), result.stderr.strip()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--bottle", default="cm01-02")
    args = parser.parse_args()
    original = ROOT / "game/cm0102.exe"
    if digest(original) != TARGET:
        raise RuntimeError("Original EXE differs from the analyzed build")
    build = ROOT / "build"
    build.mkdir(exist_ok=True)
    oracle = build / "penalty_oracle.exe"
    output = build / "penalty-oracle.bin"
    run([CC, "-O2", "-Wall", "-Wextra", "-Wl,--image-base,0x10000000",
         "-o", str(oracle), "tools/penalty_oracle/main.c"])
    # Use a Windows path for an output that may not yet exist. CrossOver converts
    # existing input paths; its standard Z: drive exposes the host filesystem.
    windows_output = "Z:" + str(output).replace("/", "\\")
    _, oracle_log = run([WINE, "--bottle", args.bottle, "--no-update", "--no-gui",
                         "--workdir", str(ROOT), str(oracle), str(original), windows_output])
    expected_log = [f"completed control word 0x{cw:04x}" for cw in (0x007f, 0x027f, 0x037f)]
    if any(line not in oracle_log for line in expected_log):
        raise RuntimeError("Oracle did not complete all three precision modes")
    if output.stat().st_size != 7864320:
        raise RuntimeError("Incomplete oracle output")
    result, _ = run([ODIN, "run", "tools/check_penalty", "-o:speed", "--", str(output)])
    required = [f"precision={p} cases=1310720 mismatches=0" for p in (24, 53, 64)]
    if result.splitlines() != required:
        raise RuntimeError("Unexpected comparison output: " + result)
    if digest(original) != TARGET:
        raise RuntimeError("Original EXE changed during test")
    sources = ["tools/penalty_oracle/main.c", "tools/penalty_oracle/run.py",
               "tools/check_penalty/main.odin", "src/sim/penalty/penalty.odin"]
    report = {
        "schema_version": 1,
        "date": datetime.now(ZoneInfo("Europe/Warsaw")).date().isoformat(),
        "target_sha256": TARGET,
        "method": "isolated original x86 fragment and original conversion helper under CrossOver",
        "game_entrypoint_executed": False,
        "original_file_modified": False,
        "in_memory_changes": ["rebase two absolute constant addresses", "RET at original VA 0x006EF5D8"],
        "domain": {"penalty": [-32768, 32767], "integer_versatility": [1, 20],
                   "x87_control_words": ["0x007f", "0x027f", "0x037f"],
                   "arithmetic_rounding": "nearest even; conversion truncates toward zero"},
        "cases": 3932160,
        "mismatches": 0,
        "oracle_sha256": digest(output),
        "sources_sha256": {p: digest(ROOT / p) for p in sources},
        "compiler": run([CC, "-dumpfullversion"])[0],
        "odin": run([ODIN, "version"])[0],
        "comparison_output": result.splitlines(),
        "limitations": ["actual in-game x87 control word not captured",
                        "full positional-penalty calculation not tested",
                        "noninteger versatility and other rounding modes not supported"]
    }
    report_path = ROOT / "research/experiments/penalty-pilot-result.json"
    report_path.write_text(json.dumps(report, indent=2) + "\n")
    print(result)
    print("Result: research/experiments/penalty-pilot-result.json")


if __name__ == "__main__":
    main()
