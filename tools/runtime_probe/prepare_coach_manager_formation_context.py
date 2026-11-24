#!/usr/bin/env python3
"""Opt-in157: append raw preferred-formation ID table from formation-manager."""
import argparse, hashlib, json, struct
from pathlib import Path
from run import ROOT, digest


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('label')
    a = p.parse_args()
    assert a.label.replace('-', '').isalnum()
    stem = ROOT / 'build' / a.label
    parent = ROOT / 'research/experiments' / (a.label + '-coach156-context.json')
    proof = json.loads(parent.read_text())
    for group in ['inputs_sha256', 'outputs_sha256']:
        for name, expected in proof[group].items():
            assert digest(ROOT / name) == expected
    source = stem.with_suffix('.coach156.corpus.bin')
    ctx_source = stem.with_suffix('.loop-refresh-v156.json')
    payload = source.read_bytes()
    arena = bytearray(payload[48:])
    assert len(arena) == 1048576 and struct.unpack_from('<I', arena, 0xFF324)[0] == 156
    entry = stem.with_suffix('.input.json')
    bundle = json.loads(entry.read_text())
    fmanifest = bundle['formation_context']
    fpacket = stem.with_suffix('.formation-input.json')
    assert fmanifest['file'] == fpacket.name and fmanifest['sha256'] == digest(fpacket)
    fdata = json.loads(fpacket.read_text())
    fmgr = next(r for r in fdata['records'] if r['label'] == 'formation-manager')
    raw_mgr = bytes.fromhex(fmgr['hex'])
    assert len(raw_mgr) >= 0x30
    pref_ids = struct.unpack_from('<10I', raw_mgr, 0x08)
    assert not any(arena[0xFF938:0xFF964])
    struct.pack_into('<I10I', arena, 0xFF938, 0x32424D46, *pref_ids)
    struct.pack_into('<I', arena, 0xFF324, 157)
    dest = stem.with_suffix('.coach157.corpus.bin')
    out = payload[:48] + arena
    assert not dest.exists() or dest.read_bytes() == out
    dest.write_bytes(out)
    ctx = json.loads(ctx_source.read_text())
    ctx['initial_arena_sha256'] = list(hashlib.sha256(arena).hexdigest().encode())
    ctx_dest = stem.with_suffix('.loop-refresh-v157.json')
    ctx_dest.write_text(json.dumps(ctx, separators=(',', ':')) + '\n')
    report = dict(
        label=a.label,
        capability=157,
        inputs_sha256={str(x.relative_to(ROOT)): digest(x) for x in [parent, source, ctx_source, fpacket, entry]},
        outputs_sha256={str(x.relative_to(ROOT)): digest(x) for x in [dest, ctx_dest]},
        script_sha256=digest(Path(__file__)),
        scope='Same-held raw preferred-formation ID table (10x u32 from formation-manager+0x08) appended at 0xFF938. Enables explicit-manager 006E0230 scoring when 70-byte restart-manager is present.',
    )
    (ROOT / 'research/experiments' / (a.label + '-coach157-context.json')).write_text(json.dumps(report, indent=2) + '\n')
    print('coach157 appended preferred-formation IDs')


if __name__ == '__main__':
    main()
