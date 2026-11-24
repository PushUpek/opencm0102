"""Fingerprint all reached league helpers; memory/sort primitives are explicit."""
import json,re,struct,subprocess
from run import ROOT,TARGET,digest
from run_notify_reaction_club import read_va

def prepare():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 raw=(ROOT/'game/cm0102.exe').read_bytes();relocs={};blocks=[]
 for lo,hi in [(0x4b0700,0x4b0780),(0x6854a0,0x685600),(0x687710,0x687970),(0x687970,0x687a20),(0x685f60,0x686670),(0x6827d0,0x682b30),(0x683210,0x683410),(0x68aad0,0x68ab65)]:
  out=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','--insn-width=16',f'--start-address={lo}',f'--stop-address={hi}',str(ROOT/'game/cm0102.exe')],text=True)
  blocks.append(out)
  for line in out.splitlines():
   m=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t(.+)',line)
   if not m:continue
   at=int(m[1],16);data=bytes.fromhex(m[2]);ins=m[3];assert data==read_va(raw,at,len(data))
   if re.match(r'(call|j[a-z]+)\s+0x',ins):continue
   for j in range(len(data)-3):
    value=struct.unpack_from('<I',data,j)[0]
    if 0x400000<=value<0xe00000 and hex(value) in ins:relocs[at+j]=value
 for j in range(5):relocs[0x6833f0+j*4]=struct.unpack('<I',read_va(raw,0x6833f0+j*4,4))[0]
 p=ROOT/'build/league-first-round-relocations.inc';p.write_text(''.join('{0x%x,0x%x},\n'%v for v in sorted(relocs.items())))
 hooks={hex(at):read_va(raw,at,5).hex() for at in [0x944e46,0x9452ca,0x945333]}
 (ROOT/'build/league-first-round-hooks.inc').write_text(''.join('{0x%x,{%s}},\n'%(int(at,16),','.join('0x'+b[i:i+2] for i in range(0,10,2)))for at,b in hooks.items()))
 (ROOT/'research/functions/league-first-round-static.json').write_text(json.dumps(dict(target_sha256=TARGET,relocations={hex(k):hex(v)for k,v in relocs.items()},runtime_primitive_hooks=hooks,disassembly=blocks,scope='Actual004B0700/006854A0/00687710/00685F60/006827D0/00683210/00687970/0068AAD0. Only CRT malloc,free,qsort supplied by harness; no football helper answer substituted.'),indent=2)+'\n')
if __name__=='__main__':prepare()
