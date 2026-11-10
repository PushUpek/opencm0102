#!/usr/bin/env python3
"""Compare original interception roll scaling with the exact x87 numeric port."""
import json
import subprocess
from datetime import datetime, timezone
from run import ROOT, TARGET, CC, WINE, run, digest


def main():
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    exe = ROOT/'build/shot_outcome_intensity_original.exe'
    run([CC, '-O0', '-Wall', '-Wextra', '-Werror', '-Wno-unused-function',
         '-Wno-unused-parameter', '-Wno-misleading-indentation', '-Wl,--image-base,0x10000000',
         'tools/penalty_oracle/shot_outcome_intensity.c', '-o', str(exe)])
    original = ROOT/'build/g2-shot-outcome-intensity-original.bin'
    repeat = ROOT/'build/g2-shot-outcome-intensity-repeat.bin'
    win = lambda path: 'Z:' + str(path).replace('/', '\\')
    for output in [original, repeat]:
        run([WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui', str(exe),
             win(ROOT/'game/cm0102.exe'), win(output)])
    assert original.read_bytes() == repeat.read_bytes()
    checker = ROOT/'build/g2-check-shot-outcome-intensity'
    run(['/opt/homebrew/bin/odin', 'build', 'tools/check_shot_outcome_intensity', '-o:speed',
         '-out:'+str(checker)])
    output, _ = run([str(checker), str(original)])
    assert 'cases=24576 mismatches=0' in output
    raw = bytearray(original.read_bytes());raw[12+28] ^= 1
    bad = ROOT/'build/g2-shot-outcome-intensity-mutated.bin';bad.write_bytes(raw)
    rejected = subprocess.run([str(checker), str(bad)], cwd=ROOT, capture_output=True, text=True)
    assert rejected.returncode == 3 and 'shot intensity mismatch' in rejected.stderr
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    sources = ['tools/penalty_oracle/shot_outcome_intensity.c',
               'tools/penalty_oracle/run_shot_outcome_intensity.py', 'tools/penalty_oracle/main.c',
               'tools/check_shot_outcome_intensity/main.odin',
               'src/sim/numeric/shot_outcome_intensity.odin', 'src/sim/numeric/shot_binary.odin',
               'src/sim/match/loop_shot_outcome_commentary.odin']
    report = dict(date=datetime.now(timezone.utc).isoformat(), target_sha256=TARGET,
                  original_range=['00703FF7', '007040B5'], cases=24576, mismatches=0,
                  precision=[24,53,64], actions=256, input_patterns=32, repeat_identical=True,
                  single_bit_mutation_detected=True, write_footprint='match+4786 only; full match/player footprint checked',
                  checker_stdout=output, corpus_sha256=digest(original), oracle_sha256=digest(exe),
                  sources_sha256={name:digest(ROOT/name) for name in sources},
                  scope='Original signed margin, action jump tables, constants, x87 operations and ftol. All action bytes, signed input patterns, both keeper flags and wrapping accumulator, PC24/53/64. No commentary or full match acceptance.')
    (ROOT/'research/experiments/shot-outcome-intensity-2026-11-08.json').write_text(json.dumps(report,indent=2)+'\n')
    print(output.strip())


if __name__ == '__main__':
    main()
