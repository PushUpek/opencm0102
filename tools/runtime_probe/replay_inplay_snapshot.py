#!/usr/bin/env python3
"""Replay the full caller on a paused in-play snapshot in private original/Odin processes."""
import json
import struct
from datetime import datetime, timezone
from replay_refresh_caller import compare
from run import ROOT, TARGET, WINE, CC, digest, run


def main():
    snapshot_path = ROOT / 'build/inplay-snapshot.json'
    input_path = ROOT / 'build/inplay-refresh-input.json'
    report_path = ROOT / 'research/experiments/inplay-snapshot-result.json'
    capture = json.loads(report_path.read_text())
    assert digest(snapshot_path) == capture['snapshot_sha256'] and digest(input_path) == capture['input_sha256']
    snapshot, bundle = json.loads(snapshot_path.read_text()), json.loads(input_path.read_text())
    original = ROOT / 'game/cm0102.exe'
    assert digest(original) == TARGET
    run(['/opt/homebrew/bin/odin', 'build', 'tools/run_live_refresh', '-o:speed', '-out:build/run_inplay_refresh'])
    odin = ROOT / 'build/inplay-api.json'
    odin_repeat = ROOT / 'build/inplay-api-repeat.json'
    for path in (odin, odin_repeat):
        assert run([str(ROOT/'build/run_inplay_refresh'), str(input_path), str(path), '--captured-snapshot']).strip() == 'players=22 API_calls=132 rejected=0'
    assert odin.read_bytes() == odin_repeat.read_bytes()
    regions = snapshot['prefix_records'] + [r for group in snapshot['groups'] for r in group]
    memory = {}
    for region in regions:
        data = bytes.fromhex(region['hex'])
        assert len(data) == region['size'] and 0 < len(data) <= 4096
        for offset, value in enumerate(data):
            address = region['address'] + offset
            assert memory.setdefault(address, value) == value, f'Conflicting byte at {address:x}'
    indices = [c['index'] for c in bundle['cases']]
    assert len(set(indices)) == len(indices) == 22
    payload = bytearray(struct.pack('<25I', 0x314d434c, len(regions), snapshot['match'], *indices))
    for region in regions:
        data = bytes.fromhex(region['hex'])
        payload += struct.pack('<2I', region['address'], len(data)) + data
    pack = ROOT / 'build/inplay-caller-pack.bin'
    pack.write_bytes(payload)
    run([CC, '-O2', '-DCM_LIVE_REPLAY', '-Wl,--image-base,0x10000000',
         'tools/penalty_oracle/refresh_caller.c', '-o', 'build/inplay_original_caller.exe'])
    win = lambda p: 'Z:' + str(p).replace('/', '\\')
    command = [WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui',
               str(ROOT/'build/inplay_original_caller.exe'), str(original), win(pack)]
    output = ROOT / 'build/inplay-original.bin'
    repeat = ROOT / 'build/inplay-original-repeat.bin'
    for path in (output, repeat):
        run(command + [win(path)])
    assert output.read_bytes() == repeat.read_bytes()
    api = json.loads(odin.read_text())
    comparisons, mismatches = compare(api, output.read_bytes())
    mutated = bytearray(output.read_bytes());mutated[0] ^= 1
    _, mutation_errors = compare(api, mutated)
    if not mismatches:
        assert len(mutation_errors) == 1 and mutation_errors[0]['group'] == 'floats'
    sources = ['tools/runtime_probe/replay_inplay_snapshot.py', 'tools/runtime_probe/replay_refresh_caller.py',
               'tools/run_live_refresh/main.odin', 'tools/penalty_oracle/refresh_caller.c',
               'tools/penalty_oracle/live_refresh_fixture.h']
    for folder in ('src/legacy/match', 'src/legacy/date', 'src/legacy/tactics', 'src/sim/penalty', 'src/sim/random', 'src/sim/numeric'):
        sources += [str(p.relative_to(ROOT)) for p in sorted((ROOT/folder).glob('*.odin'))]
    report = {'date': datetime.now(timezone.utc).isoformat(), 'target_sha256': TARGET,
              'context': capture['context'], 'capture_report_sha256': digest(report_path),
              'pack_sha256': digest(pack), 'odin_sha256': digest(odin), 'original_sha256': digest(output),
              'players': 22, 'cases': len(api), 'comparisons': comparisons,
              'mismatches': len(mismatches), 'first_mismatches': mismatches[:30],
              'odin_repeat_identical': True, 'original_repeat_identical': True,
              'single_bit_mutation_detected': not mismatches and len(mutation_errors) == 1,
              'sources_sha256': {p: digest(ROOT/p) for p in sources},
              'limitations': ['Offline private PE replay on a paused in-play snapshot; no running-game writes',
                              '132 independent resets: PC24/53/64 and update=false/true are explicit variants',
                              'Separate from live trace: entry-time full external inputs for those 22 calls remain uncaptured',
                              'Regular-club on-pitch players only; no full-match or all-thread equality claim']}
    (ROOT/'research/experiments/inplay-caller-result.json').write_text(json.dumps(report, indent=2) + '\n')
    print(json.dumps({'cases': len(api), 'comparisons': comparisons, 'mismatches': len(mismatches), 'first': mismatches[:5]}))
    assert not mismatches


if __name__ == '__main__':
    main()
