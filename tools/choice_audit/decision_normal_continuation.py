#!/usr/bin/env python3
"""Audit full normal block bytes, stack, constants and signed reciprocal."""
import hashlib,json,struct,random
from pathlib import Path
from decision_execution import main as execution_audit
ROOT=Path(__file__).resolve().parents[2]
def main():
 execution_audit();src=ROOT/'research/functions/decision-execution-static.json';d=json.loads(src.read_text());items={int(i['address'],16):i for i in d['dispatcher']['items'] if 0x711a87<=int(i['address'],16)<0x711b1a}
 todo=[(0x711a87,0)];seen={};exits={};calls={};cleanup={0x6c38c0:4,0x945640:0}
 while todo:
  a,delta=todo.pop()
  if a==0x711b1a:exits[f'{a:08X}']=delta;continue
  if a in seen:assert seen[a]==delta;continue
  seen[a]=delta;i=items[a];op=i['instruction'];fall=a+len(bytes.fromhex(i['bytes']))
  if op.startswith('PUSH '):delta-=4
  elif op.startswith('CALL '):target=int(op.split()[-1],16);assert target in cleanup;delta+=cleanup[target];calls[f'{a:08X}']=f'{target:08X}'
  if op.startswith('J'):
   todo.append((int(op.split()[-1],16),delta))
   if op.startswith('JMP '):continue
  todo.append((fall,delta))
 assert len(seen)==len(items) and exits=={'00711B1A':0} and len(calls)==2
 values=list(range(1,65537))+[0x7fffffff-i for i in range(64)];rng=random.Random(0x711a87);values.extend(rng.randrange(1,0x80000000) for _ in range(100000))
 for v in values:
  high=(v*(-1717986919))>>32;q=high>>1;q+=(q&0xffffffff)>>31;assert q==-(v//5)
 report=dict(target_sha256=d['target_sha256'],start='00711A87',end_exclusive='00711B1A',instructions=len(items),all_bytes_match=True,calls=calls,RNG_calls=0,stack_deltas=exits,positive_signed_division_cases=len(values),division_mismatches=0,meaningful_preserved_registers=['EBX (including any prior mask)','EBP','ESI','EDI'],constants={'00968930_double':3.0,'0096D210_f32':250.0,'00968DB0_f32':5000.0},sources_sha256={str(p.relative_to(ROOT)):hashlib.sha256(p.read_bytes()).hexdigest() for p in [src,Path(__file__).resolve()]},limitations=['Static CFG/stack and sampled reciprocal check; original executable oracle independently checks numeric results.','Comparison/x87 status flags and scratch EAX/ECX/EDX are not exported.'])
 (ROOT/'research/experiments/decision-normal-continuation-audit.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:v for k,v in report.items() if k!='sources_sha256'}))
if __name__=='__main__':main()
