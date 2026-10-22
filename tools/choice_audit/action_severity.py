#!/usr/bin/env python3
"""Byte/decoder/CFG audit of the severity prefix and original empty return."""
import hashlib,json,re,struct,subprocess
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
def main():
 d=json.loads((ROOT/'research/functions/action-event-selection-static.json').read_text());c=json.loads((ROOT/'research/functions/injury-class-static.json').read_text());pe=(ROOT/'game/cm0102.exe').read_bytes()
 assert hashlib.sha256(pe).hexdigest()==d['target_sha256']
 nt=struct.unpack_from('<I',pe,60)[0];sh=nt+24+struct.unpack_from('<H',pe,nt+20)[0]
 def read(a,n):
  for j in range(struct.unpack_from('<H',pe,nt+6)[0]):
   va,size,off=struct.unpack_from('<III',pe,sh+j*40+12);r=a-0x400000
   if va<=r and r+n<=va+size:return pe[off+r-va:off+r-va+n]
  raise AssertionError(hex(a))
 items={int(i['address'],16):i for i in d['function']['items']};assert not d['function']['has_more'] and len(items)==d['function']['total']==887
 for a,i in items.items():assert read(a,len(bytes.fromhex(i['bytes'])))==bytes.fromhex(i['bytes'])
 prefix={a:i for a,i in items.items() if 0x6cfe10<=a<0x6cfeac}
 forced={0x6cfeb2:0x6cffbe,0x6cffc4:0x6d00db,0x6d00dd:0x6d0107,0x6d0115:0x6d01fc,0x6d0227:0x6d0564}
 def cfg(empty):
  todo=[(0x6cfe10,0)];seen={};returns={};calls={}
  while todo:
   a,delta=todo.pop()
   if a in seen:assert seen[a]==delta,(hex(a),delta,seen[a]);continue
   seen[a]=delta
   if not empty and a==0x6cfeac:assert delta==-40;continue
   op=items[a]['instruction'];fall=a+len(bytes.fromhex(items[a]['bytes']))
   if op.startswith('SUB ESP,'):delta-=int(op.split(',')[1],16)
   elif op.startswith('ADD ESP,'):delta+=int(op.split(',')[1],16)
   elif op.startswith('PUSH '):delta-=4
   elif op.startswith('POP '):delta+=4
   elif op.startswith('CALL '):
    target=int(op.split()[-1],16);assert target==0x90cfc0;calls[a]=target
   elif op.startswith('RET '):returns[a]=delta+4+int(op.split()[-1],16);continue
   if empty and a in forced:todo.append((forced[a],delta));continue
   if op.startswith('J'):
    todo.append((int(op.split()[-1],16),delta))
    if op.startswith('JMP '):continue
   todo.append((fall,delta))
  return seen,returns,calls
 pre,pre_ret,pre_calls=cfg(False);empty,empty_ret,empty_calls=cfg(True)
 assert not pre_ret and empty_ret=={0x6d057d:24} and pre_calls==empty_calls
 expected_sites={0x6cfe35,0x6cfe3b,0x6cfe50,0x6cfe5e,0x6cfe64,0x6cfe74,0x6cfe7a,0x6cfe8c,0x6cfe9a,0x6cfea0};assert set(pre_calls)==expected_sites
 for block,start,end in [(items,0x6cfe10,0x6d0580),({int(i['address'],16):i for i in c['items']},0x62ec00,0x62ec12)]:
  decoded=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','-Mintel','--insn-width=16',f'--start-address={start:#x}',f'--stop-address={end:#x}',str(ROOT/'game/cm0102.exe')],text=True)
  fresh={int(m[1],16):m[2].replace(' ','') for line in decoded.splitlines() if (m:=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t',line))}
  for a in (empty if block is items else block):assert fresh[a]==block[a]['bytes'];assert read(a,len(bytes.fromhex(block[a]['bytes'])))==bytes.fromhex(block[a]['bytes'])
 assert [i['bytes'] for i in c['items']]==['0fbe442404','8d0c40','8a8488d97a9e00','c20400']
 table=read(0x9e7459,3328);assert 0x9e7459==0x9e7ad9-128*13
 report=dict(target_sha256=d['target_sha256'],all_function_bytes_match=True,independent_reached_decoder_matches=True,prefix_instructions=len(prefix),prefix_boundary='006CFEAC',boundary_stack_delta=-40,empty_reached_instructions=len(empty),empty_actual_RET20='006D057D',empty_return_stack_delta=24,forced_null_edges={f'{a:08X}':f'{b:08X}' for a,b in forced.items()},rng_sites=[f'{a:08X}' for a in sorted(expected_sites)],rng_calls_min=4,rng_calls_max=10,rng_bounds=[0,3,76,102],class_instructions=4,class_table=dict(base='009E7AD9',signed_min_address='009E7459',rows=256,stride=13,bytes=3328,sha256=hashlib.sha256(table).hexdigest(),distinct_bytes=len(set(table[::13]))),limitations=['Only the severity prefix and the complete path with both player pointers null.','No record refresh, injury risk arithmetic, event selection/registration, caller epilogue or live.','Classifier input is low signed byte; negative indices read preceding original data, not a semantic claim about valid injury IDs.'])
 (ROOT/'research/experiments/action-severity-audit.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report))
if __name__=='__main__':main()
