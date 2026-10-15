#!/usr/bin/env python3
"""Compare original refresh source fragment with Odin."""
import json
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
output=ROOT/'build/refresh-source.bin'
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/refresh_source.c','-o','build/refresh_source_oracle.exe'])
run([ODIN,'build','tools/check_refresh_source','-o:speed','-out:build/check_refresh_source'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/refresh_source_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed refresh source' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_refresh_source'),str(output)])
count=int(text);assert count==3*16*7*256
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/sim/penalty/refresh_source.odin','src/sim/penalty/refresh_modifier.odin','src/sim/penalty/refresh_common.odin','src/legacy/date/difference.odin','src/sim/penalty/refresh_common.odin','src/sim/penalty/refresh_float.odin','src/sim/penalty/penalty.odin','tools/check_refresh_source/main.odin','tools/penalty_oracle/refresh_source.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_refresh_source.py','tools/penalty_oracle/run.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'original_function':'0x006EBD70','cases':count,'comparisons':count*2,'mismatches':0,'precisions':[24,53,64],'sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'limitations':['Original full helper exercised on finite synthetic valid records','General club aliases remain unported; no-alias path only','Date static initialization flag pre-set to skip CRT registration','Only low signed return byte and link adjustment compared','No live match']}
(ROOT/'research/experiments/refresh-source-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({'cases':count,'comparisons':count*2,'mismatches':0}))
