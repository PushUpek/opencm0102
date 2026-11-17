#!/usr/bin/env python3
"""Compare original source setter fragment with Odin."""
import json,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
output=ROOT/'build/source-setter.bin'
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/source_setter.c','-o','build/source_setter_oracle.exe'])
run([ODIN,'build','tools/check_source_setter','-o:speed','-out:build/check_source_setter'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/source_setter_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed source setter' not in log:raise RuntimeError(log)
repeat=output.with_name(output.stem+'-repeat.bin')
run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/source_setter_oracle.exe'),str(original),'Z:'+str(repeat).replace('/','\\')])
assert output.read_bytes()==repeat.read_bytes()
text,_=run([str(ROOT/'build/check_source_setter'),str(output)])
count=int(text);assert count==32*7*3*20*25
for offset in [0,4,8]:
 raw=bytearray(output.read_bytes());raw[offset]^=1;changed=output.with_name(output.stem+'-mutated-'+str(offset)+'.bin');changed.write_bytes(raw)
 result=subprocess.run([str(ROOT/'build/check_source_setter'),str(changed)],cwd=ROOT,capture_output=True,text=True);assert result.returncode==3
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/legacy/match/source_selection.odin','research/experiments/source-selector-static.json','tools/check_source_setter/main.odin','tools/penalty_oracle/source_setter.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_source_setter.py','tools/penalty_oracle/run.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'original_functions':['0x00897760','0x008982B0','0x00600A50 (managed/no-parent paths)','0x005409B0','0x0053B900'],'cases':count,'repeat_identical':True,'mutations_rejected':3,'comparisons':count*3,'mismatches':0,'sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'limitations':['Valid non-null club and in-range staff records','Parent-club chain traversal remains unsupported','Invalid mapped rows triggering original diagnostic UI not tested','Finite profiles; no live game state']}
(ROOT/'research/experiments/source-setter-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({'cases':count,'repeat_identical':True,'mutations_rejected':3,'comparisons':count*3,'mismatches':0}))
