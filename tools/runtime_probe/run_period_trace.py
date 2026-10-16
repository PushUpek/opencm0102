#!/usr/bin/env python3
"""Test or attach the period-boundary tracer; preserve distinct experiments."""
import argparse
import json
import re
import subprocess
from datetime import datetime, timezone
from capture_match import isolated_paths
from capture_session import Reader
from capture_context import TABLE_BASE, TABLE_BYTES, TABLE_HASH
from run import ROOT, TARGET, WINE, CC, digest, run

POINTS = (0x6bd930, 0x90cfc0, 0x6eecb0, 0x6b9eed)
SOURCES = ['tools/runtime_probe/trace_period.c', 'tools/runtime_probe/run_period_trace.py',
           'tools/runtime_probe/main.c', 'tools/runtime_probe/capture_match.py',
           'tools/runtime_probe/capture_session.py']


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument('--self-test', action='store_true')
    mode.add_argument('--attach', action='store_true')
    parser.add_argument('--label', default='period-half-01')
    parser.add_argument('--boundary', type=int, choices=(495, 990), default=495)
    args = parser.parse_args()
    assert re.fullmatch('[a-z0-9][a-z0-9-]{0,40}', args.label)
    exe = ROOT/'build/trace_period.exe'
    run([CC, '-O0', '-Wall', '-Wextra', '-Werror', '-Wl,--image-base,0x10000000',
         '-Wl,--disable-dynamicbase', '-Wl,--no-insert-timestamp',
         'tools/runtime_probe/trace_period.c', '-lpsapi', '-o', str(exe)])
    sources = {p: digest(ROOT/p) for p in SOURCES}
    wine = [WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui']
    win = lambda p: 'Z:'+str(p).replace('/', '\\')
    tested_path = ROOT/'research/experiments/period-tracer-self-test.json'
    if args.self_test:
        path = ROOT/'build/period-fixture-verified.jsonl'
        run(wine+[str(exe), '--self-test', win(path)])
        records = [json.loads(line) for line in path.read_text().splitlines()]
        assert [r['result'] for r in records if r['event'] == 'period_exit'] == [0, 0, 1]
        assert [r['bound'] for r in records if r['event'] == 'bounded_entry'] == [50, 50, 20, 25]*3
        assert len([r for r in records if r['event'] == 'refresh_entry']) == 3
        assert all(r['cw'] == 0x27f for r in records if 'cw' in r)
        assert records[-1] == {'event': 'finished', 'error': 0, 'completed': 3, 'bounded_hits': 12, 'exit_code': 0}
        report = {'date': datetime.now(timezone.utc).isoformat(), 'period_results': [0, 0, 1],
                  'bounded_hits': 12, 'nested_refresh_hits': 3, 'detached_child_exit': 0,
                  'output_sha256': digest(path), 'sources_sha256': sources, 'exe_sha256': digest(exe),
                  'limitations': ['Controlled fixture only; no live boundary measurement']}
        tested_path.write_text(json.dumps(report, indent=2)+'\n')
        print('period self-test: entries/exits=3 RNG=12 refresh=3 child_exit=0')
        return
    tested = json.loads(tested_path.read_text())
    assert tested['sources_sha256'] == sources and tested['exe_sha256'] == digest(exe)
    for name in ('game/cm0102.exe', 'build/runtime-game/cm0102.exe'):
        assert digest(ROOT/name) == TARGET
    probe = json.loads(run(wine+[str(ROOT/'build/runtime_probe.exe')]))
    assert isolated_paths(probe, 'cm-analysis') and probe['threads']
    prefix = ROOT/'build'/args.label
    output, arm, identity_path = prefix.with_suffix('.jsonl'), prefix.with_suffix('.arm'), prefix.with_suffix('.identity.json')
    assert not any(p.exists() for p in (output, arm, identity_path))
    identity_path.write_text(json.dumps({'date': datetime.now(timezone.utc).isoformat(),
        'probe': probe, 'target_sha256': TARGET, 'boundary': args.boundary,
        'sources_sha256': sources, 'exe_sha256': digest(exe)}, indent=2)+'\n')
    print(f'Attached unarmed; create {arm} only at verified intended phase; {arm}.stop requests clean detach', flush=True)
    subprocess.run(wine+[str(exe), '--attach-period', str(probe['pid']),
                        str(probe['threads'][0]['tid']), win(arm), win(output),
                        str(args.boundary), 'confirmed-isolated-copy'], check=True)
    reader = Reader(wine, probe['pid'])
    restored = reader.read([(f'point_{i}', a, 1) for i, a in enumerate(POINTS)])
    assert [r['hex'] for r in restored] == ['51', '51', '83', '0f']
    table_rows = reader.read([(f'table_{o}', TABLE_BASE+o, min(4096, TABLE_BYTES-o)) for o in range(0, TABLE_BYTES, 4096)])
    table = b''.join(bytes.fromhex(r['hex']) for r in table_rows)
    table_path = prefix.with_suffix('.table.bin');table_path.write_bytes(table)
    assert digest(table_path) == TABLE_HASH
    after = json.loads(run(wine+[str(ROOT/'build/runtime_probe.exe')]))
    assert after['pid'] == probe['pid'] and isolated_paths(after, 'cm-analysis')
    prefix.with_suffix('.cleanup.json').write_text(json.dumps({'probe': after,
        'restored_instructions': restored, 'table_sha256': TABLE_HASH}, indent=2)+'\n')
    print('period trace detached; restored=4/4, table verified')


if __name__ == '__main__':
    main()
