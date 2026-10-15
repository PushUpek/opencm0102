#!/usr/bin/env python3
"""Compare original x86 with the Odin port, with explicit x87 precision."""
import json
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
output=ROOT/'build/human_control.bin'
run([CC,'-O2','-Wall','-Wextra','-Wl,--image-base,0x10000000','tools/penalty_oracle/human_control.c','-o','build/human_control_oracle.exe'])
run([ODIN,'build','tools/check_human_control','-o:speed','-out:build/check_human_control'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/human_control_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed human control' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_human_control'),str(output)])
count=int(text);assert count==1184
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/legacy/match/human_control.odin','src/legacy/match/source_selection.odin','tools/check_human_control/main.odin','tools/penalty_oracle/human_control.c','tools/penalty_oracle/human_control_fixture.h','tools/penalty_oracle/main.c','tools/penalty_oracle/run_human_control.py','tools/penalty_oracle/run.py']
report={'target_sha256':TARGET,'comparisons':count,'mismatches':0,'original_call':'0x00600A50(club,0,1,NULL,0)','sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'limitations':['Valid non-null clubs, valid session indices, fixed arguments only','Parent traversal and diagnostics excluded; unsupported traversal rejected','No live match']}
(ROOT/'research/experiments/human-control-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({'comparisons':count,'mismatches':0}))
