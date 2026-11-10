"""Bind a held-entry refresh context to its own root capture, by identity."""
import json
import struct
import hashlib
from run import digest
from build_refresh_input import make_bundle


def prepare_refresh_context(prefix, source, arena):
    assert len(arena) == 1048576
    metadata = source['refresh_context']
    path = prefix.with_suffix('.refresh-input.json')
    assert metadata['file'] == path.name and metadata['sha256'] == digest(path)
    assert metadata['held_entry'] == source['entry']
    captured = json.loads(path.read_text())
    prefix_bytes = b''.join(bytes.fromhex(row['hex']) for row in source['records']
                            if row['label'].startswith('match-'))
    assert len(prefix_bytes) == 65536
    rebuilt = make_bundle(prefix_bytes, captured['groups'], captured['reports'], expected_cases=None)
    rebuilt['source_checks'] = []
    assert rebuilt == captured['bundle'], 'refresh values do not match the saved raw graph'
    baseline = {row['label']: row for row in captured['groups'][0]}
    present, ids = [False]*40, [0]*40
    for index in range(40):
        player = 0x4796 + index*446
        staff, auxiliary = struct.unpack_from('<II', prefix_bytes, player+0x69)
        present[index] = bool(staff)
        if not staff:
            assert f'staff_{index}' not in baseline
            continue
        staff_row, aux_row = baseline[f'staff_{index}'], baseline[f'player_{index}']
        assert (staff_row['address'], aux_row['address']) == (staff, auxiliary)
        for row, label in [(staff_row, f'staff-{index}'), (aux_row, f'aux-{index}')]:
            root_row = next(r for r in source['records'] if r['label'] == label)
            assert root_row['address'] == row['address'] and root_row['hex'] == row['hex']
        ids[index], = struct.unpack_from('<i', bytes.fromhex(staff_row['hex']))
    output = dict(bundle=rebuilt, present=present, staff_record_ids=ids,
                  initial_arena_sha256=list(hashlib.sha256(arena).hexdigest().encode('ascii')))
    # Keep earlier replay capabilities bound to their original arena. The
    # reserved support word is part of that identity, not captured game data.
    mode, = struct.unpack_from('<I', arena, 0xFF324)
    destination = prefix.with_suffix(f'.loop-refresh-v{mode}.json' if mode >= 111 else '.loop-refresh.json')
    destination.write_text(json.dumps(output, separators=(',', ':'), allow_nan=False)+'\n')
    return destination
