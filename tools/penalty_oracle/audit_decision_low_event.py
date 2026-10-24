#!/usr/bin/env python3
"""Byte audit of low-field gate, event admission and original low-field RET20."""
import hashlib,json,re,struct,subprocess
from run import ROOT,TARGET,digest
from run_notify_reaction_club import read_va

def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 pe=(ROOT/'game/cm0102.exe').read_bytes();blocks={}
 for lo,hi in [(0x6d00db,0x6d0107),(0x6d0980,0x6d09f8),(0x6d09f8,0x6d0ba1)]:
  text=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','-Mintel','--insn-width=16',f'--start-address={lo}',f'--stop-address={hi}',str(ROOT/'game/cm0102.exe')],text=True)
  items=[];cursor=lo
  for line in text.splitlines():
   m=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t(.+)',line)
   if not m:continue
   address=int(m[1],16);raw=bytes.fromhex(m[2]);assert address==cursor and raw==read_va(pe,address,len(raw));cursor+=len(raw)
   items.append(dict(address=f'{address:08X}',bytes=raw.hex(),instruction=m[3]))
  assert cursor==hi
  blocks[f'{lo:08X}']=dict(end_exclusive=f'{hi:08X}',bytes=hi-lo,instructions=len(items),items=items,sha256=hashlib.sha256(read_va(pe,lo,hi-lo)).hexdigest())
 assert read_va(pe,0x96d40c,4)==bytes.fromhex('00007a45')
 assert read_va(pe,0x6d0104,3)==bytes.fromhex('c21400')
 assert read_va(pe,0x70ed94,6)==bytes.fromhex('660fbe442418')
 assert read_va(pe,0x70eda1,5)==bytes.fromhex('e86a10fcff')
 report=dict(target_sha256=TARGET,blocks=blocks,raw_graph='player+69 -> staff{id,club24,club39,info61}; player+6D -> info2D; manager[0]/31-byte rows, manager[4]/48-byte injuries, manager[8]/index limit',risk_end='006D00DB',normal_stop='006D0107',low_return='006D0104',threshold4000_bits=read_va(pe,0x96d40c,4).hex(),low_ret20=read_va(pe,0x6d0104,3).hex(),first_seam='006CFFBE',current_date='00AE2C90',scratch_date='00AE2428',record_count='00AE2364',manager='00B63D28',limitations=['Audit establishes bytes and ABI only; numerical/continuous/live evidence is separate.','Low-field cases execute original RET20 at006D0104; normal cases stop at006D0107 and use a private unwind. Later event selection is outside the proof.'])
 path=ROOT/'research/functions/decision-low-event-static.json';path.write_text(json.dumps(report,indent=2)+'\n');print({k:v['instructions']for k,v in blocks.items()})
if __name__=='__main__':main()
