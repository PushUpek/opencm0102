#!/usr/bin/env python3
"""Validate trace-state arithmetic against the saved full-caller oracle outputs."""
import json
import struct
from check_live_trace import advance, TABLE_BASE, TABLE_HASH
from run import ROOT, digest


def main():
    reference_path = ROOT / 'research/experiments/live-refresh-caller-result.json'
    reference = json.loads(reference_path.read_text())
    assert reference['mismatches'] == 0
    original = ROOT / 'build/live-caller-original.bin'
    assert digest(original) == reference['original_output_sha256']
    table_path = ROOT / 'build/live-trace-table.bin'
    assert digest(table_path) == TABLE_HASH
    table = struct.unpack('<51000i', table_path.read_bytes())
    data = original.read_bytes()
    stride = 34 * 4 + 63 * 4 + 2 + 1 + 20 + 28 * 4 + 12
    assert len(data) == 132 * stride
    checked = 0
    for case in range(132):
        off = case * stride + stride - 124
        bounds = struct.unpack_from('<14i', data, off)
        draws = struct.unpack_from('<14i', data, off + 56)
        crt, index, bias = struct.unpack_from('<3I', data, off + 112)
        start = index - sum(bound != 0 for bound in bounds)
        assert start >= 0, 'This saved fixture must not wrap within the final helper'
        state = [crt, TABLE_BASE + start * 4, bias]
        for bound, expected in zip(bounds, draws):
            state, actual = advance(state, bound, table)
            assert actual == expected
            checked += 1
        assert state == [crt, TABLE_BASE + index * 4, bias]
    paths = ['tools/runtime_probe/check_trace_model.py', 'tools/runtime_probe/check_live_trace.py']
    report = {'reference_report_sha256': digest(reference_path), 'cases': 132,
              'original_draws_checked': checked, 'mismatches': 0,
              'sources_sha256': {p: digest(ROOT / p) for p in paths},
              'limitations': ['Offline validation of the transition checker; not a live measurement',
                              'This fixture does not wrap inside the final 14 draws']}
    (ROOT / 'research/experiments/trace-model-checks.json').write_text(json.dumps(report, indent=2) + '\n')
    print(f'original draws checked={checked} mismatches=0')


if __name__ == '__main__':
    main()
