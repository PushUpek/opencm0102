#!/usr/bin/env python3
"""Offline checks of the remaining-context traversal and PRNG validation."""
import copy
import json
import struct
from capture_context import TABLE_BASE, collect_context
from check_session_capture import FixtureReader
from run import ROOT, digest


def main():
    report_path = ROOT / 'research/experiments/live-match-context-result.json'
    report = json.loads(report_path.read_text())
    raw = ROOT / 'build/live-match-context.json'
    assert digest(raw) == report['output_sha256']
    fixture = {r['label']: r for r in json.loads(raw.read_text())}
    baseline = json.loads((ROOT / 'build/live-match-records.json').read_text())
    prefix = (ROOT / 'build/live-match-prefix.bin').read_bytes()
    assert collect_context(FixtureReader(fixture), prefix, baseline) == report['values']
    mutations = [('random_last', 0), ('random_cursor', TABLE_BASE - 4),
                 ('random_cursor', TABLE_BASE + 1), ('random_bias', 32768), ('crt_mode', 1)]
    rejected = 0
    for label, value in mutations:
        altered = copy.deepcopy(fixture)
        altered[label]['hex'] = struct.pack('<I', value).hex()
        try:
            collect_context(FixtureReader(altered), prefix, baseline)
        except AssertionError:
            rejected += 1
        else:
            raise AssertionError(f'Accepted invalid {label}')
    altered = copy.deepcopy(fixture)
    data = bytearray.fromhex(altered['random_table_0']['hex'])
    data[0] ^= 1
    altered['random_table_0']['hex'] = data.hex()
    try:
        collect_context(FixtureReader(altered), prefix, baseline)
    except AssertionError:
        rejected += 1
    else:
        raise AssertionError('Accepted corrupted PRNG table')
    paths = ['tools/runtime_probe/check_context_capture.py', 'tools/runtime_probe/capture_context.py',
             'tools/runtime_probe/check_session_capture.py']
    result = {'fixture_report_sha256': digest(report_path), 'exact_traversal': True,
              'invalid_cases_rejected': rejected, 'sources_sha256': {p: digest(ROOT / p) for p in paths},
              'limitations': ['Offline saved-fixture tests; no process accessed']}
    (ROOT / 'research/experiments/context-collector-checks.json').write_text(json.dumps(result, indent=2) + '\n')
    print(json.dumps({'exact_traversal': True, 'invalid_cases_rejected': rejected}))


if __name__ == '__main__':
    main()
