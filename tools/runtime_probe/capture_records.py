#!/usr/bin/env python3
"""Collect bounded external records referenced by the existing match prefix."""
import argparse
import json
import struct
import subprocess
from datetime import datetime, timezone
from capture_match import isolated_paths
from run import ROOT, TARGET, WINE, CC, digest, run


def u32(data, offset):
    return struct.unpack_from('<I', data, offset)[0]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--bottle', default='cm-analysis')
    parser.add_argument('--self-test', action='store_true')
    args = parser.parse_args()
    wine = [WINE, '--bottle', args.bottle, '--no-update', '--no-gui']
    for path in ('game/cm0102.exe', 'build/runtime-game/cm0102.exe'):
        assert digest(ROOT / path) == TARGET
    for source, exe in [('main.c', 'runtime_probe.exe'), ('read_records.c', 'read_records.exe')]:
        run([CC, '-O2', '-Wall', '-Wextra', '-Werror', 'tools/runtime_probe/' + source,
             '-lpsapi', '-o', str(ROOT / 'build' / exe)])
    sources = ['tools/runtime_probe/read_records.c', 'tools/runtime_probe/capture_records.py',
               'tools/runtime_probe/main.c', 'tools/runtime_probe/capture_match.py', 'tools/runtime_probe/run.py']
    if args.self_test:
        command = wine + [str(ROOT / 'build/read_records.exe')]
        fixture = json.loads(run(command + ['--self-test']))
        assert fixture == {'fixture_bytes': 4096, 'exact': True, 'invalid_address_rejected': True}
        checks = [('', 4), ('65536 0\n', 3), ('65536 4097\n', 3), ('1 10\n', 3),
                  ('2147483647 2\n', 3), ('65536 4 garbage\n', 4),
                  ('65536 4\n' * 129, 3), ('65536 4\n', 5)]
        plan = ROOT / 'build/invalid-record-plan.txt'
        for content, expected in checks:
            plan.write_text(content)
            result = subprocess.run(command + ['4294967295', 'Z:' + str(plan).replace('/', '\\')],
                                    capture_output=True, text=True)
            assert result.returncode == expected and not result.stdout
        report = {'date': datetime.now(timezone.utc).isoformat(), 'fixture': fixture,
                  'rejection_cases': len(checks), 'mismatches': 0,
                  'sources_sha256': {p: digest(ROOT / p) for p in sources},
                  'limitations': ['Controlled collector test; no game process accessed']}
        (ROOT / 'research/experiments/record-collector-self-test.json').write_text(json.dumps(report, indent=2) + '\n')
        print(json.dumps({'fixture': fixture, 'rejection_cases': len(checks), 'mismatches': 0}))
        return
    probe = ROOT / 'build/runtime_probe.exe'
    before = json.loads(run(wine + [str(probe)]))
    assert isolated_paths(before, args.bottle)
    capture_path = ROOT / 'research/experiments/live-match-capture-result.json'
    capture = json.loads(capture_path.read_text())
    prefix = (ROOT / 'build/live-match-prefix.bin').read_bytes()
    assert digest(ROOT / 'build/live-match-prefix.bin') == capture['output_sha256']
    assert before['pid'] == capture['capture']['pid']
    base = capture['capture']['address']
    records = []

    def collect(plan):
        assert plan and len(plan) <= 128
        plan_path = ROOT / 'build/record-read-plan.txt'
        plan_path.write_text(''.join(f'{address} {size}\n' for _, address, size in plan))
        result = json.loads(run(wine + [str(ROOT / 'build/read_records.exe'), str(before['pid']),
                                      'Z:' + str(plan_path).replace('/', '\\')]))
        assert len(result) == len(plan)
        for item, (label, address, size) in zip(result, plan):
            assert item['address'] == address and item['size'] == size
            assert len(bytes.fromhex(item['hex'])) == size
            item['label'] = label
        return result

    # Anchor all reads to the same inline objects, rather than trusting stale pointers.
    anchor = collect([('inline_players', base + 0x4796, 4096)])
    assert bytes.fromhex(anchor[0]['hex']) == prefix[0x4796:0x4796 + 4096]
    plan = [('match_record', u32(prefix, 0x4792), 0x42)]
    for i in range(40):
        off = 0x4796 + i * 0x1be
        staff, player = struct.unpack_from('<2I', prefix, off + 0x69)
        if not staff and not player:
            continue
        assert staff and player
        plan += [(f'staff_{i}', staff, 110), (f'player_{i}', player, 70)]
    records += collect(plan)
    fixture = bytes.fromhex(records[0]['hex'])
    club_plan = [(f'club_{side}', u32(fixture, 0x1c + side * 4), 0x245) for side in range(2)]
    records += collect(club_plan)
    # Re-read all captured records together to detect changes across the staged traversal.
    repeat = collect([(r['label'], r['address'], r['size']) for r in records])
    assert repeat == records, 'External records changed during traversal'
    # Check every inline pointer again, including records outside the first anchor chunk.
    inline_plan = [('inline_' + str(i), base + 0x4796 + i * 0x1be, 0x1be) for i in range(40)]
    inline = collect(inline_plan)
    for i, item in enumerate(inline):
        off = 0x4796 + i * 0x1be
        assert bytes.fromhex(item['hex']) == prefix[off:off + 0x1be], 'Inline record changed'
    after = json.loads(run(wine + [str(probe), str(before['pid'])]))
    assert isolated_paths(after, args.bottle) and before['module'] == after['module']
    for path in ('game/cm0102.exe', 'build/runtime-game/cm0102.exe'):
        assert digest(ROOT / path) == TARGET
    output = ROOT / 'build/live-match-records.json'
    output.write_text(json.dumps(records, indent=2) + '\n')
    report = {'date': datetime.now(timezone.utc).isoformat(), 'target_sha256': TARGET,
              'capture_report_sha256': digest(capture_path), 'prefix_sha256': capture['output_sha256'],
              'output_sha256': digest(output), 'records': [{k: r[k] for k in ('label', 'address', 'size')} for r in records],
              'bytes': sum(r['size'] for r in records), 'repeated_records_equal': True,
              'all_inline_records_unchanged': True, 'probe_before': before, 'probe_after': after,
              'sources_sha256': {p: digest(ROOT / p) for p in sources},
              'limitations': ['Sequential read-only observations; not an atomic snapshot',
                              'Club records are bounded prefixes through +244',
                              'Relationships, managers, session tables and PRNG stream still require collection',
                              'No complete Odin API replay performed']}
    (ROOT / 'research/experiments/live-match-records-result.json').write_text(json.dumps(report, indent=2) + '\n')
    print(json.dumps({'records': len(records), 'bytes': report['bytes'], 'equal': True}))


if __name__ == '__main__':
    main()
