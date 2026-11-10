#!/usr/bin/env python3
"""Differential check of the mutable-arena refresh adapter, with private x86."""
import argparse
import copy
import json
import struct
import sys
from datetime import datetime, timezone
from run import ROOT, TARGET, CC, WINE, digest, run
from replay_refresh_caller import STRIDE as VALUE_STRIDE

RECORD_SIZE = 446
ODIN_STRIDE = RECORD_SIZE+2+12
NATIVE_STRIDE = VALUE_STRIDE+RECORD_SIZE+2
POINTER_FIELDS = [0x69, 0x6d, 0x19e, 0x1a6, 0x1aa, 0x1ae, 0x1b2, 0x1b6]


def patch_regions(regions, address, data):
    covered = set()
    for base, region in regions:
        start, end = max(address, base), min(address+len(data), base+len(region))
        if start < end:
            region[start-base:end-base] = data[start-address:end-address]
            covered.update(range(start, end))
    assert len(covered) == len(data), ('missing mutation target', hex(address))


def pack_regions(path, base, indices, regions):
    payload = bytearray(struct.pack('<25I', 0x314d434c, len(regions), base, *indices))
    memory = {}
    for address, data in regions:
        for offset, value in enumerate(data):
            assert memory.setdefault(address+offset, value) == value, ('conflicting snapshot', hex(address+offset))
        payload.extend(struct.pack('<2I', address, len(data)))
        payload.extend(data)
    path.write_bytes(payload)


def compare(actual, native, original_prefix, arena, indices):
    count = len(indices)*6
    assert len(actual) == count*ODIN_STRIDE and len(native) == count*NATIVE_STRIDE
    mismatches = []
    for case in range(count):
        index = indices[case//6]
        player = 0x4796+index*RECORD_SIZE
        expected = bytearray(native[case*NATIVE_STRIDE+VALUE_STRIDE:(case+1)*NATIVE_STRIDE])
        for offset in POINTER_FIELDS:
            assert expected[offset:offset+4] == original_prefix[player+offset:player+offset+4], ('native changed pointer', index, hex(offset))
            expected[offset:offset+4] = arena[player+offset:player+offset+4]
        # The same original run already includes its terminal shared RNG.
        expected.extend(native[case*NATIVE_STRIDE+VALUE_STRIDE-12:case*NATIVE_STRIDE+VALUE_STRIDE])
        observed = actual[case*ODIN_STRIDE:(case+1)*ODIN_STRIDE]
        for offset, (value, wanted) in enumerate(zip(observed, expected)):
            if value != wanted:
                mismatches.append(dict(player=index, precision=[24, 53, 64][case%6//2], update=bool(case%2),
                                       offset=hex(offset), odin=value, original=wanted))
    return count*ODIN_STRIDE, mismatches


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('label')
    args = parser.parse_args()
    assert args.label.replace('-', '').isalnum()
    stem = ROOT/'build'/args.label
    original = ROOT/'game/cm0102.exe'
    assert digest(original) == TARGET
    source = json.loads(stem.with_suffix('.input.json').read_text())
    snapshot = json.loads(stem.with_suffix('.refresh-input.json').read_text())
    indices = [case['index'] for case in snapshot['bundle']['cases']]
    assert len(indices) == len(set(indices)) == 22
    options = ['--prefix-only'] if not stem.with_suffix('.output.json').exists() else []
    run([sys.executable, 'tools/runtime_probe/prepare_loop_entry_replay.py', args.label, '--live-series']+options)
    corpus = stem.with_suffix('.corpus.bin').read_bytes()
    assert struct.unpack_from('<3I', corpus) == (0x31504d43 if options else 0x504c4d43, 1, 1048576)
    baseline_arena = corpus[48:48+1048576]
    support, = struct.unpack_from('<I', baseline_arena, 0xFF324)
    context_path = stem.with_suffix(f'.loop-refresh-v{support}.json' if support >= 111 else '.loop-refresh.json')
    match = sorted((row for row in source['records'] if row['label'].startswith('match-')), key=lambda r:r['address'])
    prefix = b''.join(bytes.fromhex(row['hex']) for row in match)
    assert len(prefix) == 65536
    base = source['entry']['match']
    regions = [(r['address'], bytearray.fromhex(r['hex'])) for r in match+[r for group in snapshot['groups'] for r in group]]
    checker = ROOT/'build/check-loop-refresh'
    run(['/opt/homebrew/bin/odin', 'build', 'tools/check_loop_refresh', '-o:speed', '-out:'+str(checker),
         '-extra-linker-flags:-Wl,-stack_size,0x4000000'])
    executable = ROOT/'build/loop_refresh_arena_original.exe'
    run([CC, '-O2', '-DCM_LIVE_REPLAY', '-DCM_LOOP_REFRESH_REPLAY', '-Wl,--image-base,0x10000000',
         'tools/penalty_oracle/refresh_caller.c', '-o', str(executable)])
    windows = lambda path:'Z:'+str(path).replace('/', '\\')
    results = []
    for variant in ['held-entry', 'changed-state']:
        local_regions = copy.deepcopy(regions)
        local_prefix = bytearray(prefix)
        arena = bytearray(baseline_arena)
        if variant == 'changed-state':
            for index in indices:
                at = 0x4796+index*RECORD_SIZE
                edits = [(0x17, bytes([max(1, local_prefix[at+0x17]-2)])),
                         (0x118, bytes([(local_prefix[at+0x118]+1)&255])),
                         (0x19, bytes([(local_prefix[at+0x19]+1)%11])),
                         (0x4d, struct.pack('<f', 2500+index*4))]
                for offset, data in edits:
                    local_prefix[at+offset:at+offset+len(data)] = data
                    arena[at+offset:at+offset+len(data)] = data
                    patch_regions(local_regions, base+at+offset, data)
                auxiliary, = struct.unpack_from('<I', prefix, at+0x6d)
                normalized, = struct.unpack_from('<I', arena, at+0x6d)
                for offset in [0x12, 0x23]:
                    value = (arena[normalized-0x20000000+offset]+1)%20
                    arena[normalized-0x20000000+offset] = value
                    patch_regions(local_regions, auxiliary+offset, bytes([value]))
            for team in range(2):
                value = bytes([(arena[0xaf+team]+1)&255])
                arena[0xaf+team] = value[0];local_prefix[0xaf+team] = value[0]
                patch_regions(local_regions, base+0xaf+team, value)
            random = snapshot['bundle']['random']
            for address, value in [(0xad6c30, random['crt'] ^ 0x12345678),
                                   (0xde1f5c, (random['bias']+37)%32768),
                                   (0xde1f60, 0xaa2454+4*((random['index']+13)%51000))]:
                patch_regions(local_regions, address, struct.pack('<I', value))
        variant_stem = ROOT/'build'/(args.label+'-adapter-'+variant)
        pack, corpus_path = variant_stem.with_suffix('.pack.bin'), variant_stem.with_suffix('.corpus.bin')
        pack_regions(pack, base, indices, local_regions)
        corpus_path.write_bytes(corpus[:48]+arena+corpus[48+1048576:])
        odin_path, native_path, repeat_path = [variant_stem.with_suffix(s) for s in ['.odin.bin', '.native.bin', '.repeat.bin']]
        run([str(checker), str(context_path), str(corpus_path), str(odin_path)]+(['--advanced-rng', str(stem.with_suffix('.corpus.bin'))] if variant == 'changed-state' else []))
        command = [WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui', str(executable), windows(original), windows(pack)]
        run(command+[windows(native_path)]);run(command+[windows(repeat_path)])
        assert native_path.read_bytes() == repeat_path.read_bytes()
        comparisons, mismatches = compare(odin_path.read_bytes(), native_path.read_bytes(), local_prefix, arena, indices)
        mutation = bytearray(odin_path.read_bytes());mutation[0] ^= 1
        _, mutation_errors = compare(mutation, native_path.read_bytes(), local_prefix, arena, indices)
        assert len(mutation_errors) == len(mismatches)+1
        results.append(dict(variant=variant, calls=132, byte_comparisons=comparisons, mismatches=len(mismatches),
                            first_mismatches=mismatches[:20], native_repeat_identical=True, mutation_detected=True,
                            pack_sha256=digest(pack), odin_sha256=digest(odin_path), native_sha256=digest(native_path)))
        print(variant, comparisons, 'comparisons', len(mismatches), 'mismatches')
    assert digest(original) == TARGET
    paths = ['src/sim/match/loop_refresh.odin', 'src/legacy/match/refresh_bundle.odin',
             'tools/check_loop_refresh/main.odin', 'tools/runtime_probe/check_loop_refresh.py',
             'tools/runtime_probe/prepare_loop_refresh_context.py', 'tools/penalty_oracle/live_refresh_fixture.h',
             'tools/penalty_oracle/refresh_caller.c']
    report = dict(date=datetime.now(timezone.utc).isoformat(), target_sha256=TARGET,
                  input_sha256=digest(stem.with_suffix('.input.json')), context_sha256=digest(context_path),
                  sources_sha256={p:digest(ROOT/p) for p in paths}, results=results,
                  stale_identity_rejected=True, wrong_entry_rejected=True, outside_arena_writes=0,
                  scope='Private native replay of mutable-arena refresh. Changed-state is synthetic; this does not establish a complete live G2 match.')
    (ROOT/'research/experiments'/(args.label+'-adapter-check.json')).write_text(json.dumps(report, indent=2)+'\n')
    if any(r['mismatches'] for r in results):raise SystemExit(3)


if __name__ == '__main__':
    main()
