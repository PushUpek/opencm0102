#!/usr/bin/env python3
"""Compare original x86 with the Odin port, with explicit x87 precision."""
import json
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
output=ROOT/'build/tactic_predicate.bin'
run([CC,'-O2','-Wall','-Wextra','-Wl,--image-base,0x10000000','tools/penalty_oracle/tactic_predicate.c','-o','build/tactic_predicate_oracle.exe'])
run([ODIN,'build','tools/check_tactic_predicate','-o:speed','-out:build/check_tactic_predicate'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/tactic_predicate_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed tactic predicate' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_tactic_predicate'),str(output)])
count=int(text);assert count==5767168
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/legacy/tactics/predicate.odin','src/legacy/tactics/pct.odin','src/legacy/match/opponent_predicate.odin','src/legacy/match/positions.odin','tools/check_tactic_predicate/main.odin','tools/penalty_oracle/tactic_predicate.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_tactic_predicate.py','tools/penalty_oracle/run.py']
report={'target_sha256':TARGET,'comparisons':count,'mismatches':0,'original_functions':['0x005B8DC0','0x006D5B20','0x005B2AE0'],'corpus':'All u16 masks in each slot and each half, both selected sides; opposite team alternates between rejecting and accepting masks','sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'limitations':['Stable valid tactic records only','Single variable mask; finite corpus does not exhaust all 22-mask combinations','No live match']}
(ROOT/'research/experiments/tactic-predicate-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({'comparisons':count,'mismatches':0}))
