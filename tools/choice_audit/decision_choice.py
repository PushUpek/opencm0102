#!/usr/bin/env python3
"""Fingerprint the composed dispatcher span against original PE bytes."""
import hashlib
import json
import struct
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]

def main(start=0x7110bb, end=0x711370, output="decision-choice-audit.json", next_branch=False):
    pe = (ROOT / 'game/cm0102.exe').read_bytes()
    nt = struct.unpack_from('<I', pe, 60)[0]
    count = struct.unpack_from('<H', pe, nt + 6)[0]
    opt = struct.unpack_from('<H', pe, nt + 20)[0]
    def read(address, size):
        rva = address - 0x400000
        for k in range(count):
            h = nt + 24 + opt + 40 * k
            va, raw_size, offset = struct.unpack_from('<III', pe, h + 12)
            if va <= rva and rva + size <= va + raw_size:
                return pe[offset + rva - va:offset + rva - va + size]
        raise AssertionError(hex(address))
    first = json.loads((ROOT / 'research/functions/decision-continuation-static.json').read_text())
    follow = json.loads((ROOT / 'research/functions/decision-followup-static.json').read_text())
    sha = hashlib.sha256(pe).hexdigest()
    assert first['target_sha256'] == follow['target_sha256'] == sha
    source = first['continuation'] + follow['items']
    if next_branch:
        branch = json.loads((ROOT / 'research/functions/decision-tactic-static.json').read_text())
        assert branch['target_sha256'] == sha
        source = branch['items']
    items = {int(i['address'], 16): i for i in source
             if start <= int(i['address'], 16) < end}
    cursor = start
    calls = []
    for address, item in sorted(items.items()):
        raw = bytes.fromhex(item['bytes'])
        assert address == cursor and read(address, len(raw)) == raw
        cursor += len(raw)
        if item['instruction'].startswith('CALL '):
            calls.append(dict(site=f'{address:08X}', instruction=item['instruction']))
    assert cursor == end
    report = dict(target_sha256=sha, start=f'{start:08X}', end_exclusive=f'{end:08X}',
                  instructions=len(items), bytes=cursor-start,
                  all_instruction_bytes_match=True, calls=calls,
                  scope='Static contiguous span fingerprint; no dynamic coverage is implied')
    (ROOT / 'research/experiments' / output).write_text(json.dumps(report, indent=2)+'\n')
    print(json.dumps(report))

if __name__ == '__main__':
    main()
    main(0x711370, 0x711442, "decision-tactic-gate-audit.json", True)
    main(0x711442, 0x7116a7, "decision-action-score-audit.json", True)
