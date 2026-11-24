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
    parser.add_argument("--report", default="research/experiments/full-time-league-gate-2026-11-18.json")
    args = parser.parse_args()
    assert digest(ROOT/'game/cm0102.exe') == TARGET
    native = ROOT/'build/full_time_league_gate_original.exe'
    checker = ROOT/'build/check-full-time-league-gate'
    run([CC, '-O0', '-Wall', '-Wextra', '-Werror', '-Wno-misleading-indentation',
         '-Wl,--image-base,0x10000000', 'tools/penalty_oracle/full_time_league_gate.c', '-o', str(native)])
    run(['/opt/homebrew/bin/odin', 'build', 'tools/check_full_time_league_gate', '-o:speed', '-out:'+str(checker)])
    files = [ROOT/('build/full-time-league-gate-'+suffix+'.bin') for suffix in ['original', 'repeat']]
    win = lambda p: 'Z:'+str(p).replace('/', '\\')
    native_logs = []
    for path in files:
        stdout, stderr = run([WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui',
                             str(native), win(ROOT/'game/cm0102.exe'), win(path)])
        assert 'cases196608 classification' in stdout+stderr and 'CW/TOP PASS' in stdout+stderr
        native_logs.append(stdout+stderr)
    assert files[0].read_bytes() == files[1].read_bytes()
    output, _ = run([str(checker), str(files[0])])
    assert output == 'cases=196608 full_time_league_gate=true mismatches=0 unknown=76998 classified=148608'
    raw = files[0].read_bytes()
    assert struct.unpack_from('<3I', raw) == (0x31474c46, 196608, 64)
    offsets = list(range(52, 64, 4))
    for offset in offsets:
        data = bytearray(raw)
        data[12+offset] ^= 1
        mutated = ROOT/'build/full-time-league-gate-mutated.bin'
        mutated.write_bytes(data)
        result = subprocess.run([str(checker), str(mutated)],
                                cwd=ROOT, capture_output=True, text=True)
        assert result.returncode == 3 and 'case=0' in result.stderr
    sources = ['tools/penalty_oracle/full_time_league_gate.c', 'tools/penalty_oracle/late_player_publication.c',
               'tools/penalty_oracle/run_full_time_league_gate.py',
               'tools/check_full_time_league_gate/main.odin']
    sources += [str(p.relative_to(ROOT)) for folder in ['records', 'numeric', 'random']
                for p in sorted((ROOT/'src/sim'/folder).glob('*.odin'))]
    report = dict(date=datetime.now(timezone.utc).isoformat(), target_sha256=TARGET,
                  cases=196608, native_qualifier_calls=71610, unknown_late_or_missing=76998, precisions=[24, 53, 64], mismatches=0, repeat_identical=True,
                  control_word_and_top_preserved=True, rng_free_integer_component=True,
                  compared_outputs=['004B0700 classification', '006854A0 non-qualifying early return when supported', 'explicit unknown outside supported raw domain'],
                  mutated_result_offsets_detected=offsets, native_logs=native_logs, checker_stdout=output,
                  corpus_sha256=digest(files[0]), table_sha256=digest(ROOT/'build/random-table.bin'),
                  oracle_sha256=digest(native), checker_sha256=digest(checker),
                  sources_sha256={name:digest(ROOT/name) for name in sources},
                  scope='Actual004B0700 classification for196608 PC24/53/64 integer cases;71610 actual006854A0 calls on independently selected non-qualifying gates.76998 late-standings or missing-league cases are explicitly unknown, not native helper return coverage. Three output mutations and CW/TOP/repeat checked. No live full-match acceptance.')
    (ROOT/args.report).write_text(json.dumps(report, indent=2)+'\n')
    print(output+'; repeat/CW/TOP/3 mutations PASS', flush=True)


if __name__ == '__main__':
    main()
