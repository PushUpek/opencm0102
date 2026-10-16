#!/usr/bin/env python3
"""Verify four original pointer-identity relationship predicates."""
import json
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
output=ROOT/'build/relation-corrections.bin'
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/relation_corrections.c','-o','build/relation_corrections_oracle.exe'])
run([ODIN,'build','tools/check_relation_corrections','-o:speed','-out:build/check_relation_corrections'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/relation_corrections_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed relation corrections' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_relation_corrections'),str(output)])
cases=int(text);assert cases==4*3*2*16*256
comparisons=cases*34
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/sim/penalty/working_relations.odin','src/sim/penalty/working_relation_corrections.odin','src/sim/penalty/refresh_float.odin','src/sim/penalty/penalty.odin','src/sim/penalty/refresh_earlier.odin','tools/penalty_oracle/relation_corrections.c','tools/check_relation_corrections/main.odin','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','tools/penalty_oracle/run_relation_corrections.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'original_interval':'0x006EE745..0x006EEA75','phases':['0x006EE82B','0x006EE918','0x006EE9B2','0x006EEA75'],'precisions':[24,53,64],'cases':cases,'comparisons':comparisons,'mismatches':0,'sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'limitations':['Isolated four correction stages; continuous prefix integration remains separate','Original relation helpers execute; no mocked relationship predicates','Both sides, independent club/manager identities, null relation records and targets, conflicting group matches','Finite values zero or 2^-32<=abs(value)<=2^32 including signed zeros; signed-byte boundaries; nearest-even masked x87','Private mapped image; original game files unchanged']}
(ROOT/'research/experiments/relation-corrections-result.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps({k:report[k] for k in ['cases','comparisons','mismatches']}))
