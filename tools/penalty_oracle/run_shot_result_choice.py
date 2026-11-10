#!/usr/bin/env python3
"""Compare original shot outcome classification with the exact x87 numeric port."""
import json
import subprocess
from datetime import datetime, timezone
from run import ROOT, TARGET, CC, WINE, run, digest


def main():
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    exe = ROOT/'build/shot_result_choice_original.exe'
    run([CC, '-O0', '-Wall', '-Wextra', '-Werror', '-Wno-unused-function',
         '-Wno-unused-parameter', '-Wno-misleading-indentation', '-Wl,--image-base,0x10000000',
         'tools/penalty_oracle/shot_result_choice.c', '-o', str(exe)])
    original = ROOT/'build/g2-shot-result-choice-original.bin'
    repeat = ROOT/'build/g2-shot-result-choice-repeat.bin'
    win = lambda path: 'Z:' + str(path).replace('/', '\\')
    for output in [original, repeat]:
        run([WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui', str(exe),
             win(ROOT/'game/cm0102.exe'), win(output)])
    assert original.read_bytes() == repeat.read_bytes()
    checker = ROOT/'build/g2-check-shot-result-choice'
    run(['/opt/homebrew/bin/odin', 'build', 'tools/check_shot_result_choice', '-o:speed',
         '-out:'+str(checker)])
    output, _ = run([str(checker), str(original)])
    assert 'cases=524288 mismatches=0' in output
    raw = bytearray(original.read_bytes());raw[12+16] ^= 1
    bad = ROOT/'build/g2-shot-result-choice-mutated.bin';bad.write_bytes(raw)
    rejected = subprocess.run([str(checker), str(bad)], cwd=ROOT, capture_output=True, text=True)
    assert rejected.returncode == 3 and 'shot choice mismatch' in rejected.stderr
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    sources = ['tools/penalty_oracle/shot_result_choice.c',
               'tools/penalty_oracle/run_shot_result_choice.py', 'tools/penalty_oracle/main.c',
               'tools/check_shot_result_choice/main.odin',
               'src/sim/numeric/shot_result_choice.odin', 'src/sim/match/loop_shot_outcome_prefix.odin',
               'src/sim/match/loop_dispatch_direct.odin', 'src/sim/match/loop_shot_goal_line.odin']
    report = dict(date=datetime.now(timezone.utc).isoformat(), target_sha256=TARGET,
                  original_range=['00703B25', '00703BEB'], cases=524288, mismatches=0,
                  score_range=[-32768,32767], thresholds=[120,240], styles=[False,True], controlled_draw_variants=2, repeat_identical=True,
                  single_bit_mutation_detected=True, write_footprint='scratch stack only',
                  checker_stdout=output, corpus_sha256=digest(original), oracle_sha256=digest(exe),
                  sources_sha256={name:digest(ROOT/name) for name in sources},
                  scope='Original classification instructions with a controlled RNG return provider. Exhaustive signed16 score, both native thresholds, both styles, zero and nonzero/ten returns. Checks requested bound and draw count. Not an oracle for RNG implementation, shot effects or full match acceptance.')
    (ROOT/'research/experiments/shot-result-choice-2026-11-08.json').write_text(json.dumps(report,indent=2)+'\n')
    print(output.strip())


if __name__ == '__main__':
    main()
