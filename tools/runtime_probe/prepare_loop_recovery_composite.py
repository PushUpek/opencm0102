#!/usr/bin/env python3
"""Build an explicitly SYNTHETIC recovery integration fixture from two captures.

This never recreates a historical live state. It tests the connected code with
raw recovery records measured later, preserving both sources and their hashes.
"""
import argparse
import json
import shutil
import struct
from run import ROOT, digest


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('match_label')
    parser.add_argument('recovery_label')
    parser.add_argument('output_label')
    args = parser.parse_args()
    assert all(label.replace('-', '').isalnum() for label in vars(args).values())
    source, recovery, output = [ROOT/'build'/label for label in vars(args).values()]
    assert output not in (source, recovery)
    first = json.loads(source.with_suffix('.input.json').read_text())
    later = json.loads(recovery.with_suffix('.input.json').read_text())
    originals = {r['label']:r for r in first['records']}
    captured = {r['label']:r for r in later['records']}
    assert {'recovery-manager','recovery-statics','injury-rows-0'} <= captured.keys()
    for label, row in originals.items():
        if not label.startswith('staff-'):
            continue
        other = captured[label]
        raw, late_raw = bytes.fromhex(row['hex']), bytes.fromhex(other['hex'])
        assert row['address'] == other['address'] and raw[:4] == late_raw[:4]
        assert raw[0x61:0x65] == late_raw[0x61:0x65], 'recovery-info pointer changed'
        pointer = struct.unpack_from('<I', raw, 0x61)[0]
        if pointer:
            assert captured['recovery-info-'+label[6:]]['address'] == pointer
    extra = [r for r in later['records'] if r['label'].startswith(('recovery-', 'injury-'))]
    assert not originals.keys() & {r['label'] for r in extra}
    first['records'] += extra
    first['provenance'] = dict(kind='synthetic composite', match_source=source.name,
        recovery_source=recovery.name,
        sources_sha256={label:digest(path.with_suffix('.input.json')) for label,path in
                        [(source.name,source),(recovery.name,recovery)]},
        limitation='Different measurement times; no live equality claim for the composite state.')
    output.with_suffix('.input.json').write_text(json.dumps(first,separators=(',',':'))+'\n')
    for suffix in ['.jsonl','.table.bin','.identity.json']:
        shutil.copyfile(source.with_suffix(suffix),output.with_suffix(suffix))
    output.with_suffix('.cleanup.json').write_text(json.dumps(dict(synthetic_composite=True,
        sources_sha256={label:digest(path.with_suffix('.cleanup.json')) for label,path in
                        [(source.name,source),(recovery.name,recovery)]}),indent=2)+'\n')
    print(output.with_suffix('.input.json'))


if __name__ == '__main__':
    main()
