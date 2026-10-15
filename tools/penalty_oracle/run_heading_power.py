#!/usr/bin/env python3
"""Compare two original working attribute fragments bit for bit with Odin."""
import json
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
output=ROOT/'build/heading-power.bin'
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/heading_power.c','-o','build/heading_power_oracle.exe'])
run([ODIN,'build','tools/check_heading_power','-o:speed','-out:build/check_heading_power'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/heading_power_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed heading power' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_heading_power'),str(output)])
count=int(text);assert count==393216
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/sim/penalty/working_heading.odin','src/sim/penalty/working_power.odin','src/sim/penalty/refresh_float.odin','src/sim/penalty/penalty.odin','tools/check_heading_power/main.odin','tools/penalty_oracle/heading_power.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_heading_power.py','tools/penalty_oracle/run.py']
report={'target_sha256':TARGET,'comparisons':count,'mismatches':0,'original_interval':'0x006ECF74..0x006ECFAD','precisions':[24,53,64],'sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'limitations':['Bounded Q96 approximation, final binary32 checked; internal 80-bit intermediates not compared','Finite input corpus; exponent is original binary64 1.2, threshold 18','No live match']}
(ROOT/'research/experiments/heading-power-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({'comparisons':count,'mismatches':0}))
