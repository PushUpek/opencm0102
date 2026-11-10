#!/usr/bin/env python3
"""Compare original shot keeper ratio and flag prefix with the exact x87 numeric port."""
import json
import subprocess
from datetime import datetime, timezone
from run import ROOT, TARGET, CC, WINE, run, digest


def main():
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    exe = ROOT/'build/shot_keeper_ratio_original.exe'
    run([CC, '-O0', '-Wall', '-Wextra', '-Werror', '-Wno-unused-function',
         '-Wno-misleading-indentation', '-Wl,--image-base,0x10000000',
         'tools/penalty_oracle/shot_keeper_ratio.c', '-o', str(exe)])
    original = ROOT/'build/g2-shot-keeper-ratio-original.bin'
    repeat = ROOT/'build/g2-shot-keeper-ratio-repeat.bin'
    win = lambda path: 'Z:' + str(path).replace('/', '\\')
    for output in [original, repeat]:
        run([WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui', str(exe),
             win(ROOT/'game/cm0102.exe'), win(output)])
    assert original.read_bytes() == repeat.read_bytes()
    checker = ROOT/'build/g2-check-shot-keeper-ratio'
    run(['/opt/homebrew/bin/odin', 'build', 'tools/check_shot_keeper_ratio', '-o:speed',
         '-out:'+str(checker)])
    output, _ = run([str(checker), str(original)])
    assert 'cases=197088 ratio_and_flags=true mismatches=0' in output
    raw = bytearray(original.read_bytes());raw[12+24] ^= 1
    bad = ROOT/'build/g2-shot-keeper-ratio-mutated.bin';bad.write_bytes(raw)
    rejected = subprocess.run([str(checker), str(bad)], cwd=ROOT, capture_output=True, text=True)
    assert rejected.returncode == 3 and 'shot keeper mismatch' in rejected.stderr
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    sources = ['tools/penalty_oracle/shot_keeper_ratio.c',
               'tools/penalty_oracle/run_shot_keeper_ratio.py', 'tools/penalty_oracle/main.c',
               'tools/check_shot_keeper_ratio/main.odin',
               'src/sim/numeric/shot_keeper_ratio.odin', 'src/sim/numeric/shot_binary.odin',
               'src/sim/numeric/action_injury_risk.odin', 'src/sim/match/loop_shot_keeper_outcome.odin', 'src/sim/match/loop_shot_outcome_commentary.odin']
    report = dict(date=datetime.now(timezone.utc).isoformat(), target_sha256=TARGET,
                  original_range=['00706CBA', '00706D2C'], cases=197088, mismatches=0,
                  precision=[24,53,64], score_range=[-32768,32767], repeat_identical=True,
                  single_bit_mutation_detected=True, write_footprint='scratch stack only',
                  checker_stdout=output, corpus_sha256=digest(original), oracle_sha256=digest(exe),
                  sources_sha256={name:digest(ROOT/name) for name in sources},
                  scope='Original 00706CBA ratio, two f32 stores, conditional mode 2/8 boost for ratio <=68, and 0070241B flags. All signed shot words with varied keeper/context inputs plus explicit threshold pairs, PC24/53/64; player/match footprint and CW/TOP preserved. No commentary or full-match acceptance.')
    (ROOT/'research/experiments/shot-keeper-ratio-2026-11-08.json').write_text(json.dumps(report,indent=2)+'\n')
    print(output.strip())


if __name__ == '__main__':
    main()
