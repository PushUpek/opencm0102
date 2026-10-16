#!/usr/bin/env python3
"""Verify ordered PRNG transitions within each captured period-helper call."""
import argparse
import json
import struct
from collections import Counter
from datetime import datetime, timezone
from check_live_trace import advance
from capture_context import TABLE_HASH
from capture_match import isolated_paths
from run import ROOT, TARGET, digest


def fields(row):
    data = bytes.fromhex(row['fields_hex'])
    assert len(data) == 58
    return dict(zip(('tick', 'subtick', 'period_end'), struct.unpack_from('<3h', data, 0x32)),
                added=struct.unpack_from('<b', data, 0x19)[0], event=data[0x14], series=data[0x15])


def check(rows, table, boundary):
    assert rows[0]['event'] == 'started' and not rows[0]['self_test']
    assert rows[0]['boundary'] == boundary
    assert rows[-1]['event'] == 'finished' and rows[-1]['error'] == 0
    calls, active, samples = [], None, Counter()
    for row in rows:
        event = row['event']
        if 'cw' in row:
            samples[row['cw']] += 1
            assert row['cw'] == 0x27f
        if event == 'period_entry':
            assert active is None and row['call'] == len(calls)
            active = {'entry': fields(row), 'state': row['state'], 'draws': [], 'refreshes': []}
        elif event == 'bounded_entry':
            assert active and row['call'] == len(calls) and row['state'] == active['state']
            active['state'], predicted = advance(active['state'], row['bound'], table)
            active['draws'].append({'return': f"0x{row['return']:08X}", 'bound': row['bound'],
                                    'predicted_result': predicted})
        elif event == 'refresh_entry':
            assert active and row['call'] == len(calls)
            active['refreshes'].append({'object': row['object'], 'update': row['update']})
        elif event == 'period_exit':
            assert active and row['call'] == len(calls) and row['state'] == active['state']
            calls.append({'call': row['call'], 'entry': active['entry'], 'exit': fields(row),
                          'result': row['result'], 'draws': active['draws'], 'refreshes': active['refreshes']})
            active = None
        else:
            assert event in ('started', 'armed', 'finished'), event
    assert active is None and len(calls) == rows[-1]['completed']
    assert sum(len(c['draws']) for c in calls) == rows[-1]['bounded_hits']
    assert calls[-1]['entry']['period_end'] == boundary and calls[-1]['result'] != 0
    assert all(c['result'] == 0 for c in calls[:-1])
    final = calls[-1]
    assert final['entry']['tick'] > boundary + final['entry']['added']
    assert final['exit']['event'] == 8
    if boundary == 495:
        assert final['result'] == 1
        assert (final['exit']['tick'], final['exit']['period_end'], final['exit']['added']) == (495, 990, 0)
    else:
        assert final['result'] == 4 and final['exit']['period_end'] == 0 and final['exit']['series'] == 4
        assert [d['bound'] for d in final['draws']] == [7,7,5]
    return calls, samples


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--label', required=True)
    parser.add_argument('--gui', required=True, help='Fresh screenshot filename under build/')
    args = parser.parse_args()
    prefix = ROOT/'build'/args.label
    trace, table_path = prefix.with_suffix('.jsonl'), prefix.with_suffix('.table.bin')
    identity_path, cleanup_path = prefix.with_suffix('.identity.json'), prefix.with_suffix('.cleanup.json')
    identity, cleanup = json.loads(identity_path.read_text()), json.loads(cleanup_path.read_text())
    rows = [json.loads(line) for line in trace.read_text().splitlines()]
    assert digest(table_path) == TABLE_HASH
    assert identity['target_sha256'] == TARGET
    assert identity['probe']['pid'] == cleanup['probe']['pid'] == rows[0]['pid']
    assert isolated_paths(cleanup['probe'], 'cm-analysis')
    assert [(r['address'], r['hex']) for r in cleanup['restored_instructions']] == [
        (0x6bd930, '51'), (0x90cfc0, '51'), (0x6eecb0, '83'), (0x6b9eed, '0f')]
    calls, samples = check(rows, struct.unpack('<51000i', table_path.read_bytes()), identity['boundary'])
    report = {'date': datetime.now(timezone.utc).isoformat(), 'target_sha256': TARGET,
              'boundary': identity['boundary'], 'completed_calls': len(calls),
              'bounded_entries': sum(len(c['draws']) for c in calls),
              'refresh_entries': sum(len(c['refreshes']) for c in calls),
              'prng_transition_mismatches': 0, 'x87_samples': dict(samples), 'calls': calls,
              'trace_sha256': digest(trace), 'table_sha256': TABLE_HASH,
              'identity_sha256': digest(identity_path), 'cleanup_sha256': digest(cleanup_path),
              'measured_sources_sha256': identity['sources_sha256'],
              'measured_tracer_exe_sha256': identity['exe_sha256'],
              'gui_evidence_sha256': {args.gui: digest(ROOT/'build'/args.gui)},
              'restored_instructions': cleanup['restored_instructions'],
              'checker_sha256': digest(ROOT/'tools/runtime_probe/check_period_trace.py'),
              'limitations': ['Only primary-thread calls between helper entry and its immediate return are traced',
                              'PRNG state resets to observed entry for each call; intervening game actions are outside scope',
                              'PRNG results predicted from transitions, not directly observed at RNG return',
                              'Software breakpoints alter timing; x87 sampled at selected entries/exits only',
                              'State changes describe helper entry/exit, not the order of individual stores inside it']}
    path = ROOT/'research/experiments'/f'{args.label}-result.json'
    path.write_text(json.dumps(report, indent=2)+'\n')
    print(json.dumps({k: report[k] for k in ('completed_calls', 'bounded_entries', 'refresh_entries', 'x87_samples')}))
    print(json.dumps(calls[-1]))


if __name__ == '__main__':
    main()
