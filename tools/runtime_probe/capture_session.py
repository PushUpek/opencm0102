#!/usr/bin/env python3
"""Read the remaining relation/manager/selector dependencies for regular match clubs."""
import argparse
import json
import struct
import tempfile
from datetime import datetime, timezone
from pathlib import Path
from capture_match import isolated_paths
from capture_records import u32
from run import ROOT, TARGET, WINE, CC, digest, run


def i32(data, offset=0):
    return struct.unpack_from('<i', data, offset)[0]


class Reader:
    def __init__(self, wine, pid):
        self.wine, self.pid, self.records = wine, pid, []

    def read(self, plan):
        result = []
        for start in range(0, len(plan), 128):
            chunk = plan[start:start + 128]
            # Concurrent captures must never overwrite another reader's plan
            # while its Wine process is opening the file.
            with tempfile.TemporaryDirectory(prefix='session-read-',dir=ROOT/'build') as directory:
                path = Path(directory)/'plan.txt'
                path.write_text(''.join(f'{address} {size}\n' for _, address, size in chunk))
                records = json.loads(run(self.wine + [str(ROOT / 'build/read_records.exe'), str(self.pid),
                                                     'Z:' + str(path).replace('/', '\\')]))
            assert len(records) == len(chunk)
            for item, (label, address, size) in zip(records, chunk):
                assert item['address'] == address and item['size'] == size
                assert len(bytes.fromhex(item['hex'])) == size
                item['label'] = label
            result.extend(records)
        return result

    def add(self, plan):
        records = self.read(plan)
        self.records.extend(records)
        return {r['label']: bytes.fromhex(r['hex']) for r in records}


def row_index(club_id, human_id, alternate, staff, clubs, extra):
    # Only regular clubs: parent traversal requires a separate dependency walk.
    assert 0 <= club_id < clubs - 2 * extra
    if human_id is not None and human_id >= staff - 16 and alternate:
        assert 0 <= human_id - staff + 16 < 16
        return clubs + staff - human_id - 1
    return club_id


def collect_dependencies(reader, prefix, baseline):
    by_label = {r['label']: bytes.fromhex(r['hex']) for r in baseline}
    globals_ = reader.add([('limits', 0xae2350, 0x18), ('selection_root', 0xde1d08, 4),
                           ('staff_base', 0xae23bc, 4), ('session_root', 0xb63c98, 4)])
    limits = globals_['limits']
    extra, clubs, staff = i32(limits), i32(limits, 0xc), i32(limits, 0x14)
    assert 16 <= staff <= 1000000 and 0 <= 2 * extra <= clubs <= 100000
    roots = reader.add([('selection_rows_pointer', u32(globals_['selection_root'], 0) + 0x601, 4),
                        ('session_header', u32(globals_['session_root'], 0), 8)])
    states, count = struct.unpack('<Ii', roots['session_header'])
    assert 1 <= count <= 32
    plan = []
    for label, data in by_label.items():
        if label.startswith('staff_') and u32(data, 0x65):
            plan.append(('relations_' + label[6:], u32(data, 0x65), 0x34))
    humans = {}
    for side in range(2):
        club = by_label[f'club_{side}']
        human = u32(club, 0xcf)
        leader = u32(prefix, 0x904d + side * 0xd0)
        if human:
            humans[side] = human
            plan.append((f'human_{side}', human, 110))
        if leader:
            plan.append((f'leader_{side}', leader, 110))
        if u32(club, 0x53):
            plan.append((f'country_{side}', u32(club, 0x53), 0x8c))
    deps = reader.add(plan)
    plan, row_indices, human_ids = [], {}, {}
    for side in range(2):
        human_id = i32(deps[f'human_{side}']) if side in humans else None
        human_ids[side] = human_id
        if human_id is not None and human_id >= staff - 16:
            index = human_id - staff + 16
            assert 0 <= index < count
            plan.append((f'session_{side}', states + index * 42735 + 0x9a01, 0xd1))
        if f'leader_{side}' in deps and u32(deps[f'leader_{side}'], 0x69):
            plan.append((f'manager_data_{side}', u32(deps[f'leader_{side}'], 0x69), 0x22))
        for alternate in (False, True):
            row = row_index(i32(by_label[f'club_{side}']), human_id, alternate, staff, clubs, extra)
            row_indices[f'{side}_{int(alternate)}'] = row
            plan.append((f'row_{side}_{int(alternate)}', u32(roots['selection_rows_pointer'], 0) + row * 145, 145))
    rows = reader.add(plan)
    indices = set()
    for label, data in rows.items():
        if label.startswith('row_'):
            for index in struct.unpack_from('<20i', data, 2):
                # The observed database contains generated records beyond staff_limit.
                # That global is a classification threshold, not an allocation bound.
                # Bound traversal independently; the native helper verifies readability.
                assert index == -1 or 0 <= index < 1000000, (label, index)
                if index != -1:
                    indices.add(index)
    ids = reader.add([(f'staff_id_{index}', u32(globals_['staff_base'], 0) + index * 110, 4)
                      for index in sorted(indices)])
    selectors = []
    for side in range(2):
        for alternate in (False, True):
            key = f'{side}_{int(alternate)}'
            data = rows['row_' + key]
            entries = list(struct.unpack_from('<20i', data, 2))
            target = i32(data, 0x52)
            matches = [slot for slot, index in enumerate(entries)
                       if index != -1 and i32(ids[f'staff_id_{index}']) == target]
            selectors.append({'side': side, 'alternate': alternate, 'row': row_indices[key],
                              'target_id': target, 'staff_indices': entries,
                              'matching_slots': matches, 'selected_slot': matches[0] if matches else 0})
    return {'limits': {'staff': staff, 'clubs': clubs, 'extra_clubs': extra},
            'human_ids': human_ids, 'session_count': count, 'selectors': selectors,
            'relation_records': sum(r['label'].startswith('relations_') for r in reader.records),
            'leaders': [u32(prefix, 0x904d + side * 0xd0) for side in range(2)]}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--bottle', default='cm-analysis')
    args = parser.parse_args()
    for path in ('game/cm0102.exe', 'build/runtime-game/cm0102.exe'):
        assert digest(ROOT / path) == TARGET
    for source, exe in [('main.c', 'runtime_probe.exe'), ('read_records.c', 'read_records.exe')]:
        run([CC, '-O2', '-Wall', '-Wextra', '-Werror', 'tools/runtime_probe/' + source,
             '-lpsapi', '-o', str(ROOT / 'build' / exe)])
    wine = [WINE, '--bottle', args.bottle, '--no-update', '--no-gui']
    probe = ROOT / 'build/runtime_probe.exe'
    before = json.loads(run(wine + [str(probe)]))
    assert isolated_paths(before, args.bottle)
    capture_path = ROOT / 'research/experiments/live-match-capture-result.json'
    baseline_path = ROOT / 'research/experiments/live-match-records-result.json'
    capture = json.loads(capture_path.read_text())
    baseline_report = json.loads(baseline_path.read_text())
    assert digest(ROOT / 'build/live-match-prefix.bin') == capture['output_sha256']
    assert digest(ROOT / 'build/live-match-records.json') == baseline_report['output_sha256']
    assert baseline_report['capture_report_sha256'] == digest(capture_path)
    assert before['pid'] == capture['capture']['pid']
    prefix = (ROOT / 'build/live-match-prefix.bin').read_bytes()
    baseline = json.loads((ROOT / 'build/live-match-records.json').read_text())
    reader = Reader(wine, before['pid'])
    baseline_plan = [(r['label'], r['address'], r['size']) for r in baseline]
    assert reader.read(baseline_plan) == baseline
    base = capture['capture']['address']
    inline_plan = [(f'inline_{i}', base + 0x4796 + i * 0x1be, 0x1be) for i in range(40)]
    def check_inline():
        for i, r in enumerate(reader.read(inline_plan)):
            off = 0x4796 + i * 0x1be
            assert bytes.fromhex(r['hex']) == prefix[off:off + 0x1be]
        anchor = reader.read([('fixture_pointer', base + 0x4792, 4), ('leaders', base + 0x904d, 0xd4)])
        assert bytes.fromhex(anchor[0]['hex']) == prefix[0x4792:0x4796]
        assert bytes.fromhex(anchor[1]['hex']) == prefix[0x904d:0x9121]
    check_inline()
    values = collect_dependencies(reader, prefix, baseline)
    assert reader.read([(r['label'], r['address'], r['size']) for r in reader.records]) == reader.records
    assert reader.read(baseline_plan) == baseline
    check_inline()
    after = json.loads(run(wine + [str(probe), str(before['pid'])]))
    assert isolated_paths(after, args.bottle) and before['module'] == after['module']
    for path in ('game/cm0102.exe', 'build/runtime-game/cm0102.exe'):
        assert digest(ROOT / path) == TARGET
    output = ROOT / 'build/live-match-session.json'
    output.write_text(json.dumps(reader.records, indent=2) + '\n')
    sources = ['tools/runtime_probe/capture_session.py', 'tools/runtime_probe/read_records.c',
               'tools/runtime_probe/capture_records.py', 'tools/runtime_probe/main.c',
               'tools/runtime_probe/capture_match.py', 'tools/runtime_probe/run.py']
    report = {'date': datetime.now(timezone.utc).isoformat(), 'target_sha256': TARGET,
              'capture_report_sha256': digest(capture_path), 'baseline_report_sha256': digest(baseline_path),
              'output_sha256': digest(output), 'values': values,
              'records': [{k: r[k] for k in ('label', 'address', 'size')} for r in reader.records],
              'bytes': sum(r['size'] for r in reader.records), 'repeated_records_equal': True,
              'baseline_and_inline_unchanged': True, 'probe_before': before, 'probe_after': after,
              'sources_sha256': {p: digest(ROOT / p) for p in sources},
              'limitations': ['Sequential observations, not an atomic snapshot',
                              'Selector collection supports regular clubs only; rejects parent/affiliate paths',
                              'Selector values are decoded predictions, not results observed inside original calls',
                              'Contract links, database rows and PRNG stream remain outside this collection',
                              'No complete refresh API replay']}
    (ROOT / 'research/experiments/live-match-session-result.json').write_text(json.dumps(report, indent=2) + '\n')
    print(json.dumps({'records': len(reader.records), 'bytes': report['bytes'], 'values': values}))


if __name__ == '__main__':
    main()
