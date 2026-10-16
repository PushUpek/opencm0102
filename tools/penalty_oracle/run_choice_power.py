#!/usr/bin/env python3
"""Verify the reachable pow/multiply/ftol block with original x87 instructions."""
import json,struct,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,digest,run

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    exe=ROOT/'build/choice_power_oracle.exe'
    run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/choice_power.c','-o',str(exe)])
    wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];win=lambda p:'Z:'+str(p).replace('/','\\')
    original=ROOT/'build/choice-power-original.bin';repeat=ROOT/'build/choice-power-repeat.bin'
    for path in (original,repeat):run(wine+[str(exe),win(ROOT/'game/cm0102.exe'),win(path)])
    raw=original.read_bytes();assert raw==repeat.read_bytes()
    run(['/opt/homebrew/bin/odin','build','tools/check_choice_power','-out:build/check_choice_power']);checker=ROOT/'build/check_choice_power'
    output,_=run([str(checker),str(original)]);print(output.strip())
    mutations={};bad=ROOT/'build/choice-power-mutated.bin'
    for name,offset in [('count',0),('precision',1),('math_flag',2),('stack_depth',3),('sticky_precision',4),('return',5)]:
        changed=bytearray(raw);changed[12+offset]^=8 if offset in (0,2,3,4) else 1;bad.write_bytes(changed);p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);assert p.returncode==3,(name,p.stdout,p.stderr);mutations[name]=True
    observations={}
    for k in range(180):
        b=raw[12+k*29:12+(k+1)*29];key=f'count={b[0]},pc={b[1]}'
        item=dict(result=struct.unpack_from('<i',b,5)[0],power_f80_le=b[9:19].hex(),scaled_f80_le=b[19:29].hex())
        if key in observations:assert observations[key]==item
        observations[key]=item
    sources=['src/sim/numeric/choice_power.odin','tools/check_choice_power/main.odin','tools/penalty_oracle/choice_power.c','tools/penalty_oracle/run_choice_power.py','tools/penalty_oracle/main.c','research/functions/choice-power-static.json']
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,scope='006C76A1..006C76BD, reachable count 0..2, pow then multiply 100 then ftol',cases=180,mismatches=0,repeat_identical=True,precision=[24,53,64],math_flag_values=[0,1],initial_x87_stack_depths=list(range(5)),initial_precision_sticky=[False,True],observations=observations,mutations_detected=mutations,x87_control_and_stack_preserved=True,lower_stack_sentinels_preserved=True,corpus_sha256=digest(original),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Caller count comes from a nonnegative 20-record scan, max 60; pow branch requires count<3.','Masked exceptions, nearest-even PC24/53/64. Other rounding modes and generic pow inputs are outside scope.','Raw f80 observations document this Wine/x87 host; the port promises only consumed integer EAX, not transcendental intermediates.','Original positive finite CRT path executed without error callback mocks; absolute references on the reachable path are fingerprinted and rebased.','Shared loader patches an unrelated unused penalty fragment; a private fragment return and two passive observers delimit the original caller block.','Full candidate choice and live equality remain open.'])
    (ROOT/'research/experiments/choice-power-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:v for k,v in report.items() if k not in ('sources_sha256','observations')}))
if __name__=='__main__':main()
