#!/usr/bin/env python3
"""Wider original-x87 comparison of the first two caller score sequences."""
import json,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,digest,run

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    exe=ROOT/'build/choice_initial_numeric_oracle.exe'
    run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/choice_initial_numeric.c','-o',str(exe)])
    wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];win=lambda p:'Z:'+str(p).replace('/','\\')
    original=ROOT/'build/choice-initial-numeric-original.bin';repeat=ROOT/'build/choice-initial-numeric-repeat.bin'
    for path in (original,repeat):run(wine+[str(exe),win(ROOT/'game/cm0102.exe'),win(path)])
    raw=original.read_bytes();assert raw==repeat.read_bytes()
    run(['/opt/homebrew/bin/odin','build','tools/check_choice_initial_numeric','-out:build/check_choice_initial_numeric']);checker=ROOT/'build/check_choice_initial_numeric';output,_=run([str(checker),str(original)]);print(output)
    mutations={};bad=ROOT/'build/choice-initial-numeric-mutated.bin'
    for name,offset in [('distance_integer',14),('quality_integer',18),('distance_raw',22),('quality_raw',32),('signed_word',8),('float_domain',10)]:
        changed=bytearray(raw);changed[12+offset]^=1;bad.write_bytes(changed);p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);assert p.returncode==3,(name,p.stdout,p.stderr);mutations[name]=True
    rows=[raw[12+i*42:12+(i+1)*42] for i in range(104640)];span=34880
    raw_sensitive=sum(len({rows[i+pc*span][22:42] for pc in range(3)})>1 for i in range(span));integer_sensitive=sum(len({rows[i+pc*span][14:22] for pc in range(3)})>1 for i in range(span))
    sources=['src/sim/numeric/choice_initial.odin','src/sim/numeric/angle_threshold.odin','src/sim/numeric/neighbor_score.odin','src/sim/numeric/dyadic.odin','tools/check_choice_initial_numeric/main.odin','tools/penalty_oracle/choice_initial_numeric.c','tools/penalty_oracle/run_choice_initial_numeric.py','tools/penalty_oracle/main.c']
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,scope='Original 006C6E47..006C6E5F and 006C6EB2..006C6ED1, including original ftol',cases=104640,comparisons=418560,mismatches=0,repeat_identical=True,precision=[24,53,64],distance_inputs=109,signed_word_inputs=16,float_inputs=20,raw_precision_sensitive_inputs=raw_sensitive,integer_precision_sensitive_inputs=integer_sensitive,mutations_detected=mutations,control_and_stack_preserved=True,corpus_sha256=digest(original),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Distance zero or finite 1..5000; quality f32 zero or finite magnitude 2^-32..32768; signed word i16.','Original sequence boundaries use private returns; ftol observer preserves f80 and executes actual original converter.','Four constant operands and both calls fingerprinted; shared loader patches an unrelated unused penalty fragment.','Position and nearest-opponent search are compared separately through full-caller initial checkpoints.','This report only validates two conversion sequences; full caller and actual live invocations have separate reports.'])
    (ROOT/'research/experiments/choice-initial-numeric-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:v for k,v in report.items() if k!='sources_sha256'}))
if __name__=='__main__':main()
