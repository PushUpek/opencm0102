#!/usr/bin/env python3
"""Compare a physically captured continuous window with the Odin loop."""
import argparse
from collections import Counter
import json
import re
import struct
import subprocess
import sys
from pathlib import Path

from run import ROOT, digest
from prepare_loop_entry_replay import load_partial_capture


def trace_rng_continuity(events):
    """Check the physical RNG timeline, including draws between roots."""
    table_base = 0xaa2454
    table_end = table_base + 51000*4
    draw_events = ('rng', 'outside_rng', 'foreign_rng')
    previous = expected = first_gap = None
    gaps = root_draws = 0
    root = None
    for event in events:
        kind = event['event']
        if kind == 'root_entry':
            root = event['root']
        if kind not in (*draw_events, 'root_entry', 'root_return'):
            continue
        actual = event['state']
        if expected is not None and actual != expected:
            gaps += 1
            if first_gap is None:
                first_gap = dict(root=root, root_draws=root_draws, previous_event=previous['event'],
                                 next_event=kind, previous_site=previous.get('site'),
                                 next_site=event.get('site'), expected=expected, actual=actual)
        crt, cursor, bias = actual
        if kind in draw_events and event['bound'] != 0:
            cursor += 4
            if cursor == table_end:
                cursor = table_base
                crt = (crt*214013+2531011) & 0xffffffff
                bias = (crt>>16) & 32767
        expected = [crt, cursor, bias]
        previous = event
        root_draws += kind == 'rng'
    return dict(gaps=gaps, first_gap=first_gap)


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
            fields = ('site', 'bound', 'formatter_return', 'renderer_return', 'rendered_code',
                      'rendered_variant', 'rendered_fragment', 'rendered_actor', 'rendered_side',
                      'rendered_other_actor', 'rendered_other_side', 'template_token_offset')
            windows[-1]['draws'].append({key: event[key] for key in fields if key in event})
    return windows


def check_queue_endpoint(sample, capture):
    if 'queue_ring' in sample:
        ring = bytes.fromhex(sample['queue_ring'])
        assert len(ring) == 0xd8
        record = next((row for row in capture['records'] if row['label'] == 'commentary-queue-0'), None)
        if record is not None:
            assert bytes.fromhex(record['hex'])[:len(ring)] == ring


def formatter_glyphs(font):
    glyphs = {}
    for row in font['glyphs']:
        raw = bytes.fromhex(row['hex'])
        code, = struct.unpack_from('<H', raw, 0x1f)
        assert code not in glyphs
        glyphs[code] = tuple(struct.unpack_from('<i', raw, at)[0] for at in (0, 8, 0x18))
    return glyphs


def compare_formatter_widths(prefix, events, samples, table, windows):
    keys = ('formatter_return', 'renderer_return', 'rendered_code', 'rendered_variant',
            'rendered_fragment', 'rendered_actor', 'rendered_side',
            'rendered_other_actor', 'rendered_other_side', 'template_token_offset')
    measured = [e for e in events if e['event'] == 'formatter_width']
    assert all(b'\0' not in bytes.fromhex(e['text_hex']) for e in measured)
    predicted = [(e['after_root'], *(e[k] for k in keys)) for e in measured if e['width'] < 300]
    observed = [(window['after_root'], *(draw[k] for k in keys))
                for window in windows for draw in window['draws']
                if draw.get('formatter_return') in (0x6D7DB4, 0x6D7F2F)]
    assert predicted == observed, (predicted, observed)
    report = dict(measurements=len(measured), below_300=len(predicted),
                  at_least_300=len(measured)-len(predicted), samples=measured)
    context_path = ROOT/'research'/'experiments'/(prefix.name+'-formatter-context.json')
    glyphs = {}
    if context_path.exists():
        context = json.loads(context_path.read_text())
        assert context['source_sha256'] == digest(prefix.with_suffix('.jsonl'))
        font = context.get('font_metrics')
        if font:
            assert context['pid'] == events[0]['pid']
            assert all(row['font'] == font['font'] for row in measured)
            glyphs = formatter_glyphs(font)
    foreign = {window['after_root'] for window in windows
               if any(draw['site'] != 0x6DB2E8 or draw['bound'] != 5 or
                      draw.get('formatter_return') not in (0x6D7DB4, 0x6D7F2F)
                      for draw in window['draws'])}
    by_root = {}
    for row in measured:
        root = row['after_root']
        assert 1 <= root < len(samples)//2
        if root not in foreign:
            by_root.setdefault(root, []).append(row)
    if by_root:
        missing = sorted({code for row in measured for code in bytes.fromhex(row['text_hex'])
                          if glyphs and code not in glyphs})
        # A partial font map cannot recompute every width; keep the captured
        # widths for the formatter RNG timeline and skip only the glyph check.
        if missing:
            glyphs = {}
        payload = bytearray(struct.pack('<II', len(by_root), len(glyphs)))
        for code, metrics in sorted(glyphs.items()):
            payload += struct.pack('<Iiii', code, *metrics)
        for root, rows in by_root.items():
            before, after = samples[2*root-1:2*root+1]
            assert before['cw'] == after['cw']
            payload += struct.pack('<III', root, len(rows), before['cw'])
            for row in (before, after):
                crt, cursor, bias = row['state']
                offset = cursor-0xAA2454
                assert offset % 4 == 0 and 0 <= offset//4 < 51000
                payload += struct.pack('<III', crt, offset//4, bias)
            for row in rows:
                payload += struct.pack('<i', row['width'])
                if glyphs:
                    text = bytes.fromhex(row['text_hex'])
                    payload += struct.pack('<I', len(text)) + text
        path = prefix.with_suffix('.formatter-widths.bin')
        path.write_bytes(payload)
        result = subprocess.run(['/opt/homebrew/bin/odin', 'run', 'tools/check_commentary_queue',
                                 '-out:'+str(ROOT/'build'/'check-commentary-widths'),
                                 '--', '--render-rng-live', str(path), str(table)],
                                cwd=ROOT, capture_output=True, text=True)
        assert result.returncode == 0, result.stdout+result.stderr
        report.update(odin_windows=len(by_root), odin_output=result.stdout,
                      odin_calculated_widths=sum(map(len, by_root.values())) if glyphs else 0,
                      missing_glyphs=missing)
    return report


def compare_display_queue(prefix, report, samples):
    context_path = ROOT/'research'/'experiments'/(prefix.name+'-formatter-context.json')
    if not context_path.exists():
        return
    context = json.loads(context_path.read_text())
    assert context['source_sha256'] == report['trace_sha256']
    windows = {window['after_root']: window for window in report['caller_rng_windows']}
    # A caller may consume a fragment such as <t> without any bounded draw.
    for root in range(1, len(samples)//2):
        before, after = samples[2*root-1:2*root+1]
        if before.get('queue_ring') != after.get('queue_ring'):
            windows.setdefault(root, dict(after_root=root, draws=[]))
    if half := report.get('half_time_window'):
        root = half['root'] + 1
        if samples[2*root-1].get('queue_ring') != samples[2*root].get('queue_ring'):
            windows.setdefault(root, dict(after_root=root, draws=[]))
    width_report = report.get('formatter_width_comparison', {})
    for row in width_report.get('samples', []):
        root = row['after_root']
        windows.setdefault(root, dict(after_root=root, draws=[]))
    templates = context['templates']
    templates_by_variant = {}
    payload = bytearray(struct.pack('<II', len(templates), len(windows)))
    for row in templates:
        code, variant = row['label'].split('-')
        text = bytes.fromhex(row['hex'])
        assert len(text) == row['size'] and b'\0' not in text
        key = (int(code, 16), int(variant))
        assert key not in templates_by_variant
        templates_by_variant[key] = text
        payload += struct.pack('<HhI', *key, len(text)) + text
    def verify_token(row):
        key = (row['rendered_code'], row['rendered_variant'])
        fragment = max(0, row['rendered_fragment'])
        text = templates_by_variant[key].split(b'|')[fragment]
        offset = row['template_token_offset']
        token = {0x6D7DB4: b'<p1', 0x6D7F2F: b'<p2'}[row['formatter_return']]
        assert offset >= 0 and text[offset:offset+3].lower() == token, (key, fragment, offset)

    matched_tokens = 0
    for root, window in sorted(windows.items()):
        for draw in window['draws']:
            if 'rendered_code' in draw:
                verify_token(draw)
                matched_tokens += 1
        payload += struct.pack('<I', root)
        for sample in samples[2*root-1:2*root+1]:
            ring = bytes.fromhex(sample['queue_ring'])
            assert len(ring) == 0xd8
            payload += ring
    width_samples = width_report.get('samples', [])
    for row in width_samples:
        verify_token(row)
    path = prefix.with_suffix('.display.bin')
    path.write_bytes(payload)
    result = subprocess.run(['/opt/homebrew/bin/odin', 'run', 'tools/check_commentary_queue',
                             '-out:'+str(ROOT/'build'/'check-commentary-display'),
                             '--', '--display-live', str(path)], cwd=ROOT, capture_output=True, text=True)
    report['display_queue_comparison'] = dict(exit=result.returncode, output=result.stdout+result.stderr,
                                              context_sha256=digest(context_path), roots=sorted(windows))
    if matched_tokens:
        report['display_queue_comparison']['matched_renderer_tokens'] = matched_tokens
    if width_samples:
        report['display_queue_comparison']['matched_width_tokens'] = len(width_samples)
    assert result.returncode == 0, result.stdout+result.stderr
    if (width_samples or report.get('half_time_window') or context.get('templates_only')) and context.get('font_metrics'):
        glyphs = formatter_glyphs(context['font_metrics'])
        assets = bytearray(struct.pack('<II', len(templates), len(glyphs)))
        for code, metrics in sorted(glyphs.items()):
            assets += struct.pack('<Iiii', code, *metrics)
        for (code, variant), template in templates_by_variant.items():
            assets += struct.pack('<HhI', code, variant, len(template)) + template
        assets_path = prefix.with_suffix('.display-input.bin')
        assets_path.write_bytes(assets)
        return assets_path
    return None


def compare_caller_display(events, stdout):
    completed = 0
    draws = []
    widths = Counter()
    formatter_only = True
    for event in events:
        if event['event'] == 'root_return':
            completed += 1
        elif event['event'] == 'outside_rng':
            formatter_only &= (event['site'] == 0x6DB2E8 and event.get('formatter_return') in (0x6D7DB4, 0x6D7F2F))
            crt, cursor, bias = event['state']
            precision = {0: 24, 2: 53, 3: 64}[(event['cw']>>8)&3]
            draws.append((completed, crt, (cursor-0xaa2454)//4, bias, event['bound'], precision))
        elif event['event'] == 'formatter_width':
            widths[completed] += 1
    port_draws = []
    port_widths = {}
    for line in stdout.splitlines():
        if line.startswith('live-display draw '):
            port_draws.append(tuple(map(int, line.split()[2:])))
        elif line.startswith('live-display widths '):
            root, count = map(int, line.split()[2:])
            port_widths[root] = count
    return dict(port_draws=len(port_draws), live_draws=len(draws), widths_by_root=port_widths,
                matched=formatter_only and bool(widths) and port_draws == draws and port_widths == widths)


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
    last_link_root = None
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
            last_link_root = got[1][0]
    return dict(port_events=len(actual), live_events=len(expected), matched_prefix_events=matched,
                command11_matched_through_next_action=linked,
                command11_last_next_root=last_link_root,
                first_port=actual[matched] if matched < len(actual) else None,
                first_live=expected[matched] if matched < len(expected) else None)


def ordered_rng_difference(events, stderr):
    first = re.search(r'^first ordered RNG divergence (\d+) port .*?bound = (-?\d+),.*? original ', stderr, re.M)
    roots = re.search(r'^live_root_returns_matched=(\d+)$', stderr, re.M)
    if first is None or roots is None:
        return None
    index, port_bound = map(int, first.groups())
    root = None
    ordered = 0
    for event in events:
        if event['event'] == 'root_entry':
            root = event['root']
        elif event['event'] == 'rng':
            if ordered == index:
                return dict(complete_roots=int(roots[1]), ordered_rng=index, native_root=root,
                            native_site=f'{event["site"]:08X}', native_bound=event['bound'], port_bound=port_bound)
            ordered += 1
    return None


def early_stop(stderr):
    found = re.search(r'^early stop in continuous run (\d+) Match_Loop_Result\{ok = (\w+), boundary = (\d+),.*?reason = "([^"]*)"', stderr, re.M)
    if not found:
        return None
    root, ok, boundary, reason = found.groups()
    return dict(root=int(root), ok=ok == 'true', boundary=f'{int(boundary):08X}', reason=reason)


def assess_g3(report, events, samples):
    """Accept the measured class only inside complete, continuously matched roots."""
    stderr = report['odin_stderr']
    returns = re.search(r'^live_root_returns_matched=(\d+)$', stderr, re.M)
    rng_prefix = re.search(r'^RNG shared prefix (\d+) port count (\d+) original count \d+$', stderr, re.M)
    stop = re.search(r'^early stop in continuous run (\d+) Match_Loop_Result\{ok = true, boundary = (\d+),', stderr, re.M)
    if not returns or not rng_prefix:
        return False
    roots = int(returns[1])
    ordered, emitted = map(int, rng_prefix.groups())
    if stop:
        next_root, boundary = map(int, stop.groups())
    else:
        last = re.search(r'^Match_Loop_Result\{ok = true, boundary = (\d+),', stderr, re.M)
        if not last or roots != len(samples)//2-1:
            return False
        next_root, boundary = roots, int(last[1])
    actions = report['odin_action_comparison']
    queue = report.get('odin_root_queue_comparison', {})
    rng = (event for event in events if event['event'] == 'rng')
    next_rng = next((row for index, row in enumerate(rng) if index == ordered), None)
    # 006E1090 is the coach's substitution decision. In both captures
    # 006C5821 admits the home coach and 006E12A5 is the first draw in the callee.
    explained = (boundary == 0x006E1090 and next_rng is not None and next_rng['site'] == 0x006E12A5)
    clock_start = samples[0]['clock']
    clock_end = samples[2*roots-1]['clock'] if roots else clock_start
    report['g3_evidence'] = dict(complete_roots=roots, clock=[clock_start, clock_end],
                                 ordered_rng=ordered, first_boundary=f'{boundary:08X}',
                                 boundary_root=next_root,
                                 next_native_rng_site=f'{next_rng["site"]:08X}' if next_rng else None)
    if explained:
        report['g3_evidence']['explanation'] = 'The port reaches the coach substitution decision (006E1090) before its first native RNG at 006E12A5.'
    return (explained and next_root == roots and ordered == emitted
            and report['exit_snapshot_present'] and roots >= 55 and clock_end-clock_start >= 55
            and all(window['after_root'] > roots for window in report['caller_rng_windows'])
            and queue.get('matched', 0) == queue.get('compared', -1) == 2*roots+1
            and actions['first_port'] is None
            and actions['command11_matched_through_next_action'] >= 20
            and actions['command11_last_next_root'] < roots)


def half_time_window(samples):
    entries, returns = samples[::2], samples[1::2]
    if len(returns) < 2 or [row['value'] for row in returns[-2:]] != [4, 1]:
        return None
    if any(row['value'] != 1 for row in returns[:-2]):
        return None
    before, half, restart, resumed = entries[-2], returns[-2], entries[-1], returns[-1]
    if before['period'] != 495 or (half['clock'], half['period']) != (495, 990):
        return None
    if (restart['clock'], restart['period']) != (495, 990):
        return None
    if resumed['period'] != 990 or resumed['clock'] <= restart['clock']:
        return None
    return dict(root=half['root'], before_clock=before['clock'],
                half_clock=half['clock'], resumed_clock=resumed['clock'])


def full_match_window(samples):
    entries, returns = samples[::2], samples[1::2]
    if len(returns) < 3 or (entries[0]['clock'], entries[0]['period']) != (0, 495):
        return None
    specials = [(index, row['value']) for index, row in enumerate(returns) if row['value'] != 1]
    if len(specials) != 2 or specials[0][1] != 4 or specials[1] != (len(returns)-1, 2):
        return None
    last = returns[-1]
    if last['clock'] < 990 or last['period'] != 0:
        return None
    return half_time_window(samples[:2*(specials[0][0]+2)])



def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('label')
    parser.add_argument('--coach-context', action='store_true', help='Enable opt-in capability114 from the same saved entry')
    parser.add_argument('--prefix-only', action='store_true', help='Compare archived root and action samples without a final arena')
    parser.add_argument('--derived-context',type=Path,help='Verify and replay an already prepared opt-in context; keep the canonical gate report')
    args = parser.parse_args()
    assert args.label.replace('-', '').isalnum()
    prefix = ROOT / 'build' / args.label
    replay_corpus=prefix.with_suffix('.corpus.bin')
    report_label=args.label
    derived_manifest=None
    if args.derived_context:
        derived_manifest=args.derived_context.resolve()
        derived=json.loads(derived_manifest.read_text())
        assert derived['label']==args.label
        for key in ('inputs_sha256','outputs_sha256'):
            for name,expected in derived[key].items():assert digest(ROOT/name)==expected
        replay_corpus=prefix.with_suffix('.coach'+str(derived['capability'])+'.corpus.bin')
        assert str(replay_corpus.relative_to(ROOT)) in derived['outputs_sha256']
        report_label+='-coach'+str(derived['capability'])
    identity = json.loads(prefix.with_suffix('.identity.json').read_text())
    trace = prefix.with_suffix('.jsonl')
    events = [json.loads(line) for line in trace.read_text().splitlines()]
    samples = [e for e in events if e['event'] in ('root_entry', 'root_return')]
    counts = Counter(e['event'] for e in events)
    expected_bytes = {0x6b98c0: '81', 0x6b573b: '3c', 0x90cfc0: '51', 0x6fad40: '81'}
    if identity.get('formatter_widths'):
        expected_bytes.update({0x6d7d91: '83', 0x6d7f0c: '83'})
    if args.prefix_only:
        partial, _, table = load_partial_capture(prefix)
        # Both the held-exit timeout (16) and the tracing deadline (22)
        # can leave a complete root prefix. Neither provides a terminal arena.
        assert partial['tracer_exit'] in (16, 22)
        series = dict(returns=partial['live_roots'], rng=partial['live_rng'], outside_rng=partial['outside_rng'],
                      clock=partial['clock'], periods=sorted({sample['period'] for sample in samples}),
                      ordinary_returns=sum(sample['value']==1 for sample in samples[1::2]),
                      continuous_rng_between_roots=all(a['state']==b['state'] for a,b in zip(samples[1::2],samples[2::2])),
                      action11_entries=sum(e['event']=='action_entry' and e['command']==11 for e in events),
                      action11_returns=counts['action_return'])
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
    full_match = identity.get('full_match', False)
    assert 1 <= roots <= (1200 if full_match else 165) and len(samples) == 2*roots
    assert events[-1]['event'] == 'finished' and events[-1]['error'] == (partial['tracer_exit'] if args.prefix_only else 0)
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
    if identity.get('formatter_widths'):
        report['formatter_width_comparison'] = compare_formatter_widths(prefix, events, samples, table,
                                                                        report['caller_rng_windows'])
    if identity.get('through_half_time'):
        report['half_time_window'] = full_match_window(samples) if full_match else half_time_window(samples)
        if full_match:report['full_match'] = True
        alias_context = ROOT/'research/experiments'/(args.label+'-restart-alias-context.json')
        if alias_context.exists() and not any(r['label'].startswith('restart-alias-')
                                              for r in captured_input.get('readonly_records', [])):
            report['restart_alias_context_read_after'] = digest(alias_context)
    display_assets = compare_display_queue(prefix, report, samples)
    blockers = ['The archived capture has no verified final arena or registry.'] if args.prefix_only else []
    report['trace_rng_continuity'] = trace_rng_continuity(events)
    if report['trace_rng_continuity']['gaps']:
        blockers.append('The RNG state changes between consecutive trace samples without a recorded draw.')
    if counts['foreign_rng']:
        report['foreign_rng'] = counts['foreign_rng']
        blockers.append('The trace contains RNG calls from another thread that the replay does not model.')
    if identity.get('through_half_time'):
        if report['half_time_window'] is None:
            message = ('The capture did not run from kickoff through the regulation final return.' if full_match
                       else 'The capture did not include half-time followed by a second-half return.')
            blockers.append(message)
        if 'event_registry' not in captured_input or (not args.prefix_only and 'event_registry' not in captured_output):
            blockers.append('The capture is missing a verified event registry at an endpoint.')
    elif roots != series['ordinary_returns']:
        blockers.append('A root returned a non-ordinary live status.')
    report['comparison_blockers'] = blockers
    base = begin['match']
    include_ring = report['queue_ring_samples'] == len(samples)
    if full_match:
        assert include_ring
    series_format = 0x33533247 if full_match else 0x32533247 if include_ring else 0x31533247
    physical_diagnostics = include_ring and all('p10a' in sample and 'cellcounts' in sample for sample in samples)
    if physical_diagnostics:
        series_format = 0x34533247
    payload = bytearray(struct.pack('<II', series_format, roots))
    for row in samples:
        carrier = row['carrier']
        assert not carrier or base <= carrier < base + 65536
        crt, cursor, bias = row['state']
        delta = cursor-0xaa2454
        assert delta % 4 == 0 and 0 <= delta//4 < 51000
        payload += struct.pack('<6I', row['clock'] & 65535, row['period'] & 65535,
                               0x20000000 + carrier - base if carrier else 0, crt, delta//4, bias)
        if include_ring:
            ring = bytes.fromhex(row['queue_ring'])
            assert len(ring) == 0xd8
            payload += ring
        if physical_diagnostics:
            players, cells = bytes.fromhex(row['p10a']), bytes.fromhex(row['cellcounts'])
            assert len(players) == 40 and len(cells) == 216
            payload += players + cells
    sample_path = prefix.with_suffix('.series.bin')
    sample_path.write_bytes(payload)
    options = ['--prefix-only'] if args.prefix_only else []
    if args.coach_context:options.append('--coach-context')
    if derived_manifest:
        prepared=subprocess.CompletedProcess([],0,'','')
        report['derived_context']=dict(manifest=str(derived_manifest.relative_to(ROOT)),sha256=digest(derived_manifest),corpus=str(replay_corpus.relative_to(ROOT)),corpus_sha256=digest(replay_corpus))
    else:
        prepared = subprocess.run([sys.executable, 'tools/runtime_probe/prepare_loop_entry_replay.py', args.label, '--live-series'] + options,
                                  cwd=ROOT, capture_output=True, text=True)
    report['prepare_exit'] = prepared.returncode
    if prepared.returncode == 0:
        checker = ROOT / 'build' / 'check-loop-live-series'
        subprocess.run(['/opt/homebrew/bin/odin', 'build', 'tools/check_loop_prefix', '-o:speed',
                        '-out:'+str(checker), '-extra-linker-flags:-Wl,-stack_size,0x4000000'],
                       cwd=ROOT, check=True)
        command = [str(checker), str(replay_corpus), str(table)] + [str(prefix.with_suffix('.'+part)) for part in
                                   ('rng.bin','dispatch.bin','series-choice.json','series.bin')]
        if 'event_registry' in captured_input or display_assets:
            command.append(str(prefix.with_suffix('.registry.bin')) if 'event_registry' in captured_input else '')
        if display_assets:
            command.append(str(display_assets))
        if 'refresh_context' in captured_input:
            while len(command) < 9:
                command.append('')
            prepared_arena = replay_corpus.read_bytes()[48:48+1048576]
            support, = struct.unpack_from('<I', prepared_arena, 0xFF324)
            suffix = f'.loop-refresh-v{support}.json' if support >= 111 else '.loop-refresh.json'
            command.append(str(prefix.with_suffix(suffix)))
        compared = subprocess.run(command, cwd=ROOT, capture_output=True, text=True)
        report.update(odin_exit=compared.returncode, odin_stdout=compared.stdout, odin_stderr=compared.stderr)
        if physical_diagnostics:
            matched = re.search(r'^live-physical samples (\d+)$',compared.stdout,re.M)
            report['odin_physical_state_comparison'] = dict(compared=int(matched[1]) if matched else 0,
                player10a_bytes=40, cellcount_bytes=216, first_difference=next((line for line in compared.stderr.splitlines() if line.startswith('series physical ')),None))
        difference = ordered_rng_difference(events, compared.stderr)
        if difference:
            report['odin_first_rng_divergence'] = difference
            blockers.append(f"The port diverges in root {difference['native_root']} at ordered RNG {difference['ordered_rng']} "
                            f"(native bound {difference['native_bound']}, port bound {difference['port_bound']}).")
        stopped = early_stop(compared.stderr)
        if stopped:
            report['odin_early_stop'] = stopped
        shared = re.search(r'^RNG shared prefix (\d+) port count', compared.stderr, re.M)
        if shared:
            report['odin_matched_rng'] = int(shared[1])
        if display_assets:
            report['odin_caller_display'] = compare_caller_display(events, compared.stdout)
        report['odin_action_comparison'] = compare_actions(events, compared.stdout, base)
        port_statuses = [tuple(map(int, line.split()[1:])) for line in compared.stdout.splitlines()
                         if line.startswith('live-root-status ')]
        native_statuses = [(row['root'], row['value']) for row in samples[1::2] if row['value'] != 1]
        if native_statuses or port_statuses:
            report['odin_terminal_status_comparison'] = dict(port=port_statuses, live=native_statuses,
                                                            matched=port_statuses == native_statuses)
            stopped = report.get('odin_early_stop')
            if (identity.get('through_half_time') and port_statuses != native_statuses and not stopped
                    and not difference):
                blockers.append('The port did not return the same half-time status as the game.')
        stopped = report.get('odin_early_stop')
        if stopped and stopped['boundary'] != '00000000':
            blockers.append(f"The port stops in root {stopped['root']} at {stopped['boundary']}: {stopped['reason']}.")
        terminal_boundary = re.search(r'^live-terminal-boundary ([0-9A-F]{8})$', compared.stdout, re.M)
        if terminal_boundary:
            report['odin_terminal_boundary'] = terminal_boundary[1]
            blockers.append(f"The port stops before final match publication at {terminal_boundary[1]}.")
        regulation = {}
        for line in compared.stdout.splitlines():
            if line.startswith('live-regulation '):
                _, field, value = line.split()
                regulation[field] = value == 'true' if value in ('true', 'false') else int(value)
        if regulation:
            report['odin_regulation_projection'] = regulation
        if include_ring:
            queue = {}
            for line in compared.stdout.splitlines():
                if line.startswith('live-queue samples '):
                    queue['compared'], queue['matched'] = map(int, line.split()[2:])
                elif line.startswith('live-queue difference '):
                    root, returned, offset, port, live = map(int, line.split()[2:])
                    queue['first_difference'] = dict(root=root, stage='return' if returned else 'entry',
                                                     offset=offset, port=port, live=live)
                elif line.startswith('live-queue missing '):
                    root, returned = map(int, line.split()[2:])
                    queue['first_difference'] = dict(root=root, stage='return' if returned else 'entry',
                                                     missing_port_ring=True)
            report['odin_root_queue_comparison'] = queue
        report['g3_complete'] = assess_g3(report, events, samples)
    else:
        report['prepare_stderr'] = prepared.stderr
    if (series['outside_rng'] or not series['continuous_rng_between_roots']) and not report.get('odin_caller_display', {}).get('matched'):
        blockers.append('The caller consumes RNG between root calls.')
    return write_report(report_label, report, not blockers and report.get('odin_exit')==0)


def write_report(label, report, compared):
    # A complete ordinary window is separate from the period-transition evidence.
    roots = report['ordinary_returns']
    clock_start, clock_end = report['live_clock']
    queue = report.get('odin_root_queue_comparison', {})
    report['g2_ordinary_window_complete'] = (
        compared and report['exit_snapshot_present'] and roots >= 55
        and clock_end-clock_start >= 55
        and queue.get('compared') == queue.get('matched') == 2*roots
    )
    if 'half_time_window' in report:
        field = 'g2_full_match_complete' if report.get('full_match') else 'g2_half_time_window_complete'
        report[field] = (
            compared and report['half_time_window'] is not None
            and queue.get('compared') == queue.get('matched') == 2*report['live_roots']
        )
    report['g2_complete'] = False
    report.setdefault('g3_complete', False)
    report['scope'] = 'Root samples and ordered RNG, with separate evidence for action events and caller display when captured. Period effects require their own comparison.'
    path = ROOT / 'research' / 'experiments' / (label+'-gate-check.json')
    path.write_text(json.dumps(report, indent=2)+'\n')
    print(json.dumps({k:v for k,v in report.items() if k!='action11_with_return_and_next'}, indent=2))
    return 0 if compared else 3


if __name__ == '__main__':
    sys.exit(main())
