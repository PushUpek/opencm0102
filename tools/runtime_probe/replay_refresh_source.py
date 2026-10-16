#!/usr/bin/env python3
"""Compare source helper and link lookup on captured match data in PC24/53/64."""
import json
import struct
from datetime import datetime, timezone
from capture_session import i32
from run import ROOT, TARGET, WINE, CC, digest, run


def main():
    original = ROOT / 'game/cm0102.exe'
    assert digest(original) == TARGET
    link_report_path = ROOT / 'research/experiments/live-match-links-result.json'
    report = json.loads(link_report_path.read_text())
    link_path = ROOT / 'build/live-match-links.json'
    assert digest(link_path) == report['output_sha256']
    link_data = {r['label']: bytes.fromhex(r['hex']) for r in json.loads(link_path.read_text())}
    baseline_path = ROOT / 'research/experiments/live-match-records-result.json'
    baseline_report = json.loads(baseline_path.read_text())
    assert digest(baseline_path) == report['baseline_report_sha256']
    assert digest(ROOT / 'build/live-match-records.json') == baseline_report['output_sha256']
    baseline = {r['label']: bytes.fromhex(r['hex']) for r in json.loads((ROOT / 'build/live-match-records.json').read_text())}
    session_path = ROOT / 'research/experiments/live-match-session-result.json'
    session = json.loads(session_path.read_text())
    assert digest(session_path) == report['session_report_sha256']
    capture_path = ROOT / 'research/experiments/live-match-capture-result.json'
    capture = json.loads(capture_path.read_text())
    assert digest(capture_path) == report['capture_report_sha256']
    assert digest(ROOT / 'build/live-match-prefix.bin') == capture['output_sha256']
    prefix = (ROOT / 'build/live-match-prefix.bin').read_bytes()
    limits = session['values']['limits']
    cases = report['values']['cases']
    assert len(cases) == 31 and all(c['route'] in ('direct', 'staff threshold') for c in cases)
    data = bytearray(struct.pack('<3i', limits['staff'], limits['clubs'], limits['extra_clubs']))
    data.extend(link_data['current_date'])
    data.extend(struct.pack('<I', len(cases)))
    for case in cases:
        index, staff_id = case['player_index'], case['staff_id']
        staff, player, club = baseline[f'staff_{index}'], baseline[f'player_{index}'], baseline[f'club_{index // 20}']
        assert i32(staff) == staff_id
        off = 0x4796 + index * 0x1be
        row = bytearray(link_data.get(f'database_{staff_id}', bytes(79)))
        links = bytearray(160)
        if staff_id < limits['staff']:
            first, second = struct.unpack_from('<2i', row)
            assert first >= 0
            links[:80] = link_data[f'link_{first}']
            if second >= 0:
                links[80:] = link_data[f'link_{second}']
            struct.pack_into('<2i', row, 0, 0, 1 if second >= 0 else -1)
        else:
            struct.pack_into('<2i', row, 0, -1, -1)
        data.extend(staff + player + club + prefix[off:off + 0x1be] + row + links)
    input_path = ROOT / 'build/live-refresh-source-input.bin'
    output_path = ROOT / 'build/live-refresh-source-output.bin'
    input_path.write_bytes(data)
    run([CC, '-O2', '-Wall', '-Wextra', '-Werror', '-Wl,--image-base,0x10000000',
         'tools/penalty_oracle/live_refresh_source.c', '-o', 'build/live_refresh_source.exe'])
    run(['/opt/homebrew/bin/odin', 'build', 'tools/check_live_refresh_source', '-o:speed', '-out:build/check_live_refresh_source'])
    windows = lambda p: 'Z:' + str(p).replace('/', '\\')
    run([WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui', str(ROOT / 'build/live_refresh_source.exe'),
         str(original), windows(input_path), windows(output_path)])
    result = run([str(ROOT / 'build/check_live_refresh_source'), str(input_path), str(output_path)]).strip()
    assert result == 'cases=93 comparisons=279 mismatches=0'
    assert digest(original) == TARGET
    output = output_path.read_bytes()
    observed = []
    for case_index, case in enumerate(cases):
        observed.append({'player_index': case['player_index'], 'route': case['route'],
                         'modes': [{'precision': precision, 'link_fixture_index': values[0], 'adjustment': values[1], 'source': values[2]}
                                   for mode, precision in enumerate((24, 53, 64))
                                   for values in [struct.unpack_from('<ibb', output, (case_index * 3 + mode) * 6)]]})
    sources = ['tools/runtime_probe/replay_refresh_source.py', 'tools/runtime_probe/run.py',
               'tools/penalty_oracle/live_refresh_source.c', 'tools/penalty_oracle/main.c',
               'tools/check_live_refresh_source/main.odin', 'src/legacy/match/club_link.odin',
               'src/legacy/match/club_alias.odin', 'src/sim/penalty/refresh_source.odin',
               'src/sim/penalty/refresh_float.odin', 'src/sim/penalty/refresh_modifier.odin',
               'src/sim/penalty/refresh_common.odin', 'src/legacy/date/difference.odin']
    result_report = {'date': datetime.now(timezone.utc).isoformat(), 'target_sha256': TARGET,
                     'links_report_sha256': digest(link_report_path), 'input_sha256': digest(input_path),
                     'output_sha256': digest(output_path), 'players': 31, 'cases': 93, 'comparisons': 279,
                     'mismatches': 0, 'observed': observed,
                     'sources_sha256': {p: digest(ROOT / p) for p in sources},
                     'limitations': ['Captured inputs replayed in private mapped PE; no code injected into the game',
                                     'Regular-club direct-link and staff-threshold routes only; alias entry rejected',
                                     'Link indices remapped to a two-record local fixture while preserving record contents',
                                     'Explicit PC24/53/64 and date CRT initialization bypass; no inference about in-match x87',
                                     'Source helper only, not full refresh caller or PRNG trace']}
    (ROOT / 'research/experiments/live-refresh-source-result.json').write_text(json.dumps(result_report, indent=2) + '\n')
    print(result)


if __name__ == '__main__':
    main()
