#!/usr/bin/env python3
"""Compare every state update after real point edits, including complete grids."""
import json,random,struct
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE hash')
files=sorted((ROOT/'game/Data').glob('*.pct'));snapshots={p:digest(p) for p in files}
if not files:raise RuntimeError('No local PCT files')
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/tactic_actions.c','-o',str(ROOT/'build/tactic_actions_oracle.exe')])
run([ODIN,'build','tools/check_tactic_actions','-o:speed','-out:build/check_tactic_actions'])
rng=random.Random(0x5b3561);cases=[]
candidates=[1]+[role|side for role in [2,4,8,16,32,64] for side in [128,256,512,1024,2048]]
# All slots, states and cells, with all four corner points and a centre point.
actions=[(slot,state,x|(y<<16),px|(py<<16)) for slot in range(11) for state in range(2) for x in range(3) for y in range(4) for px,py in [(0,0),(0,35),(26,0),(26,35),(13,17)]]
cases.append((files[0].read_bytes(),actions))
# Preserve state across successive edits and deliberately duplicate old position masks.
for i in range(100):
    data=bytearray(files[i%len(files)].read_bytes())
    if i%2==0:
        for slot in range(11):struct.pack_into('<H',data,258+slot*2,rng.choice(candidates));data[280+slot]=1
    actions=[]
    for step in range(40):
        slot=rng.randrange(11);state=step%2;x=rng.randrange(3);y=rng.randrange(4)
        if step%5==0:
            # Reassign identical point: classification still runs and may update masks/markers.
            px,py=struct.unpack_from('<hh',data,313+slot*96+state*48+(x*4+y)*4)
        else:px,py=rng.randrange(27),rng.randrange(36)
        struct.pack_into('<hh',data,313+slot*96+state*48+(x*4+y)*4,px,py)
        actions.append((slot,state,x|(y<<16),px|(py<<16)))
    # Initial data must be unedited; retain only the intentional first-mask changes.
    initial=bytearray(files[i%len(files)].read_bytes());initial[258:291]=data[258:291]
    cases.append((initial,actions))
bundle=ROOT/'build/tactic-actions.bundle';output=ROOT/'build/tactic-actions.bin'
bundle.write_bytes(struct.pack('<I',len(cases))+b''.join(struct.pack('<I',len(data))+data+struct.pack('<I',len(actions))+b''.join(struct.pack('<4I',*a) for a in actions) for data,actions in cases))
_,log=run([WINE,'--bottle','cm01-02','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/tactic_actions_oracle.exe'),str(original),str(bundle),'Z:'+str(output).replace('/','\\')])
if 'exception' in log.lower() or 'page fault' in log.lower() or f'completed {len(cases)} original tactic action sequences' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_tactic_actions'),str(bundle),str(output)])
keys=['sequences','actions','changed_first','other_marker_changes','averaged_second'];counts=dict(zip(keys,map(int,text.split())))
if len(counts)!=5 or counts['actions']!=sum(len(a) for _,a in cases) or not counts['other_marker_changes']:raise RuntimeError(text)
if digest(original)!=TARGET or any(digest(p)!=s for p,s in snapshots.items()):raise RuntimeError('Original changed')
paths=['src/legacy/tactics/classify.odin','src/legacy/tactics/reference.odin','src/legacy/tactics/pct.odin','tools/check_tactic_actions/main.odin','tools/penalty_oracle/tactic_actions.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_tactic_actions.py','tools/penalty_oracle/run.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'counts':counts,'bytes_compared_per_action':1115,'mismatches':0,'all_slots_states_cells_and_corner_points':True,'original_runtime_field_187f_clear_asserted_each_action':True,'bundle_sha256':digest(bundle),'output_sha256':digest(output),'sources_sha256':{p:digest(ROOT/p) for p in paths},'original_tactics_sha256':{str(p.relative_to(ROOT)):s for p,s in snapshots.items()},'limitations':['Isolated functions; game entrypoint not executed','Finite action corpus; not exhaustive across all grid combinations','Runtime field T+0x187F is checked in original harness but omitted from Partial_Tactic','UI possession-state labels remain unconfirmed']}
(ROOT/'research/experiments/tactic-actions-result.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps(counts))
