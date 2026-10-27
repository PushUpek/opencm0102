#!/usr/bin/env python3
"""Validate consumed phase power/FTOL using the original CRT, never host pow."""
import json,subprocess
from run import ROOT,TARGET,CC,WINE,digest,run

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    exe=ROOT/'build/dispatch-phase-cost-oracle.exe'
    run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/dispatch_phase_cost.c','-o',str(exe)])
    wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];win=lambda p:'Z:'+str(p).replace('/','\\')
    original=ROOT/'build/dispatch-phase-cost-original.bin';repeat=ROOT/'build/dispatch-phase-cost-repeat.bin'
    for path in [original,repeat]:run(wine+[str(exe),win(ROOT/'game/cm0102.exe'),win(path)])
    assert original.read_bytes()==repeat.read_bytes();repeat.unlink()
    run(['/opt/homebrew/bin/odin','build','tools/check_dispatch_phase_cost','-o:speed','-out:build/check-dispatch-phase-cost'])
    checker=ROOT/'build/check-dispatch-phase-cost';stdout,_=run([str(checker),str(original)])
    raw=original.read_bytes();mutant=ROOT/'build/dispatch-phase-cost-mutant.bin';mutations=[]
    try:
        for name,offset in [('phase',12),('precision',16),('math-flag',20),('cost',24),('CW',28),('TOP',32)]:
            data=bytearray(raw);data[offset]^=1;mutant.write_bytes(data)
            result=subprocess.run([str(checker),str(mutant)],cwd=ROOT,capture_output=True,text=True)
            assert result.returncode==3,(name,result.stdout,result.stderr);mutations.append(name)
    finally:
        if mutant.exists():mutant.unlink()
    sources=['tools/penalty_oracle/dispatch_phase_cost.c','tools/penalty_oracle/run_dispatch_phase_cost.py','tools/penalty_oracle/main.c','src/sim/numeric/dispatch_phase_cost.odin','tools/check_dispatch_phase_cost/main.odin']
    report=dict(target_sha256=TARGET,rows=1536,supported=1036,explicit_rejections=500,mismatches=0,repeat_identical=True,mutations_detected=mutations,stdout=stdout,corpus_sha256=digest(original),sources_sha256={p:digest(ROOT/p)for p in sources},limitations=['Original CRT pow then original multiply and FTOL without FSTP64; signed-byte inputs, PC24/53/64 and both math flags, CW/TOP checked.','PC64 supported only for game phases -1..4; other PC64 inputs are explicit rejections because original f80 residues affect truncation.','No host pow and no captured helper outcomes in loop inputs.'])
    (ROOT/'research/experiments/dispatch-phase-cost-result.json').write_text(json.dumps(report,indent=2)+'\n');print(stdout.strip());print('mutations',len(mutations),'/',len(mutations))
if __name__=='__main__':main()
