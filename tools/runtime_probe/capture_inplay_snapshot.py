#!/usr/bin/env python3
"""Collect a separate stable in-play snapshot; never overwrite preparation captures."""
import json
import struct
from datetime import datetime, timezone
from capture_match import isolated_paths
from capture_records import u32
from capture_session import Reader, collect_dependencies
from capture_links import collect_links
from capture_context import collect_context
from build_refresh_input import make_bundle
from run import ROOT, TARGET, WINE, digest, run


def main():
    wine = [WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui']
    probe = json.loads(run(wine + [str(ROOT / 'build/runtime_probe.exe')]))
    assert isolated_paths(probe, 'cm-analysis')
    for name in ('game/cm0102.exe', 'build/runtime-game/cm0102.exe'):
        assert digest(ROOT / name) == TARGET
    trace = [json.loads(x) for x in (ROOT / 'build/inplay-01.jsonl').read_text().splitlines()]
    assert probe['pid'] == trace[0]['pid']
    matches = {r['match'] for r in trace if r['event'] == 'caller_entry'}
    assert len(matches) == 1
    base = matches.pop()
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
    bundle = make_bundle(prefix, groups, reports)
    bundle['source_checks'] = []  # Full original caller is the independent comparison for this snapshot.
    out = ROOT / 'build/inplay-snapshot.json'
    out.write_text(json.dumps({'probe': probe, 'match': base, 'groups': groups,
                               'prefix_records': prefix_records, 'values': reports}, separators=(',', ':')) + '\n')
    input_path = ROOT / 'build/inplay-refresh-input.json'
    input_path.write_text(json.dumps(bundle, separators=(',', ':'), allow_nan=False) + '\n')
    paths = ['tools/runtime_probe/capture_inplay_snapshot.py', 'tools/runtime_probe/build_refresh_input.py',
             'tools/runtime_probe/capture_session.py', 'tools/runtime_probe/capture_links.py',
             'tools/runtime_probe/capture_context.py', 'tools/runtime_probe/read_records.c']
    report = {'date': datetime.now(timezone.utc).isoformat(), 'target_sha256': TARGET,
              'context': 'Arsenal-Liverpool paused minute 5, after Edu/Ljungberg substitution and Vieira/Bergkamp positional swap',
              'pid': probe['pid'], 'match_address': base, 'records': len(all_records),
              'bytes': sum(r['size'] for r in all_records), 'complete_repeat_equal': True,
              'starting_players': len(bundle['cases']), 'snapshot_sha256': digest(out),
              'input_sha256': digest(input_path), 'sources_sha256': {p: digest(ROOT/p) for p in paths},
              'limitations': ['Sequential repeated reads while GUI paused; not an atomic debugger-entry capture',
                              'Distinct from earlier 22 traced live calls; cannot assert full caller live-trace equality',
                              'Regular clubs only; no affiliate graph']}
    (ROOT / 'research/experiments/inplay-snapshot-result.json').write_text(json.dumps(report, indent=2) + '\n')
    print(f"captured records={len(all_records)} bytes={report['bytes']} players=22 repeat_equal=true")


if __name__ == '__main__':
    main()
