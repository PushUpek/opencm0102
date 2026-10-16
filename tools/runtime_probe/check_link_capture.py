#!/usr/bin/env python3
"""Check link traversal and rejection paths offline using the saved fixture."""
import copy
import json
import struct
from capture_links import collect_links
from check_session_capture import FixtureReader
from run import ROOT, digest


def main():
    report_path = ROOT / 'research/experiments/live-match-links-result.json'
    report = json.loads(report_path.read_text())
    raw_path = ROOT / 'build/live-match-links.json'
    assert digest(raw_path) == report['output_sha256']
    fixture = {r['label']: r for r in json.loads(raw_path.read_text())}
    baseline = json.loads((ROOT / 'build/live-match-records.json').read_text())
    session = json.loads((ROOT / 'build/live-match-session.json').read_text())
    assert collect_links(FixtureReader(fixture), baseline, session) == report['values']
    row_label = next(label for label in fixture if label.startswith('database_') and label[9:].isdigit())
    rejected = 0
    for offset in (0, 4):
        altered = copy.deepcopy(fixture)
        data = bytearray.fromhex(altered[row_label]['hex'])
        struct.pack_into('<i', data, offset, 1000000)
        altered[row_label]['hex'] = data.hex()
        try:
            collect_links(FixtureReader(altered), baseline, session)
        except AssertionError:
            rejected += 1
        else:
            raise AssertionError('Oversized link index accepted')
    # A negative first link must suppress inspection of the second index.
    altered = copy.deepcopy(fixture)
    data = bytearray.fromhex(altered[row_label]['hex'])
    struct.pack_into('<2i', data, 0, -1, 1000000)
    altered[row_label]['hex'] = data.hex()
    absent = collect_links(FixtureReader(altered), baseline, session)
    assert any(c['route'] == 'no first link' for c in absent['cases'])
    sources = ['tools/runtime_probe/check_link_capture.py', 'tools/runtime_probe/check_session_capture.py',
               'tools/runtime_probe/capture_links.py', 'research/structures/club-alias-table.json']
    result = {'fixture_report_sha256': digest(report_path), 'exact_traversal': True,
              'oversized_indices_rejected': rejected, 'absent_first_ignores_second': True,
              'sources_sha256': {p: digest(ROOT / p) for p in sources},
              'limitations': ['Offline saved-fixture test; no game process accessed']}
    (ROOT / 'research/experiments/link-collector-checks.json').write_text(json.dumps(result, indent=2) + '\n')
    print(json.dumps({'exact_traversal': True, 'oversized_indices_rejected': rejected, 'absent_first_ignores_second': True}))


if __name__ == '__main__':
    main()
