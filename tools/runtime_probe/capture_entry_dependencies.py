#!/usr/bin/env python3
"""Capture the existing refresh dependency graph while its debug event is held."""
import json
import struct
from capture_records import u32
from capture_session import Reader, collect_dependencies
from capture_links import collect_links
from capture_context import collect_context
from build_refresh_input import make_bundle


def capture(wine, probe, base):
    reader = Reader(wine, probe['pid'])
    prefix_plan = [(f'prefix_{o}', base + o, min(4096, 0xc4d5 - o)) for o in range(0, 0xc4d5, 4096)]
    prefix_records = reader.read(prefix_plan)
    prefix = b''.join(bytes.fromhex(r['hex']) for r in prefix_records)
    assert [u32(prefix, 0x8ebc + 4*i) for i in range(4)] == [base+o for o in (0x930f, 0xabf2, 0x9330, 0xac13)]
    fixture_ptr = u32(prefix, 0x4792)
    plan = [('match_record', fixture_ptr, 0x42)]
    for i in range(40):
        off = 0x4796 + i * 0x1be
        staff, player = struct.unpack_from('<2I', prefix, off + 0x69)
        if not staff and not player:
            continue
        assert staff and player
        plan += [(f'staff_{i}', staff, 110), (f'player_{i}', player, 70)]
    baseline = reader.read(plan)
    fixture = bytes.fromhex(baseline[0]['hex'])
    baseline += reader.read([(f'club_{s}', u32(fixture, 0x1c + s*4), 0x245) for s in range(2)])
    sr, lr, cr = (Reader(wine, probe['pid']) for _ in range(3))
    session_values = collect_dependencies(sr, prefix, baseline)
    links_values = collect_links(lr, baseline, sr.records)
    context_values = collect_context(cr, prefix, baseline)
    groups = [baseline, sr.records, lr.records, cr.records]
    all_records = prefix_records + [r for g in groups for r in g]
    assert reader.read([(r['label'], r['address'], r['size']) for r in all_records]) == all_records, 'Snapshot changed while traversing dependencies'
    reports = {'session': {'values': session_values}, 'links': {'values': links_values}, 'context': {'values': context_values}}
    bundle = make_bundle(prefix, groups, reports, expected_cases=None)
    bundle['source_checks'] = []  # Full original caller is the independent comparison for this snapshot.
    return dict(probe=probe, match=base, groups=groups, prefix_records=prefix_records, values=reports), bundle
