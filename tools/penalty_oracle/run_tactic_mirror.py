#!/usr/bin/env python3
"""Compare original role-group mirror with Odin across sequential mutations."""
import json,random,struct
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
files=sorted((ROOT/'game/Data').glob('*.pct'));snapshots={p:digest(p) for p in files}
actions=[(state,x|(y<<16)) for state in range(2) for x in range(3) for y in range(4)]
cases=[(p.read_bytes(),actions) for p in files];rng=random.Random(0x5b47a0)
for i in range(100):
 data=bytearray(files[i%len(files)].read_bytes())
 for slot in range(11):
  role=rng.choice([1,2,4,8,16,32,64,6,12,24,48,96,127])
  struct.pack_into('<H',data,258+slot*2,role|rng.choice([128,256,512,1024,2048]))
  data[280+slot]=rng.randrange(256)
  for st in range(2):
   for c in range(12):struct.pack_into('<hh',data,313+slot*96+st*48+c*4,rng.choice([0,13,26,rng.randrange(27)]),rng.randrange(36))
 seq=[(rng.randrange(2),rng.randrange(3)|(rng.randrange(4)<<16)) for _ in range(60)]
 cases.append((data,seq))
bundle=ROOT/'build/tactic-mirror.bundle';output=ROOT/'build/tactic-mirror.bin'
bundle.write_bytes(struct.pack('<I',len(cases))+b''.join(struct.pack('<I',len(d))+d+struct.pack('<I',len(a))+b''.join(struct.pack('<2I',*x) for x in a) for d,a in cases))
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/tactic_mirror.c','-o','build/tactic_mirror_oracle.exe'])
run([ODIN,'build','tools/check_tactic_mirror','-o:speed','-out:build/check_tactic_mirror'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/tactic_mirror_oracle.exe'),str(original),str(bundle),'Z:'+str(output).replace('/','\\')])
if f'completed {len(cases)} original mirror sequences' not in log or 'exception' in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_tactic_mirror'),str(bundle),str(output)])
counts=list(map(int,text.split()));assert counts==[len(cases),sum(len(a) for _,a in cases)]
if digest(original)!=TARGET or any(digest(p)!=h for p,h in snapshots.items()):raise RuntimeError('Original changed')
paths=['src/legacy/tactics/mirror.odin','src/legacy/tactics/classify.odin','src/legacy/tactics/reference.odin','src/legacy/tactics/pct.odin','tools/check_tactic_mirror/main.odin','tools/penalty_oracle/tactic_mirror.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_tactic_mirror.py','tools/penalty_oracle/run.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'original_function':'0x005B47A0','sequences':counts[0],'mirror_operations':counts[1],'classifier_calls':counts[1]*11,'bytes_compared_per_operation':1115,'mismatches':0,'sources_sha256':{p:digest(ROOT/p) for p in paths},'bundle_sha256':digest(bundle),'output_sha256':digest(output),'original_tactics_sha256':{str(p.relative_to(ROOT)):h for p,h in snapshots.items()},'limitations':['Valid states, cells and points only','Finite sequential corpus, not exhaustive for all geometries','Partial tactic comparison; runtime T+187F checked separately in original','No full-game UI or match validation']}
(ROOT/'research/experiments/tactic-mirror-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:report[k] for k in ['sequences','mirror_operations','classifier_calls','mismatches']}))
