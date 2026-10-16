#!/usr/bin/env python3
"""Run the original 00713E90 closure and compare every observable with Odin."""
import json,struct,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,digest,run

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    exe=ROOT/'build/action_direction_oracle.exe'
    run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/action_direction.c','-o',str(exe)])
    wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];win=lambda p:'Z:'+str(p).replace('/','\\')
    original=ROOT/'build/action-direction-original.bin';repeat=ROOT/'build/action-direction-repeat.bin'
    for path in (original,repeat):run(wine+[str(exe),win(ROOT/'game/cm0102.exe'),win(path)])
    raw=original.read_bytes();assert raw==repeat.read_bytes()
    run(['/opt/homebrew/bin/odin','build','tools/check_action_direction','-out:build/check_action_direction']);checker=ROOT/'build/check_action_direction'
    output,_=run([str(checker),str(original)]);print(output.strip())
    mutations={};bad=ROOT/'build/action-direction-mutated.bin'
    for name,offset in [('return',24),('short_output',25),('threshold_called',27),('threshold',28),('signed_delta',32),('argument',15),('current_angle',7)]:
        changed=bytearray(raw);changed[12+offset]^=1;bad.write_bytes(changed);p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);assert p.returncode==3,(name,p.stdout,p.stderr);mutations[name]=True
    rows=[raw[12+i*34:12+(i+1)*34] for i in range(196608)]
    sensitive=sum(len({r[28:32] for r in rows[k:k+3]})>1 for k in range(0,len(rows),3))
    results={str(v):sum(r[24]==v for r in rows) for v in range(256)};results={k:v for k,v in results.items() if v}
    sources=['src/sim/numeric/action_threshold.odin','src/sim/numeric/angle_threshold.odin','src/sim/numeric/dyadic.odin','src/sim/geometry/action_direction.odin','tools/check_action_direction/main.odin','tools/penalty_oracle/action_direction.c','tools/penalty_oracle/run_action_direction.py','tools/penalty_oracle/main.c','research/functions/action-direction-static.json']
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,function='00713E90 -> 006CB6C0 / 00945640',cases=196608,all_65536_action_words_each_pc=True,precision=[24,53,64],mismatches=0,repeat_identical=True,threshold_precision_sensitive_inputs=sensitive,return_counts=results,bypass_cases=sum(not r[27] for r in rows),mutations_detected=mutations,output_word_canaries_preserved=True,subject_preserved=True,x87_control_and_stack_preserved=True,corpus_sha256=digest(original),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Finite numeric arguments: zero or magnitude 2^-32..5000; nearest-even PC24/53/64.','Valid non-aliasing output, subject, backing record and match; pitch coordinates; selected runtime angle word is an explicit input.','Shared PE loader patches an unrelated unused penalty fragment; applicable calls execute original instructions with three fingerprinted data relocations and one passive threshold observer.','No full 006C6A30 candidate selection or live equality.'])
    (ROOT/'research/experiments/action-direction-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:v for k,v in report.items() if k not in ('sources_sha256','return_counts')}))
if __name__=='__main__':main()
