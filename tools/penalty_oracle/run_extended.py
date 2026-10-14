#!/usr/bin/env python3
"""Reproduce base and combined positional-penalty experiments."""
import argparse
from datetime import datetime
import json
from zoneinfo import ZoneInfo

from run import ROOT, TARGET, CC, ODIN, WINE, digest, run


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--bottle", default="cm01-02")
    parser.add_argument("--stage", choices=["base", "full", "all"], default="all")
    args = parser.parse_args()
    original = ROOT / "game/cm0102.exe"
    if digest(original) != TARGET:
        raise RuntimeError("Unexpected original EXE hash")
    (ROOT / "build").mkdir(exist_ok=True)
    stages = ["base", "full"] if args.stage == "all" else [args.stage]
    for stage in stages:
        base_only = stage == "base"
        cases = 6291456 if base_only else 18874368
        executable = ROOT / f"build/{stage}_oracle.exe"
        output = ROOT / f"build/{stage}-oracle.bin"
        run([CC, "-O2", "-Wall", "-Wextra", "-Wl,--image-base,0x10000000",
             "-o", str(executable), f"tools/penalty_oracle/{stage}.c"])
        _, log = run([WINE, "--bottle", args.bottle, "--no-update", "--no-gui", "--workdir", str(ROOT),
                      str(executable), str(original), "Z:"+str(output).replace("/", "\\")])
        if any(f"completed {stage} control word 0x{cw:04x}" not in log for cw in (0x007f,0x027f,0x037f)):
            raise RuntimeError("Oracle did not complete all precision modes")
        if output.stat().st_size != cases*(2 if base_only else 3):
            raise RuntimeError("Incomplete oracle output")
        checker = f"tools/check_{stage}_penalty"
        comparison, _ = run([ODIN, "run", checker, "-o:speed", "--", str(output)])
        if comparison.splitlines() != [f"precision={p} cases={cases//3} mismatches=0" for p in (24,53,64)]:
            raise RuntimeError("Comparison failed: "+comparison)
        if digest(original) != TARGET:
            raise RuntimeError("Original EXE changed during experiment")
        sources = ["tools/penalty_oracle/main.c", "tools/penalty_oracle/base.c",
                   "tools/penalty_oracle/run.py", "tools/penalty_oracle/run_extended.py",
                   checker+"/main.odin", "src/sim/penalty/penalty.odin", "src/sim/penalty/base.odin"]
        if not base_only:
            sources += ["tools/penalty_oracle/full.c", "src/sim/penalty/compute.odin"]
        report = {
            "schema_version": 1,
            "date": datetime.now(ZoneInfo("Europe/Warsaw")).date().isoformat(),
            "stage": stage,
            "target_sha256": TARGET,
            "original_interval": ["0x006EECBE", "0x006EF1B5" if base_only else "0x006EF5D8"],
            "interval_end_is_exclusive": True,
            "method": "original isolated x86 instructions and original helpers under CrossOver",
            "game_entrypoint_executed": False,
            "original_file_modified": False,
            "in_memory_changes": ["rebase absolute constant operands", "insert RET after interval"],
            "domain": {
                "first_mask": [0,8191],
                "attribute_profiles": 16,
                "profile_definition": "profile 0: all 0; profile 1: all 20; otherwise byte j=(profile*7+j*11+profile*j*3)%21, j=0..11",
                "attribute_offsets": ["0x0f","0x1a"],
                "second_masks": ["0x0000","0x0808","0x0804","0x0810","0x0840","0x0088","0x0082","0x0101"] + ([] if base_only else ["0x0220","0x0240","0x1000","equal to first mask"]),
                "tactical_flag": [False,True],
                "update_state": [False] if base_only else [False,True],
                "versatility": "not used" if base_only else "1+(profile+first_mask)%20",
                "team_counter": "not used" if base_only else "(254+profile*23)%256",
                "side": "profile%2", "slot": "profile%11",
                "x87_control_words": ["0x007f","0x027f","0x037f"]
            },
            "cases": cases,
            "mismatches": 0,
            "compared_outputs": ["int16 penalty"] + ([] if base_only else ["uint8 team counter"]),
            "oracle_sha256": digest(output),
            "sources_sha256": {p:digest(ROOT/p) for p in sources},
            "compiler": run([CC,"-dumpfullversion"])[0],
            "odin": run([ODIN,"version"])[0],
            "comparison_output": comparison.splitlines(),
            "limitations": ["synthetic contexts; no live match trace", "actual in-game x87 control word unknown",
                            "not all combinations of twelve attributes or second masks tested",
                            "initial attribute refresh and downstream derived attributes excluded"]
        }
        path = ROOT / f"research/experiments/penalty-{stage}-result.json"
        path.write_text(json.dumps(report,indent=2)+"\n")
        print(stage+":\n"+comparison)
        print("Report: "+str(path.relative_to(ROOT)))


if __name__ == "__main__":
    main()
