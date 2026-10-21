#!/usr/bin/env python3
"""Verify the initialized, clubless/no-injury refresh closure against PE bytes."""
import hashlib,json,re,struct,subprocess
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
def main():
 d=json.loads((ROOT/'research/functions/recovery-refresh-static.json').read_text());pe=(ROOT/'game/cm0102.exe').read_bytes();assert hashlib.sha256(pe).hexdigest()==d['target_sha256']
 nt=struct.unpack_from('<I',pe,60)[0];sh=nt+24+struct.unpack_from('<H',pe,nt+20)[0]
 def read(a,n):
  for k in range(struct.unpack_from('<H',pe,nt+6)[0]):
   va,size,off=struct.unpack_from('<III',pe,sh+k*40+12);r=a-0x400000
   if va<=r and r+n<=va+size:return pe[off+r-va:off+r-va+n]
  raise AssertionError(hex(a))
 prune={0x62c6b6:0x62c6da,0x62c6e1:0x62c705,0x62c70f:0x62c732,0x62c7e6:0x62c8b6,0x62c8c5:0x62c930,0x62c93c:0x62cb35,0x54cc5d:0x54cc93,0x62ed83:0x62edee}
 counts={};calls={};relocs=set();ranges={'refresh':(0x62c680,0x62cdf5),'date_difference':(0x54cc30,0x54cd96),'date_copy':(0x417c10,0x417c43),'lookup':(0x62ed70,0x62ee2b),'hint':(0x62ece0,0x62ed26)}
 for name,(start,end) in ranges.items():
  block=d[name];assert not block['has_more'] and block['total']==len(block['items'])
  items={int(i['address'],16):i for i in block['items']}
  # Independent decoder must recover exactly the same address/byte inventory.
  out=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','-Mintel','--insn-width=16',f'--start-address={start:#x}',f'--stop-address={end:#x}',str(ROOT/'game/cm0102.exe')],text=True)
  fresh={int(m[1],16):m[2].replace(' ','') for line in out.splitlines() if (m:=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t',line))}
  assert fresh=={a:i['bytes'] for a,i in items.items()},name
  for a,i in items.items():
   b=bytes.fromhex(i['bytes']);assert read(a,len(b))==b
   if not i['instruction'].startswith(('CALL','J')):
    for target in re.findall(r'0x([0-9a-fA-F]+)',i['instruction']):
     target=int(target,16)
     if 0x400000<=target<0xe00000:
      off=b.find(target.to_bytes(4,'little'))
      if off>=0:relocs.add((a+off,target))
  seen=set();todo=[start];block_calls={}
  while todo:
   a=todo.pop()
   if a in seen:continue
   seen.add(a);i=items[a];op=i['instruction'];fall=a+len(bytes.fromhex(i['bytes']))
   if op.startswith('RET'):continue
   if op.startswith('CALL'):block_calls[f'{a:08X}']=op.split()[-1].upper()
   if a in prune:todo.append(prune[a]);continue
   if op.startswith('J'):
    todo.append(int(op.split()[-1],16))
    if op.startswith('JMP'):continue
   todo.append(fall)
  counts[name]=dict(all=len(items),conditional_reachable=len(seen));calls[name]=block_calls
 assert set(calls['refresh'].values())=={'0X0054CC30','0X00417C10','0X00945640'}
 assert set(calls['date_difference'].values())=={'0X0054CC30'} and not calls['date_copy']
 assert set(calls['lookup'].values())=={'0X0062C680'} and not calls['hint']
 expected=''.join('{0x%08x,0x%08x},\n'%r for r in sorted(relocs));assert expected==(ROOT/'tools/penalty_oracle/recovery_relocations.inc').read_text()
 constants={0x967880:0x3fb999999999999a,0x968918:0x3fc999999999999a,0x96af30:0x3fed99999999999a,0x96bad0:0x3fcc28f5c28f5c29,0x968968:0x3fe0000000000000,0x967890:0x3ff0000000000000,0x96a608:0x3f3a36e2eb1c432d,0x968dc0:0x3ff6666666666666,0x9689d0:0x3fee666666666666}
 for a,v in constants.items():assert struct.unpack('<Q',read(a,8))[0]==v
 report=dict(target_sha256=d['target_sha256'],all_bytes_match=True,independent_decoder_matches=True,instructions=counts,conditional_calls=calls,pruned_edges={f'{a:08X}':f'{v:08X}' for a,v in prune.items()},relocations=len(relocs),constants={f'{a:08X}':f'{v:016X}' for a,v in constants.items()},RNG_sites_in_conditional_closure=0,limitations=['Initialized static bits B63D10&7=7 and AE249D&1=1; initial atexit registration excluded.','Reached cold path requires normalized injury index=-1 and record club pointers +24/+39=null.','Other branches and live match integration remain unvalidated.'])
 (ROOT/'research/experiments/recovery-refresh-audit.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report))
if __name__=='__main__':main()
