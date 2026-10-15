#!/usr/bin/env python3
"""Compare two original working attribute fragments bit for bit with Odin."""
import json
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
output=ROOT/'build/working-95.bin'
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/working_95.c','-o','build/working_95_oracle.exe'])
run([ODIN,'build','tools/check_working_95','-o:speed','-out:build/check_working_95'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/working_95_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed working 95' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_working_95'),str(output)])
count=int(text);assert count==3*(8*16*256+65536)
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/sim/penalty/working_float.odin','src/sim/penalty/refresh_float.odin','src/sim/penalty/refresh_common.odin','src/sim/penalty/penalty.odin','tools/check_working_95/main.odin','tools/penalty_oracle/working_95.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_working_95.py','tools/penalty_oracle/run.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'original_fragments':['0x006ECD32..0x006ECDC9'],'comparisons':count,'mismatches':0,'precisions':[24,53,64],'sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'limitations':['Finite modifier zero or magnitude in [2^-32,65536]; no subnormals/NaN/Inf','Original full +0x95 fragment and mask readers execute; upstream generator external','All signed skills with selected common/modifier patterns; all u16 masks sampled; valid/missing match and invalid slots; sides 0/1','No live match']}
(ROOT/'research/experiments/working-95-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({'comparisons':count,'mismatches':0}))
