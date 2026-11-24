#!/usr/bin/env python3
"""Verify signed-WORD human selection and the native0x300 slot stride."""
import struct
from capture_restart_name_context import capture_restart_name_context

class Reader:
 def __init__(self,index,drift=None):
  self.index=index;self.calls={};self.drift=drift
  self.memory={0xb63c98:struct.pack('<I',0x30000),0xb77c7a:struct.pack('<h',index),0xae2364:struct.pack('<I',100),0x30000:struct.pack('<II',0x40000,16),0x50000:struct.pack('<I',84),0x40000+0xa6e3:bytes(12)}
  if 0<=index<32:self.memory[0xb74c26+index*0x300]=struct.pack('<I',0x50000)
 def read(self,plan):
  out=[]
  for label,address,size in plan:
   value=self.memory[address];assert len(value)==size,(hex(address),size,len(value))
   self.calls[address]=self.calls.get(address,0)+1
   if address==self.drift and self.calls[address]>1:value=bytes([value[0]^1])+value[1:]
   out.append(dict(label=label,address=address,size=size,hex=value.hex()))
  return out

checks=0
for index in [0,1,2,16,31]:
 reader=Reader(index);rows=capture_restart_name_context(reader,bytes(65536));by={r['label']:r for r in rows}
 assert by['restart-name-current-human']['size']==2
 assert by['restart-name-human-slot']['address']==0xb74c26+index*0x300
 assert bytes.fromhex(by['restart-name-alias-header']['hex'])==bytes(12)
 checks+=1
for index in [-1,32,256]:
 try:capture_restart_name_context(Reader(index),bytes(65536))
 except AssertionError:checks+=1
 else:raise AssertionError(('accepted invalid signed WORD',index))
for address in Reader(1).memory:
 try:capture_restart_name_context(Reader(1,address),bytes(65536))
 except AssertionError:checks+=1
 else:raise AssertionError(('missed held-read drift',hex(address)))
print(f'restart name capture checks={checks} mismatches=0 (synthetic acquisition only)')
