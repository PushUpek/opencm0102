#!/usr/bin/env python3
"""Extract exact absolute operands for the private whole-coach oracle."""
import re,subprocess,struct
from pathlib import Path
from run import ROOT,CC,TARGET,digest
SPANS=[(0x6e2f20,0x6e6340),(0x6e86d0,0x6e8903),(0x5407e0,0x540a50),(0x62c3d0,0x62c654),(0x62ed70,0x62ede0),(0x7c1e30,0x7c254c),(0x7c3920,0x7c3a28),(0x4cf5a0,0x4cf6c1)]
def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 rows={}
 for lo,hi in SPANS:
  out=subprocess.check_output([CC.replace('gcc','objdump'),'-d','-Mintel','--start-address='+hex(lo),'--stop-address='+hex(hi),str(ROOT/'game/cm0102.exe')],text=True)
  for line in out.splitlines():
   m=re.match(r'\s*([0-9a-f]+):\s*((?:[0-9a-f]{2}\s)+)\s*(.*)',line)
   if not m:continue
   address=int(m[1],16);raw=bytes.fromhex(m[2]);asm=m[3]
   values=[int(x,16)for x in re.findall(r'(?:ds:|\+)(0x[0-9a-f]+)',asm)]
   if re.match(r'(?:mov\s+\w+,|push\s+)0x',asm):values += [int(x,16)for x in re.findall(r'0x[0-9a-f]+',asm)]
   for value in values:
    if not 0x400000<=value<0xdf0000:continue
    encoded=struct.pack('<I',value)
    if encoded not in raw:continue
    at=address+raw.index(encoded);assert at not in rows or rows[at]==value;rows[at]=value
 p=ROOT/'tools/penalty_oracle/coach_domestic_relocations.inc'
 data=''.join('{0x%08x,0x%08x},\n'%(a,v)for a,v in sorted(rows.items()))
 if p.exists():assert p.read_text()==data,'Changed operand list requires review'
 else:p.write_text(data)
 print('whole-coach exact absolute operands',len(rows))
if __name__=='__main__':main()
