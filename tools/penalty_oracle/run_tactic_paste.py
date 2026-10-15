#!/usr/bin/env python3
"""Compare original paste callback and Undo with Odin across sequential mutations."""
import json,random,struct
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
files=sorted((ROOT/'game/Data').glob('*.pct'));snapshots={p:digest(p) for p in files}
base_actions=[]
for mode in [0,1,2,3,255]:
 for locked in [0,1,255]:
  for kind in [0,1,2,3,255]:
   for source in range(2):
    for x,y in [(0,0),(2,3)]:
     base_actions.append((source|(2 if kind==2 else 0),x|(y<<16),mode|(locked<<8)|(kind<<16),(2-x)|((3-y)<<16)))
     base_actions.extend([(4,0,3,0),(4,0,3,0)])
cases=[(p.read_bytes(),base_actions) for p in files];rng=random.Random(0x5b47a0)
for i in range(100):
 data=bytearray(files[i%len(files)].read_bytes())
 for slot in range(11):
  role=rng.choice([1,2,4,8,16,32,64,6,12,24,48,96,127])
  struct.pack_into('<H',data,258+slot*2,role|rng.choice([128,256,512,1024,2048]))
  data[280+slot]=rng.randrange(256)
  for st in range(2):
   for c in range(12):struct.pack_into('<hh',data,313+slot*96+st*48+c*4,rng.choice([0,13,26,rng.randrange(27)]),rng.randrange(36))
 seq=[(rng.randrange(8),rng.randrange(3)|(rng.randrange(4)<<16),rng.choice([1,2,3])|(rng.randrange(2)<<8)|(rng.randrange(4)<<16),rng.randrange(3)|(rng.randrange(4)<<16)) for _ in range(100)]
 cases.append((data,seq))
bundle=ROOT/'build/tactic-paste.bundle';output=ROOT/'build/tactic-paste.bin'
bundle.write_bytes(struct.pack('<I',len(cases))+b''.join(struct.pack('<I',len(d))+d+struct.pack('<I',len(a))+b''.join(struct.pack('<4I',*x) for x in a) for d,a in cases))
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/tactic_paste.c','-o','build/tactic_paste_oracle.exe'])
run([ODIN,'build','tools/check_tactic_paste','-o:speed','-out:build/check_tactic_paste'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/tactic_paste_oracle.exe'),str(original),str(bundle),'Z:'+str(output).replace('/','\\')])
if f'completed {len(cases)} original paste sequences' not in log or 'exception' in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_tactic_paste'),str(bundle),str(output)])
counts=list(map(int,text.split()));assert counts==[len(cases),sum(len(a) for _,a in cases)]
if digest(original)!=TARGET or any(digest(p)!=h for p,h in snapshots.items()):raise RuntimeError('Original changed')
paths=['src/legacy/tactics/editor_clipboard.odin','src/legacy/tactics/editor.odin','src/legacy/tactics/undo.odin','src/legacy/tactics/clipboard.odin','src/legacy/tactics/classify.odin','src/legacy/tactics/reference.odin','src/legacy/tactics/pct.odin','tools/check_tactic_paste/main.odin','tools/penalty_oracle/tactic_paste.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_tactic_paste.py','tools/penalty_oracle/run.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'original_functions':['0x005B3F90','0x005B3DE0','0x005B42A0','0x005B4120'],'sequences':counts[0],'clipboard_operations':counts[1],'original_callback':'0x008A9CB0','includes_undo_sequences':True,'original_assertions':['Rejected paste leaves entire UI buffer unchanged','Successful paste saves all 0x3C1F backup bytes','Paste and Undo preserve clipboard bytes'],'bytes_compared_per_operation':2246,'mismatches':0,'sources_sha256':{p:digest(ROOT/p) for p in paths},'bundle_sha256':digest(bundle),'output_sha256':digest(output),'original_tactics_sha256':{str(p.relative_to(ROOT)):h for p,h in snapshots.items()},'limitations':['Valid cells and points; mode and clipboard bytes include out-of-range values','Finite sequential corpus, not exhaustive for all geometries','No full-game UI or match validation','Clipboard copies use previously verified grid functions, not outer copy-action dispatch','Only modeled tactic fields and flags compared; not the complete UI buffer']}
(ROOT/'research/experiments/tactic-paste-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:report[k] for k in ['sequences','clipboard_operations','mismatches']}))
