#!/usr/bin/env python3
"""Compare the held-entry refresh bundle with private original x86 execution."""
import argparse
import json
import struct
from datetime import datetime, timezone
from replay_refresh_caller import compare
from run import ROOT, TARGET, WINE, CC, digest, run


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('label')
    args = parser.parse_args()
    assert args.label.replace('-', '').isalnum()
    stem = ROOT/'build'/args.label
    original = ROOT/'game/cm0102.exe'
    assert digest(original) == TARGET
    source = json.loads(stem.with_suffix('.input.json').read_text())
    metadata = source['refresh_context']
    context_path = stem.with_suffix('.refresh-input.json')
    assert metadata['file'] == context_path.name and metadata['sha256'] == digest(context_path)
    assert metadata['held_entry'] == source['entry']
    context = json.loads(context_path.read_text())
    bundle = context['bundle']
    indices = [case['index'] for case in bundle['cases']]
    assert len(indices) == len(set(indices)) == 22, 'native pack supports 22 on-pitch players'
    api_input = stem.with_suffix('.refresh-api-input.json')
    api_output = stem.with_suffix('.refresh-api-output.json')
    api_input.write_text(json.dumps(bundle, separators=(',', ':'), allow_nan=False)+'\n')
    checker = ROOT/'build/loop-refresh-api'
    run(['/opt/homebrew/bin/odin', 'build', 'tools/run_live_refresh', '-o:speed', '-out:'+str(checker)])
    run([str(checker), str(api_input), str(api_output), '--captured-snapshot'])
    api = json.loads(api_output.read_text())
    assert len(api) == 132

    base = source['entry']['match']
    match = sorted((row for row in source['records'] if row['label'].startswith('match-')),
                   key=lambda row: row['address'])
    assert len(match) == 16 and [r['address'] for r in match] == list(range(base, base+65536, 4096))
    regions = [(row['address'], bytes.fromhex(row['hex']))
               for row in match + [row for group in context['groups'] for row in group]]
    memory = {}
    for address, data in regions:
        assert 0 < len(data) <= 4096
        for offset, value in enumerate(data):
            assert memory.setdefault(address+offset, value) == value, ('conflicting snapshot', hex(address+offset))
    payload = bytearray(struct.pack('<25I', 0x314d434c, len(regions), base, *indices))
    for address, data in regions:
        payload.extend(struct.pack('<2I', address, len(data)))
        payload.extend(data)
    pack = stem.with_suffix('.refresh-native-pack.bin')
    pack.write_bytes(payload)
    executable = ROOT/'build/loop_refresh_original.exe'
    run([CC, '-O2', '-DCM_LIVE_REPLAY', '-Wl,--image-base,0x10000000',
         'tools/penalty_oracle/refresh_caller.c', '-o', str(executable)])
    win = lambda path: 'Z:'+str(path).replace('/', '\\')
    output = stem.with_suffix('.refresh-native.bin')
    command = [WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui', str(executable),
               win(original), win(pack)]
    run(command+[win(output)])
    repeated = stem.with_suffix('.refresh-native-repeat.bin')
    run(command+[win(repeated)])
    assert output.read_bytes() == repeated.read_bytes()
    comparisons, mismatches = compare(api, output.read_bytes())
    mutation = bytearray(output.read_bytes())
    mutation[0] ^= 1
    _, mutation_errors = compare(api, mutation)
    assert len(mutation_errors) == len(mismatches)+1
    assert digest(original) == TARGET
    paths = [
        'tools/runtime_probe/replay_loop_refresh_context.py',
        'tools/runtime_probe/replay_refresh_caller.py',
        'tools/runtime_probe/capture_loop_refresh_context.py',
        'tools/runtime_probe/build_refresh_input.py',
        'tools/runtime_probe/run.py',
        'tools/run_live_refresh/main.odin',
        'tools/penalty_oracle/refresh_caller.c',
        'tools/penalty_oracle/live_refresh_fixture.h',
        'tools/penalty_oracle/main.c',
        'tools/penalty_oracle/human_control_fixture.h',
        'tools/penalty_oracle/saved_prefix_fixture.h',
        'tools/penalty_oracle/club_alias_fixture.h',
    ]
    report = dict(date=datetime.now(timezone.utc).isoformat(), target_sha256=TARGET,
                  input_sha256=digest(stem.with_suffix('.input.json')),
                  context_sha256=digest(context_path), native_pack_sha256=digest(pack),
                  players=22, calls=132, comparisons=comparisons, mismatches=len(mismatches),
                  first_mismatches=mismatches[:20], native_repeat_identical=True,
                  mutation_detected=True, native_output_sha256=digest(output),
                  api_output_sha256=digest(api_output),
                  sources_sha256={path: digest(ROOT/path) for path in paths},
                  scope='Held-entry snapshot, private original refresh caller versus existing value API. PC24/53/64 and update false/true; does not integrate refresh into G2.')
    report_path = ROOT/'research/experiments'/(args.label+'-refresh-check.json')
    report_path.write_text(json.dumps(report, indent=2)+'\n')
    print(json.dumps(report, indent=2))
    if mismatches:
        raise SystemExit(3)


if __name__ == '__main__':
    main()
