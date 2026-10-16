#!/usr/bin/env python3
"""Exercise dependency traversal using saved records, without accessing a process."""
import copy
import json
import struct
from capture_session import collect_dependencies
from run import ROOT, digest


class FixtureReader:
    def __init__(self, fixture):
        self.fixture, self.records = fixture, []

    def add(self, plan):
        result = {}
        for label, address, size in plan:
            record = self.fixture[label]
            assert record['address'] == address and record['size'] == size
            data = bytes.fromhex(record['hex'])
            assert len(data) == size
            self.records.append(record)
            result[label] = data
        return result


def main():
    report_path = ROOT / 'research/experiments/live-match-session-result.json'
    report = json.loads(report_path.read_text())
    raw_path = ROOT / 'build/live-match-session.json'
    assert digest(raw_path) == report['output_sha256']
    fixture = {r['label']: r for r in json.loads(raw_path.read_text())}
    prefix = (ROOT / 'build/live-match-prefix.bin').read_bytes()
    baseline = json.loads((ROOT / 'build/live-match-records.json').read_text())
    values = collect_dependencies(FixtureReader(fixture), prefix, baseline)
    assert json.loads(json.dumps(values)) == report['values']
    rejected = 0
    mutations = [('limits', 0x14, -1), ('limits', 0xc, 100001),
                 ('session_header', 4, 0), ('human_1', 0, 20000),
                 ('row_0_0', 2, -2), ('row_0_0', 2, 1000000)]
    for label, offset, value in mutations:
        altered = copy.deepcopy(fixture)
        data = bytearray.fromhex(altered[label]['hex'])
        struct.pack_into('<i', data, offset, value)
        altered[label]['hex'] = data.hex()
        try:
            collect_dependencies(FixtureReader(altered), prefix, baseline)
        except AssertionError:
            rejected += 1
        else:
            raise AssertionError(f'Accepted invalid {label} at {offset}')
    # This real fixture includes generated staff indices greater than staff_limit.
    assert any(index >= values['limits']['staff'] for case in values['selectors']
               for index in case['staff_indices'])
    sources = ['tools/runtime_probe/check_session_capture.py', 'tools/runtime_probe/capture_session.py']
    result = {'fixture_report_sha256': digest(report_path), 'exact_traversal': True,
              'generated_indices_above_threshold': True, 'invalid_cases_rejected': rejected,
              'sources_sha256': {p: digest(ROOT / p) for p in sources},
              'limitations': ['Offline tests using saved live fixture; no game process accessed']}
    (ROOT / 'research/experiments/session-collector-checks.json').write_text(json.dumps(result, indent=2) + '\n')
    print(json.dumps({'exact_traversal': True, 'invalid_cases_rejected': rejected}))


if __name__ == '__main__':
    main()
