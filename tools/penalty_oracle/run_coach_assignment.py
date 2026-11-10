#!/usr/bin/env python3
"""Validate the original006E2000 assignment using controlled test ratings."""
import json,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,run,digest

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    native=ROOT/'build/coach_assignment_original.exe';checker=ROOT/'build/g2-check-coach-assignment'
    run([CC,'-O0','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/coach_assignment.c','-o',str(native)])
    run(['/opt/homebrew/bin/odin','build','tools/check_coach_assignment','-o:speed','-out:'+str(checker)])
    files=[ROOT/f'build/g2-coach-assignment-{name}.bin' for name in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
    for path in files:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(native),win(ROOT/'game/cm0102.exe'),win(path)])
    assert files[0].read_bytes()==files[1].read_bytes()
    output,_=run([str(checker),str(files[0])]);assert 'cases=8192 coach_assignment=true mismatches=0' in output
    raw=bytearray(files[0].read_bytes());raw[12+1688]^=1;bad=ROOT/'build/g2-coach-assignment-mutated.bin';bad.write_bytes(raw)
    rejected=subprocess.run([str(checker),str(bad)],cwd=ROOT,capture_output=True,text=True);assert rejected.returncode==3 and 'mismatch' in rejected.stderr
    sources=['tools/penalty_oracle/coach_assignment.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_coach_assignment.py','tools/check_coach_assignment/main.odin','src/sim/geometry/coach_assignment.odin']
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,original_function='006E2000',cases=8192,mismatches=0,repeat_identical=True,single_bit_mutation_detected=True,original_heap_adapters=['00945501 uses calloc','009452CA uses free'],test_rating_adapter='006E2F20 uses a deterministic controlled matrix in this oracle only',checker_stdout=output,corpus_sha256=digest(files[0]),oracle_sha256=digest(native),sources_sha256={p:digest(ROOT/p) for p in sources},scope='Validates original assignment for candidate_count>=position_count, enough valid candidates, no reserve recursion, no human preference list. Includes greedy choices, duplicate resolution, signed-short loss and pair swaps. Does not validate006E2F20 player ratings and supplies no recorded native answers to production G2.')
    (ROOT/'research/experiments/coach-assignment-2026-11-09.json').write_text(json.dumps(report,indent=2)+'\n');print(output.strip(),flush=True)
if __name__=='__main__':main()
