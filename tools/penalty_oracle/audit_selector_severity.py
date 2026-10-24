#!/usr/bin/env python3
"""Byte audit of selector initialization and actual caller->severity boundary."""
import hashlib,json,re,struct,subprocess
from run import ROOT,TARGET,digest
from run_notify_reaction_club import read_va

def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 pe=(ROOT/'game/cm0102.exe').read_bytes();blocks={}
 for lo,hi in [(0x6c87e0,0x6c8924),(0x714d30,0x714d34),(0x70ed8e,0x70eda6),(0x6cfe10,0x6cfeac),(0x6d0846,0x6d0850)]:
  text=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','-Mintel','--insn-width=16',f'--start-address={lo}',f'--stop-address={hi}',str(ROOT/'game/cm0102.exe')],text=True)
  items=[];cursor=lo
  for line in text.splitlines():
   m=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t(.+)',line)
   if not m:continue
   address=int(m[1],16);raw=bytes.fromhex(m[2]);assert address==cursor and raw==read_va(pe,address,len(raw));cursor+=len(raw)
   items.append(dict(address=f'{address:08X}',bytes=raw.hex(),instruction=m[3]))
  assert cursor==hi
  blocks[f'{lo:08X}']=dict(end_exclusive=f'{hi:08X}',bytes=hi-lo,instructions=len(items),items=items,sha256=hashlib.sha256(read_va(pe,lo,hi-lo)).hexdigest())
 assert read_va(pe,0x70ed94,6)==bytes.fromhex('660fbe442418')
 assert read_va(pe,0x70eda1,5)==bytes.fromhex('e86a10fcff')
 report=dict(target_sha256=TARGET,blocks=blocks,caller_command='MOVSX AX, byte[ESP+18]; high16 of EAX retain selected token; PUSH EAX',caller_flag=0,caller_kind=16,callee_prefix_end='006CFEAC',distance_fallback_bits=read_va(pe,0x96d2dc,4).hex(),initial_distance_table_sha256=hashlib.sha256(read_va(pe,0xa15e44,108*4)).hexdigest(),limitations=['Audit establishes bytes and ABI only; numerical/continuous/live evidence is separate.','Original callee RET20 is used only for harness unwind after the limited prefix, not proof that the real body was executed.'])
 path=ROOT/'research/functions/selector-severity-static.json';path.write_text(json.dumps(report,indent=2)+'\n');print({k:v['instructions']for k,v in blocks.items()})
if __name__=='__main__':main()
