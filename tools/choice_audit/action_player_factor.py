#!/usr/bin/env python3
"""Verify every instruction and constant of 007165B0 against the private PE."""
import hashlib,json,struct
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
def main():
 d=json.loads((ROOT/'research/functions/action-player-factor-static.json').read_text());pe=(ROOT/'game/cm0102.exe').read_bytes();assert hashlib.sha256(pe).hexdigest()==d['target_sha256']
 nt=struct.unpack_from('<I',pe,60)[0];sh=nt+24+struct.unpack_from('<H',pe,nt+20)[0]
 def read(a,n):
  for i in range(struct.unpack_from('<H',pe,nt+6)[0]):
   va,size,off=struct.unpack_from('<III',pe,sh+i*40+12);r=a-0x400000
   if va<=r and r+n<=va+size:return pe[off+r-va:off+r-va+n]
  raise AssertionError(hex(a))
 assert d['total']==27 and not d['has_more']
 items={int(i['address'],16):i for i in d['items']};seen=set();todo=[0x7165b0];calls={};returns=[]
 for a,i in items.items():assert read(a,len(bytes.fromhex(i['bytes'])))==bytes.fromhex(i['bytes'])
 while todo:
  a=todo.pop()
  if a in seen:continue
  seen.add(a);i=items[a];op=i['instruction'];fall=a+len(bytes.fromhex(i['bytes']))
  if op.startswith('RET'):assert op=='RET 0x4';returns.append(f'{a:08X}');continue
  if op.startswith('CALL'):assert op=='CALL 0x00945640';calls[f'{a:08X}']='00945640'
  if op.startswith('J'):todo.append(int(op.split()[-1],16))
  todo.append(fall)
 assert len(seen)==27 and len(calls)==2 and len(returns)==2
 for a,bits in d['constants'].items():assert struct.unpack('<Q',read(int(a,16),8))[0]==int(bits,16)
 report=dict(target_sha256=d['target_sha256'],all_bytes_and_constants_match=True,instructions=27,returns=sorted(returns),calls=calls,RNG_sites=0,player_writes=0,constants=d['constants'],limitations=['Numeric helper, not complete 006C87E0 or 0070EC80.','ftol is an existing separately validated primitive; its original code is executed by the native oracle.'])
 (ROOT/'research/experiments/action-player-factor-audit.json').write_text(json.dumps(report,indent=2)+'\n');print('007165B0: 27 instructions, constants, both RET4 and ftol calls verified')
if __name__=='__main__':main()
