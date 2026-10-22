#!/usr/bin/env python3
"""Flagged first-present normal path, real positive registration closure."""
import hashlib,json,re,struct,subprocess,sys
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/'tools/penalty_oracle'))
from run_action_single_selection import audit as selector_audit

def main():
 for name in ['action_low_event.py','event_registration.py']:
  subprocess.run(['python3',str(ROOT/'tools/choice_audit'/name)],cwd=ROOT,check=True,capture_output=True,text=True)
 selector=selector_audit();d=json.loads((ROOT/'research/functions/action-event-selection-static.json').read_text())
 pe=(ROOT/'game/cm0102.exe').read_bytes();assert hashlib.sha256(pe).hexdigest()==d['target_sha256']
 nt=struct.unpack_from('<I',pe,60)[0];sh=nt+24+struct.unpack_from('<H',pe,nt+20)[0]
 def read(a,n):
  for k in range(struct.unpack_from('<H',pe,nt+6)[0]):
   va,size,off=struct.unpack_from('<III',pe,sh+k*40+12);r=a-0x400000
   if va<=r and r+n<=va+size:return pe[off+r-va:off+r-va+n]
  raise AssertionError(hex(a))
 items={int(i['address'],16):i for i in d['function']['items'] if 0x6cfe10<=int(i['address'],16)<0x6d01fc or 0x6d0846<=int(i['address'],16)<=0x6d084d}
 for start,end in [(0x6cfe10,0x6d01fc),(0x6d0846,0x6d0850)]:
  out=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','-Mintel','--insn-width=16',f'--start-address={start:#x}',f'--stop-address={end:#x}',str(ROOT/'game/cm0102.exe')],text=True)
  fresh={int(m[1],16):m[2].replace(' ','') for line in out.splitlines() if (m:=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t',line))}
  assert fresh=={a:i['bytes'] for a,i in items.items() if start<=a<end}
 for a,i in items.items():assert read(a,len(bytes.fromhex(i['bytes'])))==bytes.fromhex(i['bytes'])
 todo=[(0x6cfe10,0,0)];seen={};returns={};calls={}
 while todo:
  a,sp,fp=todo.pop()
  if a in seen:assert seen[a]==(sp,fp),(hex(a),seen[a],(sp,fp));continue
  seen[a]=(sp,fp);op=items[a]['instruction'];fall=a+len(bytes.fromhex(items[a]['bytes']))
  if op.startswith('SUB ESP,'):sp-=int(op.split(',')[1],16)
  elif op.startswith('ADD ESP,'):sp+=int(op.split(',')[1],16)
  elif op.startswith('PUSH '):sp-=4
  elif op.startswith('POP '):sp+=4
  elif op.startswith(('FLD ','FILD ')):fp+=1
  elif op.startswith(('FSTP ','FCOMP ')):fp-=1
  elif op.startswith('CALL '):
   target=int(op.split()[-1],16);assert target in {0x90cfc0,0x62ed70,0x62ec00,0x62ece0,0x6d0980,0x945640};calls[a]=target
   if target==0x945640:fp-=1
   sp+=16 if target==0x6d0980 else 0 if target in {0x90cfc0,0x945640} else 4
  elif op.startswith('RET '):assert fp==0;returns[a]=sp+4+int(op.split()[-1],16);continue
  assert fp>=0
  # First present, first.field>=4000, low flag byte nonzero.
  if a in [0x6cfeb2,0x6d00dd,0x6d010d,0x6d0115]:todo.append((fall,sp,fp));continue
  if a==0x6d00ed:todo.append((0x6d0107,sp,fp));continue
  if a in [0x6d014c,0x6d016e]:
   for target in [0x6d0175,0x6d0190,0x6d01ab,0x6d01c6,0x6d01e1]:todo.append((target,sp,fp))
   continue
  if op.startswith('J'):
   todo.append((int(op.split()[-1],16),sp,fp))
   if op.startswith('JMP '):continue
  todo.append((fall,sp,fp))
 assert returns=={a:24 for a in [0x6d018d,0x6d01a8,0x6d01c3,0x6d01de,0x6d01f9,0x6d084d]},returns
 pairs=re.findall(r'\{0x([0-9a-f]+),0x([0-9a-f]+)\}',(ROOT/'tools/penalty_oracle/action_single_event_relocations.inc').read_text())
 for a,b in pairs:assert read(int(a,16),4)==struct.pack('<I',int(b,16))
 report=dict(target_sha256=d['target_sha256'],all_bytes_match=True,independent_decoder_matches=True,instructions=len(items),reachable_instructions=len(seen),original_RET20={f'{a:08X}':v for a,v in sorted(returns.items())},x87_depth_at_all_returns=0,absolute_relocations=len(pairs),selector=selector,conditional_dependency_audits={name:hashlib.sha256((ROOT/'research/experiments'/name).read_bytes()).hexdigest() for name in ['action-low-event-audit.json','event-registration-audit.json']},limitations=['First present, flag low byte nonzero, first finite field4D>=4000; inherited pair/refresh and positive event domains.','Successful allocations, CRT mode zero/private heap. No flag-zero loop, other cold refresh paths, full caller action or live.'])
 (ROOT/'research/experiments/action-single-event-audit.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report))
if __name__=='__main__':main()
