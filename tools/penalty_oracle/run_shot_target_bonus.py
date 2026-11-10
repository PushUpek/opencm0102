#!/usr/bin/env python3
"""Compare original shot target rating bonus with the exact x87 numeric port."""
import json
import subprocess
from datetime import datetime, timezone
from run import ROOT, TARGET, CC, WINE, run, digest


def main():
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    exe = ROOT/'build/shot_target_bonus_original.exe'
    run([CC, '-O0', '-Wall', '-Wextra', '-Werror', '-Wno-unused-function',
         '-Wno-misleading-indentation', '-Wl,--image-base,0x10000000',
         'tools/penalty_oracle/shot_target_bonus.c', '-o', str(exe)])
    original = ROOT/'build/g2-shot-target-bonus-original.bin'
    repeat = ROOT/'build/g2-shot-target-bonus-repeat.bin'
    win = lambda path: 'Z:' + str(path).replace('/', '\\')
    for output in [original, repeat]:
        run([WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui', str(exe),
             win(ROOT/'game/cm0102.exe'), win(output)])
    assert original.read_bytes() == repeat.read_bytes()
    checker = ROOT/'build/g2-check-shot-target-bonus'
    run(['/opt/homebrew/bin/odin', 'build', 'tools/check_shot_target_bonus', '-o:speed',
         '-out:'+str(checker)])
    output, _ = run([str(checker), str(original)])
    assert 'cases=196608 target_bonus=true mismatches=0' in output
    raw = bytearray(original.read_bytes());raw[12+16] ^= 1
    bad = ROOT/'build/g2-shot-target-bonus-mutated.bin';bad.write_bytes(raw)
    rejected = subprocess.run([str(checker), str(bad)], cwd=ROOT, capture_output=True, text=True)
    assert rejected.returncode == 3 and 'shot target bonus mismatch' in rejected.stderr
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    sources = ['tools/penalty_oracle/shot_target_bonus.c',
               'tools/penalty_oracle/run_shot_target_bonus.py', 'tools/penalty_oracle/main.c',
               'tools/check_shot_target_bonus/main.odin',
               'src/sim/numeric/shot_target_bonus.odin', 'src/sim/match/loop_shot_outcome_prefix.odin', 'src/sim/match/loop_shot_goal_line.odin']
    report = dict(date=datetime.now(timezone.utc).isoformat(), target_sha256=TARGET,
                  original_range=['00703C88', '00703CE6'], cases=196608, mismatches=0,
                  precision=[24,53,64], initial_rating_words=[0,65535], repeat_identical=True,
                  single_bit_mutation_detected=True, write_footprint='player +0B byte and +35 word only',
                  checker_stdout=output, corpus_sha256=digest(original), oracle_sha256=digest(exe),
                  sources_sha256={name:digest(ROOT/name) for name in sources},
                  scope='Original on-target counter and bonus block, including the original FTOL. All initial rating words, cycling results 1/14/15 and action bytes including penalty 51, PC24/53/64, word/byte wrapping, full player footprint and CW/TOP. No complete match acceptance.')
    (ROOT/'research/experiments/shot-target-bonus-2026-11-08.json').write_text(json.dumps(report,indent=2)+'\n')
    print(output.strip())


if __name__ == '__main__':
    main()
