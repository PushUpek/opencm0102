#!/usr/bin/env python3
"""Compare the consumed 00712EAF bound against the original x86 CRT."""
import json
import random
import struct

from run import CC, ODIN, ROOT, TARGET, WINE, digest, run


def cases():
    rng = random.Random(0x712eaf)
    bases = [0, 0x410bf0a4]
    bases.extend(0x410bf0a4+i for i in range(-128, 129))
    for label in 'cd':
        path = ROOT / f'build/gates-live-20261105{label}.input.json'
        records = {row['label']: row for row in json.loads(path.read_text())['records']}
        arena = b''.join(bytes.fromhex(records[f'match-{at}']['hex']) for at in range(0, 65536, 4096))
        for player in range(40):
            value, = struct.unpack_from('<I', arena, 0x4796 + player*446 + 0x95)
            if 0x2f800000 <= value <= 0x42000000:
                bases.append(value)
    bases.extend(struct.unpack('<I', struct.pack('<f', i/2))[0] for i in range(65))
    bases.extend(rng.randrange(0x3d800000, 0x42000000) for _ in range(30000))
    bases.extend(0x3f800000+i for i in range(-32, 33))
    for base in bases:
        bonus, delta = 3*rng.randrange(-32768, 32768), rng.randrange(-900000, 900000)
        for flag in (0, 1):
            yield struct.pack('<Iiii', base, bonus, delta, flag)


def main():
    original = ROOT/'game/cm0102.exe'
    assert digest(original) == TARGET
    build = ROOT/'build/skill-cube-oracle'
    build.mkdir(parents=True, exist_ok=True)
    inputs = build/'cases.bin'
    inputs.write_bytes(b''.join(cases()))
    source = 'tools/penalty_oracle/dispatch_skill_cube.c'
    checker = 'tools/check_dispatch_skill_cube'
    exe = build/'native.exe'
    run([CC, '-O2', '-Wall', '-Wextra', '-Werror', '-Wno-misleading-indentation',
         '-Wl,--image-base,0x10000000', source, '-o', str(exe)])
    win = lambda path: 'Z:' + str(path).replace('/', '\\')
    first, second = build/'native.bin', build/'repeat.bin'
    for output in (first, second):
        run([WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui',
             str(exe), win(original), win(inputs), win(output)])
    raw = first.read_bytes()
    assert raw == second.read_bytes()
    second.unlink()
    assert b''.join(raw[i:i+16] for i in range(0, len(raw), 20)) == inputs.read_bytes()
    port = build/'check'
    run([ODIN, 'build', checker, '-out:'+str(port)])
    stdout, _ = run([str(port), str(first)])
    checked, rejected, mismatches = (int(field.split('=')[1]) for field in stdout.split())
    assert checked and checked+rejected == len(raw)//20 and mismatches == 0
    assert digest(original) == TARGET
    sources = [source, checker+'/main.odin', 'tools/penalty_oracle/run_dispatch_skill_cube.py',
               'tools/penalty_oracle/main.c', 'src/sim/numeric/dispatch_skill_cube.odin',
               'src/sim/numeric/shot_binary.odin']
    result = dict(target_sha256=TARGET, precision=53, math_flags=[0, 1], compared=checked,
                  rejected=rejected, mismatches=mismatches, repeat_identical=True,
                  native_sha256=digest(first), inputs_sha256=digest(inputs),
                  sources_sha256={p:digest(ROOT/p) for p in sources})
    path = ROOT/'research/experiments/dispatch-skill-cube-2026-11-05.json'
    path.write_text(json.dumps(result, indent=2)+'\n')
    print(stdout)


if __name__ == '__main__':
    main()
