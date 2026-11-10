#!/usr/bin/env python3
"""Compare original two keeper rating blocks with the exact x87 numeric port."""
import json
import subprocess
from datetime import datetime, timezone
from run import ROOT, TARGET, CC, WINE, run, digest


def main():
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    exe = ROOT/'build/shot_keeper_rating_original.exe'
    run([CC, '-O0', '-Wall', '-Wextra', '-Werror', '-Wno-unused-function',
         '-Wno-misleading-indentation', '-Wl,--image-base,0x10000000',
         'tools/penalty_oracle/shot_keeper_rating.c', '-o', str(exe)])
    original = ROOT/'build/g2-shot-keeper-rating-original.bin'
    repeat = ROOT/'build/g2-shot-keeper-rating-repeat.bin'
    win = lambda path: 'Z:' + str(path).replace('/', '\\')
    for output in [original, repeat]:
        run([WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui', str(exe),
             win(ROOT/'game/cm0102.exe'), win(output)])
    assert original.read_bytes() == repeat.read_bytes()
    checker = ROOT/'build/g2-check-shot-keeper-rating'
    run(['/opt/homebrew/bin/odin', 'build', 'tools/check_shot_keeper_rating', '-o:speed',
         '-out:'+str(checker)])
    output, _ = run([str(checker), str(original)])
    assert 'cases=196608 keeper_rating=true mismatches=0' in output
    raw = bytearray(original.read_bytes());raw[12+20] ^= 1
    bad = ROOT/'build/g2-shot-keeper-rating-mutated.bin';bad.write_bytes(raw)
    rejected = subprocess.run([str(checker), str(bad)], cwd=ROOT, capture_output=True, text=True)
    assert rejected.returncode == 3 and 'shot keeper rating mismatch' in rejected.stderr
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    sources = ['tools/penalty_oracle/shot_keeper_rating.c',
               'tools/penalty_oracle/run_shot_keeper_rating.py', 'tools/penalty_oracle/main.c',
               'tools/check_shot_keeper_rating/main.odin',
               'src/sim/numeric/shot_keeper_rating.odin', 'src/sim/match/loop_dispatch_direct.odin']
    report = dict(date=datetime.now(timezone.utc).isoformat(), target_sha256=TARGET,
                  original_range=['007008CF..00700919', '00700AB4..00700B88'], cases=196608, mismatches=0,
                  precision=[24,53,64], ability_words=[-32768,32767], repeat_identical=True,
                  single_bit_mutation_detected=True, write_footprint='scratch stack and controlled RNG recorder only',
                  checker_stdout=output, corpus_sha256=digest(original), oracle_sha256=digest(exe),
                  sources_sha256={name:digest(ROOT/name) for name in sources},
                  scope='Original rating boost with a controlled RNG and final rating arithmetic. All signed ability words, varied signed variance, valid endpoint/interior RNG results, PC24/53/64. Original FTOL calls and CW/TOP preserved. Not additional live match roots.')
    (ROOT/'research/experiments/shot-keeper-rating-2026-11-08.json').write_text(json.dumps(report,indent=2)+'\n')
    print(output.strip())


if __name__ == '__main__':
    main()
