"""Fingerprint the original early team predicate and its real date/RNG closure."""
import json,re,struct,subprocess
from pathlib import Path
from run import ROOT,TARGET,digest
from run_notify_reaction_club import read_va
from prepare_commentary_actor import RANGES as ACTOR_RANGES

def prepare():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    raw=(ROOT/'game/cm0102.exe').read_bytes();relocs={};blocks=[]
    ranges=ACTOR_RANGES+[(0x6d4b70,0x6d58b8),(0x6ce310,0x6ce4a0),
        (0x48f150,0x48f2c0),(0x7e6f20,0x7e6f68),(0x5c6710,0x5c673a),
        (0x90cfc0,0x90d080),(0x945640,0x9456c0),(0x9469fa,0x946a26)]
    for lo,hi in ranges:
        text=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','--insn-width=16',f'--start-address={lo}',f'--stop-address={hi}',str(ROOT/'game/cm0102.exe')],text=True)
        items=[]
        for line in text.splitlines():
            m=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t(.+)',line)
            if not m:continue
            at=int(m[1],16);b=bytes.fromhex(m[2]);ins=m[3];assert b==read_va(raw,at,len(b))
            items.append(dict(address=hex(at),bytes=b.hex(),instruction=ins))
            if re.match(r'(call|j[a-z]+)\s+0x',ins):continue
            for off in range(len(b)-3):
                value=struct.unpack_from('<I',b,off)[0]
                if 0x400000<=value<0xe00000 and hex(value) in ins:relocs[at+off]=value
        blocks.append(dict(start=hex(lo),end=hex(hi),instructions=items))
    for base,count in [(0x6d58b8,13),(0x717c10,15)]:
        for j in range(count):relocs[base+j*4]=struct.unpack('<I',read_va(raw,base+j*4,4))[0]
    path=ROOT/'build/goal_team_early_relocations.inc'
    path.write_text(''.join('{0x%x,0x%x},\n'%pair for pair in sorted(relocs.items())))
    report=dict(target_sha256=TARGET,blocks=blocks,relocations={hex(k):hex(v) for k,v in sorted(relocs.items())},scope='Full original006D4B70 plus date, score and RNG helpers. Oracle domain:clock0..330, standings NULL and raw manager/secondary inputs that exclude qualification. No helper substitution.')
    (ROOT/'research/functions/goal-team-early-static.json').write_text(json.dumps(report,indent=2)+'\n')
    return path

if __name__=='__main__':print(prepare())
