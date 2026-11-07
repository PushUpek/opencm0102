#!/usr/bin/env python3
"""Compare the original discipline function 006EAB60 with the Odin port."""
import json
import subprocess
from datetime import datetime, timezone
from run import ROOT, TARGET, CC, ODIN, WINE, digest


def main():
    game = ROOT/'game/cm0102.exe'
    assert digest(game) == TARGET
    executable = ROOT/'build/foul_discipline_original.exe'
    subprocess.run([CC,'-O2','-Wl,--image-base,0x10000000',
                    'tools/penalty_oracle/foul_discipline.c','-o',str(executable)],cwd=ROOT,check=True)
    win = lambda path:'Z:'+str(path).replace('/', '\\')
    native = ROOT/'build/foul-discipline-original.bin'
    repeat = ROOT/'build/foul-discipline-repeat.bin'
    command = [WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(executable),
               win(game),win(ROOT/'build/random-table.bin')]
    for path in (native,repeat):subprocess.run(command+[win(path)],cwd=ROOT,check=True,capture_output=True)
    assert native.read_bytes() == repeat.read_bytes(),'original is not deterministic'
    checker = ROOT/'build/check-foul-discipline'
    subprocess.run([ODIN,'build','tools/check_foul_discipline','-o:speed','-out:'+str(checker)],cwd=ROOT,check=True)
    result = subprocess.run([str(checker),str(native)],cwd=ROOT,text=True,capture_output=True)
    if result.returncode != 0:
        raise SystemExit(result.stdout+result.stderr)
    mutation = bytearray(native.read_bytes());mutation[12+32] ^= 1
    mutated = ROOT/'build/foul-discipline-mutation.bin';mutated.write_bytes(mutation)
    rejected = subprocess.run([str(checker),str(mutated)],cwd=ROOT,text=True,capture_output=True)
    assert rejected.returncode == 3,'single byte mutation was not detected'
    paths = ['src/sim/match/loop_foul_discipline.odin','tools/check_foul_discipline/main.odin',
             'tools/penalty_oracle/foul_discipline.c','tools/penalty_oracle/run_foul_discipline.py']
    report = dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,
                  cases=int(result.stdout.split('cases=')[1].split()[0]),mismatches=0,
                  native_repeat_identical=True,single_bit_mutation_detected=True,
                  corpus_sha256=digest(native),
                  sources_sha256={p:digest(ROOT/p) for p in paths},
                  scope='Original 006EAB60 executed from the image rebased to 0x20000000 with rewritten absolute operands; foul type 6, flag 0, referee record, clock 0/494/495/990/1015, referee attribute 0..20, bookings 0..2, severity bound 0..6, PC24/53/64. Not a live match.')
    (ROOT/'research/experiments/foul-discipline-2026-11-07.json').write_text(json.dumps(report,indent=2)+'\n')
    print(result.stdout.strip())


if __name__ == '__main__':main()
