#!/usr/bin/env python3
"""Decode local PCTs and verify mask reconstruction by original x86 code."""
import argparse
import csv
from datetime import datetime
import io
import json
import struct
from zoneinfo import ZoneInfo
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--bottle",default="cm01-02")
    args=parser.parse_args()
    original=ROOT/"game/cm0102.exe"
    if digest(original)!=TARGET:raise RuntimeError("Unexpected EXE hash")
    files=sorted((ROOT/"game/Data").glob("*.pct"))
    if not files:raise RuntimeError("No local tactics")
    snapshots={p:digest(p) for p in files}
    (ROOT/"build").mkdir(exist_ok=True)
    inputs=[]
    for p in files:
        b=p.read_bytes();inputs.append((p,None,b))
        for slot in range(11):
            mutated=bytearray(b)
            second=struct.unpack_from("<H",b,291+slot*2)[0]
            struct.pack_into("<H",mutated,291+slot*2,1 if second!=1 else 0x202)
            inputs.append((p,slot,mutated))
    bundle=ROOT/"build/tactics-mutated.bundle"
    with bundle.open("wb") as f:
        f.write(struct.pack("<I",len(inputs)))
        for _,_,b in inputs:f.write(struct.pack("<I",len(b)));f.write(b)
    executable=ROOT/"build/tactics_oracle.exe"
    output=ROOT/"build/tactics-mutated-normalized.bin"
    run([CC,"-O2","-Wall","-Wextra","-Wl,--image-base,0x10000000","-o",str(executable),"tools/penalty_oracle/tactics.c"])
    _,log=run([WINE,"--bottle",args.bottle,"--no-update","--no-gui","--workdir",str(ROOT),str(executable),str(original),str(bundle),"Z:"+str(output).replace("/","\\")])
    if "exception" in log.lower() or "page fault" in log.lower() or f"completed {len(inputs)} original tactic normalizations" not in log:
        raise RuntimeError("Oracle did not complete cleanly: "+log)
    normalized=output.read_bytes()
    if len(normalized)!=59*len(inputs):raise RuntimeError("Incomplete normalized output")
    for i,(p,slot,_) in enumerate(inputs):
        b=p.read_bytes()
        if normalized[i*59:i*59+44]!=b[258:280]+b[291:313]:
            raise RuntimeError(f"Normalization disagrees with baseline: {p.name}, mutation slot {slot}")
    text,_=run([ODIN,"run","tools/inspect_tactics","--",*[str(p.relative_to(ROOT)) for p in files]])
    rows=list(csv.DictReader(io.StringIO(text)))
    if len(rows)!=len(files)*11:raise RuntimeError("Incorrect Odin row count")
    for row in rows:
        b=(ROOT/row["file"]).read_bytes();slot=int(row["slot"])
        expected=struct.unpack_from("<H",b,258+slot*2)[0],struct.unpack_from("<H",b,291+slot*2)[0]
        if (int(row["first_mask"]),int(row["second_mask"]))!=expected:raise RuntimeError("Odin masks disagree")
    report_files=[]
    for p in files:
        if digest(p)!=snapshots[p]:raise RuntimeError("Original tactic changed")
        b=p.read_bytes();first=struct.unpack_from("<11H",b,258);second=struct.unpack_from("<11H",b,291)
        report_files.append({"path":str(p.relative_to(ROOT)),"sha256":snapshots[p],"size":len(b),
                             "marker":f"0x{struct.unpack_from('<I',b)[0]:08x}",
                             "different_mask_slots":[i for i in range(11) if first[i]!=second[i]]})
    if digest(original)!=TARGET:raise RuntimeError("Original EXE changed")
    source_paths=["tools/penalty_oracle/main.c","tools/penalty_oracle/tactics.c","tools/penalty_oracle/run.py",
                  "tools/penalty_oracle/run_tactics.py","src/legacy/tactics/pct.odin","tools/inspect_tactics/main.odin"]
    report={
        "schema_version":1,"date":datetime.now(ZoneInfo("Europe/Warsaw")).date().isoformat(),
        "target_sha256":TARGET,"files":report_files,
        "raw_decoder_mask_pairs":len(rows),"validated_grid_points":len(files)*11*2*12,
        "baseline_tactics":len(files),"mutated_inputs":len(files)*11,
        "original_normalization_cases":len(inputs),"normalization_mismatches":0,
        "different_first_second_slots":sum(len(r["different_mask_slots"]) for r in report_files),
        "mutation":"replace one second mask with 0x0001, or 0x0202 if it was already 0x0001; grids unchanged",
        "original_functions":["0x005B3560","0x005B59A0","0x005B5A60","0x005B73A0","0x005B7E60"],
        "in_memory_relocations":["three references to 0x009CC368","two formation-dispatch operands","eight formation jump-table entries"],
        "game_entrypoint_executed":False,"original_files_modified":False,
        "sources_sha256":{p:digest(ROOT/p) for p in source_paths},
        "oracle_sha256":digest(output),"bundle_sha256":digest(bundle),
        "compiler":run([CC,"-dumpfullversion"])[0],"odin":run([ODIN,"version"])[0],
        "limitations":["partial Odin PCT parser, not an Odin port of mask reconstruction",
                       "PCT versions present locally only; no TCT import or full loader",
                       "UI circle/arrow semantics and possession-state naming not confirmed live",
                       "40 local tactics; no exhaustive geometry or malformed-grid oracle testing"]
    }
    path=ROOT/"research/experiments/tactics-normalization-result.json"
    path.write_text(json.dumps(report,indent=2)+"\n")
    print(f"Odin decoded {len(files)} tactics / {len(rows)} mask pairs")
    print(f"Original x86: {len(inputs)} normalization cases, zero differences")
    print(f"Different first/second slots: {report['different_first_second_slots']}")
    print("Report: "+str(path.relative_to(ROOT)))


if __name__=="__main__":main()
