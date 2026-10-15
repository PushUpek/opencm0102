#!/usr/bin/env python3
"""Compare the original age-adjusted +0x7D base with Odin bit for bit."""
import json
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
output=ROOT/'build/working-8d-base.bin'
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/working_8d_base.c','-o','build/working_8d_base_oracle.exe'])
run([ODIN,'build','tools/check_working_8d_base','-o:speed','-out:build/check_working_8d_base'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/working_8d_base_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed working 8d base' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_working_8d_base'),str(output)])
count=int(text);assert count==3*8*256*7
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/sim/penalty/working_8d.odin','src/sim/penalty/penalty.odin','src/sim/penalty/refresh_float.odin','src/sim/penalty/refresh_common.odin','tools/check_working_8d_base/main.odin','tools/penalty_oracle/working_8d_base.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_working_8d_base.py','tools/penalty_oracle/run.py']
report={'target_sha256':TARGET,'comparisons':count,'mismatches':0,'original_fragment':'0x006ECBCA..0x006ECC06','precisions':[24,53,64],'skills':'All signed bytes','common':[-32768,-1,0,150,151,32766,32767],'sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'limitations':['Base only; club and mask corrections excluded','Finite input corpus, no live match','Common, modifier and skill supplied; later opponent-mask and nonlinear corrections excluded']}
(ROOT/'research/experiments/working-8d-base-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({'comparisons':count,'mismatches':0}))
