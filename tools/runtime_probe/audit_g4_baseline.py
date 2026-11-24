#!/usr/bin/env python3
"""Inventory restart routes and native discipline in an accepted complete replay.

This is an evidence inventory, not a new gate acceptance or native action trace.
"""
import hashlib
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    label = 'g2-publication-20261118a'
    accepted_path = ROOT/'research/experiments/g2-publication140-full-match-result-2026-11-18.json'
    accepted = json.loads(accepted_path.read_text())
    assert accepted['status'] == 'accepted_scoped_capture' and accepted['roots'] == 739
    log = ROOT/'build/g2-publication140-full-match.log'
    assert digest(log) == accepted['evidence_sha256'][str(log.relative_to(ROOT))]
    trace = ROOT/'build'/f'{label}.jsonl'
    series = json.loads((ROOT/'build'/f'{label}.series.json').read_text())
    assert digest(trace) == series['trace_sha256']
    routes = {52: set(), 54: set(), 55: set(), 90: set()}
    for line in log.read_text().splitlines():
        fields = line.split()
        if fields[:2] == ['live-action', 'entry']:
            root, command = int(fields[2]), int(fields[5])
            if command in routes:
                assert 0 <= root < accepted['roots']
                routes[command].add(root)
    changes = []
    previous = None
    sample_count = 0
    for line in trace.open():
        event = json.loads(line)
        if event['event'] not in ('root_entry', 'root_return'):
            continue
        raw = bytes.fromhex(event['players'])
        assert len(raw) == 40*446
        assert (event['event'], event['root']) == ('root_entry' if sample_count % 2 == 0 else 'root_return', sample_count//2)
        if event['event'] == 'root_entry':
            previous = raw
        else:
            for player in range(40):
                for offset, name in ((0x22, 'injury'), (0x24, 'yellow_counter'), (0x25, 'card_type')):
                    index = player*446+offset
                    if previous[index] != raw[index]:
                        changes.append(dict(root=event['root'], clock=event['clock'], player=player,
                                            field=f'{offset:02X}', name=name,
                                            before=previous[index], after=raw[index]))
        sample_count += 1
    assert sample_count == accepted['full_player_samples']
    assert any(c['root'] == 671 and c['player'] == 30 and c['name'] == 'yellow_counter'
               and (c['before'], c['after']) == (0, 1) for c in changes)
    report = dict(status='baseline_inventory_not_g4_acceptance', gate='G4', label=label,
                  accepted_g2_roots=accepted['roots'], full_player_samples=sample_count,
                  restart_routes={str(command): sorted(roots) for command, roots in routes.items()},
                  route_names={'52': 'corner', '54': 'throw_in', '55': 'free_kick', '90': 'goal_kick'},
                  route_evidence='Port action entries from the accepted replay, corroborated by native full-state comparison. Native action trace captures selector11 only; no direct native trace of these selectors is claimed.',
                  native_player_changes=changes,
                  evidence_sha256={str(p.relative_to(ROOT)): digest(p) for p in (accepted_path, trace, log)},
                  source_sha256=digest(Path(__file__)),
                  remaining=['New complete league capture with all raw contexts.',
                             'Own complete league replay including publication and terminal arena.',
                             'Explicit supported/unsupported rule matrix and repeated acceptance checks.'],
                  scope='Reuses accepted G2 Friendly evidence only. Does not close G4, cover league FT, penalties, extra time, red cards or unobserved restart variants.')
    target = ROOT/'research/experiments/g4-baseline-audit-2026-11-18.json'
    target.write_text(json.dumps(report, indent=2)+'\n')
    print('G4 baseline:', {command: len(roots) for command, roots in routes.items()},
          'native discipline/injury changes=', len(changes), 'samples=', sample_count)


if __name__ == '__main__':
    main()
