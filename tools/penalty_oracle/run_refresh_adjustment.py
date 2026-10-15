#!/usr/bin/env python3
"""Compare original refresh adjustment fragment with Odin."""
import json
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
output=ROOT/'build/refresh-adjustment.bin'
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/refresh_adjustment.c','-o','build/refresh_adjustment_oracle.exe'])
run([ODIN,'build','tools/check_refresh_adjustment','-o:speed','-out:build/check_refresh_adjustment'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/refresh_adjustment_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed refresh adjustment' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_refresh_adjustment'),str(output)])
count=int(text);assert count==2*16*4*65536
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/sim/penalty/refresh_adjustment.odin','src/sim/penalty/penalty.odin','tools/check_refresh_adjustment/main.odin','tools/penalty_oracle/refresh_adjustment.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_refresh_adjustment.py','tools/penalty_oracle/run.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'original_fragment':'0x006EC3F0..0x006EC4CC','comparisons':count,'mismatches':0,'comparison':'Exact signed byte after original wrap and clamp','axes':['all int16 object+0x33','all int16 object+0x31'],'profiles':16,'contexts':['null match','mask 0','mask 1','mask 0x101'],'sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'limitations':['Only integer adjustment preceding common field/modifier creation','No full refresh or match capture','Both int16 axes exhausted independently, not all pairs','Finite staff-byte profiles, not all triples','Valid sides and slots; original getter used']}
(ROOT/'research/experiments/refresh-adjustment-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({'comparisons':count,'mismatches':0}))
