#!/usr/bin/env python3
"""Verify four original pointer-identity relationship predicates."""
import json
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
output=ROOT/'build/derived-head.bin'
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/derived_head.c','-o','build/derived_head_oracle.exe'])
run([ODIN,'build','tools/check_derived_head','-o:speed','-out:build/check_derived_head'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/derived_head_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed derived_head' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_derived_head'),str(output)])
cases=int(text);assert cases==3*16*8*256
comparisons=cases*6
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/sim/penalty/derived_goalkeeper_seed.odin','src/sim/penalty/derived_head.odin','src/sim/penalty/derived.odin','src/sim/penalty/refresh_common.odin','src/sim/penalty/refresh_float.odin','src/sim/penalty/penalty.odin','tools/penalty_oracle/derived_head.c','tools/check_derived_head/main.odin','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','tools/penalty_oracle/run_derived_head.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'original_interval':'0x006EF840..0x006EFA24','precisions':[24,53,64],'cases':cases,'comparisons':comparisons,'mismatches':0,'sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'limitations':['First six initial int16 fields only; remaining57 and connection to positional penalty remain pending','All256 signed seed bytes;16 float-bit patterns including signed zeros, near-integer and near-wrap values','Consumed float input contract zero or 2^-32<=abs(value)<=2^24; no NaN/infinity/subnormal claims','Original __ftol executes before signed16 extension and integer averaging; game file unchanged']}
(ROOT/'research/experiments/derived-head-result.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps({k:report[k] for k in ['cases','comparisons','mismatches']}))
