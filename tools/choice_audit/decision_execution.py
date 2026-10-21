#!/usr/bin/env python3
"""Verify action/dispatcher bytes and resolve all five action jump tables."""
import hashlib,json,struct,re,subprocess
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
def main():
 source=ROOT/'research/functions/decision-execution-static.json';d=json.loads(source.read_text());pe=(ROOT/'game/cm0102.exe').read_bytes();assert hashlib.sha256(pe).hexdigest()==d['target_sha256']
 nt=struct.unpack_from('<I',pe,60)[0];count=struct.unpack_from('<H',pe,nt+6)[0];opt=struct.unpack_from('<H',pe,nt+20)[0]
 def read(a,n):
  for k in range(count):
   va,size,off=struct.unpack_from('<III',pe,nt+24+opt+k*40+12);rva=a-0x400000
   if va<=rva and rva+n<=va+size:return pe[off+rva-va:off+rva-va+n]
  raise AssertionError(hex(a))
 decoded=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','-Mintel','--insn-width=16','--start-address=0x70ec80','--stop-address=0x71026a',str(ROOT/'game/cm0102.exe')],text=True)
 fresh=[]
 for line in decoded.splitlines():
  m=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t(.+)',line)
  if m:fresh.append(dict(address=f'{int(m[1],16):08x}',bytes=m[2].replace(' ',''),instruction=re.sub(r'\s+',' ',m[3].split(' <')[0]).strip().upper()))
 assert fresh==d['raw_action']['items'],'raw instruction decoder differs'
 sections={}
 for name in ['raw_action','action','dispatcher','side_adjust','player_adjust','list_destroy','role']:
  block=d[name];assert not block['has_more'] and len(block['items'])==block['total']
  for i in block['items']:
   b=bytes.fromhex(i['bytes']);assert read(int(i['address'],16),len(b))==b
  sections[name]=len(block['items'])
 items={int(i['address'],16):i for i in d['raw_action']['items']};switches={}
 for site,table,n,index in [(0x70ef8d,0x71026c,12,0x71029c),(0x70f142,0x7102cc,4,0),(0x70f872,0x7102dc,7,0x7102f8),(0x70f8cf,0x710328,12,0x710358),(0x70fa83,0x710388,11,0)]:
  targets=list(struct.unpack('<'+'I'*n,read(table,n*4)));indices=list(read(index,46)) if index else list(range(n));assert max(indices)<n and all(a in items for a in targets),(hex(site),indices,targets,[hex(a) for a in targets if a not in items])
  switches[site]=dict(table=f'{table:08X}',targets=[f'{a:08X}' for a in targets],selector_indices=indices,edges=sorted(set(targets)))
 seen=set();todo=[0x70ec80];returns=[]
 while todo:
  a=todo.pop()
  if a in seen:continue
  seen.add(a);i=items[a];op=i['instruction'];fall=a+len(bytes.fromhex(i['bytes']))
  if op.startswith('RET'):assert op.upper()=='RET 0X4';returns.append(f'{a:08X}');continue
  if a in switches:edges=switches[a]['edges']
  elif op.startswith('J'):
   target=int(op.split()[-1],16);edges=[target] if op.startswith('JMP ') else [target,fall]
  else:edges=[fall]
  assert all(x in items for x in edges),(i,edges)
  todo+=edges
 calls=[dict(site=i['address'],target=i['instruction'].split()[-1]) for a,i in items.items() if a in seen and i['instruction'].startswith('CALL ')]
 assert len(calls)>=72 and len(returns)==3
 assert read(0x7139cb,16).hex()=='8bcee8aeb2ffff66c786980100001000'
 assert struct.unpack('<d',read(0x9688a8,8))[0]==100.0
 assert struct.unpack('<d',read(0x968930,8))[0]==3.0
 report=dict(target_sha256=d['target_sha256'],all_bytes_match=True,instruction_counts=sections,action_cfg_reachable=len(seen),action_unreachable=sorted(f'{a:08X}' for a in items.keys()-seen),action_returns=sorted(returns),direct_call_sites=len(calls),direct_targets=sorted(set(x['target'] for x in calls)),rng_sites=[x['site'] for x in calls if x['target']=='0X90CFC0'],switches={f'{a:08X}':v for a,v in switches.items()},ghidra_missing_action_instructions=len(items)-len(d['action']['items']),prefix_dependency_closure=['006BB950','00716450'],prefix_dependency_calls=1,prefix_rng_calls=0,sources_sha256={str(p.relative_to(ROOT)):hashlib.sha256(p.read_bytes()).hexdigest() for p in [source,ROOT/'research/functions/decision-execution-dependencies.json',Path(__file__).resolve()]},limitations=['Complete action intraprocedural CFG and direct calls; second-level call graph is an inventory, not complete transitive closure.','No original action execution or Odin equivalence established by this static report.','Prefix side-adjust closure is complete; larger action helpers require separate contracts.'])
 out=ROOT/'research/experiments/decision-execution-audit.json';out.write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:v for k,v in report.items() if k not in ['switches','sources_sha256']}))
if __name__=='__main__':main()
