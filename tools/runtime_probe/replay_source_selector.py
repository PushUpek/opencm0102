#!/usr/bin/env python3
"""Replay captured selector rows through original instructions and Odin."""
import json
import struct
from datetime import datetime, timezone
from run import ROOT, TARGET, WINE, CC, digest, run


def main():
    original = ROOT / 'game/cm0102.exe'
    assert digest(original) == TARGET
    session_path = ROOT / 'research/experiments/live-match-session-result.json'
    session = json.loads(session_path.read_text())
    raw_path = ROOT / 'build/live-match-session.json'
    assert digest(raw_path) == session['output_sha256']
    records = json.loads(raw_path.read_text())
    raw = {r['label']: bytes.fromhex(r['hex']) for r in records}
    baseline_path = ROOT / 'research/experiments/live-match-records-result.json'
    assert digest(baseline_path) == session['baseline_report_sha256']
    baseline = json.loads(baseline_path.read_text())
    assert digest(ROOT / 'build/live-match-records.json') == baseline['output_sha256']
    clubs = {r['label']: bytes.fromhex(r['hex']) for r in json.loads((ROOT / 'build/live-match-records.json').read_text())}
    values = session['values']
    limits = values['limits']
    indexed_ids = {int(label[9:]): struct.unpack('<i', data)[0] for label, data in raw.items() if label.startswith('staff_id_')}
    count = max(indexed_ids) + 1
    data = bytearray(struct.pack('<4i', limits['staff'], limits['clubs'], limits['extra_clubs'], count))
    for index in range(count):
        data.extend(struct.pack('<i', indexed_ids.get(index, 0)))
    for case in values['selectors']:
        side, alternate, row = case['side'], case['alternate'], case['row']
        human_id = values['human_ids'][str(side)]
        club_id = struct.unpack_from('<i', clubs[f'club_{side}'])[0]
        data.extend(struct.pack('<5i', club_id, human_id or 0, int(human_id is not None), int(alternate), row))
        data.extend(raw[f'row_{side}_{int(alternate)}'])
    input_path = ROOT / 'build/live-source-selector-input.bin'
    output_path = ROOT / 'build/live-source-selector-output.bin'
    input_path.write_bytes(data)
    run([CC, '-O2', '-Wall', '-Wextra', '-Werror', '-Wl,--image-base,0x10000000',
         'tools/penalty_oracle/live_source_selector.c', '-o', 'build/live_source_selector.exe'])
    run(['/opt/homebrew/bin/odin', 'build', 'tools/check_live_source_selector', '-o:speed', '-out:build/check_live_source_selector'])
    windows = lambda p: 'Z:' + str(p).replace('/', '\\')
    run([WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui', str(ROOT / 'build/live_source_selector.exe'),
         str(original), windows(input_path), windows(output_path)])
    result = run([str(ROOT / 'build/check_live_source_selector'), str(input_path), str(output_path)]).strip()
    assert result == 'cases=4 comparisons=8 mismatches=0'
    output = output_path.read_bytes()
    observed = []
    for index, case in enumerate(values['selectors']):
        row, slot = struct.unpack_from('<ib', output, index * 5)
        assert row == case['row'] and slot == case['selected_slot']
        observed.append({'side': case['side'], 'alternate': case['alternate'], 'original_row': row, 'original_slot': slot})
    assert digest(original) == TARGET
    sources = ['tools/runtime_probe/replay_source_selector.py', 'tools/runtime_probe/run.py',
               'tools/penalty_oracle/live_source_selector.c', 'tools/penalty_oracle/main.c',
               'tools/check_live_source_selector/main.odin', 'src/legacy/match/source_selection.odin']
    report = {'date': datetime.now(timezone.utc).isoformat(), 'target_sha256': TARGET,
              'session_report_sha256': digest(session_path), 'input_sha256': digest(input_path),
              'output_sha256': digest(output_path), 'cases': 4, 'comparisons': 8, 'mismatches': 0,
              'observed': observed, 'sources_sha256': {p: digest(ROOT / p) for p in sources},
              'limitations': ['Replay in private mapped PE; no code injected into the live game',
                              'Four captured regular-club selector cases only, not full attribute refresh',
                              'Pointer fields relocated to private fixture buffers; only referenced staff IDs populated',
                              'No live x87 or PRNG call-order trace']}
    (ROOT / 'research/experiments/live-source-selector-result.json').write_text(json.dumps(report, indent=2) + '\n')
    print(result)


if __name__ == '__main__':
    main()
