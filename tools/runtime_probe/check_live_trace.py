#!/usr/bin/env python3
"""Check refresh x87 samples and ordered bounded-PRNG transitions from a live trace."""
import json
import struct
from collections import Counter
from datetime import datetime, timezone
from run import ROOT, TARGET, digest
from capture_context import TABLE_BASE, TABLE_HASH

ROLL_RETURNS = [site + 5 for site in (0x6f44c1, 0x6f44e5, 0x6f4501, 0x6f4510,
                0x6f452c, 0x6f453f, 0x6f4552, 0x6f4565, 0x6f4574, 0x6f4590,
                0x6f459f, 0x6f45bb, 0x6f45ce, 0x6f45e1)]
TRAIT_RETURNS = {0x6ee2ed: 50, 0x6ee5a3: 20, 0x6ee6b4: 25}


def advance(state, bound, table):
    assert -65535 <= bound <= 65535, 'Recursive bounds need a nested-call trace model'
    crt, cursor, bias = state
    assert TABLE_BASE <= cursor < TABLE_BASE + 51000 * 4 and (cursor - TABLE_BASE) % 4 == 0
    assert bias <= 32767
    if bound == 0:
        return list(state), 0
    index = (cursor - TABLE_BASE) // 4 + 1
    if index == 51000:
        index = 0
        crt = (crt * 214013 + 2531011) & 0xffffffff
        bias = (crt >> 16) & 32767
    result = (bias + table[index]) % abs(bound)
    if bound < 0:
        result = -result
    return [crt, TABLE_BASE + index * 4, bias], result


def main():
    path = ROOT / 'build/live-match-trace.jsonl'
    records = [json.loads(line) for line in path.read_text().splitlines()]
    assert records[0]['event'] == 'started' and not records[0]['self_test']
    end = records[-1]
    assert end['event'] == 'finished' and end['error'] == 0 and end['completed'] == 22
    table_path = ROOT / 'build/live-trace-table.bin'
    assert digest(table_path) == TABLE_HASH
    table = struct.unpack('<51000i', table_path.read_bytes())
    calls, active, samples, transitions = [], None, Counter(), 0
    for record in records:
        event = record['event']
        if 'cw' in record:
            samples[record['cw']] += 1
        if event == 'caller_entry':
            assert active is None and record['call'] == len(calls)
            active = {'entry': record, 'state': record['state'], 'draws': [], 'refresh_entries': 0}
        elif event == 'refresh_entry':
            assert active is not None and record['call'] == active['entry']['call']
            assert record['object'] == active['entry']['object']
            active['refresh_entries'] += 1
        elif event == 'bounded_entry':
            assert active is not None and record['call'] == active['entry']['call']
            assert record['state'] == active['state'], ('PRNG transition mismatch', record)
            active['state'], result = advance(active['state'], record['bound'], table)
            active['draws'].append({'return': record['return'], 'bound': record['bound'], 'predicted_result': result})
            transitions += 1
        elif event == 'caller_exit':
            assert active is not None and record['call'] == active['entry']['call']
            assert record['state'] == active['state'] and active['refresh_entries'] == 1
            draws = active['draws']
            assert [r['return'] for r in draws[-14:]] == ROLL_RETURNS
            for draw in draws[:-14]:
                assert TRAIT_RETURNS[draw['return']] == draw['bound']
            calls.append({'call': record['call'], 'side': active['entry']['side'], 'slot': active['entry']['slot'],
                          'update': active['entry']['update'], 'match': active['entry']['match'],
                          'draws': draws, 'entry_state': active['entry']['state'], 'exit_state': record['state']})
            active = None
    assert active is None and len(calls) == 22
    assert samples and all(cw & 0xf00 == 0x200 for cw in samples), 'Unexpected x87 precision/rounding'
    assert len({c['match'] for c in calls}) == 1
    assert [(c['side'], c['slot']) for c in calls] == [(side, slot) for side in range(2) for slot in range(11)]
    identity_path = ROOT / 'build/live-trace-identity.json'
    cleanup_path = ROOT / 'build/live-trace-cleanup.json'
    identity, cleanup = json.loads(identity_path.read_text()), json.loads(cleanup_path.read_text())
    assert identity['probe']['pid'] == cleanup['probe']['pid'] == records[0]['pid']
    assert identity['exe_sha256'] == TARGET
    assert [r['hex'] for r in cleanup['restored_instructions']] == ['83', '83', '51', '5f']
    sources = ['tools/runtime_probe/check_live_trace.py', 'tools/runtime_probe/trace_match.c',
               'tools/runtime_probe/run_trace.py', 'tools/runtime_probe/main.c', 'tools/runtime_probe/run.py']
    report = {'date': datetime.now(timezone.utc).isoformat(), 'target_sha256': TARGET,
              'trace_sha256': digest(path), 'table_sha256': TABLE_HASH, 'completed_calls': len(calls),
              'bounded_entries': transitions,
              'context': 'Arsenal-Liverpool, Charity Shield, 12 August 2001 PM; match preparation before lineup confirmation',
              'identity_sha256': digest(identity_path), 'cleanup_sha256': digest(cleanup_path),
              'measured_sources_sha256': cleanup['measured_sources_sha256'],
              'measured_tracer_exe_sha256': cleanup['tracer_exe_sha256'],
              'restored_instructions': cleanup['restored_instructions'],
              'gui_evidence_sha256': {name: digest(ROOT / 'build' / name) for name in ('trace-matchday2.png', 'trace-match-select.png')}, 'x87_samples': dict(samples), 'calls': calls,
              'sources_sha256': {p: digest(ROOT / p) for p in sources},
              'limitations': ['Instrumented run: software breakpoints pause/resume execution and alter timing',
                              'Sampled refresh invocations only; no claim of a whole-match or all-thread trace',
                              'PRNG return values predicted from verified transitions, not directly sampled at return',
                              'Control word sampled at caller/refresh/RNG entries and caller exit, not every instruction']}
    (ROOT / 'research/experiments/live-match-trace-result.json').write_text(json.dumps(report, indent=2) + '\n')
    print(json.dumps({'calls': len(calls), 'bounded_entries': transitions,
              'context': 'Arsenal-Liverpool, Charity Shield, 12 August 2001 PM; match preparation before lineup confirmation',
              'identity_sha256': digest(identity_path), 'cleanup_sha256': digest(cleanup_path),
              'measured_sources_sha256': cleanup['measured_sources_sha256'],
              'measured_tracer_exe_sha256': cleanup['tracer_exe_sha256'],
              'restored_instructions': cleanup['restored_instructions'],
              'gui_evidence_sha256': {name: digest(ROOT / 'build' / name) for name in ('trace-matchday2.png', 'trace-match-select.png')}, 'x87_samples': dict(samples)}))


if __name__ == '__main__':
    main()
