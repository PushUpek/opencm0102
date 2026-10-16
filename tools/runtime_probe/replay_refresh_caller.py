#!/usr/bin/env python3
"""Differential replay of the complete caller on the saved real-match capture."""
import json
import struct
import sys
from datetime import datetime, timezone
from run import ROOT, TARGET, WINE, CC, digest, run

STRIDE = 34 * 4 + 63 * 4 + 2 + 1 + 20 + 28 * 4 + 12


def compare(api, raw_output):
    assert len(raw_output) == STRIDE * len(api)
    comparisons, mismatches = 0, []
    for case_number, actual in enumerate(api):
        offset = case_number * STRIDE
        expected = []
        for count, fmt in ((34, 'I'), (63, 'h'), (63, 'h'), (1, 'h'), (1, 'B'),
                           (10, 'B'), (10, 'B'), (14, 'i'), (14, 'i'), (3, 'I')):
            values = list(struct.unpack_from('<' + str(count) + fmt, raw_output, offset))
            offset += struct.calcsize('<' + str(count) + fmt)
            expected.append(values)
        arrays = [('floats', actual['value_bits']), ('derived inputs', actual['initial']),
                  ('derived outputs', actual['final']), ('penalty', [actual['penalty']]),
                  ('team counter', [actual['team_counter']]), ('auxiliary', actual['auxiliary']),
                  ('roll bytes', actual['rolls']['values']), ('roll bounds', actual['rolls']['bounds']),
                  ('roll results', actual['rolls']['draws']),
                  ('PRNG', [actual['random'][key] for key in ('crt', 'index', 'bias')])]
        for (label, values), reference in zip(arrays, expected):
            assert len(values) == len(reference)
            comparisons += len(values)
            for field, (value, wanted) in enumerate(zip(values, reference)):
                if value != wanted:
                    mismatches.append(dict(player=actual['player_index'], precision=actual['precision'],
                                           update=actual['update_state'], group=label, field=field,
                                           odin=value, original=wanted))
    return comparisons, mismatches


def main():
    original = ROOT / 'game/cm0102.exe'
    assert digest(original) == TARGET
    run([sys.executable, 'tools/runtime_probe/run_refresh_input.py'])
    api_path = ROOT / 'research/experiments/live-refresh-api-result.json'
    api_report = json.loads(api_path.read_text())
    api_output = ROOT / 'build/live-refresh-api-output.json'
    assert digest(api_output) == api_report['output_sha256']
    api = json.loads(api_output.read_text())
    input_path = ROOT / 'build/live-refresh-input.json'
    bundle = json.loads(input_path.read_text())
    assert digest(input_path) == api_report['input_sha256']
    capture_path = ROOT / 'research/experiments/live-match-capture-result.json'
    capture = json.loads(capture_path.read_text())
    prefix_path = ROOT / 'build/live-match-prefix.bin'
    assert digest(prefix_path) == capture['output_sha256']
    prefix = prefix_path.read_bytes()
    base = capture['capture']['address']
    regions = [(base + offset, prefix[offset:offset + 4096]) for offset in range(0, len(prefix), 4096)]
    for name in ('records', 'session', 'links', 'context'):
        report_path = ROOT / f'research/experiments/live-match-{name}-result.json'
        report = json.loads(report_path.read_text())
        assert digest(report_path) == json.loads((ROOT / 'research/experiments/live-refresh-input-result.json').read_text())['capture_reports_sha256'][name]
        raw = ROOT / f'build/live-match-{name}.json'
        assert digest(raw) == report['output_sha256']
        regions.extend((r['address'], bytes.fromhex(r['hex'])) for r in json.loads(raw.read_text()))
    # Reject inconsistent overlapping observations before native address recreation.
    memory = {}
    for address, data in regions:
        assert 0 < len(data) <= 4096
        for offset, value in enumerate(data):
            old = memory.setdefault(address + offset, value)
            assert old == value, f'Conflicting saved byte at {address + offset:x}'
    indices = [case['index'] for case in bundle['cases']]
    assert len(indices) == len(set(indices)) == 22
    pack = ROOT / 'build/live-caller-pack.bin'
    payload = bytearray(struct.pack('<25I', 0x314d434c, len(regions), base, *indices))
    for address, data in regions:
        payload.extend(struct.pack('<2I', address, len(data)))
        payload.extend(data)
    pack.write_bytes(payload)
    output = ROOT / 'build/live-caller-original.bin'
    run([CC, '-O2', '-DCM_LIVE_REPLAY', '-Wl,--image-base,0x10000000',
         'tools/penalty_oracle/refresh_caller.c', '-o', 'build/live_refresh_caller.exe'])
    windows = lambda p: 'Z:' + str(p).replace('/', '\\')
    command = [WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui', str(ROOT / 'build/live_refresh_caller.exe'),
               str(original), windows(pack)]
    run(command + [windows(output)])
    repeat = ROOT / 'build/live-caller-original-repeat.bin'
    run(command + [windows(repeat)])
    assert output.read_bytes() == repeat.read_bytes()
    raw_output = output.read_bytes()
    comparisons, mismatches = compare(api, raw_output)
    changed = bytearray(raw_output)
    changed[0] ^= 1
    mutation_count, mutation_errors = compare(api, changed)
    assert mutation_count == comparisons and len(mutation_errors) == 1
    assert mutation_errors[0]['group'] == 'floats' and mutation_errors[0]['field'] == 0
    assert digest(original) == TARGET
    paths = ['tools/runtime_probe/replay_refresh_caller.py', 'tools/penalty_oracle/refresh_caller.c',
             'tools/penalty_oracle/live_refresh_fixture.h', 'tools/penalty_oracle/main.c',
             'tools/penalty_oracle/human_control_fixture.h', 'tools/penalty_oracle/saved_prefix_fixture.h',
             'tools/penalty_oracle/club_alias_fixture.h', 'tools/runtime_probe/run.py']
    report = {'date': datetime.now(timezone.utc).isoformat(), 'target_sha256': TARGET,
              'api_report_sha256': digest(api_path), 'pack_sha256': digest(pack),
              'original_output_sha256': digest(output), 'players': 22, 'cases': len(api),
              'comparisons': comparisons, 'mismatches': len(mismatches), 'first_mismatches': mismatches[:30],
              'original_repeat_identical': True, 'single_bit_mutation_detected': True,
              'sources_sha256': {p: digest(ROOT / p) for p in paths},
              'limitations': ['Offline private PE replay with captured dynamic addresses recreated locally; no running-game access',
                              'Each call restores the same pre-kickoff snapshot; precision/update are explicit test variants',
                              'Reuses synthetic harness relocation and diagnostic hooks with unchanged original arithmetic',
                              'On-pitch regular-club snapshot only; no live x87 or PRNG call-order trace']}
    (ROOT / 'research/experiments/live-refresh-caller-result.json').write_text(json.dumps(report, indent=2) + '\n')
    print(json.dumps({'cases': len(api), 'comparisons': comparisons, 'mismatches': len(mismatches), 'first_mismatches': mismatches[:8]}))
    if mismatches:
        raise SystemExit(3)


if __name__ == '__main__':
    main()
