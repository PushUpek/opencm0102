#!/usr/bin/env python3
"""Audit a captured match prefix without accessing the running game."""
import hashlib
import json
import math
import struct
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    capture_path = ROOT / 'research/experiments/live-match-capture-result.json'
    capture = json.loads(capture_path.read_text())
    binary = ROOT / 'build/live-match-prefix.bin'
    data = binary.read_bytes()
    assert len(data) == 0xc4d5
    assert digest(binary) == capture['output_sha256']
    base = capture['capture']['address']
    assert list(struct.unpack_from('<4I', data, 0x8ebc)) == [
        base + off for off in (0x930f, 0xabf2, 0x9330, 0xac13)]
    players = []
    empty = []
    for i in range(40):
        off = 0x4796 + i * 0x1be
        staff, player = struct.unpack_from('<2I', data, off + 0x69)
        own = struct.unpack_from('<I', data, off + 0x19e)[0]
        slot = struct.unpack_from('<b', data, off + 0x19)[0]
        side = data[off + 0x27]
        if not staff and not player:
            assert own == 0 and slot == -5, (i, own, slot)
            empty.append(i)
            continue
        assert staff and player and own == base and side == i // 20
        assert -1 <= slot <= 10
        floats = list(struct.unpack_from('<34f', data, off + 0x71))
        assert all(math.isfinite(v) for v in floats)
        players.append({'index': i, 'side': side, 'slot': slot,
                        'working_f32_71_f5': floats,
                        'derived_i16_11a_196': list(struct.unpack_from('<63h', data, off + 0x11a))})
    starters = [[p['slot'] for p in players if p['side'] == side and p['slot'] >= 0]
                for side in range(2)]
    assert all(sorted(slots) == list(range(11)) for slots in starters)
    report = {
        'capture_report': str(capture_path.relative_to(ROOT)),
        'capture_report_sha256': digest(capture_path),
        'prefix_sha256': digest(binary),
        'source_sha256': digest(Path(__file__)),
        'populated_records': len(players), 'empty_indices': empty,
        'starters_per_side': [len(slots) for slots in starters],
        'players': players,
        'limitations': ['Structural audit of captured outputs, not API replay or comparison against recomputed values',
                        'External records and PRNG call order have not been captured',
                        'Two equal reads do not prove global atomicity']}
    output = ROOT / 'research/experiments/live-match-audit-result.json'
    output.write_text(json.dumps(report, indent=2, allow_nan=False) + '\n')
    print(json.dumps({key: report[key] for key in ('populated_records', 'empty_indices', 'starters_per_side')}))


if __name__ == '__main__':
    main()
