#!/usr/bin/env python3
"""Compare original x86 with the Odin port, with explicit x87 precision."""
import json
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
output=ROOT/'build/working_staff_score.bin'
run([CC,'-O2','-Wall','-Wextra','-Wl,--image-base,0x10000000','tools/penalty_oracle/working_staff_score.c','-o','build/working_staff_score_oracle.exe'])
run([ODIN,'build','tools/check_working_staff_score','-o:speed','-out:build/check_working_staff_score'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/working_staff_score_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed working staff score' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_working_staff_score'),str(output)])
count=int(text);assert count==1376256
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/sim/penalty/working_finish.odin', 'src/sim/penalty/penalty.odin', 'src/sim/penalty/refresh_float.odin', 'src/sim/penalty/refresh_common.odin', 'tools/check_working_staff_score/main.odin', 'tools/penalty_oracle/working_staff_score.c', 'tools/penalty_oracle/main.c', 'tools/penalty_oracle/run_working_staff_score.py', 'tools/penalty_oracle/run.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'comparisons':count,'mismatches':0,'original_fragment':'0x00544410..0x00544496 + original 0x00945640','precisions':[24,53,64],'sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'limitations':['All int16 field04 values; signed field21 values -128,-1,0,1,10,20,127', 'Finite corpus; no live match']}
(ROOT/'research/experiments/working-staff-score-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({'comparisons':count,'mismatches':0}))
