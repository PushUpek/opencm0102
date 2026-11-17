#!/usr/bin/env python3
"""Compare the bounded formation balance tail with original x86 at PC53."""
import json
import subprocess
from pathlib import Path
from run import ROOT, TARGET, CC, WINE, ODIN, run, digest


def main():
    original = ROOT / 'game/cm0102.exe'
    assert digest(original) == TARGET
    source = ROOT / 'tools/penalty_oracle/coach_formation_balance.c'
    exe = ROOT / 'build/coach-formation-balance53.exe'
    checker = ROOT / 'build/check_coach_formation_balance'
    run([CC, '-O0', '-Wall', '-Wextra', '-Werror', '-Wno-unused-function',
         '-Wno-misleading-indentation', '-Itools/penalty_oracle',
         '-Wl,--image-base,0x10000000', str(source), '-o', str(exe)])
    run([ODIN, 'build', 'tools/check_coach_formation_balance', '-o:speed',
         '-out:' + str(checker)])
    win = lambda p: 'Z:' + str(p).replace('/', '\\')
    files = [ROOT / ('build/coach-formation-balance53-' + name + '.bin')
             for name in ('original', 'repeat')]
    for path in files:
        _, log = run([WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui',
                      str(exe), win(original), win(path)])
        assert 'completed formation balance32768' in log
    assert files[0].read_bytes() == files[1].read_bytes()
    stdout, _ = run([str(checker), str(files[0])])
    assert stdout == 'cases=32768 coach_formation_balance=true mismatches=0'
    mutations = []
    for offset in (40, 43, 47):
        raw = bytearray(files[0].read_bytes())
        raw[12 + offset] ^= 1
        path = ROOT / ('build/coach-formation-balance53-mutated-' + str(offset) + '.bin')
        path.write_bytes(raw)
        result = subprocess.run([str(checker), str(path)], cwd=ROOT,
                                capture_output=True, text=True)
        assert result.returncode == 3
        mutations.append(offset)
    paths = [source, Path(__file__),
             ROOT / 'tools/penalty_oracle/coach_formation_balance_relocations.inc',
             ROOT / 'tools/penalty_oracle/main.c',
             ROOT / 'tools/check_coach_formation_balance/main.odin']
    paths += sorted((ROOT / 'src/sim/numeric').glob('*.odin'))
    report = dict(
        date='2026-11-17', target_sha256=TARGET, cases=32768, precisions=[53],
        mismatches=0, repeat_identical=True, mutations=mutations,
        checker_stdout=stdout, corpus_sha256=digest(files[0]),
        oracle_sha256=digest(exe), checker_sha256=digest(checker),
        sources_sha256={str(p.resolve().relative_to(ROOT)): digest(p) for p in paths},
        scope='Original006E0A9A..006E0B81 with actual CRT00945FF0, raw local-frame inputs, original instruction order; only end continuation replaced with RET in the private mapped image. CW/TOP and local-frame footprint checked. Half-integer role counts, finite bounded bias, signed sum, denominator >=2000, styles0..6. PC53 only; PC64 CRT residues are unsupported. This isolated numeric test does not prove formation selection or full live G2.')
    assert digest(original) == TARGET
    (ROOT / 'research/experiments/coach-formation-balance-2026-11-17.json').write_text(
        json.dumps(report, indent=2) + '\n')
    print(stdout + '; repeat/CW/TOP/frame/3 mutations PASS')


if __name__ == '__main__':
    main()
