#!/usr/bin/env python3
"""Compare two original working attribute fragments bit for bit with Odin."""
import json,struct
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
output=ROOT/'build/working-99.bin'
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/working_99.c','-o','build/working_99_oracle.exe'])
run([ODIN,'build','tools/check_working_99','-o:speed','-out:build/check_working_99'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/working_99_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed working 99' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_working_99'),str(output)])
count=int(text);assert count==3*(8*16*256+65536)*8
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/sim/penalty/working_power.odin','src/sim/penalty/refresh_earlier.odin','tools/penalty_oracle/working_99_fixture.h','src/sim/penalty/working_99.odin','src/sim/penalty/refresh_float.odin','src/sim/penalty/refresh_common.odin','src/sim/penalty/penalty.odin','tools/check_working_99/main.odin','tools/penalty_oracle/working_99.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_working_99.py','tools/penalty_oracle/run.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'original_fragments':['0x006ECDCA..0x006ECEF6'],'comparisons':count,'mismatches':0,'precisions':[24,53,64],'sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'limitations':['Finite modifier zero or magnitude in [2^-32,65536]; no subnormals/NaN/Inf','Original +0x99 fragment and mask readers execute; upstream generator external','All signed skills with selected common/modifier patterns; all u16 masks sampled; valid/missing match and invalid slots; sides 0/1','Real 0x0053B900 classification executes on related IDs 89,90,-1,99 and high flags 0/1','Q96 nonlinear model shares the separately validated bounded power approximation; internal 80-bit intermediates not compared','No live match']}
eligible,changed=0,0
for group in struct.iter_unpack('<8I',output.read_bytes()):
 assert group[0]==group[2]==group[4]==group[6]==group[3]==group[7], 'Unexpected modern/high bypass result'
 assert group[1]==group[5], 'Old related record result differs by ID'
 eligible+=struct.unpack('<f',struct.pack('<I',group[0]))[0]>16
 changed+=group[1]!=group[3]
assert eligible>0 and changed>0, 'Corpus did not exercise nonlinear classifier gating'
report['nonlinear_guard_eligible_groups']=eligible
report['groups_with_changed_output_suppressed_by_modern_record']=changed
(ROOT/'research/experiments/working-99-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({'comparisons':count,'mismatches':0}))
