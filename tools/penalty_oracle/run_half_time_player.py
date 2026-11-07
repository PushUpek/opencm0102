#!/usr/bin/env python3
"""Compare 006F5810 against Odin on a normalized live roster."""
import argparse
import json
import subprocess

from run import CC, ODIN, ROOT, TARGET, WINE, digest


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--full-time', action='store_true')
    options = parser.parse_args()
    label = 'gates-live-20261106k' if options.full_time else 'gates-live-20261106h'
    argument = str(int(options.full_time))
    game = ROOT/'game'/'cm0102.exe'
    assert digest(game) == TARGET
    fixture = ROOT/'build'/(label+'.corpus.bin')
    assert fixture.is_file(), f'Prepare {label} with check_loop_series_capture.py first'
    output = ROOT/'build'/('g2-full-oracle' if options.full_time else 'g2-half-oracle')
    output.mkdir(exist_ok=True)
    source = ROOT/'tools'/'penalty_oracle'/'half_time_player.c'
    executable = output/'oracle.exe'
    subprocess.run([CC, '-O0', '-Wl,--image-base,0x10000000', '-Wl,--disable-dynamicbase',
                    str(source), '-o', str(executable)], cwd=ROOT, check=True)

    def windows_path(path):
        return 'Z:'+str(path).replace('/', '\\')

    result = output/'original.bin'
    subprocess.run([WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui',
                    str(executable), windows_path(game), windows_path(fixture), windows_path(result), argument],
                   cwd=ROOT, check=True)
    checked = subprocess.run([ODIN, 'run', 'tools/check_half_time_player',
                              '-out:'+str(output/'check'), '--', str(fixture), str(result), argument],
                             cwd=ROOT, check=True, capture_output=True, text=True)
    assert checked.stdout.strip() == 'cases=480 mismatches=0', checked.stdout+checked.stderr
    report = dict(cases=480, mismatches=0, target_sha256=TARGET,
                  input_sha256=digest(fixture), original_sha256=digest(result),
                  scope=f'Private x86 execution of 006F5810({argument}) on 40 records across four input variants and three precision modes.')
    print(json.dumps(report, indent=2))


if __name__ == '__main__':
    main()
