#!/usr/bin/env python3
"""Original coach comparator and CRT tie permutation against pure Odin."""
import json,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,run,digest

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    native=ROOT/'build/coach_candidate_compare_original.exe'
    run([CC,'-O0','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/coach_candidate_compare.c','-o',str(native)])
    checker=ROOT/'build/g2-check-coach-candidate-compare'
    run(['/opt/homebrew/bin/odin','build','tools/check_coach_candidate_compare','-o:speed','-out:'+str(checker)])
    win=lambda p:'Z:'+str(p).replace('/','\\')
    cases=[]
    for name,count,extra in [('compare',196608,[]),('sort',12288,['sort'])]:
        files=[ROOT/f'build/g2-coach-candidate-{name}-{suffix}.bin' for suffix in ['original','repeat']]
        for path in files:
            run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(native),win(ROOT/'game/cm0102.exe'),win(path)]+extra)
        assert files[0].read_bytes()==files[1].read_bytes()
        output,_=run([str(checker),str(files[0])]);assert f'cases={count} coach_candidate_{name}=true mismatches=0' in output
        bad=ROOT/f'build/g2-coach-candidate-{name}-mutated.bin';raw=bytearray(files[0].read_bytes());raw[12+(60 if name=='compare' else 568)]^=1;bad.write_bytes(raw)
        rejected=subprocess.run([str(checker),str(bad)],cwd=ROOT,capture_output=True,text=True)
        assert rejected.returncode==3 and 'mismatch' in rejected.stderr
        cases.append(dict(kind=name,cases=count,corpus=str(files[0].relative_to(ROOT)),corpus_sha256=digest(files[0]),stdout=output.strip(),repeat_identical=True,single_bit_mutation_detected=True))
        print(output.strip(),flush=True)
    sources=['tools/penalty_oracle/coach_candidate_compare.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_coach_candidate_compare.py','tools/check_coach_candidate_compare/main.odin','src/sim/geometry/coach_candidate_compare.odin','src/sim/match/loop_coach_prepare.odin']
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,original_functions=['006E0FE0','00717410','006C38C0','00945640','00945333','00945487'],precision=[24,53,64],cases=cases,sources_sha256={p:digest(ROOT/p) for p in sources},oracle_sha256=digest(native),checker_sha256=digest(checker),scope='Private PE execution; no attachment to game and no native results supplied to production. Exact comparator outputs and whole CRT sort permutations including equal values, aux-null, slots-2, and keeper priorities. CW/TOP preserved. Does not validate the unported006E2000 assignment or G2 full match.')
    (ROOT/'research/experiments/coach-candidate-compare-2026-11-09.json').write_text(json.dumps(report,indent=2)+'\n')

if __name__=='__main__':main()
