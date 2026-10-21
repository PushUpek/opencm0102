#!/usr/bin/env python3
"""Byte fingerprints and conditional dependency closure of 0068D040."""
import hashlib,json,struct
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
TARGET='0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86'
def main():
 pe=(ROOT/'game/cm0102.exe').read_bytes();assert hashlib.sha256(pe).hexdigest()==TARGET
 nt=struct.unpack_from('<I',pe,60)[0];opt=nt+24;sh=opt+struct.unpack_from('<H',pe,nt+20)[0]
 def read(a,n):
  for i in range(struct.unpack_from('<H',pe,nt+6)[0]):
   va,size,off=struct.unpack_from('<III',pe,sh+i*40+12);r=a-0x400000
   if va<=r and r+n<=va+size:return pe[off+r-va:off+r-va+n]
  raise AssertionError(hex(a))
 def u32(a):return struct.unpack('<I',read(a,4))[0]
 def cstr(a):
  b=bytearray()
  while read(a,1)!=b'\0':b+=read(a,1);a+=1
  return b.decode('ascii')
 expected={
  0x68d010:(10,'46e4be7c7e7ca876e9c122b5e0d37559d9c95baf8737f3603d866a9ecd562229'),
  0x68d040:(51,'c478e0f509ec6a5990c7398732939a8cb1e88687570876d4bf3878027c3c2391'),
  # Includes the following two prologue bytes, to fingerprint the boundary too.
  0x944c94:(13,'9e7e26535d56a208c5599adf82abd7b8c493a267818e3f6f963ad0085d90065b'),
  0x9452ca:(105,'9a2dcc1df676f5f373684fef9a16ec24bd66aadabbbdaa259e4eb6e577593edc')}
 for a,(n,h) in expected.items():assert hashlib.sha256(read(a,n)).hexdigest()==h
 calls={0x68d013:0x944c94,0x68d05a:0x68d010,0x68d060:0x944c94,0x944c98:0x9452ca}
 for a,target in calls.items():assert read(a,1)==b'\xe8' and a+5+struct.unpack('<i',read(a+1,4))[0]==target
 imports={};desc=0x400000+struct.unpack_from('<I',pe,opt+104)[0]
 while u32(desc+12):
  lookup=u32(desc) or u32(desc+16);iat=u32(desc+16);dll=cstr(0x400000+u32(desc+12));i=0
  while u32(0x400000+lookup+4*i):
   name=u32(0x400000+lookup+4*i)
   imports[0x400000+iat+4*i]=(dll,cstr(0x400000+name+2) if name<0x80000000 else f'ordinal {name&65535}');i+=1
  desc+=20
 assert imports[0x96715c][0].lower()=='kernel32.dll' and imports[0x96715c][1]=='HeapFree'
 for site,target in [(0x9452d7,0xde4404),(0x945326,0xde4400),(0x94532c,0x96715c)]:assert u32(site)==target
 report=dict(target_sha256=TARGET,all_bytes_match=True,blocks={f'{a:08X}':dict(size=n,sha256=h) for a,(n,h) in expected.items()},calls={f'{a:08X}':f'{t:08X}' for a,t in calls.items()},mode_zero_closure=['0068D040','0068D010','00944C94','009452CA','kernel32!HeapFree'],mode_global='00DE4404',heap_global='00DE4400',heap_free_iat='0096715C',preserved_header=['count +0','tail +6','extra +A'],head_zeroed='+2',release_order=['payload (null allowed)','node'],limitations=['Conditional CRT mode=0 only; modes 2 and 3 use additional unvalidated heap helpers.','Valid acyclic owned lists with distinct non-null allocations; no invalid-pointer or allocation-failure equivalence.','No dispatcher/action integration or live result.'])
 (ROOT/'research/experiments/owned-list-audit.json').write_text(json.dumps(report,indent=2)+'\n')
 print('owned-list bytes, call targets, IAT and mode=0 closure verified')
if __name__=='__main__':main()
