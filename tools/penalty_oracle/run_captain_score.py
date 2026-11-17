#!/usr/bin/env python3
"""Compare original captain score fragment with Odin."""
import json,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
output=ROOT/'build/captain-score.bin'
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/captain_score.c','-o','build/captain_score_oracle.exe'])
run([ODIN,'build','tools/check_captain_score','-o:speed','-out:build/check_captain_score'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/captain_score_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed captain score' not in log:raise RuntimeError(log)
repeat=output.with_name(output.stem+'-repeat.bin')
run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/captain_score_oracle.exe'),str(original),'Z:'+str(repeat).replace('/','\\')])
assert output.read_bytes()==repeat.read_bytes()
text,_=run([str(ROOT/'build/check_captain_score'),str(output)])
count=int(text);assert count==3*16*7*256
for offset in [0,1,2]:
 raw=bytearray(output.read_bytes());raw[offset]^=1;changed=output.with_name(output.stem+'-mutated-'+str(offset)+'.bin');changed.write_bytes(raw)
 result=subprocess.run([str(ROOT/'build/check_captain_score'),str(changed)],cwd=ROOT,capture_output=True,text=True);assert result.returncode==3
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/sim/penalty/captain_score.odin','src/sim/penalty/refresh_source.odin','src/sim/penalty/refresh_modifier.odin','src/sim/penalty/refresh_common.odin','src/legacy/date/difference.odin','src/sim/penalty/refresh_common.odin','src/sim/penalty/refresh_float.odin','src/sim/penalty/penalty.odin','tools/check_captain_score/main.odin','tools/penalty_oracle/captain_score.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_captain_score.py','tools/penalty_oracle/run.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'original_function':'0x006E1CF0','cases':count,'repeat_identical':True,'mutations_rejected':3,'comparisons':count*2,'mismatches':0,'precisions':[24,53,64],'sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'limitations':['Original full helper exercised on finite synthetic valid records','General club aliases remain unported; no-alias path only','Date static initialization flag pre-set to skip CRT registration','Signed16 captain score and signed8 link adjustment compared; three precision modes','Original CW and x87 TOP preserved','No live match']}
(ROOT/'research/experiments/captain-score-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({'cases':count,'repeat_identical':True,'mutations_rejected':3,'comparisons':count*2,'mismatches':0}))
