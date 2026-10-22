#!/usr/bin/env python3
"""Close continuous two-player risk, including the cross-player branch."""
import hashlib,json,re,struct,subprocess
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
def main():
 for script in ['action_first_risk.py']:
  subprocess.run(['python3',str(ROOT/'tools/choice_audit'/script)],cwd=ROOT,check=True,capture_output=True,text=True)
 d=json.loads((ROOT/'research/functions/action-event-selection-static.json').read_text());pe=(ROOT/'game/cm0102.exe').read_bytes();assert hashlib.sha256(pe).hexdigest()==d['target_sha256']
 nt=struct.unpack_from('<I',pe,60)[0];sh=nt+24+struct.unpack_from('<H',pe,nt+20)[0]
 def read(a,n):
  for k in range(struct.unpack_from('<H',pe,nt+6)[0]):
   va,size,off=struct.unpack_from('<III',pe,sh+k*40+12);r=a-0x400000
   if va<=r and r+n<=va+size:return pe[off+r-va:off+r-va+n]
  raise AssertionError(hex(a))
 items={int(i['address'],16):i for i in d['function']['items'] if 0x6cfe10<=int(i['address'],16)<0x6d00db}
 decoded=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','-Mintel','--insn-width=16','--start-address=0x6cfe10','--stop-address=0x6d00db',str(ROOT/'game/cm0102.exe')],text=True)
 fresh={int(m[1],16):m[2].replace(' ','') for line in decoded.splitlines() if (m:=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t',line))}
 assert fresh=={a:i['bytes'] for a,i in items.items()}
 relocs=set();class_items=json.loads((ROOT/'research/functions/injury-class-static.json').read_text())['items']
 for i in list(items.values())+class_items:
  a=int(i['address'],16);b=bytes.fromhex(i['bytes']);assert read(a,len(b))==b
  if i['instruction'].startswith(('CALL','J')):continue
  for v in re.findall(r'0x([0-9a-fA-F]+)',i['instruction']):
   target=int(v,16)
   if 0x400000<=target<0xe00000:
    off=b.find(target.to_bytes(4,'little'))
    if off>=0:relocs.add((a+off,target))
 for name in ['action_risk_relocations.inc']:
  relocs.update(tuple(int(x,16) for x in m) for m in re.findall(r'\{0x([0-9a-f]+),0x([0-9a-f]+)\}',(ROOT/'tools/penalty_oracle'/name).read_text()))
 assert ''.join('{0x%08x,0x%08x},\n'%x for x in sorted(relocs))==(ROOT/'tools/penalty_oracle/action_pair_risk_relocations.inc').read_text()
 todo=[(0x6cfe10,0,0)];seen={};calls={}
 while todo:
  a,sp,fp=todo.pop()
  if a in seen:assert seen[a]==(sp,fp),(hex(a),seen[a],(sp,fp));continue
  seen[a]=(sp,fp)
  if a==0x6d00db:assert (sp,fp)==(-40,0);continue
  op=items[a]['instruction'];fall=a+len(bytes.fromhex(items[a]['bytes']))
  if op.startswith('SUB ESP,'):sp-=int(op.split(',')[1],16)
  elif op.startswith('ADD ESP,'):sp+=int(op.split(',')[1],16)
  elif op.startswith('PUSH '):sp-=4
  elif op.startswith('POP '):sp+=4
  elif op.startswith(('FLD ','FILD ')):fp+=1
  elif op.startswith('FSTP '):fp-=1
  elif op.startswith('CALL '):
   target=int(op.split()[-1],16);assert target in {0x90cfc0,0x62ed70,0x62ec00,0x62ece0};calls[a]=target
   if target!=0x90cfc0:sp+=4
  assert fp>=0,(hex(a),op)
  if a==0x6cfeb2:todo.append((fall,sp,fp));continue
  if op.startswith('J'):
   todo.append((int(op.split()[-1],16),sp,fp))
   if op.startswith('JMP '):continue
  todo.append((fall,sp,fp))
 constants={0x968f18:(4,0x3f000000),0x968db0:(4,0x459c4000),0x96d2dc:(4,0x447a0000),0x96d1b0:(4,0x461c4000),0x96afc4:(4,0x3dcccccd),0x968e70:(4,0x3f800000),0x968968:(8,0x3fe0000000000000),0x968940:(8,0x3ff8000000000000),0x968930:(8,0x4008000000000000),0x969584:(4,0x40400000)}
 for a,(n,v) in constants.items():assert int.from_bytes(read(a,n),'little')==v
 assert read(0x6d00db,7).hex()=='85f67428d9464d' and read(0x62cb35,7).hex()=='8b5424208a431e'
 recovery=json.loads((ROOT/'research/experiments/recovery-refresh-audit.json').read_text())
 assert recovery['RNG_sites_in_conditional_closure']==0
 assert read(0x6d0039,7).hex()=='8b4e6d80792d0a'
 report=dict(target_sha256=d['target_sha256'],all_bytes_match=True,independent_decoder_matches=True,start='006CFE10',end_exclusive='006D00DB',first_player_required=True,second_player_optional=True,cross_player_branch=dict(first_info_pointer_load='006D0039',first_info_compare='006D003C',operand_player='second'),first_player_null_edge_pruned='006CFEB2',instructions=len(items),reached_instructions=len(seen)-1,boundary_stack_delta=-40,boundary_x87_depth=0,calls={f'{a:08X}':f'{t:08X}' for a,t in sorted(calls.items())},rng_sites=[f'{a:08X}' for a,t in sorted(calls.items()) if t==0x90cfc0],max_rng_calls=12,relocations=len(relocs),constants={f'{a:08X}':dict(bytes=n,bits=f'{v:0{n*2}X}') for a,(n,v) in constants.items()},recovery_conditional_audit_sha256=hashlib.sha256((ROOT/'research/experiments/recovery-refresh-audit.json').read_bytes()).hexdigest(),limitations=['Initialized static bits; cold refresh requires null club pointers and normalized injury index=-1; warm/no-info exits may return active rows.','First player present; second absent, distinct, same-player, or shared-metadata; distinct metadata IDs must differ. No events, full action return, dispatcher epilogue or live.','Finite f32 magnitude zero or 2^-32..32768, signed info2D byte; hint from the real supported record graph.'])
 (ROOT/'research/experiments/action-pair-risk-audit.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report))
if __name__=='__main__':main()
