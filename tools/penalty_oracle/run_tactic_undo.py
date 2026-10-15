#!/usr/bin/env python3
"""Compare the original Undo memory fragment with Odin's partial editor."""
import json,random,struct
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
rng=random.Random(0x8a1312);cases=[]
for _ in range(1024):
    current,backup=rng.randbytes(1111),rng.randbytes(1111)
    for available in [0,1,2,0x7fffffff,0x80000000,0xffffffff]:
        for changed in [0,1]:
            for backup_changed in [0,1]:cases.append(current+backup+struct.pack('<III',available,changed,backup_changed))
bundle=ROOT/'build/tactic-undo.bundle';output=ROOT/'build/tactic-undo.bin'
bundle.write_bytes(struct.pack('<I',len(cases))+b''.join(cases))
run([CC,'-O2','-Wall','-Wextra','-Wl,--image-base,0x10000000','tools/penalty_oracle/tactic_undo.c','-o','build/tactic_undo_oracle.exe'])
run([ODIN,'build','tools/check_tactic_undo','-o:speed','-out:build/check_tactic_undo'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/tactic_undo_oracle.exe'),str(original),str(bundle),'Z:'+str(output).replace('/','\\')])
if f'completed {len(cases)} undo cases' not in log:raise RuntimeError(log)
result,_=run([str(ROOT/'build/check_tactic_undo'),str(bundle),str(output)])
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/legacy/tactics/undo.odin','src/legacy/tactics/editor.odin','src/legacy/tactics/pct.odin','tools/check_tactic_undo/main.odin','tools/penalty_oracle/tactic_undo.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_tactic_undo.py','tools/penalty_oracle/run.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'original_fragment':['0x008A1312','0x008A133B'],'cases':len(cases),'bytes_compared_per_case':2234,'mismatches':0,'availability_values':[0,1,2,0x7fffffff,0x80000000,0xffffffff],'changed_values':[0,1],'backup_changed_values':[0,1],'sources_sha256':{p:digest(ROOT/p) for p in paths},'bundle_sha256':digest(bundle),'output_sha256':digest(output),'comparison':result,'limitations':['Isolated 42 original bytes copied without algorithm changes into a register-preserving wrapper','No UI dispatch or common handler tail executed','Compares partial tactic fields and backup, not all 0x3C1F copied bytes','Independent arbitrary byte payloads; no full-game edit/undo sequence','Original Undo executed twice per case; second invocation checked against all UI buffer bytes']}
(ROOT/'research/experiments/tactic-undo-result.json').write_text(json.dumps(report,indent=2)+'\n')
print(result)
