#!/usr/bin/env python3
"""Verify the next three groups of derived int16 input stores."""
import json
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
output=ROOT/'build/derived-tail.bin'
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/derived_tail.c','-o','build/derived_tail_oracle.exe'])
run([ODIN,'build','tools/check_derived_tail','-o:speed','-out:build/check_derived_tail'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/derived_tail_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed derived_tail' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_derived_tail'),str(output)])
cases,comparisons=map(int,text.split());assert cases==3*3*16*8*256 and comparisons==3*16*8*256*78
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/sim/penalty/derived_goalkeeper_seed.odin','src/sim/penalty/derived_tail.odin','src/sim/penalty/derived_opening.odin','src/sim/penalty/derived_head.odin','src/sim/penalty/derived.odin','src/sim/penalty/refresh_common.odin','src/sim/penalty/refresh_float.odin','src/sim/penalty/penalty.odin','tools/penalty_oracle/derived_tail.c','tools/check_derived_tail/main.odin','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','tools/penalty_oracle/run_derived_tail.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'original_interval':'0x006EFC1C..0x006F0425','precisions':[24,53,64],'cases':cases,'comparisons':comparisons,'mismatches':0,'sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'limitations':['Last45 inputs in three prefix phases of8/25/45 fields; positional penalty and auxiliary byte computations remain separate','16 float-bit patterns over16 spatial profiles and8 shifts,256 raw values; signed zeros and near-wrap values','Consumed float input contract zero or 2^-32<=abs(value)<=2^24; no NaN/infinity/subnormal claims','Original __ftol executes before signed16 extension and integer averaging; game file unchanged']}
(ROOT/'research/experiments/derived-tail-result.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps({k:report[k] for k in ['cases','comparisons','mismatches']}))
