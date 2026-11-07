#!/usr/bin/env python3
"""Compare the RNG-free paths of 007172D0 with the original x86."""
import json
import subprocess
from run import CC, ODIN, ROOT, TARGET, WINE, digest


def main():
    game = ROOT/'game/cm0102.exe'
    assert digest(game) == TARGET
    executable = ROOT/'build/g2-attribute17-oracle.exe'
    native = ROOT/'build/g2-attribute17-native.bin'
    subprocess.run([CC, '-O0', '-Wl,--image-base,0x10000000', '-Wl,--disable-dynamicbase',
                    str(ROOT/'tools/penalty_oracle/loop_attribute17.c'), '-o', str(executable)], check=True)
    def win(path):
        return 'Z:' + str(path).replace('/', '\\')
    subprocess.run([WINE, '--bottle', 'cm-analysis', '--no-update', '--no-gui', str(executable),
                    win(game), win(native)], cwd=ROOT, check=True)
    checked = subprocess.run([ODIN, 'run', 'tools/check_loop_attribute17',
                              '-out:'+str(ROOT/'build/g2-attribute17-check'), '--', str(native)],
                             cwd=ROOT, text=True, capture_output=True)
    assert checked.returncode == 0 and checked.stdout.strip() == 'cases=2106 mismatches=0', checked.stderr
    print(json.dumps(dict(target_sha256=TARGET, native_sha256=digest(native), cases=2106, mismatches=0,
                          scope='Original 007172D0, RNG-free paths with changes -2/-1/0, activity boundaries, match477A -1/0, PC24/53/64. Compares attribute17 and changed return; RNG branches excluded.'), indent=2))


if __name__ == '__main__':
    main()
