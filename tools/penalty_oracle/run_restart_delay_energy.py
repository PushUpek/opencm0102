#!/usr/bin/env python3
"""Compare original delay energy scaling with the exact x87 port."""
import json
import subprocess
from datetime import datetime, timezone
from run import ROOT, TARGET, CC, WINE, run, digest


def main():
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    exe = ROOT/'build/restart_delay_energy_original.exe'
    run([CC, '-O0', '-Wall', '-Wextra', '-Werror', '-Wno-unused-function',
         '-Wno-misleading-indentation', '-Wl,--image-base,0x10000000',
         'tools/penalty_oracle/restart_delay_energy.c', '-o', str(exe)])
    original = ROOT/'build/g2-restart-delay-energy-original.bin'
    repeat = ROOT/'build/g2-restart-delay-energy-repeat.bin'
    win = lambda path: 'Z:' + str(path).replace('/', '\\')
    for output in [original, repeat]:
        run([WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui', str(exe),
             win(ROOT/'game/cm0102.exe'), win(output)])
    assert original.read_bytes() == repeat.read_bytes()
    checker = ROOT/'build/g2-check-restart-delay-energy'
    run(['/opt/homebrew/bin/odin', 'build', 'tools/check_restart_delay_energy', '-o:speed',
         '-out:'+str(checker)])
    output, _ = run([str(checker), str(original)])
    assert 'cases=491520 restart_delay_energy=true mismatches=0' in output
    raw = bytearray(original.read_bytes());raw[12+16] ^= 1
    bad = ROOT/'build/g2-restart-delay-energy-mutated.bin';bad.write_bytes(raw)
    rejected = subprocess.run([str(checker), str(bad)], cwd=ROOT, capture_output=True, text=True)
    assert rejected.returncode == 3 and 'restart delay energy mismatch' in rejected.stderr
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    sources = ['tools/penalty_oracle/restart_delay_energy.c',
               'tools/penalty_oracle/run_restart_delay_energy.py', 'tools/penalty_oracle/main.c',
               'tools/check_restart_delay_energy/main.odin',
               'src/sim/numeric/restart_delay_energy.odin', 'src/sim/match/loop_restart_coach_gate.odin']
    report = dict(date=datetime.now(timezone.utc).isoformat(), target_sha256=TARGET,
                  original_range=['006C578D..006C57A8', '00716450..007164AD'], cases=491520, mismatches=0,
                  precision=[24,53,64], staff_field=[-128,127], delay=[0,9], energy_variants=64, repeat_identical=True,
                  single_bit_mutation_detected=True, write_footprint='only player+1A2..1A5 and scratch stack',
                  checker_stdout=output, corpus_sha256=digest(original), oracle_sha256=digest(exe),
                  sources_sha256={name:digest(ROOT/name) for name in sources},
                  scope='Original restart delay factor and player energy helper. All signed staff fields, delays 0..9, 64 normal energy values including signed zero and cap neighbors, PC24/53/64. Exact f32 output, full player write footprint, repeat and CW/TOP checks. Not additional live match roots.')
    (ROOT/'research/experiments/restart-delay-energy-2026-11-08.json').write_text(json.dumps(report,indent=2)+'\n')
    print(output.strip())


if __name__ == '__main__':
    main()
