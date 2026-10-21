#!/usr/bin/env python3
"""Byte-level incoming-register taint audit of the closed late block CFG."""
import hashlib,json,re
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
REGS=['EAX','EBX','ECX','EDX','ESI','EDI','EBP','ESP']
ALIASES={r:(r,0,4) for r in REGS}
for r,lo,hi,word in [('EAX','AL','AH','AX'),('EBX','BL','BH','BX'),('ECX','CL','CH','CX'),('EDX','DL','DH','DX')]:
 ALIASES.update({lo:(r,0,1),hi:(r,1,1),word:(r,0,2)})
ALIASES.update({r[1:]:(r,0,2) for r in ['ESI','EDI','EBP','ESP']})
def main():
 src=ROOT/'research/functions/decision-late-gate-static.json';data=json.loads(src.read_text());instructions={int(i['address'],16):i for i in data['items']}
 # The dedicated byte/CFG/ABI audit checks these bytes against the target PE.
 audit=json.loads((ROOT/'research/experiments/decision-late-gate-audit.json').read_text());assert audit['target_sha256']==data['target_sha256'] and audit['sources_sha256'][str(src.relative_to(ROOT))]==hashlib.sha256(src.read_bytes()).hexdigest()
 initial={r:tuple(frozenset([r]) for _ in range(4)) for r in REGS};initial['FLAGS']=(frozenset(['FLAGS']),)
 incoming={0x7118ea:initial};work=[0x7118ea];reads=set();exits={};calls=[]
 while work:
  a=work.pop();s={k:tuple(v) for k,v in incoming[a].items()}
  if a not in instructions:
   exits[f'{a:08X}']={r:sorted(set().union(*s[r])) for r in REGS};continue
  i=instructions[a];op,*rest=i['instruction'].split(' ',1);args=[x.strip() for x in rest[0].split(',')] if rest else []
  def read(x):
   if x in ALIASES:
    r,start,n=ALIASES[x];return set().union(*s[r][start:start+n])
   if '[' in x:
    origins=set()
    for token in re.findall(r'\b[A-Z]{2,3}\b',x):
     if token in ALIASES:origins.update(read(token))
    assert origins<=set(['ESI','ESP']),(hex(a),'address depends on scratch',origins)
    reads.update(origins);return set() # raw memory value, independent of incoming scratch
   return set() # immediate
  def write(x,origins):
   if x in ALIASES:
    r,start,n=ALIASES[x];v=list(s[r]);v[start:start+n]=[frozenset(origins)]*n;s[r]=tuple(v)
   else:read(x) # store address
  def meaningful(origins):
   assert not origins,(hex(a),'meaningful scratch dependency',origins)
  if op in ('MOV','MOVSX','MOVZX','LEA'):write(args[0],read(args[1]))
  elif op in ('CMP','TEST'):
   origins=read(args[0])|read(args[1]);s['FLAGS']=(frozenset(origins),)
  elif op in ('ADD','SUB','XOR','SAR','SHR'):
   origins=set() if op=='XOR' and args[0]==args[1] else read(args[0])|read(args[1]);write(args[0],origins);s['FLAGS']=(frozenset(origins),)
  elif op=='IMUL':
   origins=read('EAX')|read(args[0]);write('EAX',origins);write('EDX',origins);s['FLAGS']=(frozenset(origins),)
  elif op=='PUSH':meaningful(read(args[0]))
  elif op=='CALL':
   calls.append(i['instruction']);target=int(args[0],16);assert target in [0x90cfc0,0x6d42a0,0x6ce310]
   # Verified ABI: RNG returns i32; other two return AL. ECX/EDX are
   # caller-saved. No helper takes an incoming scratch-register argument.
   if target==0x90cfc0:write('EAX',set())
   else:write('AL',set());meaningful(read('ECX')) # thiscall match pointer
   write('ECX',set());write('EDX',set());s['FLAGS']=(frozenset(),)
  elif op.startswith('J'):
   if op!='JMP':meaningful(set().union(*s['FLAGS']))
  else:raise AssertionError((hex(a),i['instruction']))
  successors=[]
  if op.startswith('J'):successors.append(int(args[0],16))
  if op!='JMP':successors.append(a+len(bytes.fromhex(i['bytes'])))
  for target in successors:
   if target not in incoming:incoming[target]=s;work.append(target);continue
   old=incoming[target];merged={r:tuple(x|y for x,y in zip(old[r],s[r])) for r in old}
   if merged!=old:incoming[target]=merged;work.append(target)
 assert set(exits)=={'00711A87','007139CB'} and reads=={'ESI','ESP'}
 report=dict(target_sha256=data['target_sha256'],start='007118EA',end_exclusive='00711A87',instructions=len(instructions),meaningful_incoming_registers=sorted(reads),incoming_scratch_reads_affecting_branches_addresses_or_arguments=0,exit_incoming_taints=exits,contract={'always':['full frame','BL','preserved EBP cached identity','ESI source identity','PRNG and ordered events','exit address and stack delta/argument'],'full_EBX':'Only after 00711921. Otherwise export explicit mask 0x000000FF.','scratch_flags':'Not exported; each branch consumes flags established inside the block.'},sources_sha256={str(p.relative_to(ROOT)):hashlib.sha256(p.read_bytes()).hexdigest() for p in [src,ROOT/'tools/choice_audit/decision_late_join.py']},limitations=['Register-byte taint checks use verified helper ABI and raw external memory inputs; not a proof of every memory alias.','Full source/frame/raw helper dependencies still required. Future continuation must audit scratch liveness again.'])
 (ROOT/'research/experiments/decision-late-join-audit.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:v for k,v in report.items() if k not in ('sources_sha256','exit_incoming_taints')}))
if __name__=='__main__':main()
