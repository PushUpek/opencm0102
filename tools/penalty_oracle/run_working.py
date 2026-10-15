#!/usr/bin/env python3
"""Compare two original working attribute fragments bit for bit with Odin."""
import json
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
output=ROOT/'build/working-attributes.bin'
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/working.c','-o','build/working_oracle.exe'])
run([ODIN,'build','tools/check_working','-o:speed','-out:build/check_working'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/working_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed working attributes' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_working'),str(output)])
count=int(text);assert count==3*6*8*65536*2
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/sim/penalty/working.odin','src/sim/penalty/penalty.odin','tools/check_working/main.odin','tools/penalty_oracle/working.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_working.py','tools/penalty_oracle/run.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'original_fragments':['0x006ECCF0..0x006ECD31','0x006ECEF7..0x006ECF3E'],'comparisons':count,'mismatches':0,'comparison':'Exact binary32 bit patterns','precisions':[24,53,64],'common_field':'All int16 values','skills':[0,1,10,20,-128,127],'modifiers':[0,2**-16,-2**-16,0.125,5.5,20,65536,-65536],'sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'limitations':['Partial refresh: only Decisions and Handling fragments','Modifier is an input, earlier calculation not ported','API restricts modifier to finite multiples of 2^-16 with absolute value <=65536','Corpus does not exhaust all supported skills or modifiers','No live match capture, GUI or later int16 fields']}
(ROOT/'research/experiments/working-attributes-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({'comparisons':count,'mismatches':0}))
