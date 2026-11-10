#!/usr/bin/env python3
"""Compare original interception roll scaling with the exact x87 numeric port."""
import json
import subprocess
from datetime import datetime, timezone
from run import ROOT, TARGET, CC, WINE, run, digest


def main():
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    exe = ROOT/'build/shot_intercept_roll_original.exe'
    run([CC, '-O0', '-Wall', '-Wextra', '-Werror', '-Wno-unused-function',
         '-Wno-misleading-indentation', '-Wl,--image-base,0x10000000',
         'tools/penalty_oracle/shot_intercept_roll.c', '-o', str(exe)])
    original = ROOT/'build/g2-shot-intercept-roll-original.bin'
    repeat = ROOT/'build/g2-shot-intercept-roll-repeat.bin'
    win = lambda path: 'Z:' + str(path).replace('/', '\\')
    for output in [original, repeat]:
        run([WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui', str(exe),
             win(ROOT/'game/cm0102.exe'), win(output)])
    assert original.read_bytes() == repeat.read_bytes()
    checker = ROOT/'build/g2-check-shot-intercept-roll'
    run(['/opt/homebrew/bin/odin', 'build', 'tools/check_shot_intercept_roll', '-o:speed',
         '-out:'+str(checker)])
    output, _ = run([str(checker), str(original)])
    assert 'cases=207552 mismatches=0' in output
    raw = bytearray(original.read_bytes());raw[12+12] ^= 1
    bad = ROOT/'build/g2-shot-intercept-roll-mutated.bin';bad.write_bytes(raw)
    rejected = subprocess.run([str(checker), str(bad)], cwd=ROOT, capture_output=True, text=True)
    assert rejected.returncode == 3 and 'intercept roll mismatch' in rejected.stderr
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    sources = ['tools/penalty_oracle/shot_intercept_roll.c',
               'tools/penalty_oracle/run_shot_intercept_roll.py', 'tools/penalty_oracle/main.c',
               'tools/check_shot_intercept_roll/main.odin',
               'src/sim/numeric/shot_intercept_roll.odin', 'src/sim/numeric/shot_binary.odin',
               'src/sim/geometry/distance.odin', 'src/sim/match/loop_shot_goal_line.odin']
    report = dict(date=datetime.now(timezone.utc).isoformat(), target_sha256=TARGET,
                  original_range=['0070E062', '0070E0A3'], cases=207552, mismatches=0,
                  precision=[24,53,64], distance_table_entries=108, exhaustive_signed16_at='f32 1.41', repeat_identical=True,
                  single_bit_mutation_detected=True, write_footprint='scratch stack only',
                  checker_stdout=output, corpus_sha256=digest(original), oracle_sha256=digest(exe),
                  sources_sha256={name:digest(ROOT/name) for name in sources},
                  scope='Original numeric block and original ftol helper. All 108 pitch distances, all signed16 rolls at f32 1.41, signed narrowing and nonpositive divisor paths, PC24/53/64. No full interception or match acceptance.')
    (ROOT/'research/experiments/shot-intercept-roll-2026-11-08.json').write_text(json.dumps(report,indent=2)+'\n')
    print(output.strip())


if __name__ == '__main__':
    main()
