#!/usr/bin/env python3
"""Compare original refresh float fragment with Odin."""
import json
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
output=ROOT/'build/refresh-float.bin'
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/refresh_float.c','-o','build/refresh_float_oracle.exe'])
run([ODIN,'build','tools/check_refresh_float','-o:speed','-out:build/check_refresh_float'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/refresh_float_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed refresh float' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_refresh_float'),str(output)])
count=int(text);assert count==3*16*6*3*256
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/sim/penalty/refresh_float.odin','src/sim/penalty/penalty.odin','tools/check_refresh_float/main.odin','tools/penalty_oracle/refresh_float.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_refresh_float.py','tools/penalty_oracle/run.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'original_fragment':'0x006EC4CD..0x006EC646','comparisons':count,'mismatches':0,'comparison':'Exact binary32 bits','precisions':[24,53,64],'counter':'All signed byte values','profiles':16,'paths':6,'masks':[0,1,257],'sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'limitations':['Earlier local +0x18 is supplied, not generated','Not the final local +0x14 modifier or full +0x3B calculation','API limits earlier value to zero or finite 2^-32<=absolute value<=65536','Finite context profiles, not exhaustive combinations','Valid context pointers, sides and slots; no live match']}
(ROOT/'research/experiments/refresh-float-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({'comparisons':count,'mismatches':0}))
