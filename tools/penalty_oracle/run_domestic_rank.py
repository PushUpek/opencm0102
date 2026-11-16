#!/usr/bin/env python3
"""Validate sorted lookup, CRT1.5 and the whole domestic rank-factor block."""
import json,subprocess
from datetime import datetime,timezone
from pathlib import Path
from run import ROOT,TARGET,CC,WINE,run,digest

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    results=[]
    for kind,source,checker,offset in [
        ('lookup','domestic_lookup','check_domestic_lookup',520),
        ('power','domestic_power','check_domestic_power',8),
        ('rank-factor','domestic_rank_factor','check_domestic_rank_factor',32)]:
        native=ROOT/f'build/domestic-{kind}-original.exe'
        binary=ROOT/f'build/check-domestic-{kind}'
        run([CC,'-O0','-Wall','-Wextra','-Werror','-Wno-unused-function',
             '-Wno-misleading-indentation','-Wl,--image-base,0x10000000',
             f'tools/penalty_oracle/{source}.c','-o',str(native)])
        run(['/opt/homebrew/bin/odin','build','tools/'+checker,'-o:speed','-out:'+str(binary)])
        win=lambda p:'Z:'+str(p).replace('/','\\')
        original=ROOT/f'build/domestic-{kind}-original.bin'
        repeat=ROOT/f'build/domestic-{kind}-repeat.bin'
        for path in [original,repeat]:
            run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(native),win(ROOT/'game/cm0102.exe'),win(path)])
        assert original.read_bytes()==repeat.read_bytes(),('repeat differs',kind)
        stdout,_=run([str(binary),str(original)])
        assert 'cases=8192' in stdout and 'mismatches=0' in stdout,stdout
        bad=ROOT/f'build/domestic-{kind}-mutated.bin';data=bytearray(original.read_bytes());data[12+offset]^=1;bad.write_bytes(data)
        rejected=subprocess.run([str(binary),str(bad)],capture_output=True,text=True,cwd=ROOT)
        assert rejected.returncode==3 and 'mismatch' in rejected.stderr,(kind,rejected.stderr)
        results.append(dict(component=kind,cases=8192,mismatches=0,repeat_identical=True,mutation_detected=True,
                            stdout=stdout,corpus=str(original.relative_to(ROOT)),corpus_sha256=digest(original),
                            oracle_sha256=digest(native),checker_sha256=digest(binary)))
        print(stdout+'; repeat/mutation PASS',flush=True)
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    sources=['tools/penalty_oracle/main.c','tools/penalty_oracle/run_domestic_rank.py',
             'src/sim/records/domestic_standings_lookup.odin','src/sim/numeric/domestic_power.odin',
             'src/sim/numeric/domestic_rank_factor.odin','src/sim/numeric/action_direction_power.odin',
             'src/sim/numeric/shot_binary.odin']
    sources += [f'tools/penalty_oracle/{name}.c' for name in ['domestic_lookup','domestic_power','domestic_rank_factor']]
    sources += [f'tools/penalty_oracle/{name}_relocations.inc' for name in ['domestic_lookup','domestic_factor']]
    sources += [f'tools/{name}/main.odin' for name in ['check_domestic_lookup','check_domestic_power','check_domestic_rank_factor']]
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,results=results,
                total_cases=24576,mismatches=0,sources_sha256={p:digest(ROOT/p) for p in sources},
                scope='Actual004A4850 with constructors,004AD1A0 and bsearch; positive actual CRT00945FF0; actual006DF9FC..006DFB74 including CRT. Private rebased PE, exact operand fingerprints, no game entrypoint or native answer in production. Unique signed-ID ordered tables up to128 rows, no cache or sorting; PC53 rank arithmetic and positive bounded power. Power/rank preserve CW and x87 TOP. Component evidence; full live match remains separate.')
    path=ROOT/'research/experiments/domestic-rank-factor-2026-11-16.json'
    path.write_text(json.dumps(report,indent=2)+'\n')

if __name__=='__main__':main()
