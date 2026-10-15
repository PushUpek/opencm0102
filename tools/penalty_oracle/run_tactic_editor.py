#!/usr/bin/env python3
"""Compare original editor point-update wrapper with the partial Odin editor."""
import json,struct
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE hash')
files=sorted((ROOT/'game/Data').glob('*.pct'));snapshots={p:digest(p) for p in files}
if not files:raise RuntimeError('No PCTs')
(ROOT/'build').mkdir(exist_ok=True)
cases=[]
for p in files:
    for slot in range(11):
        for mode in [1,2,3]:
            for locked in [0,1]:
                x,y=(slot+mode)%3,(slot+locked)%4
                point=(26 if slot%2 else 0)|((35 if slot%3 else 0)<<16)
                cases.append((p.read_bytes(),[(slot,mode,locked,x|(y<<16),point)]))
geometry=[(slot,mode,locked,x|(y<<16),px|(py<<16)) for slot in range(11) for mode in [1,2,3] for locked in [0,1] for x in range(3) for y in range(4) for px,py in [(0,0),(0,35),(26,0),(26,35),(13,17)]]
cases.append((files[0].read_bytes(),geometry))
bundle=ROOT/'build/tactic-editor.bundle';output=ROOT/'build/tactic-editor.bin'
bundle.write_bytes(struct.pack('<I',len(cases))+b''.join(struct.pack('<I',len(data))+data+struct.pack('<I',len(actions))+b''.join(struct.pack('<5I',*a) for a in actions) for data,actions in cases))
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/tactic_editor.c','-o',str(ROOT/'build/tactic_editor_oracle.exe')])
run([ODIN,'build','tools/check_tactic_editor','-o:speed','-out:build/check_tactic_editor'])
_,log=run([WINE,'--bottle','cm01-02','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/tactic_editor_oracle.exe'),str(original),str(bundle),'Z:'+str(output).replace('/','\\')])
if 'exception' in log.lower() or 'page fault' in log.lower() or f'completed {len(cases)} original editor sequences' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_tactic_editor'),str(bundle),str(output)])
keys=['sequences','actions','accepted','blocked'];counts=dict(zip(keys,map(int,text.split())))
if counts['actions']!=sum(len(a) for _,a in cases) or not counts['accepted'] or not counts['blocked']:raise RuntimeError(text)
if digest(original)!=TARGET or any(digest(p)!=s for p,s in snapshots.items()):raise RuntimeError('Original changed')
paths=['src/legacy/tactics/editor.odin','src/legacy/tactics/classify.odin','src/legacy/tactics/reference.odin','src/legacy/tactics/pct.odin','tools/check_tactic_editor/main.odin','tools/penalty_oracle/tactic_editor.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_tactic_editor.py','tools/penalty_oracle/run.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'wrapper':'0x008A9E90','counts':counts,'mismatches':0,'bytes_compared_per_action':2242,'labels_static_evidence':{'render_function':'0x00899EA0','overview_mode':1,'with_ball':{'string_va':'0x00A8BE00','mode':2,'grid_state':1},'without_ball':{'string_va':'0x00A8BDF0','mode':3,'grid_state':0}},'sources_sha256':{p:digest(ROOT/p) for p in paths},'bundle_sha256':digest(bundle),'output_sha256':digest(output),'original_tactics_sha256':{str(p.relative_to(ROOT)):s for p,s in snapshots.items()},'limitations':['Original wrapper and helpers executed in isolation, no UI screen or clicks','Labels mapped statically from tab render code and dispatch','Partial backup compares supported tactic fields, not all 0x3C1F UI backup bytes','Valid points/cells/slots and modes 1,2,3 only; invalid-input diagnostic path excluded','No confirmation yet of overview circle/arrow geometry or full match behaviour']}
(ROOT/'research/experiments/tactic-editor-result.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps(counts))
