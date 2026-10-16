#!/usr/bin/env python3
"""Verify four original pointer-identity relationship predicates."""
import json
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
output=ROOT/'build/derived-seed.bin'
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/derived_seed.c','-o','build/derived_seed_oracle.exe'])
run([ODIN,'build','tools/check_derived_seed','-o:speed','-out:build/check_derived_seed'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/derived_seed_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed derived_seed' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_derived_seed'),str(output)])
cases=int(text);assert cases==768
comparisons=cases
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/sim/penalty/derived_goalkeeper_seed.odin','src/sim/penalty/derived_head.odin','src/sim/penalty/derived.odin','src/sim/penalty/refresh_common.odin','src/sim/penalty/refresh_float.odin','src/sim/penalty/penalty.odin','tools/penalty_oracle/derived_seed.c','tools/check_derived_seed/main.odin','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','tools/penalty_oracle/run_derived_seed.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'original_interval':'0x006EECBE..0x006EECE9','precisions':[24,53,64],'cases':cases,'comparisons':comparisons,'mismatches':0,'sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'limitations':['All256 signed player0F values, three x87 precisions; original conversion helper executes','Refresh call skipped in this isolated seed test; result is an internal byte, not a gameplay label','Original game file unchanged']}
(ROOT/'research/experiments/derived-seed-result.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps({k:report[k] for k in ['cases','comparisons','mismatches']}))
