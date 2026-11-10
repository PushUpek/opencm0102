#!/usr/bin/env python3
"""Compare the position component of006E2F20 against original instructions."""
import json
import subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,run,digest

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    native=ROOT/'build/coach_role_fit_original.exe'
    checker=ROOT/'build/g2-check-coach-role-fit'
    run([CC,'-O0','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/coach_role_fit.c','-o',str(native)])
    run(['/opt/homebrew/bin/odin','build','tools/check_coach_role_fit','-o:speed','-out:'+str(checker)])
    files=[ROOT/f'build/g2-coach-role-fit-{name}.bin' for name in ['original','repeat']]
    win=lambda p:'Z:'+str(p).replace('/','\\')
    for path in files:
        run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(native),win(ROOT/'game/cm0102.exe'),win(path)])
    assert files[0].read_bytes()==files[1].read_bytes()
    output,_=run([str(checker),str(files[0])])
    assert output=='cases=196608 coach_role_fit=true mismatches=0'
    raw=bytearray(files[0].read_bytes());raw[12+92]^=1
    bad=ROOT/'build/g2-coach-role-fit-mutated.bin';bad.write_bytes(raw)
    rejected=subprocess.run([str(checker),str(bad)],cwd=ROOT,capture_output=True,text=True)
    assert rejected.returncode==3 and 'mismatch' in rejected.stderr
    sources=['tools/penalty_oracle/coach_role_fit.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_coach_role_fit.py','tools/check_coach_role_fit/main.odin','src/sim/geometry/coach_role_fit.odin','src/sim/records/player_actual_role.odin']
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,
                original_range=['006E3076','006E3623'],cases=196608,precisions=[24,53,64],
                mismatches=0,repeat_identical=True,single_bit_mutation_detected=True,
                control_word_and_top_preserved=True,checker_stdout=output,
                corpus_sha256=digest(files[0]),oracle_sha256=digest(native),
                checker_sha256=digest(checker),sources_sha256={p:digest(ROOT/p) for p in sources},
                memory_adapters=['explicit register and stack slice inputs','19 immutable role-weight operands rebased','2 immutable half operands rebased','jump out before006E3623'],
                scope='Original005B7D20 actual role plus position suitability arithmetic inside006E2F20. Includes all13-bit target role masks, missing/goalkeeper/outfield actual-role classes, secondary roles, policy200/400, attribute0..20 and signed side bonuses. Actual role is a component input, not a replacement in production. Executes real CRT FTOL. No complete006E2F20, no live coach continuation, no extra completed G2 roots.')
    (ROOT/'research/experiments/coach-role-fit-2026-11-09.json').write_text(json.dumps(report,indent=2)+'\n')
    print(output,flush=True)

if __name__=='__main__':main()
