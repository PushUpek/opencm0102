#!/usr/bin/env python3
"""Closed negative-code 006D0980 CFG, stack, bytes and actual constant widths."""
import hashlib,json,re,struct,subprocess
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
def main():
 d=json.loads((ROOT/'research/functions/action-event-static.json').read_text());pe=(ROOT/'game/cm0102.exe').read_bytes();assert hashlib.sha256(pe).hexdigest()==d['target_sha256']
 nt=struct.unpack_from('<I',pe,60)[0];sh=nt+24+struct.unpack_from('<H',pe,nt+20)[0]
 def read(a,n):
  for j in range(struct.unpack_from('<H',pe,nt+6)[0]):
   va,size,off=struct.unpack_from('<III',pe,sh+j*40+12);r=a-0x400000
   if va<=r and r+n<=va+size:return pe[off+r-va:off+r-va+n]
  raise AssertionError(hex(a))
 relocs=set();counts={};calls={};exits={}
 for name,start,end in [('event',0x6d0980,0x6d0b59),('setter',0x7160e0,0x7160ea)]:
  block=d[name];assert not block['has_more'] and len(block['items'])==block['total']
  items={int(i['address'],16):i for i in block['items']}
  out=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','-Mintel','--insn-width=16',f'--start-address={start:#x}',f'--stop-address={end:#x}',str(ROOT/'game/cm0102.exe')],text=True)
  fresh={int(m[1],16):m[2].replace(' ','') for line in out.splitlines() if (m:=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t',line))}
  assert fresh=={a:i['bytes'] for a,i in items.items()},name
  for a,i in items.items():
   b=bytes.fromhex(i['bytes']);assert read(a,len(b))==b
   if not i['instruction'].startswith(('CALL','J')):
    for v in re.findall(r'0x([0-9a-fA-F]+)',i['instruction']):
     target=int(v,16)
     if 0x400000<=target<0xe00000:
      off=b.find(target.to_bytes(4,'little'))
      if off>=0:relocs.add((a+off,target))
  todo=[(start,0)];seen={};local_calls={};returns={}
  while todo:
   a,delta=todo.pop()
   if a in seen:assert seen[a]==delta,(hex(a),seen[a],delta);continue
   seen[a]=delta;i=items[a];op=i['instruction'];fall=a+len(bytes.fromhex(i['bytes']))
   if op.startswith('PUSH '):delta-=4
   elif op.startswith('POP '):delta+=4
   elif op.startswith('ADD ESP,'):delta+=int(op.split(',')[1],16)
   elif op.startswith('CALL '):
    target=int(op.split()[-1],16);assert target in {0x90cfc0,0x945640,0x7160e0};local_calls[f'{a:08X}']=f'{target:08X}';delta+=4 if target==0x7160e0 else 0
   elif op.startswith('RET '):returns[f'{a:08X}']=delta+4+int(op.split()[-1],16);continue
   if a==0x6d09d7:todo.append((0x6d09f2,delta));continue
   if op.startswith('J'):
    todo.append((int(op.split()[-1],16),delta))
    if op.startswith('JMP '):continue
   todo.append((fall,delta))
  counts[name]=dict(all=len(items),negative_code_reachable=len(seen));calls[name]=local_calls;exits[name]=returns
 assert exits=={'event':{'006D0B56':20},'setter':{'007160E7':8}}
 expected=''.join('{0x%08x,0x%08x},\n'%x for x in sorted(relocs));assert expected==(ROOT/'tools/penalty_oracle/action_event_relocations.inc').read_text()
 constants={0x968968:(8,0x3fe0000000000000),0x968f18:(4,0x3f000000),0x9688e8:(8,0x40b3880000000000),0x96d458:(8,0x40bbbc0000000000),0x96d1a8:(4,0x43fa0000),0x967890:(8,0x3ff0000000000000),0x968910:(8,0x40c3880000000000)}
 for a,(n,bits) in constants.items():assert int.from_bytes(read(a,n),'little')==bits
 assert read(0x6d09f2,6).hex()=='8b44241c85c0'
 report=dict(target_sha256=d['target_sha256'],all_bytes_match=True,independent_decoder_matches=True,instructions=counts,calls=calls,stack_return_deltas=exits,negative_code_pruned_edge={'006D09D7':'006D09F2'},rng_sites=[a for a,t in calls['event'].items() if t=='0090CFC0'],max_rng_calls=4,max_rng_bound=32767,relocations=len(relocs),constants={f'{a:08X}':dict(bytes=n,bits=f'{b:0{n*2}X}') for a,(n,b) in constants.items()},limitations=['Reached code low byte must be negative; positive-code registration is outside this audit; see event-registration-audit.json.','Finite numeric domain is enforced by the port, after original early-return guards.','No parent 006CFE10/action integration or live.'])
 (ROOT/'research/experiments/action-event-audit.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report))
if __name__=='__main__':main()
