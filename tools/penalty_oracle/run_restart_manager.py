#!/usr/bin/env python3
"""Compare the original restart manager block including CRT pow with the PC53 port."""
import json
import subprocess
from datetime import datetime, timezone
from run import ROOT, TARGET, CC, WINE, run, digest


def main():
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    exe = ROOT/'build/restart_manager_original.exe'
    run([CC, '-O0', '-Wall', '-Wextra', '-Werror', '-Wno-unused-function',
         '-Wno-misleading-indentation', '-Wl,--image-base,0x10000000',
         'tools/penalty_oracle/restart_manager.c', '-o', str(exe)])
    original = ROOT/'build/g2-restart-manager-original.bin'
    repeat = ROOT/'build/g2-restart-manager-repeat.bin'
    win = lambda path: 'Z:' + str(path).replace('/', '\\')
    for output in [original, repeat]:
        run([WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui', str(exe),
             win(ROOT/'game/cm0102.exe'), win(output)])
    assert original.read_bytes() == repeat.read_bytes()
    checker = ROOT/'build/g2-check-restart-manager'
    run(['/opt/homebrew/bin/odin', 'build', 'tools/check_restart_manager', '-o:speed',
         '-out:'+str(checker)])
    output, _ = run([str(checker), str(original)])
    assert 'cases=81920 restart_manager=true mismatches=0' in output
    raw = bytearray(original.read_bytes());raw[12+12] ^= 1
    bad = ROOT/'build/g2-restart-manager-mutated.bin';bad.write_bytes(raw)
    rejected = subprocess.run([str(checker), str(bad)], cwd=ROOT, capture_output=True, text=True)
    assert rejected.returncode == 3 and 'restart manager mismatch' in rejected.stderr
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    sources = ['tools/penalty_oracle/restart_manager.c',
               'tools/penalty_oracle/run_restart_manager.py', 'tools/penalty_oracle/main.c',
               'tools/check_restart_manager/main.odin',
               'src/sim/numeric/restart_manager.odin', 'src/sim/match/loop_restart_tactical_domestic.odin']
    report = dict(date=datetime.now(timezone.utc).isoformat(), target_sha256=TARGET,
                  original_range=['006DFE1A..006DFEA4'], cases=81920, mismatches=0,
                  precision=[53], staff_field=[1,20], input_range=[-2,5.998046875], repeat_identical=True,
                  single_bit_mutation_detected=True, write_footprint='scratch stack and controlled RNG recorder only',
                  checker_stdout=output, corpus_sha256=digest(original), oracle_sha256=digest(exe),
                  sources_sha256={name:digest(ROOT/name) for name in sources},
                  scope='Original manager scaling, CRT pow exponent 2, threshold and floor. All staff fields 1..20 at 4096 dyadic input values, PC53. Exact final f64 bits, repeat and CW/TOP checks. Not additional live match roots.')
    (ROOT/'research/experiments/restart-manager-2026-11-08.json').write_text(json.dumps(report,indent=2)+'\n')
    print(output.strip())


if __name__ == '__main__':
    main()
