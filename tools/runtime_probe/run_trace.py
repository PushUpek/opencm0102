#!/usr/bin/env python3
"""Validate a debugger tracer, then launch the isolated copy unarmed on request."""
import argparse
import json
import subprocess
from datetime import datetime, timezone
from run import ROOT, TARGET, WINE, CC, digest, run


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--self-test', action='store_true')
    parser.add_argument('--launch', action='store_true')
    args = parser.parse_args()
    assert args.self_test != args.launch
    exe = ROOT / 'build/trace_match.exe'
    run([CC, '-O0', '-Wl,--image-base,0x10000000', '-Wl,--disable-dynamicbase',
         'tools/runtime_probe/trace_match.c', '-lpsapi', '-o', str(exe)])
    wine = [WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui']
    windows = lambda p: 'Z:' + str(p).replace('/', '\\')
    sources = ['tools/runtime_probe/trace_match.c', 'tools/runtime_probe/main.c',
               'tools/runtime_probe/run_trace.py', 'tools/runtime_probe/run.py']
    hashes = {p: digest(ROOT / p) for p in sources}
    report_path = ROOT / 'research/experiments/trace-collector-self-test.json'
    if args.self_test:
        runs = []
        for mode in ('software', 'software-detach'):
            output = ROOT / f'build/trace-{mode}-verified.jsonl'
            run(wine + [str(exe), '--self-test-' + mode, windows(output)])
            records = [json.loads(line) for line in output.read_text().splitlines()]
            hits = [r for r in records if r['event'] == 'fixture_hit']
            expected = [(point, value) for i in range(1, 5) for point, value in ((0, i), (1, 50), (1, 20), (1, 25))]
            assert [(r['point'], r['arg']) for r in hits] == expected
            assert all(r['cw'] == 0x27f for r in hits)
            end = records[-1]
            assert end['error'] == end['exit_code'] == 0 and end['fixture_hits'] == 16
            runs.append({'mode': mode, 'hits': len(hits), 'x87_control_word': 0x27f, 'output_sha256': digest(output)})
        report = {'date': datetime.now(timezone.utc).isoformat(), 'runs': runs, 'sources_sha256': hashes,
                  'limitations': ['Controlled child processes only; no game measurements yet',
                                  'Hardware breakpoint trials produced no hits in this CrossOver environment',
                                  'Software mode temporarily patches child memory; EXE files are not patched']}
        report_path.write_text(json.dumps(report, indent=2) + '\n')
        print('software trace checks=2, hits=32, order/x87/continued execution verified')
        return
    assert json.loads(report_path.read_text())['sources_sha256'] == hashes
    game = ROOT / 'build/runtime-game/cm0102.exe'
    assert digest(game) == digest(ROOT / 'game/cm0102.exe') == TARGET
    # The existing probe must report zero games. Do not launch a second instance.
    status = subprocess.run(wine + [str(ROOT / 'build/runtime_probe.exe')], capture_output=True, text=True)
    assert status.returncode != 0 and 'got 0' in status.stderr + status.stdout
    arm = ROOT / 'build/trace-arm.txt'
    assert not arm.exists(), 'Remove a stale arm marker only after checking its owner'
    print('Launching isolated game under debugger, unarmed until build/trace-arm.txt exists', flush=True)
    subprocess.run(wine + [str(exe), '--launch-software', windows(game), windows(game.parent),
                           windows(arm), windows(ROOT / 'build/live-match-trace.jsonl'), '22', 'confirmed-isolated-copy'], check=True)


if __name__ == '__main__':
    main()
