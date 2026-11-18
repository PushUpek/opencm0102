#!/usr/bin/env python3
"""Validate final manager and club publication against the original x87 code."""
import json
import struct
import subprocess
from datetime import datetime, timezone
from run import ROOT, TARGET, CC, WINE, run, digest


def main():
    original = ROOT/'game/cm0102.exe'
    assert digest(original) == TARGET
    native = ROOT/'build/late_team_publication_original.exe'
    checker = ROOT/'build/check-late-team-publication'
    run([CC, '-O0', '-Wall', '-Wextra', '-Werror', '-Wno-misleading-indentation',
         '-Wl,--image-base,0x10000000', 'tools/penalty_oracle/late_team_publication.c', '-o', str(native)])
    run(['/opt/homebrew/bin/odin', 'build', 'tools/check_late_team_publication', '-o:speed', '-out:'+str(checker)])
    files = [ROOT/('build/late-team-publication-'+suffix+'.bin') for suffix in ['original', 'repeat']]
    win = lambda p: 'Z:'+str(p).replace('/', '\\')
    logs = []
    for path in files:
        stdout, stderr = run([WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui',
                             str(native), win(original), win(path)])
        assert 'cases196608 PC24/53/64 manager/team CW/TOP/no RNG PASS' in stdout+stderr
        logs.append(stdout+stderr)
    assert files[0].read_bytes() == files[1].read_bytes()
    output, _ = run([str(checker), str(files[0])])
    assert output == 'cases=196608 late_team_publication=true mismatches=0'
    raw = files[0].read_bytes()
    assert struct.unpack_from('<3I', raw) == (0x314d5446, 196608, 124)
    offsets = list(range(104, 124, 4))
    for offset in offsets:
        data = bytearray(raw)
        data[12+offset] ^= 1
        mutated = ROOT/'build/late-team-publication-mutated.bin'
        mutated.write_bytes(data)
        result = subprocess.run([str(checker), str(mutated)], cwd=ROOT, capture_output=True, text=True)
        assert result.returncode == 3 and 'case=0' in result.stderr
    assert digest(original) == TARGET
    sources = ['tools/penalty_oracle/late_team_publication.c',
               'tools/penalty_oracle/run_late_team_publication.py',
               'tools/check_late_team_publication/main.odin']
    sources += [str(p.relative_to(ROOT)) for folder in ['records', 'numeric']
                for p in sorted((ROOT/'src/sim'/folder).glob('*.odin'))]
    report = dict(date=datetime.now(timezone.utc).isoformat(), target_sha256=TARGET,
                  cases=196608, precisions=[24, 53, 64], mismatches=0, repeat_identical=True,
                  unsupported_guards=4, control_word_and_top_preserved=True, rng_state_unchanged=True,
                  compared_outputs=['team+0', 'team+2', 'team+4', 'match+1D6', 'match+1D8'],
                  mutated_result_offsets_detected=offsets, native_logs=logs, checker_stdout=output,
                  corpus_sha256=digest(files[0]), oracle_sha256=digest(native), checker_sha256=digest(checker),
                  sources_sha256={name:digest(ROOT/name) for name in sources},
                  scope='Actual006D3610 then006D3DE0; raw ordinary stages0..3, non-national clubs, varied NULL manager/info pointers, relation ratings, countries, history, competition/opponent strength, fixture40, -2 fixture, side and floor flag. Includes negative and above10 scores and f32 neighbors around6.8. Supported mean1..10 or fallback6.8; zero and positive normal history only. Special/national paths and subnormal history stay unsupported. Component proof only: no helper answer input or additional completed match root/FT.')
    path = ROOT/'research/experiments/late-team-publication-2026-11-18.json'
    path.write_text(json.dumps(report, indent=2)+'\n')
    print(output+'; repeat/CW/TOP/no RNG/5 mutations PASS', flush=True)


if __name__ == '__main__':
    main()
