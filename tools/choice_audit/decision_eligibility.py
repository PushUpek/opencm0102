#!/usr/bin/env python3
"""Fingerprint reached eligibility helpers and audit their direct call graph."""
import hashlib,json,struct
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
def main():
 source=ROOT/'research/functions/decision-eligibility-static.json';data=json.loads(source.read_text());pe=(ROOT/'game/cm0102.exe').read_bytes();sha=hashlib.sha256(pe).hexdigest();assert sha==data['target_sha256']
 nt=struct.unpack_from('<I',pe,60)[0];n=struct.unpack_from('<H',pe,nt+6)[0];opt=struct.unpack_from('<H',pe,nt+20)[0]
 def read(a,size):
  for k in range(n):
   va,sz,off=struct.unpack_from('<III',pe,nt+24+opt+40*k+12);rva=a-0x400000
   if va<=rva and rva+size<=va+sz:return pe[off+rva-va:off+rva-va+size]
  raise AssertionError(hex(a))
 functions={};diagnostics={0x944cff,0x90d130,0x944c9f,0x5e8290};known={int(a,16) for a in data['functions']}
 for name,f in data['functions'].items():
  d=f['disassembly'];assert not d['has_more'] and d['total']==len(d['items']);cursor=int(name,16);calls=[];returns=[]
  for i in d['items']:
   a=int(i['address'],16);b=bytes.fromhex(i['bytes']);assert a==cursor and read(a,len(b))==b;cursor+=len(b);op=i['instruction']
   if op.startswith('CALL '):
    target=int(op.split()[1],16);assert target in known|diagnostics;calls.append(dict(site=f'{a:08X}',target=f'{target:08X}',diagnostic=target in diagnostics))
   if op.startswith('RET'):returns.append(op)
   assert not op.startswith(('FILD','FLD','FST','FMUL','FDIV','FADD','FSUB'))
  functions[name]=dict(instructions=d['total'],bytes=cursor-int(name,16),all_bytes_match=True,calls=calls,returns=returns)
 # Original 00600A50 call ABI and the new helper relocation.
 assert read(0x600ab8,6)==bytes.fromhex('8b0d983cb600')
 assert read(0x5fe096,5)==bytes.fromhex('a16423ae00')
 report=dict(target_sha256=sha,functions=functions,non_diagnostic_direct_closure_complete=True,direct_rng_calls=0,sources_sha256={str(p.relative_to(ROOT)):hashlib.sha256(p.read_bytes()).hexdigest() for p in [source,ROOT/'tools/choice_audit/decision_eligibility.py']},limitations=['Finite valid club/parent/competition graphs and valid required calendar indices; diagnostic branches excluded.','Static byte and direct-call audit is not a dynamic read-set or full-match proof.'])
 (ROOT/'research/experiments/decision-eligibility-audit.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(dict(functions=len(functions),instructions=sum(f['instructions'] for f in functions.values()),all_bytes_match=True,direct_rng_calls=0)))
if __name__=='__main__':main()
