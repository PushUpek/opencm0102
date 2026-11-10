#!/usr/bin/env python3
"""Compare original interception roll scaling with the exact x87 numeric port."""
import json
import subprocess
from datetime import datetime, timezone
from run import ROOT, TARGET, CC, WINE, run, digest


def main():
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    exe = ROOT/'build/reception_success_ratio_original.exe'
    run([CC, '-O0', '-Wall', '-Wextra', '-Werror', '-Wno-unused-function',
         '-Wno-misleading-indentation', '-Wl,--image-base,0x10000000',
         'tools/penalty_oracle/reception_success_ratio.c', '-o', str(exe)])
    original = ROOT/'build/g2-reception-success-ratio-original.bin'
    repeat = ROOT/'build/g2-reception-success-ratio-repeat.bin'
    win = lambda path: 'Z:' + str(path).replace('/', '\\')
    for output in [original, repeat]:
        run([WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui', str(exe),
             win(ROOT/'game/cm0102.exe'), win(output)])
    assert original.read_bytes() == repeat.read_bytes()
    checker = ROOT/'build/g2-check-reception-success-ratio'
    run(['/opt/homebrew/bin/odin', 'build', 'tools/check_reception_success_ratio', '-o:speed',
         '-out:'+str(checker)])
    output, _ = run([str(checker), str(original)])
    assert 'cases=196608 mismatches=0' in output
    raw = bytearray(original.read_bytes());raw[12+12] ^= 1
    bad = ROOT/'build/g2-reception-success-ratio-mutated.bin';bad.write_bytes(raw)
    rejected = subprocess.run([str(checker), str(bad)], cwd=ROOT, capture_output=True, text=True)
    assert rejected.returncode == 3 and 'reception ratio mismatch' in rejected.stderr
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    sources = ['tools/penalty_oracle/reception_success_ratio.c',
               'tools/penalty_oracle/run_reception_success_ratio.py', 'tools/penalty_oracle/main.c',
               'tools/check_reception_success_ratio/main.odin',
               'src/sim/numeric/reception_success_ratio.odin', 'src/sim/numeric/shot_binary.odin',
               'src/sim/numeric/action_injury_risk.odin', 'src/sim/match/loop_receive_finish.odin']
    report = dict(date=datetime.now(timezone.utc).isoformat(), target_sha256=TARGET,
                  original_range=['006F93F8', '006F9427'], cases=196608, mismatches=0,
                  precision=[24,53,64], successes_range=[0,255], attempts_range=[0,255], repeat_identical=True,
                  single_bit_mutation_detected=True, write_footprint='scratch stack only',
                  checker_stdout=output, corpus_sha256=digest(original), oracle_sha256=digest(exe),
                  sources_sha256={name:digest(ROOT/name) for name in sources},
                  scope='Original unsigned-byte success ratio, x87 division and f32 store. Exhaustive byte pairs, including no attempts, PC24/53/64; player footprint and CW/TOP preserved. No commentary or full-match acceptance.')
    (ROOT/'research/experiments/reception-success-ratio-2026-11-08.json').write_text(json.dumps(report,indent=2)+'\n')
    print(output.strip())


if __name__ == '__main__':
    main()
