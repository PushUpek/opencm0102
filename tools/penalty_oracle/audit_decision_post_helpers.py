"""Byte-level closure/ABI audit; no runtime results inferred from disassembly."""
import hashlib
import json
import re
import struct
import subprocess
from run import ROOT, TARGET, digest
from run_notify_reaction_club import read_va


def main():
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    pe=(ROOT/'game/cm0102.exe').read_bytes()
    blocks={}
    for lo,hi in [(0x6cfc60,0x6cfc91),(0x6e9820,0x6ea420),
                  (0x6bab90,0x6bac35),(0x6c38c0,0x6c38ea),
                  (0x6cb650,0x6cb676),(0x70eda6,0x70eee9),
                  (0x70eee9,0x70ef94),(0x70f792,0x70f8d6),
                  (0x710146,0x71019a),(0x6d6f70,0x6d7865),
                  (0x6d5d00,0x6d5d7b)]:
        text=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','-Mintel',
            '--insn-width=16',f'--start-address={lo}',f'--stop-address={hi}',str(ROOT/'game/cm0102.exe')],text=True)
        cursor=lo;items=[];calls=[]
        for line in text.splitlines():
            m=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t(.+)',line)
            if not m:continue
            address=int(m[1],16);raw=bytes.fromhex(m[2])
            assert address==cursor and raw==read_va(pe,address,len(raw));cursor+=len(raw)
            items.append(dict(address=f'{address:08X}',bytes=raw.hex(),instruction=m[3]))
            call=re.match(r'call\s+0x([0-9a-f]+)',m[3])
            if call:calls.append(dict(site=f'{address:08X}',target=f'{int(call[1],16):08X}'))
        assert cursor==hi,(hex(lo),hex(cursor),hex(hi))
        blocks[f'{lo:08X}']=dict(end_exclusive=f'{hi:08X}',items=items,direct_calls=calls,
            instructions=len(items),sha256=hashlib.sha256(read_va(pe,lo,hi-lo)).hexdigest())
    special=[j+37 for j,v in enumerate(read_va(pe,0x6cb680,61)) if v==0]
    assert special==[37,42,43,44,45,46,47,48,49,50,96,97]
    assert read_va(pe,0x6cfc8e,3)==bytes.fromhex('c21c00')
    assert read_va(pe,0x6e9859,3)==bytes.fromhex('c21c00')
    assert read_va(pe,0x71014a,12)==bytes.fromhex('8a4424138a4f2b02c8884f2b')
    assert read_va(pe,0x710267,3)==bytes.fromhex('c20400')
    action_indices=list(read_va(pe,0x6ea470,97))
    action_targets=struct.unpack('<20I',read_va(pe,0x6ea420,80))
    report=dict(target_sha256=TARGET,blocks=blocks,special_commands=special,
        action_targets=[f'{a:08X}' for a in action_targets],action_indices=action_indices,
        prefix_end='006E996E',prefix_rng=['006E9880','006E9909','006E9956'],
        output_argument_6='Only its first byte is zeroed at006E982D, including the null-match path.',
        phase_guard='006BAB90 can reset match475A..4769, not a read-only predicate.',
        direction_next_dependencies=['006F5B20','00714D30','00717410','00945FF0(power1.5)',
            '00945640','0090CFC0','005C6710','006CB650','00716450','007164B0'],
        role_contract='Active signed slot0..10, side0/1, low16 tactic word; repeated query decides59 vs70 decrement.',
        commentary_boundary=dict(function='006D6F70',first_filter='006D60B0 unless match8EB3==2',
            weather_filter='006D5D80 reached through match4792 -> object18 -> byte4C',
            table='00B68788,18-byte definitions; variant count at00B68794 and RNG bound at00B68796',
            RNG='006D71B9 invokes original0090CFC0',
            queue='006D5D00 updates indices at+6/+8 and recursively calls006D6F70',
            first_state_write='006D70B9 marks match +4*(code+1000*side)-0x7AE2',messages=['2168','211D','2133'],
            inputs='Prepared code,match,two player/side byte pairs and trailing0; high bits of byte operands unspecified.',
            required_next='Audit comment queue ownership, message-specific dependencies and PRNG before execution; no synthetic return.'),
        dispatcher_cleanup='00713CC5.. remains unexecuted; requires actual prologue, SEH frame and owned list.',
        limitations=['Static audit only. Runtime reports independently validate supported branches.',
            'Active direction suffix and command-switch branches after the new boundaries remain open.'])
    (ROOT/'research/functions/decision-post-helpers-static.json').write_text(json.dumps(report,indent=2)+'\n')
    print({k:v['instructions'] for k,v in blocks.items()})


if __name__=='__main__':
    main()
