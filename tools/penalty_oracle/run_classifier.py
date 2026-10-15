#!/usr/bin/env python3
"""Compare reconstructed masks, markers and formation summaries with original x86."""
import json,random,struct,sys
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run

original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE hash')
files=sorted((ROOT/'game/Data').glob('*.pct'))
snapshots={p:digest(p) for p in files}
run([sys.executable,'tools/penalty_oracle/run_reference.py'])
reference=(ROOT/'build/reference-original.bin').read_bytes()
templates={};offset=0
for mask in range(8192):
    if not mask&0x7f or (not mask&1 and not mask&0xf80):continue
    for state in range(2):
        templates[mask,state]=struct.unpack_from('<24h',reference,offset);offset+=48
assert offset==len(reference)
candidates=[1]+[role|side for role in [2,4,8,16,32,64] for side in [128,256,512,1024,2048]]
inputs=[];groups={}
def add(group,data):
    inputs.append(bytes(data));groups[group]=groups.get(group,0)+1
for p in files:
    b=p.read_bytes();add('baseline',b)
    for slot in range(11):
        m=bytearray(b);struct.pack_into('<H',m,291+slot*2,1 if struct.unpack_from('<H',m,291+slot*2)[0]!=1 else 0x202)
        add('second_mask_mutation',m)
base=files[0].read_bytes()
# Cross every pair of canonical templates, including both-state anchor ties.
for a in candidates:
    for b in candidates:
        m=bytearray(base)
        for state,mask in enumerate([a,b]):struct.pack_into('<24h',m,313+5*96+state*48,*templates[mask,state])
        # Old first may agree with either state, or neither; markers exercise duplicate handling.
        for old in [a,b,0x204]:
            n=bytearray(m);struct.pack_into('<H',n,258+5*2,old);n[280:291]=bytes([1]*11)
            add('template_pairs',n)
# Mix pairs within a state to create competing minima, with deterministic geometry noise.
rng=random.Random(0x5b3560)
for i in range(3000):
    m=bytearray(base);slot=i%11
    for state in range(2):
        a,b=rng.choices(candidates,k=2)
        values=[]
        for j,(x,y) in enumerate(zip(templates[a,state],templates[b,state])):
            bound=26 if j%2==0 else 35
            value=(x+y)//2
            if i%3==0:value=rng.randrange(bound+1)
            elif i%3==1:value=max(0,min(bound,value+rng.randint(-2,2)))
            values.append(value)
        struct.pack_into('<24h',m,313+slot*96+state*48,*values)
    for s in range(11):
        struct.pack_into('<H',m,258+s*2,rng.choice(candidates));m[280+s]=rng.randrange(2)
    add('mixed_and_random_grids',m)
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/tactics.c','-o',str(ROOT/'build/tactics_oracle.exe')])
run([ODIN,'build','tools/check_tactic_classifier','-o:speed','-out:build/check_tactic_classifier'])
keys=['cases','exact','same_side','first','average','changed_first','preserved_first','candidate_ties','score_ties','anchor_state_one']
totals=dict.fromkeys(keys,0);batches=[]
for start in range(0,len(inputs),1000):
    batch=inputs[start:start+1000];bundle=ROOT/f'build/classifier-{start}.bundle';output=ROOT/f'build/classifier-{start}.bin'
    bundle.write_bytes(struct.pack('<I',len(batch))+b''.join(struct.pack('<I',len(b))+b for b in batch))
    _,log=run([WINE,'--bottle','cm01-02','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/tactics_oracle.exe'),str(original),str(bundle),'Z:'+str(output).replace('/','\\')])
    if 'exception' in log.lower() or 'page fault' in log.lower() or f'completed {len(batch)} original tactic normalizations' not in log:raise RuntimeError(log)
    text,_=run([str(ROOT/'build/check_tactic_classifier'),str(bundle),str(output)])
    counts=list(map(int,text.split()))
    if len(counts)!=len(keys):raise RuntimeError(text)
    for k,v in zip(keys,counts):totals[k]+=v
    batches.append({'cases':len(batch),'bundle_sha256':digest(bundle),'output_sha256':digest(output)})
    print(f'Compared {start+len(batch)}/{len(inputs)} cases',flush=True)
if not all(totals[k]>0 for k in keys):raise RuntimeError(f'Uncovered branch: {totals}')
if digest(original)!=TARGET or any(digest(p)!=s for p,s in snapshots.items()):raise RuntimeError('Original changed')
paths=['src/legacy/tactics/classify.odin','src/legacy/tactics/reference.odin','src/legacy/tactics/pct.odin','tools/check_tactic_classifier/main.odin','tools/penalty_oracle/tactics.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_classifier.py','tools/penalty_oracle/run.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'groups':groups,'counts':totals,'compared_bytes_per_case':59,'mismatches':0,'batches':batches,'sources_sha256':{p:digest(ROOT/p) for p in paths},'original_tactics_sha256':{str(p.relative_to(ROOT)):s for p,s in snapshots.items()},'reference_output_sha256':digest(ROOT/'build/reference-original.bin'),'limitations':['Isolated normalization using unchanged state-0 point for each slot; no full game/UI','Finite geometry corpus; not exhaustive across all possible grids','Partial_Tactic excludes original cleared runtime field T+0x187F; output comparison excludes it']}
(ROOT/'research/experiments/tactic-classifier-result.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps(totals))
