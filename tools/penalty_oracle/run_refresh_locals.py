#!/usr/bin/env python3
"""Compare original refresh locals fragment with Odin."""
import json
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
output=ROOT/'build/refresh-locals.bin'
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/refresh_locals.c','-o','build/refresh_locals_oracle.exe'])
run([ODIN,'build','tools/check_refresh_locals','-o:speed','-out:build/check_refresh_locals'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/refresh_locals_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed refresh locals' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_refresh_locals'),str(output)])
count=int(text);assert count==3*32*4*256
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/sim/penalty/refresh_locals.odin','src/sim/penalty/refresh_source.odin','src/sim/penalty/refresh_earlier.odin','src/sim/penalty/refresh_float.odin','src/sim/penalty/refresh_common.odin','src/sim/penalty/refresh_modifier.odin','src/sim/penalty/penalty.odin','src/legacy/date/difference.odin','src/legacy/match/source_selection.odin','research/experiments/source-selector-static.json','tools/check_refresh_locals/main.odin','tools/penalty_oracle/refresh_locals.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_refresh_locals.py','tools/penalty_oracle/run.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'original_interval':'0x006EC0C0..0x006EC349','cases':count,'comparisons':count*5,'mismatches':0,'precisions':[24,53,64],'sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'limitations':['Valid non-null source records; club parent traversal and general aliases excluded','First selection called before interval; second selection executes inside interval','Finite profiles; not entire refresh or live match','Source slots 11..19 produce zero mask through original reader']}
(ROOT/'research/experiments/refresh-locals-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({'cases':count,'comparisons':count*5,'mismatches':0}))
