#!/usr/bin/env python3
"""Replay the held-root refresh collector against a verified saved memory graph."""
import json
from capture_loop_refresh_context import capture_loop_refresh_context
from build_refresh_input import make_bundle
from run import ROOT, digest


def main():
    names = ['records', 'session', 'links', 'context']
    paths = [ROOT/f'build/live-match-{name}.json' for name in names]
    reports = {name: json.loads((ROOT/f'research/experiments/live-match-{name}-result.json').read_text())
               for name in names}
    for name, path in zip(names, paths):
        assert digest(path) == reports[name]['output_sha256'], ('stale archive', name)
    groups = [json.loads(path.read_text()) for path in paths]
    memory = {}
    for group in groups:
        for row in group:
            for index, value in enumerate(bytes.fromhex(row['hex'])):
                address = row['address']+index
                assert address not in memory or memory[address] == value, (hex(address), row['label'])
                memory[address] = value

    class SavedReader:
        def read(self, plan):
            return [dict(address=address, size=size, label=label,
                         hex=bytes(memory[address+i] for i in range(size)).hex())
                    for label, address, size in plan]

    rows = []
    for row in groups[0]:
        name = row['label']
        name = 'meta' if name == 'match_record' else name.replace('staff_', 'staff-').replace('player_', 'aux-').replace('club_', 'club-')
        rows.append(dict(row, label=name))
    prefix = (ROOT/'build/live-match-prefix.bin').read_bytes()
    capture_path = ROOT/'research/experiments/live-match-capture-result.json'
    assert digest(ROOT/'build/live-match-prefix.bin') == json.loads(capture_path.read_text())['output_sha256']
    result = capture_loop_refresh_context(SavedReader(), prefix, rows)
    expected = make_bundle(prefix, groups, reports)
    expected['source_checks'] = []
    assert result['bundle'] == expected, 'bundle differs from established raw adapter'

    class ChangedReader(SavedReader):
        def read(self, plan):
            output = super().read(plan)
            if len(plan) > 400 and plan[0][0] == 'match_record':
                data = bytearray.fromhex(output[0]['hex'])
                data[0] ^= 1
                output[0]['hex'] = data.hex()
            return output

    try:
        capture_loop_refresh_context(ChangedReader(), prefix, rows)
    except AssertionError as error:
        assert 'changed during the held root' in str(error)
    else:
        raise AssertionError('mutation was accepted')

    class MissingReader(SavedReader):
        def read(self, plan):
            if any(address == 0xae2d0c for _, address, _ in plan):
                raise KeyError('missing database base')
            return super().read(plan)

    try:
        capture_loop_refresh_context(MissingReader(), prefix, rows)
    except KeyError:
        pass
    else:
        raise AssertionError('missing dependency was accepted')
    report = dict(players=len(result['bundle']['cases']), records=sum(map(len, result['groups'])),
                  bundle_identical=True, mutation_rejected=True, missing_dependency_rejected=True,
                  sources_sha256={str(path.relative_to(ROOT)): digest(path) for path in paths},
                  collector_sources_sha256={name: digest(ROOT/name) for name in [
                      'tools/runtime_probe/check_loop_refresh_context.py',
                      'tools/runtime_probe/capture_loop_refresh_context.py',
                      'tools/runtime_probe/build_refresh_input.py',
                      'tools/runtime_probe/capture_session.py',
                      'tools/runtime_probe/capture_links.py',
                      'tools/runtime_probe/capture_context.py']},
                  prefix_sha256=digest(ROOT/'build/live-match-prefix.bin'),
                  scope='Offline collector replay on a saved graph; no live capture and no G2 acceptance.')
    (ROOT/'build/g2-refresh-capture-self-test.json').write_text(json.dumps(report, indent=2)+'\n')
    print(f"players={report['players']} records={report['records']} identical=true mutation_rejected=true missing_rejected=true")


if __name__ == '__main__':
    main()
