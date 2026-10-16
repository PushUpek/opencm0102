#!/usr/bin/env python3
"""Verify four original pointer-identity relationship predicates."""
import json
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
output=ROOT/'build/relation-helpers.bin'
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/relation_helpers.c','-o','build/relation_helpers_oracle.exe'])
run([ODIN,'build','tools/check_relation_helpers','-o:speed','-out:build/check_relation_helpers'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/relation_helpers_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed relation helpers' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_relation_helpers'),str(output)])
comparisons=int(text);assert comparisons==4096*8*3*4
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/sim/penalty/working_relations.odin','tools/penalty_oracle/relation_helpers.c','tools/check_relation_helpers/main.odin','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','tools/penalty_oracle/run_relation_helpers.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'functions':['0x00547D60','0x00547D30','0x00547810','0x00547840'],'cases':4096*8*3,'comparisons':comparisons,'mismatches':0,'sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'limitations':['Standalone original helpers; refresh correction integration remains pending','Tokens model pointer identity; two native objects deliberately share the same stored ID','All 4096 match masks across twelve slots; null staff, relation record and target; duplicate matches and null or nonmatching slots','Private mapped image; original game files unchanged']}
(ROOT/'research/experiments/relation-helpers-result.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps({k:report[k] for k in ['cases','comparisons','mismatches']}))
