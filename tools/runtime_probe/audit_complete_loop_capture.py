#!/usr/bin/env python3
"""Check native full-match integrity without claiming own-port equivalence."""
import argparse
from collections import Counter
import json
from pathlib import Path
from run import ROOT, TARGET, digest
from audit_full_player_capture import audit as audit_players
from check_loop_series_capture import trace_rng_continuity


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('label')
    args = parser.parse_args()
    assert args.label.replace('-', '').isalnum()
    stem = ROOT / 'build' / args.label
    identity = json.loads(stem.with_suffix('.identity.json').read_text())
    assert identity['target_sha256'] == digest(ROOT / 'game/cm0102.exe') == TARGET
    assert identity['full_match'] and identity['full_player_records']
    copies = ROOT / 'build' / (args.label + '-acquisition-sources')
    for name, expected in identity['sources_sha256'].items():
        assert digest(copies / name) == expected, name
    players = audit_players(args.label)
    trace = stem.with_suffix('.jsonl')
    counts = Counter()
    statuses = []
    first = last = finished = None
    with trace.open() as stream:
        for line in stream:
            event = json.loads(line)
            kind = event['event']
            counts[kind] += 1
            if kind == 'root_entry' and first is None:
                first = event
            if kind == 'root_return':
                last = event
                if event['value'] != 1:
                    statuses.append({k: event[k] for k in ('root', 'clock', 'period', 'value')})
            if kind == 'finished':
                finished = event
    assert counts['started'] == counts['armed'] == counts['finished'] == 1
    assert finished['error'] == 0 and counts['foreign_rng'] == 0
    assert counts['root_entry'] == counts['root_return'] == players['complete_roots']
    assert first['root'] == 0 and first['clock'] == 0
    assert last['value'] == 2 and last['period'] == 0
    assert any(row['value'] == 4 for row in statuses)
    with trace.open() as stream:
        continuity = trace_rng_continuity(json.loads(line) for line in stream)
    assert continuity['gaps'] == 0
    cleanup = json.loads(stem.with_suffix('.cleanup.json').read_text())
    restored = cleanup['restored']
    assert [(r['address'], r['hex']) for r in restored] == [
        (0x6b98c0, '81'), (0x6b573b, '3c'), (0x90cfc0, '51'),
        (0x6fad40, '81'), (0x6d7d91, '83'), (0x6d7f0c, '83')]
    scores = {}
    for phase in ('input', 'output'):
        packet = json.loads(stem.with_suffix('.' + phase + '.json').read_text())
        rows = sorted((r for r in packet['records'] if r['label'].startswith('match-')),
                      key=lambda r: r['address'])
        raw = b''.join(bytes.fromhex(r['hex']) for r in rows)
        assert len(raw) == 65536
        scores[phase] = [raw[0xf5bd], raw[0xf5f3]]
    suffixes = ['input.json', 'output.json', 'jsonl', 'identity.json', 'cleanup.json',
                'series.json', 'choice.json', 'refresh-input.json', 'table.bin']
    for kind in ('story', 'formation'):
        for phase in ('input', 'output'):
            suffix = kind + '-' + phase + '.json'
            if stem.with_suffix('.' + suffix).exists():
                suffixes.append(suffix)
    paths = [stem.with_suffix('.' + suffix) for suffix in suffixes]
    report = dict(label=args.label, target_sha256=TARGET, counts=dict(counts),
                  terminal_statuses=statuses, trace_rng_continuity=continuity,
                  complete_player_samples=players['samples'], restored=restored,
                  acquisition_source_count=len(identity['sources_sha256']),
                  raw_scores=scores, raw_sha256={str(p.relative_to(ROOT)): digest(p) for p in paths},
                  script_sha256=digest(Path(__file__)),
                  scope='Native full-match integrity only: recorded kickoff, HT and FT, complete raw players, source snapshot hashes, no RNG timeline gaps, six restored instructions. This does not establish own-port HT/FT or terminal arena equivalence.')
    out = ROOT / 'research/experiments' / (args.label + '-native-integrity.json')
    out.write_text(json.dumps(report, indent=2) + '\n')
    print(args.label, 'roots', counts['root_return'], 'RNG', counts['rng'],
          'samples', players['samples'], 'restored6/6', 'gaps0', 'scores', scores)


if __name__ == '__main__':
    main()
