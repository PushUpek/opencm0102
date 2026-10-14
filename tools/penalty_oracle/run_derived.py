#!/usr/bin/env python3
"""Reproduce exhaustive category and sampled 63-word dispatcher comparisons."""
from datetime import datetime
import argparse
import json
from zoneinfo import ZoneInfo
from run import ROOT, TARGET, CC, ODIN, WINE, digest, run


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--bottle",default="cm01-02")
    args=parser.parse_args()
    original=ROOT/"game/cm0102.exe"
    if digest(original)!=TARGET: raise RuntimeError("Unexpected EXE hash")
    (ROOT/"build").mkdir(exist_ok=True)
    executable=ROOT/"build/derived_oracle.exe"
    output=ROOT/"build/derived-oracle.bin"
    run([CC,"-O2","-Wall","-Wextra","-Wl,--image-base,0x10000000","-o",str(executable),"tools/penalty_oracle/derived.c"])
    _,log=run([WINE,"--bottle",args.bottle,"--no-update","--no-gui","--workdir",str(ROOT),str(executable),str(original),"Z:"+str(output).replace("/","\\")])
    for stage in ("categories","dispatcher"):
        for cw in (0x007f,0x027f,0x037f):
            if f"completed derived {stage} 0x{cw:04x}" not in log: raise RuntimeError("Oracle incomplete")
    if output.stat().st_size!=55122432: raise RuntimeError("Incorrect oracle size")
    result,_=run([ODIN,"run","tools/check_derived","-o:speed","--",str(output)])
    expected=[f"{stage} precision={p} comparisons={count} mismatches=0"
              for stage,count in (("categories",8912896),("dispatcher",274176)) for p in (24,53,64)]
    if result.splitlines()!=expected: raise RuntimeError("Comparison failed: "+result)
    if digest(original)!=TARGET: raise RuntimeError("Original EXE changed")
    sources=["tools/penalty_oracle/main.c","tools/penalty_oracle/derived.c","tools/penalty_oracle/run.py",
             "tools/penalty_oracle/run_derived.py","tools/check_derived/main.odin",
             "src/sim/penalty/penalty.odin","src/sim/penalty/derived.odin"]
    report={
        "schema_version":1,"date":datetime.now(ZoneInfo("Europe/Warsaw")).date().isoformat(),
        "target_sha256":TARGET,
        "method":"original isolated x86 branches and 63-word dispatcher under CrossOver",
        "original_interval":["0x006F0426","0x006F05B7"],"interval_end_is_exclusive":True,
        "game_entrypoint_executed":False,"original_file_modified":False,
        "in_memory_changes":["rebase 12 floating constant operands","rebase dispatch operands and 8 jump-table targets","RET at 0x006F05B7"],
        "domain":{
            "precisions":[24,53,64],"control_words":["0x007f","0x027f","0x037f"],
            "penalties":[-32768,-32767,-1000,-255,-128,-127,-100,-80,-60,-40,-20,-1,0,1,20,255,32767],
            "categories":{"count":8,"old_value_range":[-32768,32767],"comparisons":26738688},
            "dispatcher":{"fields":63,"seeds":256,"input_definition":"int16 low bits of seed*257+index*911","comparisons":822528}
        },
        "comparisons":27561216,"mismatches":0,"oracle_sha256":digest(output),
        "sources_sha256":{p:digest(ROOT/p) for p in sources},
        "compiler":run([CC,"-dumpfullversion"])[0],"odin":run([ODIN,"version"])[0],
        "comparison_output":result.splitlines(),
        "limitations":["17 penalty values, not all combinations of two int16 inputs",
                       "synthetic contexts, not a live match",
                       "preceding field computation and following 0x006F44A0 excluded",
                       "gameplay names of the 63 output fields not established"]
    }
    path=ROOT/"research/experiments/derived-attributes-result.json"
    path.write_text(json.dumps(report,indent=2)+"\n")
    print(result)
    print("Report: "+str(path.relative_to(ROOT)))


if __name__=="__main__":main()
