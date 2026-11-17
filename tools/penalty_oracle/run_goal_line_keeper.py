#!/usr/bin/env python3
"""Compare the goal-line keeper threshold and outcome with original x86 at PC53."""
import json
import subprocess
from pathlib import Path
from run import ROOT, TARGET, CC, WINE, ODIN, run, digest


def main():
    original = ROOT / 'game/cm0102.exe'
    assert digest(original) == TARGET
    source = ROOT / 'tools/penalty_oracle/goal_line_keeper.c'
    exe = ROOT / 'build/goal-line-keeper.exe'
    checker = ROOT / 'build/check_goal_line_keeper'
    run([CC, '-O0', '-Wall', '-Wextra', '-Werror', '-Wno-unused-function',
         '-Wno-misleading-indentation', '-Itools/penalty_oracle',
         '-Wl,--image-base,0x10000000', str(source), '-o', str(exe)])
    run([ODIN, 'build', 'tools/check_goal_line_keeper', '-o:speed',
         '-out:' + str(checker)])
    win = lambda p: 'Z:' + str(p).replace('/', '\\')
    files = [ROOT / ('build/goal-line-keeper-' + name + '.bin')
             for name in ('original', 'repeat')]
    for path in files:
        _, log = run([WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui',
                      str(exe), win(original), win(path)])
        assert 'completed goal line keeper393216' in log
    assert files[0].read_bytes() == files[1].read_bytes()
    stdout, _ = run([str(checker), str(files[0])])
    assert stdout == 'cases=393216 goal_line_keeper=true mismatches=0'
    mutations = []
    for offset in (20, 36, 40):
        raw = bytearray(files[0].read_bytes())
        raw[12 + offset] ^= 1
        path = ROOT / ('build/goal-line-keeper-mutated-' + str(offset) + '.bin')
        path.write_bytes(raw)
        result = subprocess.run([str(checker), str(path)], cwd=ROOT,
                                capture_output=True, text=True)
        assert result.returncode == 3
        mutations.append(offset)
    paths = [source, Path(__file__),
             ROOT / 'tools/penalty_oracle/main.c',
             ROOT / 'tools/check_goal_line_keeper/main.odin']
    paths += sorted((ROOT / 'src/sim/numeric').glob('*.odin'))
    paths += sorted((ROOT / 'src/sim/geometry').glob('*.odin'))
    report = dict(
        date='2026-11-17', target_sha256=TARGET, cases=393216, precisions=[24, 53, 64],
        mismatches=0, repeat_identical=True, mutations=mutations,
        checker_stdout=stdout, corpus_sha256=digest(files[0]),
        oracle_sha256=digest(exe), checker_sha256=digest(checker),
        sources_sha256={str(p.resolve().relative_to(ROOT)): digest(p) for p in paths},
        scope='Original0070A910..0070A98C including zero-distance handling, actual FILD/FDIV/CRT945640 FTOL and native signed16 outcome classifier0070AA7E..0070AAFE. Two prefix RNG values and conditional rng4 are controlled external inputs with exact bound/call count checks, not native keeper scores supplied to the port. All65536 signed16 classifier inputs, both styles, all3 x87 modes. CW/TOP, repeat and3 mutations checked. The keeper lookup, response00700420, arena effects and complete live match are outside this numeric test.')
    assert digest(original) == TARGET
    (ROOT / 'research/experiments/goal-line-keeper-2026-11-17.json').write_text(
        json.dumps(report, indent=2) + '\n')
    print(stdout + '; repeat/CW/TOP/RNG ABI/3 mutations PASS')


if __name__ == '__main__':
    main()
