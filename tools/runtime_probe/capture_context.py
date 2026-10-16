#!/usr/bin/env python3
"""Collect remaining refresh context and a stable PRNG state/table snapshot."""
import argparse
import hashlib
import json
import struct
from datetime import datetime, timezone
from capture_match import isolated_paths
from capture_records import u32
from capture_session import Reader, i32
from run import ROOT, TARGET, WINE, CC, digest, run

TABLE_BASE = 0xaa2454
TABLE_BYTES = 51000 * 4
TABLE_HASH = 'e5e9bb21dfc27395f936a62d5dc2f3977b83f764a4d399fd8bbe0c8547a9e7c0'


def decode_random(records):
    crt = u32(records['random_crt'], 0)
    bias = u32(records['random_bias'], 0)
    cursor = u32(records['random_cursor'], 0)
    last = u32(records['random_last'], 0)
    assert last == TABLE_BASE + TABLE_BYTES - 4
    assert TABLE_BASE <= cursor <= last and (cursor - TABLE_BASE) % 4 == 0
    assert bias <= 32767 and i32(records['crt_mode']) == 0
    return {'crt': crt, 'index': (cursor - TABLE_BASE) // 4, 'bias': bias}


def collect_context(reader, prefix, baseline):
    data = {r['label']: bytes.fromhex(r['hex']) for r in baseline}
    plan = [('random_crt', 0xad6c30, 4), ('random_bias', 0xde1f5c, 4),
            ('random_cursor', 0xde1f60, 4), ('random_last', 0xde2798, 4),
            ('crt_mode', 0xde2f84, 4), ('special_competition_id', 0x9cf590, 4)]
    for i, address in enumerate((0x9cf4f8, 0x9cf280, 0x9cf3d0)):
        plan.append((f'special_country_{i}', address, 4))
    fixture = data['match_record']
    competition = u32(fixture, 0x14)
    if competition:
        plan.append(('fixture_competition', competition, 0x6b))
    related, countries = {}, {}
    for label, staff in data.items():
        if not label.startswith('staff_'):
            continue
        index = int(label[6:])
        off = 0x4796 + index * 0x1be
        club = u32(prefix, off + 0xf9)
        if club:
            related[index] = club
            plan.append((f'related_club_{index}', club, 4))
        country = u32(staff, 0x1a)
        if country:
            countries[index] = country
            plan.append((f'staff_country_{index}', country, 4))
        # Every current staff+61 pointer must be covered by its captured player.
        player_record = next(r for r in baseline if r['label'] == f'player_{index}')
        assert u32(staff, 0x61) == player_record['address']
    records = reader.add(plan)
    random = decode_random(records)
    table = reader.add([(f'random_table_{offset}', TABLE_BASE + offset, min(4096, TABLE_BYTES - offset))
                        for offset in range(0, TABLE_BYTES, 4096)])
    table_bytes = b''.join(table[f'random_table_{offset}'] for offset in range(0, TABLE_BYTES, 4096))
    assert hashlib.sha256(table_bytes).hexdigest() == TABLE_HASH
    assert all(value >= 0 for value in struct.unpack('<51000i', table_bytes))
    return {'random': random, 'crt_mode': 0, 'table_count': 51000, 'table_sha256': TABLE_HASH,
            'fixture_competition_pointer': competition,
            'fixture_competition_id': i32(records['fixture_competition']) if competition else None,
            'fixture_competition_category': struct.unpack_from('<h', records['fixture_competition'], 0x69)[0] if competition else None,
            'special_competition_id': i32(records['special_competition_id']),
            'special_country_ids': [i32(records[f'special_country_{i}']) for i in range(3)],
            'related_club_ids': {str(i): i32(records[f'related_club_{i}']) for i in related},
            'staff_country_ids': {str(i): i32(records[f'staff_country_{i}']) for i in countries}}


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
    capture = json.loads(capture_path.read_text())
    assert before['pid'] == capture['capture']['pid']
    assert digest(ROOT / 'build/live-match-prefix.bin') == capture['output_sha256']
    prefix = (ROOT / 'build/live-match-prefix.bin').read_bytes()
    prior, reports, raw_paths = [], {}, {}
    for name in ('records', 'session', 'links'):
        path = ROOT / f'research/experiments/live-match-{name}-result.json'
        report = json.loads(path.read_text())
        assert report['capture_report_sha256'] == digest(capture_path)
        raw = ROOT / f'build/live-match-{name}.json'
        assert digest(raw) == report['output_sha256']
        reports[name], raw_paths[name] = digest(path), raw
        prior.append(json.loads(raw.read_text()))
    session_report = json.loads((ROOT / 'research/experiments/live-match-session-result.json').read_text())
    links_report = json.loads((ROOT / 'research/experiments/live-match-links-result.json').read_text())
    assert session_report['baseline_report_sha256'] == reports['records']
    assert links_report['baseline_report_sha256'] == reports['records'] and links_report['session_report_sha256'] == reports['session']
    reader = Reader(wine, before['pid'])
    address = capture['capture']['address']
    prefix_plan = [(f'prefix_{offset}', address + offset, min(4096, len(prefix) - offset))
                   for offset in range(0, len(prefix), 4096)]
    def verify_prior():
        for records in prior:
            assert reader.read([(r['label'], r['address'], r['size']) for r in records]) == records
        for record, offset in zip(reader.read(prefix_plan), range(0, len(prefix), 4096)):
            assert bytes.fromhex(record['hex']) == prefix[offset:offset + 4096]
    verify_prior()
    values = collect_context(reader, prefix, prior[0])
    assert reader.read([(r['label'], r['address'], r['size']) for r in reader.records]) == reader.records
    verify_prior()
    after = json.loads(run(wine + [str(probe), str(before['pid'])]))
    assert isolated_paths(after, args.bottle) and before['module'] == after['module']
    assert before['random'] == after['random']
    assert values['random'] == {'crt': before['random']['crt'], 'bias': before['random']['bias'],
                                'index': (before['random']['cursor_va'] - TABLE_BASE) // 4}
    for name in ('game/cm0102.exe', 'build/runtime-game/cm0102.exe'):
        assert digest(ROOT / name) == TARGET
    output = ROOT / 'build/live-match-context.json'
    output.write_text(json.dumps(reader.records, indent=2) + '\n')
    sources = ['tools/runtime_probe/capture_context.py', 'tools/runtime_probe/capture_session.py',
               'tools/runtime_probe/capture_records.py', 'tools/runtime_probe/capture_match.py',
               'tools/runtime_probe/read_records.c', 'tools/runtime_probe/main.c', 'tools/runtime_probe/run.py']
    report = {'date': datetime.now(timezone.utc).isoformat(), 'target_sha256': TARGET,
              'capture_report_sha256': digest(capture_path), 'prior_report_hashes': reports,
              'output_sha256': digest(output), 'values': values,
              'records': [{k: r[k] for k in ('label', 'address', 'size')} for r in reader.records],
              'bytes': sum(r['size'] for r in reader.records), 'repeated_records_equal': True,
              'whole_prior_prefix_and_records_unchanged': True, 'probe_before': before, 'probe_after': after,
              'sources_sha256': {p: digest(ROOT / p) for p in sources},
              'limitations': ['Stable sequential observations, not atomic capture',
                              'PRNG state/table snapshot is not a call-order trace or refresh-entry state',
                              'No full-refresh API replay yet']}
    (ROOT / 'research/experiments/live-match-context-result.json').write_text(json.dumps(report, indent=2) + '\n')
    print(json.dumps({'records': len(reader.records), 'bytes': report['bytes'], 'values': values}))


if __name__ == '__main__':
    main()
