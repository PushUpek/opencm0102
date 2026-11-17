#!/usr/bin/env python3
"""Compare the null-manager formation template score with original x86 at PC53."""
import json
import subprocess
from pathlib import Path
from run import ROOT, TARGET, CC, WINE, ODIN, run, digest


def main():
    original = ROOT / 'game/cm0102.exe'
    assert digest(original) == TARGET
    source = ROOT / 'tools/penalty_oracle/coach_formation_template.c'
    exe = ROOT / 'build/coach-formation-template.exe'
    checker = ROOT / 'build/check_coach_formation_template'
    run([CC, '-O0', '-Wall', '-Wextra', '-Werror', '-Wno-unused-function',
         '-Wno-misleading-indentation', '-Itools/penalty_oracle',
         '-Wl,--image-base,0x10000000', str(source), '-o', str(exe)])
    run([ODIN, 'build', 'tools/check_coach_formation_template', '-o:speed',
         '-out:' + str(checker)])
    win = lambda p: 'Z:' + str(p).replace('/', '\\')
    files = [ROOT / ('build/coach-formation-template-' + name + '.bin')
             for name in ('original', 'repeat')]
    for path in files:
        _, log = run([WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui',
                      str(exe), win(original), win(path)])
        assert 'completed formation template8192' in log
    assert files[0].read_bytes() == files[1].read_bytes()
    stdout, _ = run([str(checker), str(files[0])])
    assert stdout == 'cases=8192 coach_formation_template=true mismatches=0'
    mutations = []
    for offset in (232, 235, 239):
        raw = bytearray(files[0].read_bytes())
        raw[12 + offset] ^= 1
        path = ROOT / ('build/coach-formation-template-mutated-' + str(offset) + '.bin')
        path.write_bytes(raw)
        result = subprocess.run([str(checker), str(path)], cwd=ROOT,
                                capture_output=True, text=True)
        assert result.returncode == 3
        mutations.append(offset)
    paths = [source, Path(__file__),
             ROOT / 'tools/penalty_oracle/coach_formation_template_relocations.inc',
             ROOT / 'tools/penalty_oracle/main.c',
             ROOT / 'tools/check_coach_formation_template/main.odin']
    paths += sorted((ROOT / 'src/sim/numeric').glob('*.odin'))
    paths += sorted((ROOT / 'src/sim/geometry').glob('*.odin'))
    report = dict(
        date='2026-11-17', target_sha256=TARGET, cases=8192, precisions=[53],
        mismatches=0, repeat_identical=True, mutations=mutations,
        checker_stdout=stdout, corpus_sha256=digest(files[0]),
        oracle_sha256=digest(exe), checker_sha256=digest(checker),
        sources_sha256={str(p.resolve().relative_to(ROOT)): digest(p) for p in paths},
        scope='Original006E0609..006E0B81 with actual00896570,005B2AE0 and CRT00945FF0; raw role masks, statistics and controlled precomputed caller matrix. No manager, original instruction order; only end continuation replaced with RET in the private mapped image. CW/TOP and read-only template/matrix inputs checked. Includes primary/secondary priority overlaps, signed weight with upper cap, metric cap, styles0..6, denominator >=2000. PC53 only. The matrix is controlled oracle input and is not a native score matrix supplied to a live replay. This test does not prove full formation selection, its input matrix construction, or full live G2.')
    assert digest(original) == TARGET
    (ROOT / 'research/experiments/coach-formation-template-2026-11-17.json').write_text(
        json.dumps(report, indent=2) + '\n')
    print(stdout + '; repeat/CW/TOP/frame/3 mutations PASS')


if __name__ == '__main__':
    main()
