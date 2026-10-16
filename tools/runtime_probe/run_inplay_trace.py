#!/usr/bin/env python3
"""Test and attach a bounded tracer to the verified existing isolated game."""
import argparse
import json
import re
import subprocess
from datetime import datetime, timezone
from capture_match import isolated_paths
from run import ROOT, TARGET, WINE, CC, digest, run

SOURCES = ['tools/runtime_probe/trace_match.c', 'tools/runtime_probe/main.c',
           'tools/runtime_probe/run_inplay_trace.py', 'tools/runtime_probe/run.py',
           'tools/runtime_probe/capture_match.py']


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument('--self-test', action='store_true')
    mode.add_argument('--attach', action='store_true')
    parser.add_argument('--label', default='inplay-01')
    parser.add_argument('--calls', type=int, default=22)
    args = parser.parse_args()
    assert re.fullmatch(r'[a-z0-9][a-z0-9-]{0,40}', args.label)
    assert 1 <= args.calls <= 200
    exe = ROOT / 'build/trace_match_inplay.exe'
    run([CC, '-O0', '-Wall', '-Wextra', '-Werror', '-Wl,--image-base,0x10000000',
         '-Wl,--disable-dynamicbase', '-Wl,--no-insert-timestamp',
         'tools/runtime_probe/trace_match.c', '-lpsapi', '-o', str(exe)])
    wine = [WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui']
    windows = lambda p: 'Z:' + str(p).replace('/', '\\')
    hashes = {p: digest(ROOT / p) for p in SOURCES}
    report_path = ROOT / 'research/experiments/inplay-tracer-self-test.json'
    if args.self_test:
        checks = []
        for name in ('software', 'software-detach', 'software-attach'):
            output = ROOT / f'build/inplay-fixture-{name}.jsonl'
            run(wine + [str(exe), '--self-test-' + name, windows(output)])
            records = [json.loads(line) for line in output.read_text().splitlines()]
            hits = [r for r in records if r['event'] == 'fixture_hit']
            expected = [(p, a) for i in range(1, 5) for p, a in ((0, i), (1, 50), (1, 20), (1, 25))]
            assert [(h['point'], h['arg']) for h in hits] == expected
            assert all(h['cw'] == 0x27f for h in hits)
            assert records[-1] == {'event': 'finished', 'error': 0, 'fixture_hits': 16, 'completed': 0, 'exit_code': 0}
            checks.append({'mode': name, 'hits': 16, 'sha256': digest(output)})
        report = {'date': datetime.now(timezone.utc).isoformat(), 'checks': checks,
                  'sources_sha256': hashes, 'tracer_exe_sha256': digest(exe),
                  'limitations': ['Controlled child processes only; no live match validation',
                                  'Software breakpoints change process memory and execution timing']}
        report_path.write_text(json.dumps(report, indent=2) + '\n')
        print('attach/launch/detach checks=3, ordered hits=48, x87=0x027F, child exits=0')
        return
    tested = json.loads(report_path.read_text())
    assert tested['sources_sha256'] == hashes and tested['tracer_exe_sha256'] == digest(exe)
    for name in ('game/cm0102.exe', 'build/runtime-game/cm0102.exe'):
        assert digest(ROOT / name) == TARGET
    probe_exe = ROOT / 'build/runtime_probe.exe'
    run([CC, '-O2', '-Wall', '-Wextra', '-Werror', 'tools/runtime_probe/main.c', '-lpsapi', '-o', str(probe_exe)])
    probe = json.loads(run(wine + [str(probe_exe)]))
    assert isolated_paths(probe, 'cm-analysis')
    assert probe['threads']
    prefix = ROOT / 'build' / args.label
    arm = prefix.with_suffix('.arm')
    trace = prefix.with_suffix('.jsonl')
    identity = prefix.with_suffix('.identity.json')
    assert not any(p.exists() for p in (arm, trace, identity)), 'Use a new label; preserve earlier measurements'
    identity.write_text(json.dumps({'date': datetime.now(timezone.utc).isoformat(), 'probe': probe,
        'exe_sha256': TARGET, 'sources_sha256': hashes, 'tracer_exe_sha256': digest(exe),
        'calls_limit': args.calls, 'phase': 'unarmed attach; GUI phase must be documented separately'}, indent=2) + '\n')
    print(f'Attaching unarmed; arm only at verified target screen: {arm}', flush=True)
    subprocess.run(wine + [str(exe), '--attach-software', str(probe['pid']),
        str(probe['threads'][0]['tid']), windows(arm), windows(trace), str(args.calls),
        'confirmed-isolated-copy'], check=True)


if __name__ == '__main__':
    main()
