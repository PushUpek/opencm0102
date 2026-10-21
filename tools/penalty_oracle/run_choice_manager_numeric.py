#!/usr/bin/env python3
"""Compare the actual manager F1 numeric sequence, with original ftol."""
import json,struct,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,digest,run

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    run(['python3','tools/choice_audit/run.py'])
    exe=ROOT/'build/choice_manager_numeric_oracle.exe'
    run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/choice_manager_numeric.c','-o',str(exe)])
    wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];win=lambda p:'Z:'+str(p).replace('/','\\')
    original=ROOT/'build/choice-manager-numeric-original.bin';repeat=ROOT/'build/choice-manager-numeric-repeat.bin'
    for path in (original,repeat):run(wine+[str(exe),win(ROOT/'game/cm0102.exe'),win(path)])
    raw=original.read_bytes();assert raw==repeat.read_bytes()
    run(['/opt/homebrew/bin/odin','build','tools/check_choice_manager_numeric','-out:build/check_choice_manager_numeric']);checker=ROOT/'build/check_choice_manager_numeric';output,_=run([str(checker),str(original)]);print(output)
    mutations={};bad=ROOT/'build/choice-manager-numeric-mutated.bin'
    for name,offset in [('precision',0),('input',4),('integer',8),('raw_value',12)]:
        changed=bytearray(raw);changed[12+offset]^=1;bad.write_bytes(changed);p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);assert p.returncode==3,(name,p.stdout,p.stderr);mutations[name]=True
    rows=[raw[12+i*22:12+(i+1)*22] for i in range(12288)];span=4096
    sources=['src/sim/numeric/choice_manager.odin','src/sim/numeric/dyadic.odin','src/sim/numeric/neighbor_score.odin','tools/check_choice_manager_numeric/main.odin','tools/penalty_oracle/choice_manager_numeric.c','tools/penalty_oracle/run_choice_manager_numeric.py','tools/penalty_oracle/main.c']
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,scope='Original 006C70F7..006C710C including actual ftol, not complete manager block',cases=12288,comparisons=24576,mismatches=0,repeat_identical=True,precision=[24,53,64],raw_precision_sensitive_inputs=sum(len({rows[i+pc*span][12:22] for pc in range(3)})>1 for i in range(span)),integer_precision_sensitive_inputs=sum(len({rows[i+pc*span][8:12] for pc in range(3)})>1 for i in range(span)),mutations_detected=mutations,control_and_stack_preserved=True,corpus_sha256=digest(original),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Zero or finite absolute F1 in 2^-16..5000; no NaN, infinity, subnormal or smaller magnitude.','4096 values including the observed live 0x3e00d1b6, not exhaustive f32 coverage or live inputs.','Private RET boundary, passive f80 observer and actual original converter; shared PE loader patches unrelated unused penalty fragment.','Manager branch selection, metadata, lookup identities and full-caller checkpoint remain separate work.'])
    (ROOT/'research/experiments/choice-manager-numeric-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:v for k,v in report.items() if k!='sources_sha256'}))
if __name__=='__main__':main()
