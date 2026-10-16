#!/usr/bin/env python3
"""Verify the first bounded in-play trace and replay its final roll helper in Odin."""
import json
import struct
import subprocess
from collections import Counter
from datetime import datetime, timezone
from check_live_trace import advance, ROLL_RETURNS, TRAIT_RETURNS
from capture_context import TABLE_BASE, TABLE_HASH
from capture_match import isolated_paths
from run import ROOT, TARGET, digest, run


def check(records, table):
    assert records[0]['event'] == 'started' and not records[0]['self_test']
    assert records[-1] == {'event': 'finished', 'error': 0, 'fixture_hits': 0, 'completed': 22, 'exit_code': 0}
    calls, active, samples, bundle = [], None, Counter(), bytearray(struct.pack('<I', 22))
    for row in records:
        event = row['event']
        if 'cw' in row:
            samples[row['cw']] += 1
            assert row['cw'] == 0x27f
        if event == 'caller_entry':
            assert active is None and row['call'] == len(calls)
            assert row['side'] in (0, 1) and 0 <= row['slot'] < 11 and row['update'] in (0, 1)
            active = {'entry': row, 'state': row['state'], 'draws': [], 'bytes': {}, 'refreshes': 0}
        elif event == 'player_bytes':
            assert active and row['call'] == active['entry']['call'] and row['phase'] not in active['bytes']
            value = bytes.fromhex(row['hex'])
            assert len(value) == 0x1a2 and row['phase'] in ('entry', 'exit')
            active['bytes'][row['phase']] = value
        elif event == 'refresh_entry':
            assert active and row['call'] == active['entry']['call'] and row['object'] == active['entry']['object']
            active['refreshes'] += 1
        elif event == 'bounded_entry':
            assert active and row['call'] == active['entry']['call'] and row['state'] == active['state']
            active['state'], predicted = advance(active['state'], row['bound'], table)
            active['draws'].append(dict(row, predicted_result=predicted))
        elif event == 'caller_exit':
            assert active and row['call'] == active['entry']['call']
            assert row['state'] == active['state'] and active['refreshes'] == 1
            entry, draws, snapshots = active['entry'], active['draws'], active['bytes']
            assert set(snapshots) == {'entry', 'exit'} and len(draws) >= 14
            assert [d['return'] for d in draws[-14:]] == ROLL_RETURNS
            for draw in draws[:-14]:
                assert TRAIT_RETURNS[draw['return']] == draw['bound']
            for value in snapshots.values():
                assert value[0x27] == entry['side'] and value[0x19] == entry['slot']
                assert struct.unpack_from('<I', value, 0x19e)[0] == entry['match']
            after = snapshots['exit']
            initial = draws[-14]['state']
            index = (initial[1] - TABLE_BASE) // 4
            final = [row['state'][0], (row['state'][1] - TABLE_BASE) // 4, row['state'][2]]
            bundle += after[0x10e:0x118] + after[0x4d:0x51]
            bundle += struct.pack('<3I', initial[0], index, initial[2]) + after[0x104:0x10e]
            bundle += struct.pack('<14i', *(d['bound'] for d in draws[-14:])) + struct.pack('<3I', *final)
            calls.append({'call': entry['call'], 'return': f"0x{entry['return']:08X}",
                          'side': entry['side'], 'slot': entry['slot'], 'update': entry['update'],
                          'draw_count': len(draws),
                          'changed_float_offsets': [f'0x{o:X}' for o in range(0x71, 0xf6, 4)
                              if snapshots['entry'][o:o+4] != after[o:o+4]]})
            active = None
        else:
            assert event in ('started', 'armed', 'caller_skipped', 'finished'), event
    assert active is None and len(calls) == 22
    assert [(c['return'], c['update']) for c in calls] == [('0x006FCB0D', 0)] + [('0x006BBE20', 1)] * 21
    assert [(c['side'], c['slot']) for c in calls[1:12]] == [(0, i) for i in range(11)]
    assert [(c['side'], c['slot']) for c in calls[12:]] == [(0, i) for i in range(10)]
    return calls, samples, bundle


def main():
    prefix = ROOT / 'build/inplay-01'
    trace = prefix.with_suffix('.jsonl')
    table_path = prefix.with_suffix('.table.bin')
    assert digest(table_path) == TABLE_HASH
    rows = [json.loads(line) for line in trace.read_text().splitlines()]
    calls, samples, bundle = check(rows, struct.unpack('<51000i', table_path.read_bytes()))
    identity_path, cleanup_path = prefix.with_suffix('.identity.json'), prefix.with_suffix('.cleanup.json')
    identity, cleanup = json.loads(identity_path.read_text()), json.loads(cleanup_path.read_text())
    assert identity['probe']['pid'] == cleanup['probe']['pid'] == rows[0]['pid']
    assert identity['exe_sha256'] == TARGET and isolated_paths(cleanup['probe'], 'cm-analysis')
    assert [(x['address'], x['size']) for x in cleanup['restored_instructions']] == [(a, 1) for a in (0x6eecb0, 0x6ec010, 0x90cfc0, 0x6f05be)]
    assert [x['hex'] for x in cleanup['restored_instructions']] == ['83', '83', '51', '5f']
    assert sum(samples.values()) == 374 and sum(c['draw_count'] for c in calls) == 308
    pack = prefix.with_suffix('.rolls.bin')
    pack.write_bytes(bundle)
    run(['/opt/homebrew/bin/odin', 'build', 'tools/check_inplay_rolls', '-o:speed', '-out:build/check_inplay_rolls'])
    command = [str(ROOT / 'build/check_inplay_rolls'), str(pack), str(table_path)]
    output = run(command).strip()
    assert output == 'calls=22 comparisons=594 mismatches=0'
    mutation = bytearray(bundle)
    mutation[4 + 26] ^= 1
    mutated = prefix.with_suffix('.rolls-mutated.bin')
    mutated.write_bytes(mutation)
    result = subprocess.run([command[0], str(mutated), command[2]], capture_output=True, text=True)
    assert result.returncode == 4 and 'call=0 byte=0' in result.stderr
    evidence = ['inplay-before-kickoff.png', 'inplay-observe.png', 'inplay-sub-drag.png',
                'inplay-sub-confirmed.png', 'inplay-position-swap.png', 'inplay-position-confirmed.png']
    sources = ['tools/runtime_probe/check_inplay_trace.py', 'tools/check_inplay_rolls/main.odin',
               'tools/runtime_probe/check_live_trace.py', 'src/sim/penalty/auxiliary_rolls.odin',
               'src/sim/random/stream.odin', 'src/sim/numeric/dyadic.odin']
    report = {'date': datetime.now(timezone.utc).isoformat(), 'target_sha256': TARGET,
              'context': 'Arsenal-Liverpool, Charity Shield, 12 August 2001; first half through paused minute 5',
              'completed_calls': len(calls), 'bounded_entries': sum(c['draw_count'] for c in calls),
              'x87_samples': dict(samples), 'prng_transition_mismatches': 0,
              'odin_final_helper': {'calls': 22, 'comparisons': 594, 'mismatches': 0,
                                    'single_bit_output_mutation_detected': True,
                                    'scope': '10 observed output bytes, 14 observed RNG bounds and 3 final state components per call'},
              'groups': ['1 ordinary in-play update=false call returning to 006FCB0D',
                         '11 update=true calls after GUI substitution Edu -> Ljungberg',
                         '10 of 11 update=true calls after swapping Vieira/Bergkamp positions; tracer limit stops after slot 9'],
              'calls': calls, 'trace_sha256': digest(trace), 'table_sha256': digest(table_path),
              'identity_sha256': digest(identity_path), 'cleanup_sha256': digest(cleanup_path),
              'restored_instructions': cleanup['restored_instructions'],
              'measured_sources_sha256': identity['sources_sha256'],
              'measured_tracer_exe_sha256': identity['tracer_exe_sha256'],
              'gui_evidence_sha256': {n: digest(ROOT / 'build' / n) for n in evidence},
              'sources_sha256': {n: digest(ROOT / n) for n in sources},
              'limitations': ['No full caller replay: entry-time external records and context are not captured',
                              'Final helper replay uses captured post-refresh auxiliary bytes and field+4D as explicit inputs',
                              'PRNG return values predicted from transitions; output bytes and bounds directly observed',
                              'Software breakpoints change timing; only primary-thread refresh calls are logged',
                              'Second tactical batch truncated at 10/11; no claim of full-match or all-thread tracing']}
    (ROOT / 'research/experiments/inplay-trace-result.json').write_text(json.dumps(report, indent=2) + '\n')
    print(output + '; transitions=308 x87_samples=374 restored=4/4 mutation=detected')


if __name__ == '__main__':
    main()
