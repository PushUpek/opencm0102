#!/usr/bin/env python3
"""Compare actual 00711370..00711442, including original RNG, against Odin."""
import json,struct,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,digest,run

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    (ROOT/'build/choice_caller_shared.h').write_text((ROOT/'tools/penalty_oracle/choice_caller.c').read_text().split('int main(int argc,char **argv){',1)[0])
    exe=ROOT/'build/decision_tactic_gate.exe'
    run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Ibuild','-Itools/penalty_oracle','-Wl,--image-base,0x10000000','tools/penalty_oracle/decision_tactic_gate.c','-o',str(exe)])
    original=ROOT/'build/decision-tactic-gate.bin';repeat=ROOT/'build/decision-tactic-gate-repeat.bin'
    wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];win=lambda p:'Z:'+str(p).replace('/','\\')
    for path in (original,repeat):run(wine+[str(exe),win(ROOT/'game/cm0102.exe'),win(path)])
    raw=original.read_bytes();assert raw==repeat.read_bytes()
    run(['/opt/homebrew/bin/odin','build','tools/check_decision_tactic_gate','-out:build/check_decision_tactic_gate'])
    checker=ROOT/'build/check_decision_tactic_gate';table=ROOT/'build/random-table.bin'
    output,_=run([str(checker),str(original),str(table)]);print(output)
    cases=[];pos=16
    for k in range(27648):
        row=struct.unpack_from('<16I',raw,pos);assert row[0]==k
        cases.append((pos,row));pos+=1600+row[15]*44
    assert pos==len(raw)
    drawn=next((p,v) for p,v in cases if v[15]);skipped=next((p,v) for p,v in cases if not v[15]);changed=next((p,v) for p,v in cases if raw[p+64+0x14:p+64+0x18]!=raw[p+832+0x14:p+832+0x18])
    p=drawn[0];c=changed[0];s=skipped[0]
    tests=[('BL',p+44),('RNG_after',p+48),('draw_bound',p+1600+12),('draw_result',p+1600+16),('draw_site',p+1600),('score_14',c+832+0x14),('score_44',c+832+0x44),('unchanged_frame',s+832+0x50),('attribute_input',c+24),('tactic_input',p+9)]
    bad=ROOT/'build/decision-tactic-gate-mutated.bin';bad.write_bytes(raw);mutations={}
    for name,offset in tests:
        with bad.open('r+b') as f:f.seek(offset);f.write(bytes([raw[offset]^ (4 if name=='tactic_input' else 1)]))
        try:
            r=subprocess.run([str(checker),str(bad),str(table)],capture_output=True,text=True)
            assert r.returncode==3,(name,r.stdout,r.stderr);mutations[name]=True
        finally:
            with bad.open('r+b') as f:f.seek(offset);f.write(raw[offset:offset+1])
    sources=['src/sim/geometry/decision_tactic_gate.odin','src/sim/geometry/decision_step.odin','src/sim/random/traced.odin','src/sim/random/stream.odin','tools/check_decision_tactic_gate/main.odin','tools/penalty_oracle/decision_tactic_gate.c','tools/penalty_oracle/choice_caller.c','tools/penalty_oracle/main.c','tools/penalty_oracle/choice_relocations.inc','tools/penalty_oracle/run_decision_tactic_gate.py','research/functions/decision-tactic-static.json']
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,start='00711370',end_exclusive='00711442',cases=27648,precision=[24,53,64],baseline_observer_mismatches=0,repeat_identical=True,checker_output=output.strip(),mutations_detected=mutations,corpus_sha256=digest(original),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Standalone original-code gate with signed coordinates/attributes, both sides and tactic flag states; not integrated with previous dispatcher span.','Original RNG is real; observer/baseline compare full frame, BL and RNG; source record and x87 CW/TOP preserved.','No live-game invocation or full-match equivalence claimed.'])
    (ROOT/'research/experiments/decision-tactic-gate-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:v for k,v in report.items() if k!='sources_sha256'}))
if __name__=='__main__':main()
