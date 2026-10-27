#!/usr/bin/env python3
"""Relocate explicitly typed captured pointers; retain every other raw byte."""
import argparse
import hashlib
import json
import struct
from pathlib import Path
from run import ROOT, digest


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('label')
    args = parser.parse_args()
    prefix = ROOT/'build'/args.label
    before = json.loads(prefix.with_suffix('.input.json').read_text())
    after = json.loads(prefix.with_suffix('.output.json').read_text())
    base = before['entry']['match']
    identity = json.loads(prefix.with_suffix('.identity.json').read_text())
    endpoint = identity.get('endpoint',0x5b57c0)
    assert after['entry']['match'] == base
    mapping = {base:0x20000000}
    locations = {}
    cursor = 0x14000
    for row in before['records']:
        if row['label'].startswith('match-'):continue
        address = row['address']
        if address not in locations:
            locations[address] = cursor;mapping[address] = 0x20000000+cursor;cursor += max(128,(row['size']+15)//16*16)
        assert cursor < 0xFF000
    fields = [0x4792,0x4761,0x4765,0x91DE,0xF56E,0xF572]+list(range(0x8EBC,0x8ECC,4))+list(range(0xF576,0xF5B2,4))
    # Retain legacy replay formats; the queued-action graph types the arrival pointer.
    if any(r['label']=='commentary-queue-0' for r in before['records']):fields += [0x477E,0x8F7A]
    if any(r['label']=='reception-official-context' for r in before['records']):fields += [0xF5B2,0xF5B6]
    fields += [0x8F7E+j*4 for j in range(40)]
    fields += [0x4796+j*446+off for j in range(40) for off in [0x69,0x6D,0x19E,0x1AA,0x1AE,0x1B2,0x1B6]]
    fields += [0x215E+cell*90+(side*11+j)*4 for cell in range(108) for side in range(2) for j in range(11)]

    def normalize(bundle):
        arena = bytearray(1048576)
        raw = b''.join(bytes.fromhex(row['hex']) for row in bundle['records'] if row['label'].startswith('match-'))
        assert len(raw) == 65536
        arena[:65536] = raw
        for row in bundle['records']:
            if not row['label'].startswith('match-'):
                at = locations[row['address']]
                arena[at:at+row['size']] = bytes.fromhex(row['hex'])
                if row['label'] == 'angles':
                    struct.pack_into('<II',arena,0xFF000,0x314B4E4C,0x20000000+at)
                elif row['label'] == 'meta':
                    for field in ([0x18,0x1c,0x20] if any(r["label"]=="commentary-competition-context" for r in before["records"]) else [0x1c,0x20]):
                        value = struct.unpack_from('<I',bytes.fromhex(row['hex']),field)[0]
                        struct.pack_into('<I',arena,at+field,mapping.get(value,value))
        for at in fields:
            value = struct.unpack_from('<I',raw,at)[0]
            if base <= value < base+65536:new = 0x20000000+value-base
            else:new = mapping.get(value,value)
            struct.pack_into('<I',arena,at,new)

        by_label = {r['label']:r for r in bundle['records']}
        if 'recovery-manager' in by_label:
            def pointer(label):
                return mapping[by_label[label]['address']] if label in by_label else 0
            struct.pack_into('<9I',arena,0xFF010,0x31564352,pointer('recovery-manager'),
                pointer('recovery-count'),pointer('recovery-current'),pointer('recovery-scratch'),
                pointer('injury-classes'),pointer('injury-rows-0'),
                struct.unpack_from('<I',bytes.fromhex(by_label['recovery-manager']['hex']),8)[0]+1,
                pointer('recovery-initialized'))
            struct.pack_into('<I',arena,0xFF034,pointer('recovery-statics'))
            for j in range(40):
                struct.pack_into('<I',arena,0xFF040+j*4,pointer(f'recovery-row-{j}'))
            for row in bundle['records']:
                label = row['label'];at = locations.get(row['address'])
                offsets = [0x61] if label.startswith('staff-') else [0] if label == 'recovery-manager-global' else [4] if label == 'recovery-manager' else []
                for field in offsets:
                    value = struct.unpack_from('<I',bytes.fromhex(row['hex']),field)[0]
                    struct.pack_into('<I',arena,at+field,mapping.get(value,value))
        return arena

    first, last = normalize(before), normalize(after)
    begin, end = before['entry'], after['entry']
    assert begin['argument']&255 == 1, 'scenario requires one original loop budget'
    def rng(entry):
        crt, pointer, bias = entry['state']
        delta = pointer-0xAA2454;assert delta%4 == 0 and 0 <= delta//4 < 51000
        return crt, delta//4, bias
    header = struct.pack('<III',0x504C4D43,1,1048576)
    checkpoint_caller=identity.get('checkpoint_caller',0)
    assert checkpoint_caller in (0,0x6FB512)
    # CW low16 is preserved; bit31 explicitly qualifies the repeated risk address.
    attempts=identity.get('loop_attempts',1);assert 1<=attempts<=55
    row_flags=begin['cw']|(0x80000000 if checkpoint_caller else 0)|((attempts-1)<<16)|(0x40000000 if identity.get("checkpoint_strong") else 0)
    row = struct.pack('<9I',0,row_flags,*rng(begin),*rng(end),endpoint)
    output = prefix.with_suffix('.corpus.bin');output.write_bytes(header+row+first+last)
    events = [json.loads(line) for line in prefix.with_suffix('.jsonl').read_text().splitlines()]
    draws = [e for e in events if e['event'] == 'rng']
    rng_bytes = bytearray(struct.pack('<I',len(draws)))
    for draw in draws:
        crt, pointer, bias = draw['state']
        pc = {0:24,2:53,3:64}[(draw['cw']>>8)&3]
        rng_bytes += struct.pack('<IIIiI',crt,(pointer-0xAA2454)//4,bias,draw['bound'],pc)
    prefix.with_suffix('.rng.bin').write_bytes(rng_bytes)
    manifest = dict(input_provenance=before.get('provenance',{'kind':'single held live entry'}),format='cm-loop-live-input-v1',label=args.label,entry=begin,exit=end,
        boundary=f'{endpoint:08X}',loop_attempts=attempts,completed_invocations=identity.get('completed_invocations',0),checkpoint_strong=bool(identity.get('checkpoint_strong')),checkpoint_caller=checkpoint_caller,source_sha256={str(prefix.with_suffix('.'+s).relative_to(ROOT)):digest(prefix.with_suffix('.'+s)) for s in ['input.json','output.json','jsonl','table.bin','identity.json','cleanup.json']},
        corpus_sha256=digest(output),rng_sha256=digest(prefix.with_suffix('.rng.bin')),ordered_rng_count=len(draws),pointer_fields=sorted(fields),external_locations=locations,
        limitation='See input_provenance: private execution is not a new live measurement. '+(str(identity.get('completed_invocations',int(endpoint==0)))+' complete root invocation(s); '+('normal return.' if endpoint==0 else 'final invocation stops at a boundary.')+' No 55-unit acceptance.'))
    (ROOT/f'research/experiments/{args.label}-scenario.json').write_text(json.dumps(manifest,indent=2)+'\n')
    print(output)


if __name__ == '__main__':main()
