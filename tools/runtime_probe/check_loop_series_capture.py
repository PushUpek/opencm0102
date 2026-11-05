#!/usr/bin/env python3
"""Compare a physically captured continuous window with the Odin loop."""
import argparse
from collections import Counter
import json
import struct
import subprocess
import sys

from run import ROOT, digest
from prepare_loop_entry_replay import load_partial_capture


def caller_rng_windows(events, samples):
    def queue(sample):
        if 'queue_ring' not in sample:
            return None
        data = bytes.fromhex(sample['queue_ring'])
        assert len(data) == 0xd8
        write, display_end, read = struct.unpack_from('<3h', data, 8)
        assert all(0 <= index < 12 for index in (write, display_end, read))
        slot = 0x30 + 14*read
        code, variant = struct.unpack_from('<Hh', data, slot)
        return dict(active=data[5], write=write, display_end=display_end, read=read,
                    read_code=code & 0x7fff, continuing=bool(code & 0x8000),
                    variant=variant, fragment=struct.unpack_from('<b', data, slot+13)[0])

    windows = []
    completed = 0
    for event in events:
        if event['event'] == 'root_return':
            completed += 1
        elif event['event'] == 'outside_rng':
            assert 1 <= completed < len(samples)//2
            if not windows or windows[-1]['after_root'] != completed:
                before, after = samples[2*completed-1:2*completed+1]
                windows.append(dict(after_root=completed, draws=[], return_queue=queue(before), entry_queue=queue(after)))
            windows[-1]['draws'].append({key: event[key] for key in ('site','bound','formatter_return') if key in event})
    return windows


def check_queue_endpoint(sample, capture):
    if 'queue_ring' in sample:
        ring = bytes.fromhex(sample['queue_ring'])
        assert len(ring) == 0xd8
        record = next((row for row in capture['records'] if row['label'] == 'commentary-queue-0'), None)
        if record is not None:
            assert bytes.fromhex(record['hex'])[:len(ring)] == ring


def compare_display_queue(prefix, report, samples):
    context_path = ROOT/'research'/'experiments'/(prefix.name+'-formatter-context.json')
    if not context_path.exists():
        return
    context = json.loads(context_path.read_text())
    assert context['source_sha256'] == report['trace_sha256']
    windows = report['caller_rng_windows']
    templates = context['templates']
    payload = bytearray(struct.pack('<II', len(templates), len(windows)))
    for row in templates:
        code, variant = row['label'].split('-')
        text = bytes.fromhex(row['hex'])
        assert len(text) == row['size'] and b'\0' not in text
        payload += struct.pack('<HhI', int(code, 16), int(variant), len(text)) + text
    for window in windows:
        root = window['after_root']
        payload += struct.pack('<I', root)
        for sample in samples[2*root-1:2*root+1]:
            ring = bytes.fromhex(sample['queue_ring'])
            assert len(ring) == 0xd8
            payload += ring
    path = prefix.with_suffix('.display.bin')
    path.write_bytes(payload)
    result = subprocess.run(['/opt/homebrew/bin/odin', 'run', 'tools/check_commentary_queue',
                             '-out:'+str(ROOT/'build'/'check-commentary-display'),
                             '--', '--display-live', str(path)], cwd=ROOT, capture_output=True, text=True)
    report['display_queue_comparison'] = dict(exit=result.returncode, output=result.stdout+result.stderr,
                                              context_sha256=digest(context_path))
    assert result.returncode == 0, result.stdout+result.stderr


def compare_actions(events, stdout, base):
    def pointer(value):
        assert value == 0 or base <= value < base + 65536, hex(value)
        return 0x20000000 + value - base if value else 0

    expected = []
    for event in events:
        kind = event['event']
        if kind not in ('action_entry', 'action_return'):
            continue
        fields = [event['root'], pointer(event['actor']), pointer(event['carrier'])]
        if kind == 'action_entry':
            expected.append(('entry', fields + [event['command'], pointer(event['target']), *event['from'], *event['to']]))
        else:
            expected.append(('return', fields + [event['result'], *event['ball']]))

    actual = []
    for line in stdout.splitlines():
        if line.startswith('live-action '):
            _, kind, *fields = line.split()
            actual.append((kind, [int(value) for value in fields]))
    linked = matched = 0
    pending = False
    for got, wanted in zip(actual, expected):
        if got != wanted:
            break
        matched += 1
        if got[0] == 'return':
            pending = True
        elif pending:
            linked += 1
            pending = False
    return dict(port_events=len(actual), live_events=len(expected), matched_prefix_events=matched,
                command11_matched_through_next_action=linked,
                first_port=actual[matched] if matched < len(actual) else None,
                first_live=expected[matched] if matched < len(expected) else None)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('label')
    parser.add_argument('--prefix-only', action='store_true', help='Compare archived root and action samples without a final arena')
    args = parser.parse_args()
    assert args.label.replace('-', '').isalnum()
    prefix = ROOT / 'build' / args.label
    identity = json.loads(prefix.with_suffix('.identity.json').read_text())
    trace = prefix.with_suffix('.jsonl')
    events = [json.loads(line) for line in trace.read_text().splitlines()]
    samples = [e for e in events if e['event'] in ('root_entry', 'root_return')]
    counts = Counter(e['event'] for e in events)
    expected_bytes = {0x6b98c0: '81', 0x6b573b: '3c', 0x90cfc0: '51', 0x6fad40: '81'}
    if args.prefix_only:
        partial, _, table = load_partial_capture(prefix)
        assert partial['tracer_exit'] == 16
        series = dict(returns=partial['live_roots'], rng=partial['live_rng'], outside_rng=partial['outside_rng'],
                      clock=partial['clock'], periods=sorted({sample['period'] for sample in samples}),
                      ordinary_returns=sum(sample['value']==1 for sample in samples[1::2]),
                      continuous_rng_between_roots=all(a['state']==b['state'] for a,b in zip(samples[1::2],samples[2::2])),
                      action11_entries=partial['action11_returns'], action11_returns=partial['action11_returns'])
        restored = {int(address,16): value for address,value in partial['restored_bytes'].items()}
        assert events[0]['pid'] == identity['probe']['pid']
    else:
        series = json.loads(prefix.with_suffix('.series.json').read_text())
        assert series['trace_sha256'] == digest(trace)
        assert identity['source_kind'] == 'single attached live match'
        table = prefix.with_suffix('.table.bin')
        cleanup = json.loads(prefix.with_suffix('.cleanup.json').read_text())
        restored = {row['address']: row['hex'] for row in cleanup['restored']}
    roots = series['returns']
    assert 1 <= roots <= 165 and len(samples) == 2*roots
    assert events[-1]['event'] == 'finished' and events[-1]['error'] == (16 if args.prefix_only else 0)
    assert events[-1]['draws'] == counts['rng'] + counts['outside_rng']
    assert (series['rng'], series['outside_rng']) == (counts['rng'], counts['outside_rng'])
    assert restored == expected_bytes
    assert all((row['event'], row['root']) == ('root_return' if j % 2 else 'root_entry', j//2)
               for j, row in enumerate(samples))
    captured_input = json.loads(prefix.with_suffix('.input.json').read_text())
    begin = captured_input['entry']
    assert begin['state'] == samples[0]['state']
    check_queue_endpoint(samples[0], captured_input)
    if not args.prefix_only:
        captured_output = json.loads(prefix.with_suffix('.output.json').read_text())
        end = captured_output['entry']
        assert begin['match'] == end['match'] and end['state'] == samples[-1]['state']
        check_queue_endpoint(samples[-1], captured_output)
    links = []
    action11_entries = {e['serial']: e for e in events if e['event'] == 'action_entry' and e['command'] == 11}
    action11_returns = set()
    following = None
    for event in reversed(events):
        if event['event'] == 'action_entry':
            following = event
        elif event['event'] == 'action_return':
            serial = event['serial']
            action = action11_entries[serial]
            assert serial not in action11_returns
            assert action['actor'] == event['actor'] and action['root'] == event['root']
            action11_returns.add(serial)
            if following is not None:
                assert following['serial'] > serial
                links.append(dict(entry=action, outcome=event, next_action=following))
    assert set(action11_entries) == action11_returns
    assert len(action11_returns) == series['action11_entries'] == series['action11_returns']
    report = dict(label=args.label, live_roots=roots, ordinary_returns=series['ordinary_returns'],
                  live_rng=series['rng'], outside_rng=series['outside_rng'], live_clock=series['clock'],
                  periods=series['periods'], return_statuses=dict(Counter(e['value'] for e in samples[1::2])),
                  action11_entries=len(action11_entries), action11_returns=len(action11_returns),
                  action11_linked=len(links), restored_breakpoints=restored,
                  action11_with_return_and_next=list(reversed(links)), trace_sha256=digest(trace))
    report['exit_snapshot_present'] = not args.prefix_only
    report['queue_ring_samples'] = sum('queue_ring' in row for row in samples)
    report['caller_rng_windows'] = caller_rng_windows(events, samples)
    compare_display_queue(prefix, report, samples)
    blockers = ['The archived capture has no verified final arena or registry.'] if args.prefix_only else []
    if series['outside_rng'] or not series['continuous_rng_between_roots']:
        blockers.append('The caller consumes RNG between root calls.')
    if roots != series['ordinary_returns']:
        blockers.append('A root returned a non-ordinary live status.')
    report['comparison_blockers'] = blockers
    base = begin['match']
    payload = bytearray(struct.pack('<II', 0x31533247, roots))
    for row in samples:
        carrier = row['carrier']
        assert not carrier or base <= carrier < base + 65536
        crt, cursor, bias = row['state']
        delta = cursor-0xaa2454
        assert delta % 4 == 0 and 0 <= delta//4 < 51000
        payload += struct.pack('<6I', row['clock'] & 65535, row['period'] & 65535,
                               0x20000000 + carrier - base if carrier else 0, crt, delta//4, bias)
    sample_path = prefix.with_suffix('.series.bin')
    sample_path.write_bytes(payload)
    options = ['--prefix-only'] if args.prefix_only else []
    prepared = subprocess.run([sys.executable, 'tools/runtime_probe/prepare_loop_entry_replay.py', args.label, '--live-series'] + options,
                              cwd=ROOT, capture_output=True, text=True)
    report['prepare_exit'] = prepared.returncode
    if prepared.returncode == 0:
        checker = ROOT / 'build' / 'check-loop-live-series'
        subprocess.run(['/opt/homebrew/bin/odin', 'build', 'tools/check_loop_prefix', '-o:speed',
                        '-out:'+str(checker), '-extra-linker-flags:-Wl,-stack_size,0x4000000'],
                       cwd=ROOT, check=True)
        command = [str(checker), str(prefix.with_suffix('.corpus.bin')), str(table)] + [str(prefix.with_suffix('.'+part)) for part in
                                   ('rng.bin','dispatch.bin','series-choice.json','series.bin')]
        if 'event_registry' in captured_input:
            command.append(str(prefix.with_suffix('.registry.bin')))
        compared = subprocess.run(command, cwd=ROOT, capture_output=True, text=True)
        report.update(odin_exit=compared.returncode, odin_stdout=compared.stdout, odin_stderr=compared.stderr)
        report['odin_action_comparison'] = compare_actions(events, compared.stdout, base)
    else:
        report['prepare_stderr'] = prepared.stderr
    return write_report(args.label, report, not blockers and report.get('odin_exit')==0)


def write_report(label, report, compared):
    report['g2_complete'] = False
    report['g3_complete'] = False
    report['scope'] = 'Root samples and ordered RNG, with a separate action event prefix. Period effects require their own comparison.'
    path = ROOT / 'research' / 'experiments' / (label+'-gate-check.json')
    path.write_text(json.dumps(report, indent=2)+'\n')
    print(json.dumps({k:v for k,v in report.items() if k!='action11_with_return_and_next'}, indent=2))
    return 0 if compared else 3


if __name__ == '__main__':
    sys.exit(main())
