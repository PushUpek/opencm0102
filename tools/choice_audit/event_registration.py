#!/usr/bin/env python3
"""Original registration/list/CRT closure, successful allocations in heap mode 0."""
import hashlib,json,re,struct,subprocess
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
def main():
 d=json.loads((ROOT/'research/functions/event-registration-static.json').read_text());pe=(ROOT/'game/cm0102.exe').read_bytes();assert hashlib.sha256(pe).hexdigest()==d['target_sha256']
 nt=struct.unpack_from('<I',pe,60)[0];opt=nt+24;sh=opt+struct.unpack_from('<H',pe,nt+20)[0]
 def read(a,n):
  for k in range(struct.unpack_from('<H',pe,nt+6)[0]):
   va,size,off=struct.unpack_from('<III',pe,sh+k*40+12);r=a-0x400000
   if va<=r and r+n<=va+size:return pe[off+r-va:off+r-va+n]
  raise AssertionError(hex(a))
 prune={0x62be3b:0x62be3d,0x68d107:0x68d109,0x68d14d:0x68d14f,0x68d123:0x68d191,0x68d172:0x68d188,0x944e5d:0x944e5f,0x944e6b:0x944e83,0x944e91:0x944ea8,0x944eab:0x944eda,0x944edc:0x944ee1,0x9452d4:0x9452d6,0x9452de:0x9452f6,0x9452f9:0x945321}
 blocks={};relocs=set();closure={}
 for name,block in d.items():
  if name=='target_sha256':continue
  assert not block['has_more'] and len(block['items'])==block['total'];items={int(i['address'],16):i for i in block['items']};start=min(items);end=max(a+len(bytes.fromhex(i['bytes'])) for a,i in items.items())
  raw=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','-Mintel','--insn-width=16',f'--start-address={start:#x}',f'--stop-address={end:#x}',str(ROOT/'game/cm0102.exe')],text=True)
  fresh={int(m[1],16):m[2].replace(' ','') for line in raw.splitlines() if (m:=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t',line))};assert fresh=={a:i['bytes'] for a,i in items.items()},name
  for a,i in items.items():
   b=bytes.fromhex(i['bytes']);assert read(a,len(b))==b
   if i['instruction'].startswith(('CALL','J')) and 'ptr [' not in i['instruction']:continue
   for v in re.findall(r'0x([0-9a-fA-F]+)',i['instruction']):
    v=int(v,16)
    if 0x400000<=v<0xe00000:
     o=b.find(v.to_bytes(4,'little'))
     if o>=0:relocs.add((a+o,v))
  seen=set();todo=[start];calls={}
  while todo:
   a=todo.pop()
   if a in seen:continue
   seen.add(a);i=items[a];op=i['instruction'];fall=a+len(bytes.fromhex(i['bytes']))
   if op.startswith('RET'):continue
   if op.startswith('CALL'):
    if 'ptr [' in op:
     ptr=int(re.search(r'0x([0-9a-f]+)',op)[1],16);assert ptr in {0x967154,0x96715c};calls[f'{a:08X}']=f'IAT:{ptr:08X}'
    else:
     target=op.split()[-1][2:].lower().zfill(8);assert target in d,(name,target);calls[f'{a:08X}']=target.upper()
   if a in prune:todo.append(prune[a]);continue
   if op.startswith('J'):
    todo.append(int(op.split()[-1],16))
    if op.startswith('JMP'):continue
   todo.append(fall)
  blocks[name]=dict(all=len(items),conditional_reachable=len(seen));closure[name]=calls
 assert ''.join('{0x%08x,0x%08x},\n'%x for x in sorted(relocs))==(ROOT/'tools/penalty_oracle/event_registration_relocations.inc').read_text()
 def u32(a):return int.from_bytes(read(a,4),'little')
 def cstr(a):
  b=b''
  while read(a,1)!=b'\0':b+=read(a,1);a+=1
  return b.decode('ascii')
 imports={};desc=0x400000+struct.unpack_from('<I',pe,opt+104)[0]
 while u32(desc+12):
  lookup=u32(desc) or u32(desc+16);iat=u32(desc+16);dll=cstr(0x400000+u32(desc+12));j=0
  while u32(0x400000+lookup+4*j):
   v=u32(0x400000+lookup+4*j);imports[0x400000+iat+4*j]=(dll,cstr(0x400000+v+2) if v<0x80000000 else 'ordinal');j+=1
  desc+=20
 assert imports[0x967154][0].lower()=='kernel32.dll' and imports[0x967154][1]=='HeapAlloc'
 assert imports[0x96715c][0].lower()=='kernel32.dll' and imports[0x96715c][1]=='HeapFree'
 report=dict(target_sha256=d['target_sha256'],all_bytes_match=True,independent_decoder_matches=True,blocks=blocks,conditional_calls=closure,pruned_success_mode_zero_edges={f'{a:08X}':f'{b:08X}' for a,b in prune.items()},relocations=len(relocs),heap_apis={'00967154':'kernel32!HeapAlloc','0096715C':'kernel32!HeapFree'},RNG_calls=0,limitations=['Successful allocations, valid acyclic owned six-byte payload lists; allocation failures and exceptions excluded.','CRT mode=0 only; modes 2/3 and new-handler failure recovery not validated.','Constructor/append copies six bytes; code/severity pointer aliases of each other or owned storage are excluded.'])
 (ROOT/'research/experiments/event-registration-audit.json').write_text(json.dumps(report,indent=2)+'\n');print('registration/list/original CRT mode=0 closure verified; 10 relocations')
if __name__=='__main__':main()
