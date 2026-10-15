#!/usr/bin/env python3
"""Compare original refresh common fragment with Odin."""
import json
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
output=ROOT/'build/refresh-common.bin'
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/refresh_common.c','-o','build/refresh_common_oracle.exe'])
run([ODIN,'build','tools/check_refresh_common','-o:speed','-out:build/check_refresh_common'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/refresh_common_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed refresh common' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_refresh_common'),str(output)])
counts=list(map(int,text.split()));assert counts==[3*16*2*65536,3*16*65536,3*16*4*65536]
count=sum(counts)
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/sim/penalty/refresh_common.odin','src/sim/penalty/refresh_float.odin','src/sim/penalty/penalty.odin','tools/check_refresh_common/main.odin','tools/penalty_oracle/refresh_common.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_refresh_common.py','tools/penalty_oracle/run.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'original_fragments':['0x006EC647..0x006EC699 / 0x006EC78C','0x006EC890..0x006EC8C3','0x006EC9C6..0x006ECA83'],'comparisons':count,'initial_comparisons':counts[0],'adjust_comparisons':counts[1],'finish_comparisons':counts[2],'mismatches':0,'precisions':[24,53,64],'comparison':'Exact int16 including low-word wraps','sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'limitations':['Three closed arithmetic stages, not the whole interval or full refresh','Intervening helper calls and modifier updates are not executed','Initial floats are supplied; finite context profiles','All int16 primary inputs exhausted, not all input combinations','Initial API float domain: zero or 2^-32<=abs(value)<=65536','No live match']}
(ROOT/'research/experiments/refresh-common-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({'comparisons':count,'mismatches':0}))
