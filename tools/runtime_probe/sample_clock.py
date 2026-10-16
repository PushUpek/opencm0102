#!/usr/bin/env python3
"""Sample clock fields in the existing isolated game; GUI phase is supplied explicitly."""
import argparse
import json
import re
import struct
import subprocess
from datetime import datetime, timezone
from capture_match import isolated_paths
from run import ROOT, TARGET, CC, WINE, digest, run


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--label', required=True)
    parser.add_argument('--phase', required=True)
    parser.add_argument('--samples', type=int, default=40)
    parser.add_argument('--interval-ms', type=int, default=250)
    args = parser.parse_args()
    assert re.fullmatch('[a-z0-9][a-z0-9-]{0,40}', args.label)
    assert 1 <= args.samples <= 2400 and 100 <= args.interval_ms <= 1000
    for name in ('game/cm0102.exe', 'build/runtime-game/cm0102.exe'):
        assert digest(ROOT/name) == TARGET
    exe = ROOT/'build/sample_clock.exe'
    run([CC, '-O2', '-Wall', '-Wextra', '-Werror', 'tools/runtime_probe/sample_clock.c', '-lpsapi', '-o', str(exe)])
    wine = [WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui']
    probe = json.loads(run(wine+[str(ROOT/'build/runtime_probe.exe')]))
    assert isolated_paths(probe, 'cm-analysis')
    saved = json.loads((ROOT/'build/inplay-snapshot.json').read_text())
    assert saved['probe']['pid'] == probe['pid']
    output = ROOT/'build'/f'{args.label}.jsonl'
    report_path = ROOT/'research/experiments'/f'{args.label}.json'
    assert not output.exists() and not report_path.exists(), 'Preserve prior measurements; use a new label'
    win = lambda p: 'Z:'+str(p).replace('/', '\\')
    print(f'Sampling {args.phase}: {args.samples} records -> {output}', flush=True)
    subprocess.run(wine+[str(exe), str(probe['pid']), str(saved['match']), str(args.samples),
                        str(args.interval_ms), win(output), 'confirmed-isolated-copy'],
                   check=True, timeout=args.samples*args.interval_ms/1000+60)
    rows = [json.loads(line) for line in output.read_text().splitlines()]
    assert len(rows) == args.samples
    decoded = []
    for i, row in enumerate(rows):
        assert row['sample'] == i and (not i or row['elapsed_ms'] >= rows[i-1]['elapsed_ms'])
        data = bytes.fromhex(row['fields_hex']);assert len(data) == 0x3a
        at = lambda offset: offset-0x8e9e
        decoded.append({'sample': i, 'elapsed_ms': row['elapsed_ms'],
                        'tick': struct.unpack_from('<h', data, at(0x8ed0))[0],
                        'subtick': struct.unpack_from('<h', data, at(0x8ed2))[0],
                        'period_end': struct.unpack_from('<h', data, at(0x8ed4))[0],
                        'event': data[at(0x8eb2)], 'series': data[at(0x8eb3)],
                        'added': struct.unpack_from('<b', data, at(0x8eb7))[0], 'random': row['random']})
    sources = ['tools/runtime_probe/sample_clock.c', 'tools/runtime_probe/sample_clock.py',
               'tools/runtime_probe/main.c', 'tools/runtime_probe/capture_match.py']
    report = {'date': datetime.now(timezone.utc).isoformat(), 'target_sha256': TARGET,
              'phase': args.phase, 'probe': probe, 'match': saved['match'], 'samples': decoded,
              'output_sha256': digest(output), 'sources_sha256': {p: digest(ROOT/p) for p in sources},
              'limitations': ['Polling snapshots, not an instruction/event trace; changes between samples can be missed',
                              'Clock block and three PRNG fields read sequentially, not atomically',
                              'Phase is supplied by operator and requires separate fresh GUI evidence',
                              'No target writes, suspension or debugger used by this collector']}
    report_path.write_text(json.dumps(report, indent=2)+'\n')
    print(f"samples={len(rows)} tick={decoded[0]['tick']}..{decoded[-1]['tick']} period={decoded[-1]['period_end']}")


if __name__ == '__main__':
    main()
