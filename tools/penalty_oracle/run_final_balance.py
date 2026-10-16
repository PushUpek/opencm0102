#!/usr/bin/env python3
"""Verify four original pointer-identity relationship predicates."""
import json
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
output=ROOT/'build/final-balance.bin'
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/final_balance.c','-o','build/final_balance_oracle.exe'])
run([ODIN,'build','tools/check_final_balance','-o:speed','-out:build/check_final_balance'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/final_balance_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed final balance' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_final_balance'),str(output)])
cases=int(text);assert cases==2*3*16*16*144
comparisons=cases*34
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/sim/penalty/working_relations.odin','src/sim/penalty/working_final_balance.odin','src/sim/penalty/working_relation_corrections.odin','src/sim/penalty/refresh_float.odin','src/sim/penalty/penalty.odin','src/sim/penalty/refresh_earlier.odin','tools/penalty_oracle/final_balance.c','tools/check_final_balance/main.odin','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','tools/penalty_oracle/run_final_balance.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'original_interval':'0x006EEBDA..0x006EECA9','phases':['0x006EEC43','0x006EECA9'],'precisions':[24,53,64],'cases':cases,'comparisons':comparisons,'mismatches':0,'sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'limitations':['Isolated final fragment; continuous input resolution is checked separately','Two ordered numerator branches, signed int32 extremes, denominator<=0 and numerator<0 guards, null saved link','Includes exact 101*40/4000 threshold and neighboring denominators; PC24/53/64','Finite zero or 2^-32<=abs(value)<=2^32 including signed zeros; nearest-even masked exceptions','Private mapped image; game files unchanged']}
(ROOT/'research/experiments/final-balance-result.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps({k:report[k] for k in ['cases','comparisons','mismatches']}))
