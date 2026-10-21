#!/usr/bin/env python3
"""Closed action-prefix CFG/stack and all signed-word bound cases."""
import json,hashlib
from pathlib import Path
from decision_execution import main as execution_audit
ROOT=Path(__file__).resolve().parents[2]
def main():
 execution_audit()
 src=ROOT/'research/functions/decision-execution-static.json';d=json.loads(src.read_text());items={int(x['address'],16):x for x in d['action']['items']};todo=[(0x70ec80,0)];seen={};exits={};calls={}
 cleanup={0x945640:0,0x90cfc0:0,0x6bb950:8}
 while todo:
  a,delta=todo.pop()
  if a==0x70ed1f:exits[f'{a:08X}']=delta;continue
  if a in seen:assert seen[a]==delta;continue
  seen[a]=delta;i=items[a];op=i['instruction'];fall=a+len(bytes.fromhex(i['bytes']))
  if op.startswith('PUSH '):delta-=4
  elif op.startswith('POP '):delta+=4
  elif op.startswith('SUB ESP,'):delta-=int(op.split(',')[1],16)
  elif op.startswith('ADD ESP,'):delta+=int(op.split(',')[1],16)
  elif op.startswith('CALL '):
   target=int(op.split()[-1],16);assert target in cleanup;delta+=cleanup[target];calls[f'{a:08X}']=f'{target:08X}'
  elif op.startswith('RET'):assert op=='RET 0x4';exits['return']=delta+8;continue
  if op.startswith('J'):
   todo.append((int(op.split()[-1],16),delta))
   if op.startswith('JMP '):continue
  todo.append((fall,delta))
 assert exits=={'0070ED1F':-56,'return':8},exits
 assert calls=={'0070ECB8':'0090CFC0','0070ED04':'006BB950','0070EC92':'00945640'} or set(calls.items())==set([('0070ECB8','0090CFC0'),('0070ED04','006BB950'),('0070EC92','00945640')])
 bounds=[]
 for word in range(-32768,32768):
  v=(10000-word)**2;high=(v*0x14f8b589)>>32;value=high>>12;value+=(value&0xffffffff)>>31;assert value==v//50000;bounds.append(value)
 report=dict(target_sha256=d['target_sha256'],start='0070EC80',end_exclusive='0070ED1F',rejection_return='00710267',instructions=len(seen),calls=calls,stack_deltas=exits,low_signed_word_cases=65536,bound_mismatches=0,bound_min=min(bounds),bound_max=max(bounds),known_frame_zero_offsets=[0x12,0x13,0x18,0x1c,0x20,0x21,0x22,0x23,0x30,0x31,0x32,0x33],sources_sha256={str(p.relative_to(ROOT)):hashlib.sha256(p.read_bytes()).hexdigest() for p in [src,ROOT/'tools/choice_audit/action_prefix.py']},limitations=['Closed prefix and its rejection return only, not complete action.','Meaningful source/frame/PRNG contract checked dynamically by separate oracle; arbitrary scratch/flags and uninitialized frame bytes are not exported.'])
 (ROOT/'research/experiments/action-prefix-audit.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:v for k,v in report.items() if k!='sources_sha256'}))
if __name__=='__main__':main()
