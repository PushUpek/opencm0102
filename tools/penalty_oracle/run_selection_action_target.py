#!/usr/bin/env python3
"""Reproduce the original target-selection prefix with explicit scripted draws."""
import json
import re
import subprocess
from datetime import datetime, timezone
from run import ROOT, TARGET, CC, ODIN, WINE, digest


def main():
    game = ROOT/'game/cm0102.exe'
    assert digest(game) == TARGET
    executable = ROOT/'build/selection_action_target_original.exe'
    subprocess.run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/selection_action_target.c','-o',str(executable)],cwd=ROOT,check=True)
    win = lambda path:'Z:'+str(path).replace('/', '\\')
    native = ROOT/'build/selection-action-target-original.bin'
    repeat = ROOT/'build/selection-action-target-repeat.bin'
    command = [WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(executable),win(game)]
    for path in (native,repeat):subprocess.run(command+[win(path)],cwd=ROOT,check=True,capture_output=True)
    assert native.read_bytes() == repeat.read_bytes()
    checker = ROOT/'build/check-selection-action-target'
    subprocess.run([ODIN,'build','tools/check_selection_action_target','-o:speed','-out:'+str(checker)],cwd=ROOT,check=True)
    result = subprocess.run([str(checker),str(native)],cwd=ROOT,text=True,capture_output=True)
    assert result.returncode == 0,result.stdout+result.stderr
    matched = re.fullmatch(r'cases=(\d+) RNG=(\d+) mismatches=0\n',result.stdout)
    assert matched and int(matched[1]) == 331776
    mutation = bytearray(native.read_bytes());mutation[8+12] ^= 1
    mutation_path = ROOT/'build/selection-action-target-mutation.bin';mutation_path.write_bytes(mutation)
    rejected = subprocess.run([str(checker),str(mutation_path)],cwd=ROOT,text=True,capture_output=True)
    assert rejected.returncode == 3 and 'case=0' in rejected.stderr
    paths = ['src/sim/geometry/selection_action_target.odin','src/sim/geometry/distance.odin',
             'src/sim/random/stream.odin','src/sim/random/traced.odin','tools/check_selection_action_target/main.odin',
             'tools/penalty_oracle/selection_action_target.c','tools/penalty_oracle/main.c',
             'tools/penalty_oracle/run_selection_action_target.py','tools/penalty_oracle/run.py']
    assert digest(game) == TARGET
    report = dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,
                  cases=int(matched[1]),rng=int(matched[2]),mismatches=0,native_repeat_identical=True,
                  single_bit_mutation_detected=True,corpus_sha256=digest(native),
                  sources_sha256={p:digest(ROOT/p) for p in paths},
                  scope='Original 006FA490 through acceptance argument preparation at 006FAB59; acceptance is not executed. Scripted bounded draws are explicit synthetic inputs, checked by site/bound/result. Pitch grid, angle thresholds, phase/variant/flag and PC24/53/64; not a live G2 match.')
    (ROOT/'research/experiments/selection-action-target-2026-11-07.json').write_text(json.dumps(report,indent=2)+'\n')
    print(result.stdout.strip())


if __name__ == '__main__':main()
