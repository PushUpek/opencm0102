#!/usr/bin/env python3
"""Compare the original interception margin block with the exact integer port."""
import json
import subprocess
from datetime import datetime, timezone
from run import ROOT, TARGET, CC, WINE, run, digest


def main():
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    exe = ROOT/'build/shot_intercept_margin_original.exe'
    run([CC, '-O0', '-Wall', '-Wextra', '-Werror', '-Wno-unused-function',
         '-Wno-misleading-indentation', '-Wl,--image-base,0x10000000',
         'tools/penalty_oracle/shot_intercept_margin.c', '-o', str(exe)])
    original = ROOT/'build/g2-shot-intercept-margin-original.bin'
    repeat = ROOT/'build/g2-shot-intercept-margin-repeat.bin'
    win = lambda path: 'Z:' + str(path).replace('/', '\\')
    for output in [original, repeat]:
        run([WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui', str(exe),
             win(ROOT/'game/cm0102.exe'), win(output)])
    assert original.read_bytes() == repeat.read_bytes()
    checker = ROOT/'build/g2-check-shot-intercept-margin'
    run(['/opt/homebrew/bin/odin', 'build', 'tools/check_shot_intercept_margin', '-o:speed',
         '-out:'+str(checker)])
    output, _ = run([str(checker), str(original)])
    assert 'cases=196608 shot_intercept_margin=true mismatches=0' in output
    raw = bytearray(original.read_bytes());raw[12+12] ^= 1
    bad = ROOT/'build/g2-shot-intercept-margin-mutated.bin';bad.write_bytes(raw)
    rejected = subprocess.run([str(checker), str(bad)], cwd=ROOT, capture_output=True, text=True)
    assert rejected.returncode == 3 and 'shot intercept margin mismatch' in rejected.stderr
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    sources = ['tools/penalty_oracle/shot_intercept_margin.c',
               'tools/penalty_oracle/run_shot_intercept_margin.py', 'tools/penalty_oracle/main.c',
               'tools/check_shot_intercept_margin/main.odin',
               'src/sim/numeric/shot_intercept_margin.odin', 'src/sim/match/loop_shot_goal_line.odin']
    report = dict(date=datetime.now(timezone.utc).isoformat(), target_sha256=TARGET,
                  original_range=['0070E2DB..0070E2F4'], cases=196608, mismatches=0,
                  precision=[24,53,64], score_words=[-32768,32767], scaled_roll_domain='varied signed32 including wrapping', repeat_identical=True,
                  single_bit_mutation_detected=True, write_footprint='registers and scratch stack only',
                  checker_stdout=output, corpus_sha256=digest(original), oracle_sha256=digest(exe),
                  sources_sha256={name:digest(ROOT/name) for name in sources},
                  scope='Original signed division and low-word interception margin. All signed score words, varied attempts and signed32 scaled rolls. The fake next local contains a distinct command value. PC24/53/64 CW/TOP, identical repeat and output-bit mutation. Not additional live match roots.')
    (ROOT/'research/experiments/shot-intercept-margin-2026-11-08.json').write_text(json.dumps(report,indent=2)+'\n')
    print(output.strip())


if __name__ == '__main__':
    main()
