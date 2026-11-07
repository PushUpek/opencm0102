#!/usr/bin/env python3
"""Read the immutable commentary definitions from the isolated CM process and
attach them to an already captured choice context.

Only the static definition table (0xB68788, 677 rows) and the static weight
rows are read. The mutable queue is not touched: the replay takes it from the
captured arena. This is the same class of immutable input as the formatter
context and is allowed after the match has ended.
"""
import argparse
import json
import struct
from capture_session import Reader
from capture_match import isolated_paths
from run import ROOT, WINE, CC, TARGET, digest, run

DEFS = 0xB68788
COUNT = 677
SIZE = 18
PLAN = 272


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('label')
    parser.add_argument('--bottle', default='cm-analysis')
    args = parser.parse_args()
    probe_exe = ROOT / 'build/runtime_probe.exe'
    if not probe_exe.exists():
        run([CC, '-O2', '-Wall', '-Wextra', '-Werror', 'tools/runtime_probe/main.c', '-lpsapi', '-o', str(probe_exe)])
    reader_exe = ROOT / 'build/read_records.exe'
    if not reader_exe.exists():
        run([CC, '-O2', 'tools/runtime_probe/read_records.c', '-o', str(reader_exe)])
    wine = [WINE, '--bottle', args.bottle, '--no-update', '--no-gui']
    probe = json.loads(run(wine + [str(probe_exe)]))
    assert isolated_paths(probe, args.bottle), 'process is not the isolated copy'
    reader = Reader(wine, probe['pid'])
    rows = reader.read([(f'def-{o}', DEFS + o, min(4096, COUNT * SIZE - o))
                        for o in range(0, COUNT * SIZE, 4096)])
    data = b''.join(bytes.fromhex(row['hex']) for row in rows)
    assert len(data) == COUNT * SIZE
    definitions, addresses = [], []
    for index in range(COUNT):
        d = data[index * SIZE:(index + 1) * SIZE]
        pointer, count, bound = struct.unpack_from('<Ihi', d, 8)
        assert 0 <= count <= 1024, (index, count)
        definitions.append(dict(kind=d[0], urgent=d[2] != 0, history=struct.unpack_from('<b', d, 4)[0],
                                clear=d[7] != 0, count=count, bound=bound, weights=[0] * 8))
        current = []
        if count > 1:
            assert pointer >= 0x10000, (index, hex(pointer))
            for j in range(count):
                address = pointer + j * PLAN
                current.append(address)
        addresses.append(current)
    plan = [(f'weight-{address}', address, 2) for row in addresses for address in row]
    values = {}
    for start in range(0, len(plan), 128):
        for row in reader.read(plan[start:start + 128]):
            values[row['address']] = struct.unpack('<h', bytes.fromhex(row['hex']))[0]
    weights = [[values[address] for address in row] for row in addresses]
    dictionary = dict(definitions=definitions, weights=weights)
    path = ROOT / 'build' / f'{args.label}.choice.json'
    context = json.loads(path.read_text())
    assert 'commentary' not in context, 'choice context already has commentary'
    context['commentary'] = dictionary
    context['commentary_present'] = True
    path.write_text(json.dumps(context, separators=(',', ':')) + '\n')
    print(f"commentary definitions={COUNT} weight_rows={len(values)} pid={probe['pid']} label={args.label}")


if __name__ == '__main__':
    main()
