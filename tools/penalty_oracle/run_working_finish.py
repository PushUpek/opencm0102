#!/usr/bin/env python3
"""Compare original x86 with the Odin port, with explicit x87 precision."""
import json
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
output=ROOT/'build/working_finish.bin'
run([CC,'-O2','-Wall','-Wextra','-Wl,--image-base,0x10000000','tools/penalty_oracle/working_finish.c','-o','build/working_finish_oracle.exe'])
run([ODIN,'build','tools/check_working_finish','-o:speed','-out:build/check_working_finish'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/working_finish_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed working finish' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_working_finish'),str(output)])
count=int(text);assert count==319488
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/sim/penalty/working_finish.odin', 'src/sim/penalty/penalty.odin', 'src/sim/penalty/refresh_float.odin', 'src/sim/penalty/refresh_common.odin', 'tools/check_working_finish/main.odin', 'tools/penalty_oracle/working_finish.c', 'tools/penalty_oracle/main.c', 'tools/penalty_oracle/run_working_finish.py', 'tools/penalty_oracle/run.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'comparisons':count,'mismatches':0,'original_fragment':'0x006ECB0C..0x006ECBC9 with original 0x00544410, 0x00945640 and 0x006C38C0','precisions':[24,53,64],'sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'limitations':['Human-control resolver output supplied at fragment entry; resolver and club traversal excluded', 'All 65536 mask values sampled; 16 base/manager profiles, 10 pointer/slot/human paths, all signed staff bytes in profile corpus', 'Mask reads use stable snapshots; no concurrent mutation or live match']}
(ROOT/'research/experiments/working-finish-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({'comparisons':count,'mismatches':0}))
