#!/usr/bin/env python3
"""Byte-verified reaction inventory. Static evidence, not a behavioral oracle."""
import json
from collections import Counter
from run import ROOT, TARGET, digest
from run_notify_message import audit


def main():
    baseline = audit()  # Independent objdump bytes, relocations and category table.
    path = ROOT / 'research/functions/notify-message-static.json'
    source = json.loads(path.read_text())
    instructions = source['functions']['00630ee0']['items']
    by_address = {i['address']: i for i in instructions}
    anchors = {
        '00631019': 'PUSH 0x7d00',
        '0063102d': 'CMP CL,0x51',
        '006312a4': 'MOV CL,byte ptr [ESP + 0x10c]',
        '006312ad': 'MOV CL,byte ptr [ESP + 0x110]',
        '006312b4': 'JNZ 0x0063143b',
        '006312ba': 'CMP CL,0x4d',
        '006312c3': 'TEST AX,AX',
        '0063136f': 'CMP AX,0x5',
        '00631383': 'MOV byte ptr [ECX + EDX*0x1 + 0x13],0x0',
        '00631388': 'MOV AL,byte ptr [ESI + 0x59]',
        '0063138b': 'CMP AL,0xf',
        '0063138f': 'MOV AL,byte ptr [ESI + 0x57]',
        '006312f3': 'CMP AL,0xa',
        '0063139c': 'CMP AL,0x5',
        '00631404': 'OR BL,0xff',
        '0063143b': 'CMP CL,0x4f',
        '00631440': 'CMP AX,0x7530',
        '0063146c': 'PUSH 0x5',
        '00631496': 'PUSH 0x4',
        '006314af': 'ADD CL,AL',
        '006314b5': 'CMP CL,0x4e',
        '006314ba': 'CMP AX,0x733c',
        '006314d5': 'CMP AX,0x7530',
        '006314f5': 'AND CL,0xfe',
    }
    for address, instruction in anchors.items():
        assert by_address[address]['instruction'] == instruction, address
    assert [k for k, c in enumerate(source['event_categories']) if c == 12] == list(range(77, 82))
    block = [i for i in instructions if '00631019' <= i['address'] < '006314ff']
    calls = [{'site': i['address'], 'target': i['instruction'].split()[1]}
             for i in block if i['instruction'].startswith('CALL ')]
    rng = [c['site'] for c in calls if c['target'] == '0x0090cfc0']
    assert len(rng) == 18
    report = {
        'evidence': 'static byte audit only; no native reaction execution or live equivalence',
        'target_sha256': TARGET,
        'independent_decoder_matches': baseline['independent_decoder_matches'],
        'function_instruction_count': baseline['instructions']['00630ee0'],
        'category_bytes_checked': 128,
        'category12_types': list(range(77, 82)),
        'semantic_anchors_checked': len(anchors),
        'reaction_calls': calls,
        'rng_call_sites': rng,
        'call_target_counts': dict(Counter(c['target'] for c in calls)),
        'sources_sha256': {p: digest(ROOT / p) for p in [
            'research/functions/notify-message-static.json',
            'tools/penalty_oracle/audit_notify_reactions.py',
            'tools/penalty_oracle/run_notify_message.py',
            'src/sim/records/notify_message.odin',
        ]},
        'open': ['Original RNG state and trace replay', 'Native reaction side effects',
                 'Independent Odin reaction port', 'Full type81 helper graph'],
    }
    out = ROOT / 'research/experiments/notify-reactions-static-result.json'
    out.write_text(json.dumps(report, indent=2) + '\n')
    print(json.dumps({k: v for k, v in report.items() if k not in ['sources_sha256', 'reaction_calls', 'rng_call_sites']}, indent=2))


if __name__ == '__main__':
    main()
