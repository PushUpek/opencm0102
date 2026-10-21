#!/usr/bin/env python3
"""Original score-margin block vs independent Odin, signed and wrap boundaries."""
import json,struct,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    shared=(ROOT/'tools/penalty_oracle/choice_caller.c').read_text().split('int main(int argc,char **argv){',1)[0]
    (ROOT/'build/decision_choice_shared.h').write_text(shared)
    exe=ROOT/'build/decision-score-margin-oracle.exe'
    run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wno-unused-function','-Ibuild','-Itools/penalty_oracle','-Wl,--image-base,0x10000000','tools/penalty_oracle/decision_score_margin.c','-o',str(exe)])
    paths=[ROOT/f'build/decision-score-margin-{label}.bin' for label in ('original','repeat')]
    for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(exe),'Z:'+str(ROOT/'game/cm0102.exe').replace('/','\\'),'Z:'+str(p).replace('/','\\')])
    raw=paths[0].read_bytes();assert raw==paths[1].read_bytes();assert struct.unpack_from('<4I',raw)==(0x314d5344,27648,768,44)
    run([ODIN,'build','tools/check_decision_score_margin','-out:build/check_decision_score_margin'])
    checker=ROOT/'build/check_decision_score_margin';table=ROOT/'build/random-table.bin'
    output,_=run([str(checker),str(paths[0]),str(table)]);assert 'mismatches=0' in output
    rows=[];pos=16;coverage={k:0 for k in ('negative_bound','zero_bound','positive_bound','draw_less_one','draw_ge_one','wrap_0_to_255','role_one_skipped','invalid_slot_rng','delta_minus3','delta_minus2','delta_minus1')}
    for k in range(27648):
        start=pos;row=struct.unpack_from('<16I',raw,pos);assert row[0]==k;pos+=1600;dc=row[15];draw=pos;pos+=44*dc;rows.append((start,draw,row))
        slot=struct.unpack('<i',struct.pack('<I',row[4]))[0];delta=struct.unpack_from('<b',raw,start+64+0x4b)[0]-struct.unpack_from('<b',raw,start+64+0x4a)[0]
        if delta in (-3,-2,-1):coverage[{-3:'delta_minus3',-2:'delta_minus2',-1:'delta_minus1'}[delta]]+=1
        if row[7]==0 and row[11]==255:coverage['wrap_0_to_255']+=1
        if row[3]==5 and 0<=slot<11 and row[5]==1:assert dc==0;coverage['role_one_skipped']+=1
        if row[3]==5 and not 0<=slot<11:assert dc>0;coverage['invalid_slot_rng']+=1
        if dc:
            bound,result=struct.unpack_from('<ii',raw,draw+12);coverage['negative_bound' if bound<0 else 'zero_bound' if bound==0 else 'positive_bound']+=1;coverage['draw_less_one' if result<1 else 'draw_ge_one']+=1
    assert pos==len(raw) and all(coverage.values()),coverage
    active=next(x for x in rows if x[2][15]);wrapped=next(x for x in rows if x[2][7]==0 and x[2][11]==255)
    tests=[('frame10',active[0]+832+0x10),('frame30',active[0]+832+0x30),('frame_preserved',active[0]+832+0x20),('source100',wrapped[0]+44),('RNG_final',active[0]+48),('RNG_site',active[1]),('RNG_bound',active[1]+12),('RNG_result',active[1]+16),('RNG_before',active[1]+20),('RNG_after',active[1]+32),('input_record5b',active[0]+24)]
    mutated=ROOT/'build/decision-score-margin-mutated.bin';mutated.write_bytes(raw);mutations={}
    for name,offset in tests:
        with mutated.open('r+b') as f:f.seek(offset);f.write(bytes([raw[offset]^1]))
        try:
            result=subprocess.run([str(checker),str(mutated),str(table)],capture_output=True,text=True);assert result.returncode==3,(name,result.stdout,result.stderr);mutations[name]=True
        finally:
            with mutated.open('r+b') as f:f.seek(offset);f.write(raw[offset:offset+1])
    sources=['tools/penalty_oracle/decision_score_margin.c','tools/penalty_oracle/decision_choice.c','tools/penalty_oracle/choice_caller.c','tools/penalty_oracle/choice_relocations.inc','tools/penalty_oracle/run_decision_score_margin.py','tools/check_decision_score_margin/main.odin','src/sim/geometry/decision_score_margin.odin','src/sim/geometry/role_cache_step.odin']
    assert all((ROOT/s).exists() for s in sources);sources+=['src/sim/random/'+p.name for p in (ROOT/'src/sim/random').glob('*.odin')]
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,start='007116A7',end_exclusive='00711761',cases=27648,precision=[24,53,64],repeat_identical=True,baseline_observer_mismatches=0,checker_output=output,coverage=coverage,mutations_detected=mutations,corpus_sha256=digest(paths[0]),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Constructed valid match pointers, both sides, slot and role-word boundaries; null match would already be dereferenced at entry and is not an executable path.','Actual original role lookup and RNG are executed. Full frame, source byte, ordered draws and generator state compared; no helper results supplied to Odin.','Native baseline/observer compare full frame, tracked registers and generator. Entire 1 MiB arena checked for any write beyond source+100.','Isolated block, not a live match or complete dispatcher.'])
    (ROOT/'research/experiments/decision-score-margin-result.json').write_text(json.dumps(report,indent=2)+'\n');print(output);print(json.dumps(coverage))
if __name__=='__main__':main()
