#!/usr/bin/env python3
"""Check ordinary final-player publication against original x87 code."""
import argparse
import json
import struct
import subprocess
from datetime import datetime, timezone
from pathlib import Path
from run import ROOT, TARGET, CC, WINE, run, digest


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--report", default="research/experiments/late-player-publication-2026-11-18.json")
    args = parser.parse_args()
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    native = ROOT/'build/late_player_publication_original.exe'
    checker = ROOT/'build/check-late-player-publication'
    run([CC, '-O0', '-Wall', '-Wextra', '-Werror', '-Wno-misleading-indentation',
         '-Wl,--image-base,0x10000000', 'tools/penalty_oracle/late_player_publication.c', '-o', str(native)])
    run(['/opt/homebrew/bin/odin', 'build', 'tools/check_late_player_publication', '-o:speed', '-out:'+str(checker)])
    files = [ROOT/('build/late-player-publication-'+suffix+'.bin') for suffix in ['original', 'repeat']]
    win = lambda p: 'Z:'+str(p).replace('/', '\\')
    native_logs = []
    for path in files:
        stdout, stderr = run([WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui',
                             str(native), win(ROOT/'game/cm0102.exe'), win(ROOT/'build/random-table.bin'), win(path)])
        assert 'cases196608 PC24/53/64 CW/TOP PASS' in stdout+stderr
        native_logs.append(stdout+stderr)
    assert files[0].read_bytes() == files[1].read_bytes()
    output, _ = run([str(checker), str(files[0]), str(ROOT/'build/random-table.bin')])
    assert output == 'cases=196608 late_player_publication=true mismatches=0'
    raw = files[0].read_bytes()
    assert struct.unpack_from('<3I', raw) == (0x3150504c, 196608, 148)
    offsets = list(range(112, 148, 4))
    for offset in offsets:
        data = bytearray(raw)
        data[12+offset] ^= 1
        mutated = ROOT/'build/late-player-publication-mutated.bin'
        mutated.write_bytes(data)
        result = subprocess.run([str(checker), str(mutated), str(ROOT/'build/random-table.bin')],
                                cwd=ROOT, capture_output=True, text=True)
        assert result.returncode == 3 and 'case=0' in result.stderr
    sources = ['tools/penalty_oracle/late_player_publication.c',
               'tools/penalty_oracle/run_late_player_publication.py',
               'tools/check_late_player_publication/main.odin']
    sources += [str(p.relative_to(ROOT)) for folder in ['records', 'numeric', 'random']
                for p in sorted((ROOT/'src/sim'/folder).glob('*.odin'))]
    report = dict(date=datetime.now(timezone.utc).isoformat(), target_sha256=TARGET,
                  cases=196608, unsupported_guards=6, precisions=[24, 53, 64], mismatches=0, repeat_identical=True,
                  control_word_and_top_preserved=True, ordered_rng_bounds_compared=True,
                  compared_outputs=['three final ratings', 'player17', 'CRT', 'table index', 'bias',
                                    'RNG entry count including zero bounds', 'ordered bound FNV32'],
                  mutated_result_offsets_detected=offsets, native_logs=native_logs, checker_stdout=output,
                  corpus_sha256=digest(files[0]), table_sha256=digest(ROOT/'build/random-table.bin'),
                  oracle_sha256=digest(native), checker_sha256=digest(checker),
                  sources_sha256={name:digest(ROOT/name) for name in sources},
                  scope='Actual006D26B0 plus007172D0; raw non-NULL player records, ordinary stages0..3, non-national classification. Varied fixture40/competition/opposition strength, -2 fixture, countries/relation/potential/ratings/mean/temperament/player17/activity/MOM and RNG states. Raw DB index0 and NULL quality-list head prove NULL lookup; world global NULL. Other stages, national clubs, nontrivial quality links and NULL player flags remain unsupported. Independent component only: no native rating or branch input to replay, no additional full-match root or FT proof.')
    (ROOT/args.report).write_text(json.dumps(report, indent=2)+'\n')
    print(output+'; ordered RNG/repeat/CW/TOP/9 mutations PASS', flush=True)


if __name__ == '__main__':
    main()
