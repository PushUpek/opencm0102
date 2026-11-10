#!/usr/bin/env python3
"""Compare original reserve correction with the exact x87 numeric port."""
import json
import subprocess
from datetime import datetime, timezone
from run import ROOT, TARGET, CC, WINE, run, digest


def main():
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    exe = ROOT/'build/carrier_advantage_reserve_original.exe'
    run([CC, '-O0', '-Wall', '-Wextra', '-Werror', '-Wno-unused-function',
         '-Wno-misleading-indentation', '-Wl,--image-base,0x10000000',
         'tools/penalty_oracle/carrier_advantage_reserve.c', '-o', str(exe)])
    original = ROOT/'build/g2-carrier-reserve-original.bin'
    repeat = ROOT/'build/g2-carrier-reserve-repeat.bin'
    win = lambda path: 'Z:' + str(path).replace('/', '\\')
    for output in [original, repeat]:
        run([WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui', str(exe),
             win(ROOT/'game/cm0102.exe'), win(output)])
    assert original.read_bytes() == repeat.read_bytes()
    checker = ROOT/'build/g2-check-carrier-reserve'
    run(['/opt/homebrew/bin/odin', 'build', 'tools/check_carrier_advantage_reserve', '-o:speed',
         '-out:'+str(checker)])
    output, _ = run([str(checker), str(original)])
    assert 'cases=20736 mismatches=0' in output
    raw = bytearray(original.read_bytes());raw[12+16] ^= 1
    bad = ROOT/'build/g2-carrier-reserve-mutated.bin';bad.write_bytes(raw)
    rejected = subprocess.run([str(checker), str(bad)], cwd=ROOT, capture_output=True, text=True)
    assert rejected.returncode == 3 and 'reserve mismatch' in rejected.stderr
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    sources = ['tools/penalty_oracle/carrier_advantage_reserve.c',
               'tools/penalty_oracle/run_carrier_advantage_reserve.py', 'tools/penalty_oracle/main.c',
               'tools/check_carrier_advantage_reserve/main.odin',
               'src/sim/numeric/carrier_advantage_reserve.odin', 'src/sim/numeric/shot_binary.odin',
               'src/sim/numeric/action_injury_risk.odin', 'src/sim/match/loop_carrier_outcome.odin']
    report = dict(date=datetime.now(timezone.utc).isoformat(), target_sha256=TARGET,
                  original_range=['006F2893', '006F28EF'], cases=20736, mismatches=0,
                  precision=[24,53,64], staff5d=[-128,127], repeat_identical=True,
                  single_bit_mutation_detected=True, write_footprint='player+1A2 only',
                  checker_stdout=output, corpus_sha256=digest(original), oracle_sha256=digest(exe),
                  sources_sha256={name:digest(ROOT/name) for name in sources},
                  scope='Original numeric block, stopping before commentary. Zero/normal finite inputs including signed zero, clipping thresholds and large finite values. No RNG, action/commentary acceptance or additional live roots.')
    (ROOT/'research/experiments/carrier-advantage-reserve-2026-11-08.json').write_text(json.dumps(report,indent=2)+'\n')
    print(output.strip())


if __name__ == '__main__':
    main()
