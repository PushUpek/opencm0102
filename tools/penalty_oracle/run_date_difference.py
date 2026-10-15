#!/usr/bin/env python3
"""Compare original date difference fragment with Odin."""
import json
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
output=ROOT/'build/date-difference.bin'
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/date_difference.c','-o','build/date_difference_oracle.exe'])
run([ODIN,'build','tools/check_date_difference','-o:speed','-out:build/check_date_difference'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/date_difference_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed date difference' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_date_difference'),str(output)])
count=int(text);assert count==46*65536
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/legacy/date/difference.odin','src/sim/penalty/penalty.odin','tools/check_date_difference/main.odin','tools/penalty_oracle/date_difference.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_date_difference.py','tools/penalty_oracle/run.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'original_function':'0x0054CDB0','comparisons':count,'mismatches':0,'sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'limitations':['Raw signed day and unsigned year fields; no civil-date interpretation','Finite year boundaries and adjacent-year pairs, full first-day int16','CRT registration skipped with initialized static flag; original date loops execute','Port returns difference, not scratch static state','No live match']}
(ROOT/'research/experiments/date-difference-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({'comparisons':count,'mismatches':0}))
