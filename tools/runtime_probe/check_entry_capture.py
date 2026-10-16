#!/usr/bin/env python3
"""Compare every modeled caller output with one real invocation captured at its entry."""
import argparse
import json
import struct
import subprocess
from collections import Counter
from datetime import datetime, timezone
from check_live_trace import advance, ROLL_RETURNS
from capture_context import TABLE_BASE
from run import ROOT, TARGET, digest, run


def compare(actual, expected):
    errors, count = [], 0
    for group, values in expected.items():
        assert len(values) == len(actual[group])
        for i, (a, b) in enumerate(zip(actual[group], values)):
            count += 1
            if a != b:
                errors.append(dict(group=group, field=i, odin=a, live=b))
    return count, errors


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--label', default='entry-call-01')
    args = parser.parse_args()
    prefix = ROOT/'build'/args.label
    rows = [json.loads(x) for x in prefix.with_suffix('.jsonl').read_text().splitlines()]
    assert rows[-1] == {'event':'finished','error':0,'fixture_hits':0,'completed':1,'exit_code':0}
    entry = next(r for r in rows if r['event']=='caller_entry')
    exit_ = next(r for r in rows if r['event']=='caller_exit')
    bundle = json.loads(prefix.with_suffix('.input.json').read_text())
    snapshot = json.loads(prefix.with_suffix('.snapshot.json').read_text())
    output = {r['label']: bytes.fromhex(r['hex']) for r in json.loads(prefix.with_suffix('.output.json').read_text())}
    assert entry['cw'] == exit_['cw'] == 0x27f
    assert entry['match'] == snapshot['match'] and entry['object'] == snapshot['match']+0x4796+bundle['cases'][0]['index']*0x1be
    prefix_bytes = b''.join(bytes.fromhex(r['hex']) for r in snapshot['prefix_records'])
    off = entry['object']-entry['match']
    assert prefix_bytes[off:off+0x1a2] == bytes.fromhex(next(r['hex'] for r in rows if r['event']=='player_bytes' and r['phase']=='entry'))
    initial = bundle['random']
    assert [initial['crt'], TABLE_BASE+initial['index']*4, initial['bias']] == entry['state']
    state, draws = entry['state'], []
    for row in rows:
        if row['event']=='bounded_entry':
            assert row['state'] == state
            state, predicted = advance(state, row['bound'], bundle['table'])
            draws.append(dict(row,predicted_result=predicted))
    assert state == exit_['state']
    assert [d['return'] for d in draws[-14:]] == ROLL_RETURNS
    assert len([r for r in rows if r['event']=='refresh_entry']) == 1
    assert all(r['cw'] == 0x27f for r in rows if 'cw' in r)
    player = output['player']
    traced_player = bytes.fromhex(next(r['hex'] for r in rows if r['event']=='player_bytes' and r['phase']=='exit'))
    assert traced_player == player
    unpack = lambda label: struct.unpack('<I',output[label])[0]
    assert [unpack('crt'),unpack('cursor'),unpack('bias')] == exit_['state']
    run(['/opt/homebrew/bin/odin','build','tools/run_live_refresh','-o:speed','-out:build/run_entry_refresh'])
    api_path = prefix.with_suffix('.api.json')
    repeat = prefix.with_suffix('.api-repeat.json')
    for path in (api_path,repeat):
        assert run([str(ROOT/'build/run_entry_refresh'),str(prefix.with_suffix('.input.json')),str(path),'--captured-snapshot']).strip() == 'players=1 API_calls=6 rejected=0'
    assert api_path.read_bytes() == repeat.read_bytes()
    api = [c for c in json.loads(api_path.read_text()) if c['precision']==53 and c['update_state']==bool(entry['update'])]
    assert len(api)==1
    c=api[0]
    actual = dict(floats=c['value_bits'],derived=c['final'],penalty=[c['penalty']],counter=[c['team_counter']],
                  auxiliary=c['auxiliary'],rolls=c['rolls']['values'],bounds=c['rolls']['bounds'],
                  random=[c['random'][k] for k in ('crt','index','bias')])
    expected = dict(floats=list(struct.unpack_from('<34I',player,0x71)),
                    derived=list(struct.unpack_from('<63h',player,0x11a)),
                    penalty=[struct.unpack_from('<h',player,0x37)[0]],counter=[output['counters'][entry['side']]],
                    auxiliary=list(player[0x10e:0x118]),rolls=list(player[0x104:0x10e]),
                    bounds=[d['bound'] for d in draws[-14:]],
                    random=[state[0],(state[1]-TABLE_BASE)//4,state[2]])
    count,errors=compare(actual,expected)
    mutation={k:list(v) for k,v in expected.items()};mutation['floats'][0]^=1
    _, mutation_errors=compare(actual,mutation)
    if not errors:assert len(mutation_errors)==1 and mutation_errors[0]['group']=='floats'
    cleanup=json.loads(prefix.with_suffix('.cleanup.json').read_text())
    assert [r['hex'] for r in cleanup['restored_instructions']]==['83','83','51','5f']
    paths=['.identity.json','.snapshot.json','.input.json','.output.json','.jsonl','.cleanup.json','.api.json']
    identity=json.loads(prefix.with_suffix('.identity.json').read_text())
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,
                context='Arsenal-Liverpool, second half injury substitution Bergkamp -> Lauren; one real update invocation',
                entry=entry,completed_calls=1,records=len(snapshot['prefix_records'])+sum(map(len,snapshot['groups'])),
                comparisons=count,mismatches=len(errors),first_mismatches=errors[:30],
                groups={k:len(v) for k,v in expected.items()},bounded_entries=len(draws),
                x87_samples=dict(Counter(r['cw'] for r in rows if 'cw' in r)),
                prng_transition_mismatches=0,odin_repeat_identical=True,
                entry_player_matches_dependency_snapshot=True,
                dependency_collection_repeat_equal=True,
                gui_evidence_sha256={p:digest(ROOT/'build'/p) for p in ['entry-sub-number.png','entry-confirm-status.png','entry-after.png']},
                single_bit_mutation_detected=not errors and len(mutation_errors)==1,
                artifacts_sha256={s:digest(prefix.with_suffix(s)) for s in paths},
                measured_sources_sha256=identity['sources_sha256'],
                checker_sha256=digest(ROOT/'tools/runtime_probe/check_entry_capture.py'),
                odin_runner_sha256=digest(ROOT/'tools/run_live_refresh/main.odin'),
                restored_instructions=cleanup['restored_instructions'],
                limitations=['One primary-thread invocation; full graph read while entry debug event holds all game threads',
                             'Covers all modeled final outputs and 14 final-helper bounds; intermediate derived values are not live outputs',
                             'Software breakpoints and held debug events change timing',
                             'Other precision/update variants generated by runner are not claimed as live observations'])
    (ROOT/'research/experiments'/f'{args.label}-result.json').write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps(dict(comparisons=count,mismatches=len(errors),first=errors[:5])))
    assert not errors


if __name__=='__main__':main()
