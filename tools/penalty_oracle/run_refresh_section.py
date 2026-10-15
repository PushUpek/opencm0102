#!/usr/bin/env python3
"""Compare original refresh section fragment with Odin."""
import json
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
output=ROOT/'build/refresh-section.bin'
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/refresh_section.c','-o','build/refresh_section_oracle.exe'])
run([ODIN,'build','tools/check_refresh_section','-o:speed','-out:build/check_refresh_section'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/refresh_section_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed refresh section' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_refresh_section'),str(output)])
count=int(text);assert count==3*16*8*12*256
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/sim/penalty/refresh_section.odin','src/sim/penalty/refresh_modifier.odin','src/sim/penalty/refresh_common.odin','src/sim/penalty/refresh_float.odin','src/sim/penalty/penalty.odin','tools/check_refresh_section/main.odin','tools/penalty_oracle/refresh_section.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_refresh_section.py','tools/penalty_oracle/run.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'original_interval':'0x006EC647..0x006ECA83','original_helpers':['0x0053CE90','0x004CF5F0','0x00540A50 (no alias branch)','0x00945640','0x0053B900','0x006C38C0'],'cases':count,'comparisons':count*3,'mismatches':0,'precisions':[24,53,64],'fields_compared':['common int16','modifier binary32 bits','helper signed byte'],'profiles':16,'paths':8,'late_configurations':12,'packed_byte_values':256,'sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'limitations':['Earlier floats and correction are supplied, not generated','Alias resolver only exercised with club+0x53 null; general alias generation remains unported','Lookup API requires known resolved club ID on fallback or returns ok=false','Does not start at full refresh entrypoint; earlier local +0x18 and +0x1C supplied','Positive residual branches are unreachable after signed guard; no coverage claimed','Finite input corpus; no live match']}
(ROOT/'research/experiments/refresh-section-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({'cases':count,'comparisons':count*3,'mismatches':0}))
