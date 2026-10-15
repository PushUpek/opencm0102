#!/usr/bin/env python3
"""Compare original refresh earlier fragment with Odin."""
import json
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
output=ROOT/'build/refresh-earlier.bin'
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/refresh_earlier.c','-o','build/refresh_earlier_oracle.exe'])
run([ODIN,'build','tools/check_refresh_earlier','-o:speed','-out:build/check_refresh_earlier'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/refresh_earlier_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed refresh earlier' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_refresh_earlier'),str(output)])
count=int(text);assert count==3*16*7*16*256
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/sim/penalty/refresh_earlier.odin','src/sim/penalty/refresh_source.odin','src/sim/penalty/refresh_modifier.odin','src/sim/penalty/refresh_common.odin','src/legacy/date/difference.odin','src/sim/penalty/refresh_common.odin','src/sim/penalty/refresh_float.odin','src/sim/penalty/penalty.odin','tools/check_refresh_earlier/main.odin','tools/penalty_oracle/refresh_earlier.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_refresh_earlier.py','tools/penalty_oracle/run.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'original_fragments':['0x006EC0C7..0x006EC0F6','0x006EC244..0x006EC349','0x006EC3B7..0x006EC3EF','0x006EC4CD..0x006EC646'],'cases':count,'comparisons':count*5,'mismatches':0,'precisions':[24,53,64],'age':'All signed byte values','sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'limitations':['Source selection 0x00897590 is external; fixture uses the same object for selected and current players','Intervening creation of local +0x24/+0x28 is not ported; original scratch fields initialized to zero','Original source helper executes; no general alias generation','Three original numerical fragments plus chained context fragment, not whole 0x006EC010','Finite profiles and team-factor values, no live match']}
(ROOT/'research/experiments/refresh-earlier-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({'cases':count,'comparisons':count*5,'mismatches':0}))
