#!/usr/bin/env python3
"""Collect per-staff database rows and bounded link records for the saved match."""
import argparse
import json
import struct
from datetime import datetime, timezone
from capture_match import isolated_paths
from capture_records import u32
from capture_session import Reader, i32
from run import ROOT, TARGET, WINE, CC, digest, run


def collect_links(reader, baseline, session):
    base = {r['label']: bytes.fromhex(r['hex']) for r in baseline}
    session_data = {r['label']: bytes.fromhex(r['hex']) for r in session}
    threshold = i32(session_data['limits'], 0x14)
    globals_ = reader.add([('database_base', 0xae2d0c, 4), ('links_root', 0xae1050, 4),
                           ('clubs_base', 0xae23b4, 4), ('current_date', 0xae2c90, 4)])
    links = reader.add([('links_base', u32(globals_['links_root'], 0), 4)])
    ids = {i32(data) for label, data in base.items() if label.startswith('staff_')}
    assert all(0 <= index < 1000000 for index in ids)
    eligible = sorted(index for index in ids if index < threshold)
    rows = reader.add([(f'database_{index}', u32(globals_['database_base'], 0) + index * 79, 79)
                       for index in eligible])
    link_indices = set()
    for data in rows.values():
        first, second = struct.unpack_from('<2i', data)
        # The original does not inspect the second entry when the first is absent.
        if first >= 0:
            assert first < 1000000
            link_indices.add(first)
            if second >= 0:
                assert second < 1000000
                link_indices.add(second)
    records = reader.add([(f'link_{index}', u32(links['links_base'], 0) + index * 80, 80)
                          for index in sorted(link_indices)])
    pairs = json.loads((ROOT / 'research/structures/club-alias-table.json').read_text())['pairs']
    alias_addresses = sorted({int(p[key], 16) for p in pairs for key in ('source', 'target')})
    reader.add([(f'alias_{address:x}', address, 4) for address in alias_addresses] +
               [(f'alias_country_{i}', address, 4) for i, address in enumerate((0x9cf488, 0x9cf314, 0x9cf434))])
    cases = []
    for label, staff in base.items():
        if not label.startswith('staff_'):
            continue
        index = int(label[6:])
        staff_id = i32(staff)
        club_id = i32(base[f'club_{index // 20}'])
        row = rows.get(f'database_{staff_id}')
        first, second = struct.unpack_from('<2i', row) if row is not None else (-1, -1)
        selected = None
        if first >= 0:
            for candidate in (first, second):
                if candidate >= 0 and i32(records[f'link_{candidate}'], 4) == club_id:
                    selected = candidate
                    break
        route = 'staff threshold' if row is None else 'no first link' if first < 0 else 'direct' if selected is not None else 'alias lookup required'
        cases.append({'player_index': index, 'staff_id': staff_id, 'club_id': club_id,
                      'first': first, 'second': second, 'direct_link_index': selected, 'route': route,
                      'database_0a': row[0xa] if row is not None else None})
    return {'staff_threshold': threshold, 'database_rows': len(rows), 'links': len(records),
            'alias_pairs': len(pairs), 'cases': cases}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--bottle', default='cm-analysis')
    args = parser.parse_args()
    for name in ('game/cm0102.exe', 'build/runtime-game/cm0102.exe'):
        assert digest(ROOT / name) == TARGET
    for source, exe in [('main.c', 'runtime_probe.exe'), ('read_records.c', 'read_records.exe')]:
        run([CC, '-O2', '-Wall', '-Wextra', '-Werror', 'tools/runtime_probe/' + source,
             '-lpsapi', '-o', str(ROOT / 'build' / exe)])
    wine = [WINE, '--bottle', args.bottle, '--no-update', '--no-gui']
    probe = ROOT / 'build/runtime_probe.exe'
    before = json.loads(run(wine + [str(probe)]))
    assert isolated_paths(before, args.bottle)
    capture_path = ROOT / 'research/experiments/live-match-capture-result.json'
    baseline_path = ROOT / 'research/experiments/live-match-records-result.json'
    session_path = ROOT / 'research/experiments/live-match-session-result.json'
    capture = json.loads(capture_path.read_text())
    baseline_report = json.loads(baseline_path.read_text())
    session_report = json.loads(session_path.read_text())
    assert before['pid'] == capture['capture']['pid']
    assert digest(capture_path) == baseline_report['capture_report_sha256'] == session_report['capture_report_sha256']
    assert digest(baseline_path) == session_report['baseline_report_sha256']
    for raw, report in [('live-match-records', baseline_report), ('live-match-session', session_report)]:
        assert digest(ROOT / f'build/{raw}.json') == report['output_sha256']
    assert digest(ROOT / 'build/live-match-prefix.bin') == capture['output_sha256']
    baseline = json.loads((ROOT / 'build/live-match-records.json').read_text())
    session = json.loads((ROOT / 'build/live-match-session.json').read_text())
    reader = Reader(wine, before['pid'])
    prefix = (ROOT / 'build/live-match-prefix.bin').read_bytes()
    address = capture['capture']['address']
    inline_plan = [('inline_' + str(i), address + 0x4796 + i * 0x1be, 0x1be) for i in range(40)]
    def verify_prior():
        for records in (baseline, session):
            assert reader.read([(r['label'], r['address'], r['size']) for r in records]) == records
        for i, record in enumerate(reader.read(inline_plan)):
            off = 0x4796 + i * 0x1be
            assert bytes.fromhex(record['hex']) == prefix[off:off + 0x1be]
    verify_prior()
    values = collect_links(reader, baseline, session)
    assert reader.read([(r['label'], r['address'], r['size']) for r in reader.records]) == reader.records
    verify_prior()
    after = json.loads(run(wine + [str(probe), str(before['pid'])]))
    assert isolated_paths(after, args.bottle) and before['module'] == after['module']
    for name in ('game/cm0102.exe', 'build/runtime-game/cm0102.exe'):
        assert digest(ROOT / name) == TARGET
    output = ROOT / 'build/live-match-links.json'
    output.write_text(json.dumps(reader.records, indent=2) + '\n')
    sources = ['tools/runtime_probe/capture_links.py', 'tools/runtime_probe/capture_session.py',
               'tools/runtime_probe/capture_records.py', 'tools/runtime_probe/capture_match.py',
               'tools/runtime_probe/read_records.c', 'tools/runtime_probe/main.c', 'tools/runtime_probe/run.py',
               'research/structures/club-alias-table.json']
    report = {'date': datetime.now(timezone.utc).isoformat(), 'target_sha256': TARGET,
              'capture_report_sha256': digest(capture_path), 'baseline_report_sha256': digest(baseline_path),
              'session_report_sha256': digest(session_path), 'output_sha256': digest(output), 'values': values,
              'records': [{k: r[k] for k in ('label', 'address', 'size')} for r in reader.records],
              'bytes': sum(r['size'] for r in reader.records), 'repeated_records_equal': True,
              'prior_records_and_inline_unchanged': True, 'probe_before': before, 'probe_after': after,
              'sources_sha256': {p: digest(ROOT / p) for p in sources},
              'limitations': ['Sequential non-atomic capture', 'Direct-link routes decoded, not observed original calls',
                              'Alias IDs collected; alias target club objects not yet traversed',
                              'No complete refresh replay or PRNG call trace']}
    (ROOT / 'research/experiments/live-match-links-result.json').write_text(json.dumps(report, indent=2) + '\n')
    print(json.dumps({'records': len(reader.records), 'bytes': report['bytes'],
                      'database_rows': values['database_rows'], 'links': values['links'],
                      'routes': {route: sum(c['route'] == route for c in values['cases']) for route in {c['route'] for c in values['cases']}}}))


if __name__ == '__main__':
    main()
