#!/usr/bin/env python3
"""Recheck the bounded static nonnull-first proof against the original PE."""
import hashlib
import json
from pathlib import Path
import re
import subprocess

ROOT = Path(__file__).resolve().parents[2]
EXPECTED = {'006c9e72', '006f72fe', '006fb512', '0070eda1',
            '006f0b0c', '006f0e75', '007024b4'}

def audit():
    source = ROOT / 'research/functions/action-entry-callers-static.json'
    data = json.loads(source.read_text())
    image = ROOT / 'game/cm0102.exe'
    assert hashlib.sha256(image.read_bytes()).hexdigest() == data['target_sha256']
    refs = data['xrefs']
    assert refs['total'] == 7 and not refs['has_more'] and refs['offset'] == 0
    assert {x['from'] for x in refs['items']} == EXPECTED
    listing = subprocess.check_output([
        '/opt/homebrew/bin/i686-w64-mingw32-objdump', '-d', '-Mintel',
        '--insn-width=16', str(image)], text=True)
    decoded = {}
    for line in listing.splitlines():
        m = re.match(r'\s*([0-9a-f]+):\s*((?:[0-9a-f]{2} )+)\s*(.*)', line)
        if m:
            decoded[int(m[1], 16)] = (m[2].replace(' ', ''), m[3])
    direct = {f'{a:08x}' for a, (_, asm) in decoded.items()
              if re.match(r'(?:call|jmp)\s+0x6cfe10\b', asm)}
    assert direct == EXPECTED
    assert {b['call'] for b in data['blocks']} == EXPECTED
    instructions = 0
    interiors = set()
    for block in data['blocks']:
        items = block['items']
        assert items[0]['address'] == block['start']
        assert items[-1]['address'] == block['call']
        for i, item in enumerate(items):
            address = int(item['address'], 16)
            raw, asm = decoded[address]
            assert raw == item['bytes'], item['address']
            if i:
                prev = items[i-1]
                assert int(prev['address'], 16) + len(bytes.fromhex(prev['bytes'])) == address
                interiors.add(item['address'])
            instructions += 1
        assert items[-1]['bytes'].startswith('e8')
        assert decoded[int(block['call'], 16)][1] == 'call   0x6cfe10'
        if block['call'] == '006c9e72':
            assert [i['bytes'] for i in items[:3]] == ['85ff', '88442444', '0f84c6150000']
            assert items[-4]['bytes'] == '57'  # nearest PUSH: first argument = EDI
            after = items[3:-1]
            reg = 'edi'
        else:
            assert items[0]['bytes'] == '8b8e9e010000'  # read ESI+19E
            assert [i for i in items[:-1] if i['instruction'].startswith('PUSH')][-1]['bytes'] == '56'
            after = items[1:-1]
            reg = 'esi'
        for item in after:
            asm = decoded[int(item['address'], 16)][1]
            assert not re.match(r'(?:call|ret|jmp)\b', asm)
            assert not re.match(r'(?:mov|lea|pop|xor|add|sub|inc|dec|xchg)\s+' + reg + r'\b', asm)
    assert set(data['block_xrefs']) == interiors
    for refs in data['block_xrefs'].values():
        assert refs['total'] == 0 and not refs['items'] and not refs['has_more']
    # Independently reject direct transfers into a setup block after its precondition.
    for address, (_, asm) in decoded.items():
        m = re.match(r'(?:j\w+|call)\s+0x([0-9a-f]+)\b', asm)
        if m and f'{int(m[1],16):08x}' in interiors:
            raise AssertionError(f'alternate entry at {address:08x}: {asm}')
    return dict(target_sha256=data['target_sha256'], direct_calls=7,
                setup_instructions=instructions, checked_interior_addresses=len(interiors),
                explicit_null_guards=1, preceding_field_reads=6,
                source_sha256=hashlib.sha256(source.read_bytes()).hexdigest(),
                scope='Static ordinary control flow; null page unmapped. No live-match execution.')

if __name__ == '__main__':
    result = audit()
    output = ROOT / 'research/experiments/action-entry-callers-audit.json'
    output.write_text(json.dumps(result, indent=2) + '\n')
    print(json.dumps(result, indent=2))
