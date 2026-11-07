#!/usr/bin/env python3
"""Compare the 00896290 club history row update against the original x86."""
import json
import subprocess

from run import CC, ODIN, ROOT, TARGET, WINE, digest


def main():
    game = ROOT/'game'/'cm0102.exe'
    assert digest(game) == TARGET
    output = ROOT/'build'/'g2-club-history-oracle'
    output.mkdir(exist_ok=True)
    source = ROOT/'tools'/'penalty_oracle'/'club_history.c'
    executable = output/'oracle.exe'
    native = output/'original.bin'
    subprocess.run([CC, '-O0', '-Wl,--image-base,0x10000000', '-Wl,--disable-dynamicbase',
                    str(source), '-o', str(executable)], cwd=ROOT, check=True)

    def windows_path(path):
        return 'Z:' + str(path).replace('/', '\\')

    subprocess.run([WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui', str(executable),
                    windows_path(game), windows_path(native)], cwd=ROOT, check=True)
    checked = subprocess.run([ODIN, 'run', 'tools/check_club_history', '-out:'+str(output/'check'),
                              '--', str(native)], cwd=ROOT, text=True, capture_output=True)
    assert checked.returncode == 0 and checked.stdout.strip() == 'cases=6144 mismatches=0', checked.stderr
    print(json.dumps(dict(target_sha256=TARGET, native_sha256=digest(native), cases=6144, mismatches=0,
                          scope='Private x86 execution of 00896436..0089653C. Compares the entire 40-byte row under PC24, PC53 and PC64.'), indent=2))


if __name__ == '__main__':
    main()
