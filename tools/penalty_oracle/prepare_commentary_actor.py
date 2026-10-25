"""Audit absolute operands in the actor/date/registry closure."""
import re,struct,subprocess,json
from run import ROOT,TARGET,digest
from run_notify_reaction_club import read_va
RANGES=[(0x717470,0x717c10),(0x54c8e0,0x54ca91),(0x54cdb0,0x54cf60),(0x757da0,0x757e90),(0x735780,0x7357b9),(0x757ee0,0x757f2b),(0x6c38c0,0x6c3930)]
def prepare():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 raw=(ROOT/'game/cm0102.exe').read_bytes();relocs={};blocks=[]
 for lo,hi in RANGES:
  text=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','--insn-width=16',f'--start-address={lo}',f'--stop-address={hi}',str(ROOT/'game/cm0102.exe')],text=True)
  items=[]
  for line in text.splitlines():
   m=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t(.+)',line)
   if not m:continue
   at=int(m[1],16);b=bytes.fromhex(m[2]);ins=m[3];assert b==read_va(raw,at,len(b));items.append(dict(address=hex(at),bytes=b.hex(),instruction=ins))
   if re.match(r'(call|j[a-z]+)\s+0x',ins):continue
   for off in range(len(b)-3):
    value=struct.unpack_from('<I',b,off)[0]
    if 0x400000<=value<0xe00000 and hex(value)in ins:relocs[at+off]=value
  blocks.append(dict(start=hex(lo),end=hex(hi),instructions=items))
 for j in range(15):relocs[0x717c10+j*4]=struct.unpack('<I',read_va(raw,0x717c10+j*4,4))[0]
 path=ROOT/'build/commentary_actor_relocations.inc';path.write_text(''.join('{0x%x,0x%x},\n'%pair for pair in sorted(relocs.items())))
 (ROOT/'research/functions/commentary-actor-static.json').write_text(json.dumps(dict(target_sha256=TARGET,blocks=blocks,relocations={hex(k):hex(v)for k,v in relocs.items()},scope='Actor717470, initialized positive date subtraction, record lookup and role helpers'),indent=2)+'\n')
 return path
if __name__=='__main__':print(prepare())
