#!/usr/bin/env python3
"""Compare two original working attribute fragments bit for bit with Odin."""
import json
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
output=ROOT/'build/b5-curve.bin'
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/b5_curve.c','-o','build/b5_curve_oracle.exe'])
run([ODIN,'build','tools/check_b5_curve','-o:speed','-out:build/check_b5_curve'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/b5_curve_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed b5 curve' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_b5_curve'),str(output)])
count=int(text);assert count==491520
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/sim/penalty/working_b5.odin','src/sim/penalty/working_heading.odin','src/sim/penalty/working_power.odin','src/sim/penalty/refresh_float.odin','src/sim/penalty/penalty.odin','tools/check_b5_curve/main.odin','tools/penalty_oracle/b5_curve.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_b5_curve.py','tools/penalty_oracle/run.py']
report={'target_sha256':TARGET,'comparisons':count,'mismatches':0,'original_interval':'0x006ED026..0x006ED086','precisions':[24,53,64],'sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'limitations':['Bounded Q96 approximation, final binary32 checked; internal 80-bit intermediates not compared','Finite corpus including zero/subnormal final-output shortcut, exponents 2.200000047683716 then binary64 1.2 with threshold 16','No live match']}
(ROOT/'research/experiments/b5-curve-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({'comparisons':count,'mismatches':0}))
