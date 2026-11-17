#!/usr/bin/env python3
"""Verify formation packet coverage and its binding to the same held root."""
import argparse
import json
import struct
from pathlib import Path
from run import ROOT, digest


def packet(stem, stage):
    source = stem.with_suffix('.' + stage + '.json')
    outer = json.loads(source.read_text())
    metadata = outer['formation_context']
    path = stem.with_suffix('.formation-' + stage + '.json')
    assert metadata['file'] == path.name and metadata['sha256'] == digest(path)
    raw = json.loads(path.read_text())
    assert raw['format'] == 'cm-coach-formation-v1'
    assert raw['held_entry'] == metadata['held_entry'] == outer['entry']
    assert metadata['repeated_records_equal'] is True
    assert raw['template_bytes'] == 6371 and raw['statistics_bytes'] == 40
    rows = raw['records']
    assert len({r['label'] for r in rows}) == len(rows)
    for row in rows:
        assert len(bytes.fromhex(row['hex'])) == row['size']
    assert rows[0]['label'] == 'formation-manager-root'
    assert rows[0]['address'] == 0xde1d08 and rows[0]['size'] == 4
    manager = struct.unpack('<I', bytes.fromhex(rows[0]['hex']))[0]
    assert rows[1]['label'] == 'formation-manager'
    assert rows[1]['address'] == manager and rows[1]['size'] == 0x605
    header = bytes.fromhex(rows[1]['hex'])
    u32 = lambda offset: struct.unpack_from('<I', header, offset)[0]
    default, custom = u32(0x5fd), u32(0x5f5)
    assert raw['counts'] == metadata['counts'] == dict(default=default, custom=custom)
    assert default <= 256 and custom <= 256 and 0 < default + custom <= 256
    spans = [('formation-statistics', u32(0), (default + custom) * 40),
             ('formation-default-bank', u32(0x5f9), default * 6371),
             ('formation-custom-bank', u32(0x5f1), custom * 6371)]
    cursor = 2
    blocks = {}
    for name, address, size in spans:
        pieces = []
        for offset in range(0, size, 4096):
            row = rows[cursor]
            cursor += 1
            assert (row['label'], row['address'], row['size']) == (
                name + '-' + str(offset), address + offset, min(4096, size - offset))
            pieces.append(bytes.fromhex(row['hex']))
        blocks[name] = b''.join(pieces)
    assert cursor == len(rows)
    stats = blocks['formation-statistics']
    ids = [struct.unpack_from('<h', stats, k * 40)[0] for k in range(default + custom)]
    assert all(0 <= k < default + custom for k in ids)
    banks = blocks['formation-default-bank'] + blocks['formation-custom-bank']
    assert len(banks) == (default + custom) * 6371
    return dict(stage=stage, held_entry=raw['held_entry'], counts=raw['counts'],
                records=len(rows), bytes=sum(r['size'] for r in rows),
                statistics_template_indices=ids, repeated_physical_reads=True,
                source_sha256=digest(source), packet_sha256=digest(path)), blocks


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('label')
    parser.add_argument('--input-only', action='store_true')
    args = parser.parse_args()
    assert args.label.replace('-', '').isalnum()
    stem = ROOT / 'build' / args.label
    before, blocks = packet(stem, 'input')
    report = dict(label=args.label, input=before,
                  script_sha256=digest(Path(__file__)),
                  scope='Offline raw coverage and same-held-root provenance only; no native helper answer or port equivalence. Mutable statistics remain local to this capture.')
    if not args.input_only:
        after, end = packet(stem, 'output')
        report['output'] = after
        assert before['counts'] == after['counts']
        report['changed_bytes_by_span'] = {
            key: sum(a != b for a, b in zip(value, end[key]))
            for key, value in blocks.items()}
        assert all(len(value) == len(end[key]) for key, value in blocks.items())
    suffix = '-coach-formation-input-audit.json' if args.input_only else '-coach-formation-audit.json'
    path = ROOT / 'research/experiments' / (args.label + suffix)
    path.write_text(json.dumps(report, indent=2) + '\n')
    print('formation packets verified:', args.label, before['counts'],
          report.get('changed_bytes_by_span', 'input only'))


if __name__ == '__main__':
    main()
