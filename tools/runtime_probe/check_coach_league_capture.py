#!/usr/bin/env python3
"""Controlled raw-memory plans for the held league collector, no game process."""
import struct
from capture_coach_league_context import capture_coach_league_context

class Reader:
 def __init__(self,kind=1,count=2,changed=False):
  self.memory={};self.changed=changed
  def put(address,raw):
   for i,v in enumerate(raw):self.memory[address+i]=v
  def word(address,value):put(address,struct.pack('<I',value))
  self.put=put
  for address in [0xadadfc,0xb74434,0xae2c74,0xae2378,0x9cf794,0x9cf684,0x9cf798,0x9cf6b0,0x9cf5d8,0x9cf548]:word(address,0)
  word(0xadadfc,0x10000);word(0x10000+72*4,0x20000)
  fixture=bytearray(80);struct.pack_into('<I',fixture,0,72);put(0x30000,fixture)
  league=bytearray(0xb5);league[0x30]=255;league[0x43]=kind;struct.pack_into('<h',league,0x3e,count);struct.pack_into('<I',league,0xa7 if kind==1 else 0xb1,0x40000);put(0x20000,league)
  stride=6 if kind==1 else 59;put(0x40000,bytes(range(stride))*max(0,count))
 def read(self,plan):
  out=[]
  for label,address,size in plan:
   raw=bytes(self.memory[address+i]for i in range(size))
   if self.changed and len(plan)>1 and label=='coach-league-main':raw=bytes([raw[0]^1])+raw[1:]
   out.append(dict(label=label,address=address,size=size,hex=raw.hex()))
  return out

def main():
 raw=bytearray(65536);struct.pack_into('<I',raw,0x4792,0x30000)
 checks=0
 for kind,stride in [(1,6),(2,59)]:
  r=Reader(kind);rows=capture_coach_league_context(r,raw);members=[x for x in rows if x['label'].startswith('coach-league-members-')]
  assert len(members)==2 and all(x['size']==stride for x in members)
  assert [x['address']for x in members]==[0x40000,0x40000+stride];checks+=1
 r=Reader();r.put(0x20000+0x30,b'\0');r.put(0x20000+0xc,struct.pack('<I',0x50000));r.put(0x50000,struct.pack('<I',0x60000));r.put(0x60000,bytes(r.memory[0x20000+i]for i in range(0xb5)))
 r.put(0x60000+0xa7,struct.pack('<I',0x70000));r.put(0x70000,bytes(r.memory[0x40000+i]for i in range(12)))
 rows=capture_coach_league_context(r,raw)
 assert len([x for x in rows if x['label'].startswith('coach-league-members-')])==4;checks+=1
 for reader in [Reader(count=513),Reader(changed=True)]:
  try:capture_coach_league_context(reader,raw)
  except AssertionError:checks+=1
  else:raise AssertionError('Missing budget/stability rejection')
 print('coach_league_capture controlled_checks='+str(checks)+' mismatches=0')
if __name__=='__main__':main()
