#!/usr/bin/env python3
"""Verify geometry table bits and exhaust valid pitch-coordinate pairs against x86."""
import json
import struct
import subprocess
from datetime import datetime, timezone
from run import ROOT, TARGET, CC, ODIN, WINE, digest, run


def main():
    original = ROOT / 'game/cm0102.exe'
    assert digest(original) == TARGET
    raw = original.read_bytes()
    pe = struct.unpack_from('<I', raw, 0x3c)[0]
    sections = struct.unpack_from('<H', raw, pe+6)[0]
    header_size = struct.unpack_from('<H', raw, pe+20)[0]
    table_rva = 0xa15e44-0x400000
    table = None
    for i in range(sections):
        off = pe+24+header_size+i*40
        _, rva, size, file_offset = struct.unpack_from('<4I', raw, off+8)
        if rva <= table_rva and table_rva+432 <= rva+size:
            offset = file_offset+table_rva-rva
            table = raw[offset:offset+432]
            assert raw[offset+432:offset+448] == b'CM3_MATCH_ENGINE'
    assert table is not None
    manifest = ROOT / 'research/structures/pitch-distance-table.json'
    entries = json.loads(manifest.read_text())
    assert list(struct.unpack('<108I', table)) == [int(v, 16) for v in entries['float32_bits']]
    output = ROOT / 'build/pitch-distance-original.bin'
    run([CC, '-O2', '-Wl,--image-base,0x10000000', 'tools/penalty_oracle/pitch_distance.c', '-o', 'build/pitch_distance_oracle.exe'])
    run([ODIN, 'build', 'tools/check_pitch_distance', '-o:speed', '-out:build/check_pitch_distance'])
    _, log = run([WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui',
                  str(ROOT/'build/pitch_distance_oracle.exe'), str(original), 'Z:'+str(output).replace('/', '\\')])
    assert 'geometry calls=34992' in log
    command = [str(ROOT/'build/check_pitch_distance'), str(output)]
    text, _ = run(command)
    assert text.strip() == 'comparisons=34992 rejected=982 mismatches=0'
    mutated = ROOT / 'build/pitch-distance-mutated.bin'
    data = bytearray(output.read_bytes());data[0] ^= 1;mutated.write_bytes(data)
    bad = subprocess.run([command[0], str(mutated)], capture_output=True, text=True)
    assert bad.returncode == 3 and 'geometry mismatch' in bad.stderr
    assert digest(original) == TARGET
    sources = ['src/sim/geometry/distance.odin', 'tools/check_pitch_distance/main.odin',
               'tools/penalty_oracle/pitch_distance.c', 'tools/penalty_oracle/run_pitch_distance.py',
               'tools/penalty_oracle/main.c', 'tools/penalty_oracle/run.py',
               'research/structures/pitch-distance-table.json']
    report = {'date': datetime.now(timezone.utc).isoformat(), 'target_sha256': TARGET,
              'original_function': '0x006F09B0', 'table_address': '0x00A15E44',
              'table_entries': 108, 'domain': {'x': [0, 8], 'y': [0, 11]},
              'coordinate_pairs': 11664, 'x87_control_words': ['0x007F', '0x027F', '0x037F'],
              'comparisons': 34992, 'mismatches': 0, 'port_invalid_inputs_rejected': 982,
              'single_bit_mutation_detected': True, 'output_sha256': digest(output),
              'sources_sha256': {p: digest(ROOT/p) for p in sources},
              'limitations': ['Private PE execution; no live game or event-chain trace',
                              'Port restricts coordinates to pitch domain; original has unchecked memory reads outside it',
                              'Invalid inputs tested only against port rejection, never executed in original',
                              'Only original absolute table operand relocated; common loader also patches unused penalty fragment in private memory']}
    (ROOT/'research/experiments/pitch-distance-result.json').write_text(json.dumps(report, indent=2)+'\n')
    print(text.strip())


if __name__ == '__main__':
    main()
