#!/usr/bin/env python3
"""Original low-field CALL/RET20, normal boundary and closed negative event."""
import hashlib,json,re,struct,subprocess
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
def main():
 for name in ['action_pair_risk.py','action_event.py']:subprocess.run(['python3',str(ROOT/'tools/choice_audit'/name)],cwd=ROOT,check=True,capture_output=True,text=True)
 d=json.loads((ROOT/'research/functions/action-event-selection-static.json').read_text());pe=(ROOT/'game/cm0102.exe').read_bytes();assert hashlib.sha256(pe).hexdigest()==d['target_sha256']
 nt=struct.unpack_from('<I',pe,60)[0];sh=nt+24+struct.unpack_from('<H',pe,nt+20)[0]
 def read(a,n):
  for k in range(struct.unpack_from('<H',pe,nt+6)[0]):
   va,size,off=struct.unpack_from('<III',pe,sh+k*40+12);r=a-0x400000
   if va<=r and r+n<=va+size:return pe[off+r-va:off+r-va+n]
  raise AssertionError(hex(a))
 items={int(i['address'],16):i for i in d['function']['items'] if 0x6cfe10<=int(i['address'],16)<0x6d0107}
 out=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','-Mintel','--insn-width=16','--start-address=0x6cfe10','--stop-address=0x6d0107',str(ROOT/'game/cm0102.exe')],text=True)
 decoded={int(m[1],16):m[2].replace(' ','') for line in out.splitlines() if (m:=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t',line))}
 assert decoded=={a:i['bytes'] for a,i in items.items()}
 for a,i in items.items():assert read(a,len(bytes.fromhex(i['bytes'])))==bytes.fromhex(i['bytes'])
 assert read(0x96d40c,4).hex()=='00007a45' and read(0x6d0104,3).hex()=='c21400'
 assert read(0x6d00ef,14).hex()=='6a00566a006aff8bcfe883080000'
 todo=[(0x6cfe10,0,0)];seen={};returns={};calls={}
 while todo:
  a,sp,fp=todo.pop()
  if a in seen:assert seen[a]==(sp,fp),(hex(a),seen[a],(sp,fp));continue
  seen[a]=(sp,fp)
  if a==0x6d0107:assert (sp,fp)==(-40,0);continue
  op=items[a]['instruction'];fall=a+len(bytes.fromhex(items[a]['bytes']))
  if op.startswith('SUB ESP,'):sp-=int(op.split(',')[1],16)
  elif op.startswith('ADD ESP,'):sp+=int(op.split(',')[1],16)
  elif op.startswith('PUSH '):sp-=4
  elif op.startswith('POP '):sp+=4
  elif op.startswith(('FLD ','FILD ')):fp+=1
  elif op.startswith(('FSTP ','FCOMP ')):fp-=1
  elif op.startswith('CALL '):
   target=int(op.split()[-1],16);assert target in {0x90cfc0,0x62ed70,0x62ec00,0x62ece0,0x6d0980};calls[a]=target
   sp+=16 if target==0x6d0980 else 0 if target==0x90cfc0 else 4
  elif op.startswith('RET '):assert fp==0;returns[a]=sp+4+int(op.split()[-1],16);continue
  assert fp>=0
  if a in [0x6cfeb2,0x6d00dd]:todo.append((fall,sp,fp));continue
  if op.startswith('J'):
   todo.append((int(op.split()[-1],16),sp,fp))
   if op.startswith('JMP '):continue
  todo.append((fall,sp,fp))
 assert returns=={0x6d0104:24}
 pairs={(0x6d00e4,0x96d40c)}
 for name in ['action_pair_risk_relocations.inc','action_event_relocations.inc']:
  pairs.update(tuple(int(x,16) for x in m) for m in re.findall(r'\{0x([0-9a-f]+),0x([0-9a-f]+)\}',(ROOT/'tools/penalty_oracle'/name).read_text()))
 assert ''.join('{0x%08x,0x%08x},\n'%x for x in sorted(pairs))==(ROOT/'tools/penalty_oracle/action_low_event_relocations.inc').read_text()
 report=dict(target_sha256=d['target_sha256'],all_bytes_match=True,independent_decoder_matches=True,instructions=len(items),start='006CFE10',normal_boundary='006D0107',actual_low_RET20='006D0104',full_return_stack_delta=24,normal_boundary_stack_delta=-40,x87_depth_at_both_exits=0,threshold=dict(address='0096D40C',f32_bits='457A0000',value=4000,comparison='strictly less'),event_call='006D00F8',event_arguments=dict(code=-1,severity=0,source='first',other=0),relocations=len(pairs),max_rng_calls=16,conditional_dependency_audits={name:hashlib.sha256((ROOT/'research/experiments'/name).read_bytes()).hexdigest() for name in ['action-pair-risk-audit.json','action-event-audit.json']},limitations=['First present and finite field4D; inherited pair-risk/refresh and negative-event numeric/alias domains.','Only low-field branch executes the original full RET20; other cases privately stop at 006D0107.','No positive event selection, full normal 006CFE10, caller action/dispatcher epilogue or live.'])
 (ROOT/'research/experiments/action-low-event-audit.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report))
if __name__=='__main__':main()
