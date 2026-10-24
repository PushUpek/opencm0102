#!/usr/bin/env python3
"""Byte audit of post-callee caller routing, common tail and dispatcher store."""
import hashlib,json,re,struct,subprocess
from run import ROOT,TARGET,digest
from run_notify_reaction_club import read_va

def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 pe=(ROOT/'game/cm0102.exe').read_bytes();blocks={}
 for lo,hi in [(0x70eda6,0x70ee33),(0x70f792,0x70f7d9),(0x70fff6,0x710195),(0x71024e,0x71026a),(0x7139d2,0x7139e0)]:
  text=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','-Mintel','--insn-width=16',f'--start-address={lo}',f'--stop-address={hi}',str(ROOT/'game/cm0102.exe')],text=True)
  items=[];cursor=lo
  for line in text.splitlines():
   m=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t(.+)',line)
   if not m:continue
   address=int(m[1],16);raw=bytes.fromhex(m[2]);assert address==cursor and raw==read_va(pe,address,len(raw));cursor+=len(raw)
   items.append(dict(address=f'{address:08X}',bytes=raw.hex(),instruction=m[3]))
  assert cursor==hi
  blocks[f'{lo:08X}']=dict(end_exclusive=f'{hi:08X}',bytes=hi-lo,instructions=len(items),items=items,sha256=hashlib.sha256(read_va(pe,lo,hi-lo)).hexdigest())
 assert read_va(pe,0x96d3b8,4)==bytes.fromhex('6666863f')
 assert read_va(pe,0x710267,3)==bytes.fromhex('c20400')
 assert read_va(pe,0x7139d2,9)==bytes.fromhex('66c786980100001000')
 assert read_va(pe,0x96d40c,4)==bytes.fromhex('00007a45')
 assert read_va(pe,0x6d057d,3)==bytes.fromhex('c21400')
 assert read_va(pe,0x6d0104,3)==bytes.fromhex('c21400')
 assert read_va(pe,0x70ed94,6)==bytes.fromhex('660fbe442418')
 assert read_va(pe,0x70eda1,5)==bytes.fromhex('e86a10fcff')
 report=dict(target_sha256=TARGET,blocks=blocks,raw_graph='player+69 -> staff{id,club24,club39,info61}; player+6D -> info2D; manager[0]/31-byte rows, manager[4]/48-byte injuries, manager[8]/index limit',risk_end='006D00DB',normal_entry='006D0107',loop_entry='006D01FC',normal_return='006D057D',normal_ret20=read_va(pe,0x6d057d,3).hex(),caller_fifth_argument=0,low_return='006D0104',threshold4000_bits=read_va(pe,0x96d40c,4).hex(),low_ret20=read_va(pe,0x6d0104,3).hex(),first_seam='006CFFBE',current_date='00AE2C90',scratch_date='00AE2428',record_count='00AE2364',manager='00B63D28',registry_owner='manager+28',payload_size=6,energy_coefficient_bits=read_va(pe,0x96d3b8,4).hex(),caller_ret4=read_va(pe,0x710267,3).hex(),dispatcher_store=read_va(pe,0x7139d2,9).hex(),limitations=['Audit establishes bytes and ABI only; numerical/continuous/live evidence is separate.','Known post-call routing executes. Unknown direction, role and commentary calls are boundaries; genuine returns execute the original source+198 store. Dispatcher cleanup00713CC5 remains outside scope.'])
 path=ROOT/'research/functions/decision-post-route-static.json';path.write_text(json.dumps(report,indent=2)+'\n');print({k:v['instructions']for k,v in blocks.items()})
if __name__=='__main__':main()
