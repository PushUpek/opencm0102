#!/usr/bin/env python3
"""Compare original x86 with the Odin port, with explicit x87 precision."""
import json
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
output=ROOT/'build/working_attribute.bin'
run([CC,'-O2','-Wall','-Wextra','-Wl,--image-base,0x10000000','tools/penalty_oracle/working_attribute.c','-o','build/working_attribute_oracle.exe'])
run([ODIN,'build','tools/check_working_attribute','-o:speed','-out:build/check_working_attribute'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/working_attribute_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed working attribute' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_working_attribute'),str(output)])
count=int(text);assert count==196608
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/legacy/match/working_attribute.odin','src/legacy/match/human_control.odin','src/legacy/match/source_selection.odin','src/legacy/match/positions.odin','src/legacy/tactics/pct.odin','src/sim/penalty/working_base.odin','src/sim/penalty/working_finish.odin','src/sim/penalty/penalty.odin','src/sim/penalty/refresh_float.odin','src/sim/penalty/refresh_common.odin','tools/check_working_attribute/main.odin','tools/penalty_oracle/working_attribute.c','tools/penalty_oracle/human_control_fixture.h','tools/penalty_oracle/main.c','tools/penalty_oracle/run_working_attribute.py','tools/penalty_oracle/run.py']
report={'target_sha256':TARGET,'scenarios':count,'comparisons':count*2,'mismatches':0,'original_fragment':'0x006ECA84..0x006ECBC9 with actual resolver, staff score, truncation and mask readers','precisions':[24,53,64],'sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'limitations':['Valid match and side 0/1, stable snapshots','No parent traversal or diagnostics','Common and modifier supplied; prefix integration separate','Finite corpus; no live match']}
(ROOT/'research/experiments/working-attribute-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({'scenarios':count,'comparisons':count*2,'mismatches':0}))
