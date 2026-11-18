#!/usr/bin/env python3
"""Opt-in136: forced shot routing and injury continuation on the same135 graph."""
import argparse, hashlib, json, struct
from pathlib import Path
from run import ROOT, digest


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('label')
    args = parser.parse_args()
    assert args.label.replace('-', '').isalnum()
    stem = ROOT/'build'/args.label
    parent = ROOT/'research/experiments'/(args.label+'-coach135-context.json')
    proof = json.loads(parent.read_text())
    for key in ['inputs_sha256', 'outputs_sha256']:
        for name, expected in proof[key].items():
            assert digest(ROOT/name) == expected
    source = stem.with_suffix('.coach135.corpus.bin')
    payload = source.read_bytes()
    arena = bytearray(payload[48:])
    assert len(arena) == 1048576 and struct.unpack_from('<I', arena, 0xff324)[0] == 135
    struct.pack_into('<I', arena, 0xff324, 136)
    output = stem.with_suffix('.coach136.corpus.bin')
    encoded = payload[:48]+arena
    assert not output.exists() or output.read_bytes() == encoded
    output.write_bytes(encoded)
    old = stem.with_suffix('.loop-refresh-v135.json')
    context = json.loads(old.read_text())
    context['initial_arena_sha256'] = list(hashlib.sha256(arena).hexdigest().encode())
    new = stem.with_suffix('.loop-refresh-v136.json')
    encoded = (json.dumps(context, separators=(',', ':'))+'\n').encode()
    assert not new.exists() or new.read_bytes() == encoded
    new.write_bytes(encoded)
    report = dict(label=args.label, capability=136,
                  metadata='Only135 to136: same raw graph. No chosen shot, injury decision, assignment, native rating or RNG result supplied. Severe injury supports ordinary period caps and removal without cached-captain replacement; other paths remain explicit.',
                  inputs_sha256={str(p.relative_to(ROOT)):digest(p) for p in [parent, source, old]},
                  outputs_sha256={str(p.relative_to(ROOT)):digest(p) for p in [output, new]},
                  script_sha256=digest(Path(__file__)))
    destination = ROOT/'research/experiments'/(args.label+'-coach136-context.json')
    encoded = json.dumps(report, indent=2)+'\n'
    assert not destination.exists() or destination.read_text() == encoded
    destination.write_text(encoded)
    print('coach136 same input graph')


if __name__ == '__main__':
    main()
