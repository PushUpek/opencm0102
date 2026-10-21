#!/usr/bin/env python3
"""Compare actual original dispatcher + pressure/context + full choice with Odin."""
import argparse,json,re,struct,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,digest,run

def parse(raw,action=False):
    assert struct.unpack_from('<4I',raw)==(0x31504344,432,768,44)
    pos=16;cases=[]
    for k in range(432):
        start=pos;row=struct.unpack_from('<8I',raw,pos);pos+=32;assert row[0]==k and row[3]==1048576
        arena=pos;pos+=row[3];before=pos;pos+=768;result=pos;values=struct.unpack_from('<14I',raw,pos);pos+=56;after=pos;pos+=768;payload=pos;pos+=892;world=pos;pos+=17848 if action else 0;draws=pos;pos+=values[7]*44
        cases.append(dict(start=start,row=row,arena=arena,before=before,result=result,values=values,after=after,payload=payload,world=world,draws=draws))
    assert pos==len(raw)
    return cases

def main():
    parser=argparse.ArgumentParser(description=__doc__);parser.add_argument('--tactic-gate',action='store_true');parser.add_argument('--action-score',action='store_true');parser.add_argument('--score-margin',action='store_true');parser.add_argument('--distance-adjust',action='store_true');args=parser.parse_args();distance=args.distance_adjust;margin=args.score_margin or distance;action=args.action_score or margin;gate=args.tactic_gate or action
    label='decision-distance-step' if distance else 'decision-score-margin-step' if margin else 'decision-action-score' if action else 'decision-choice-tactic' if gate else 'decision-choice'
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    shared=(ROOT/'tools/penalty_oracle/choice_caller.c').read_text().split('int main(int argc,char **argv){',1)[0]
    shared=shared.replace('static Patch patches[128];','static Patch patches[192];').replace('if(patch_count>128)','if(patch_count>192)')
    (ROOT/'build/decision_choice_shared.h').write_text(shared)
    exe=ROOT/('build/'+label+'-oracle.exe')
    run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation',*(['-DWITH_TACTIC_GATE'] if gate else []),*(['-DWITH_ACTION_SCORE'] if action else []),*(['-DWITH_SCORE_MARGIN'] if margin else []),*(['-DWITH_DISTANCE_ADJUST'] if distance else []),'-Ibuild','-Itools/penalty_oracle','-Wl,--image-base,0x10000000','tools/penalty_oracle/decision_choice.c','-o',str(exe)])
    wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];win=lambda p:'Z:'+str(p).replace('/','\\')
    original=ROOT/('build/'+label+'-original.bin');repeat=ROOT/('build/'+label+'-repeat.bin')
    for path in (original,repeat):run(wine+[str(exe),win(ROOT/'game/cm0102.exe'),win(path)])
    raw=original.read_bytes();assert raw==repeat.read_bytes();cases=parse(raw,action)
    package=ROOT/'build/check_decision_choice_sources';package.mkdir(exist_ok=True)
    (package/'main.odin').write_text((ROOT/'tools/check_decision_choice/main.odin').read_text())
    (package/'fixture.odin').write_text((ROOT/'tools/check_choice_caller/full_replay.odin').read_text())
    run(['/opt/homebrew/bin/odin','build',str(package),'-out:build/check_decision_choice'])
    checker=ROOT/'build/check_decision_choice';table=ROOT/'build/random-table.bin'
    check_args=['distance'] if distance else ['margin'] if margin else ['action'] if action else ['tactic'] if gate else []
    output,_=run([str(checker),str(original),str(table),*check_args]);print(output)
    assert 'mismatches=0' in output
    normal=next(c for c in cases if c['values'][13] and c['values'][7]);appended=next(c for c in cases if c['values'][12]);attack=next(c for c in cases if c['values'][13]==0x711309)
    tests=[('player_word',cases[0]['result']),('cached_identity',normal['result']+12),('BL',normal['result']+8),('RNG_after',normal['result']+16),('frame_score',normal['after']+0x28),('frame_scaled_score',normal['after']+0x30),('choice_pointer',normal['after']+0x58),('choice_action',normal['after']+0x8c),('choice_site',attack['result']+52),('list_payload',appended['payload']+0x2b),('draw_bound',normal['draws']+12),('draw_result',normal['draws']+16),('pressure_input',appended['arena']+0x4796+0x107)]
    if gate:tests=[t for t in tests if t[0]!='cached_identity']+[('tactic_attribute',normal['arena']+(struct.unpack_from('<I',raw,normal['arena']+0xf582)[0]-0x20000000)+0x106),('gate_frame',normal['after']+0x14)]
    if action:
        shot=next(c for c in cases if any(struct.unpack_from('<I',raw,c['draws']+44*j)[0] in (0x70149f,0x7013d4) for j in range(c['values'][7])))
        subject=(struct.unpack_from('<I',raw,shot['arena']+0xf582)[0]-0x20004796)//446
        direct=next(j for j in range(shot['values'][7]) if struct.unpack_from('<I',raw,shot['draws']+44*j)[0]==0x7115c2)
        tests=[t for t in tests if t[0]!='tactic_attribute']+[('shot_frame',shot['after']+0xa4),('shot_output_action',shot['after']+0x88),('shot_message',shot['after']+0x64),('shot_word39',shot['world']+subject*446+0x39),('keeper_cache',shot['world']+17840),('shot_RNG_bound',shot['draws']+direct*44+12),('shot_RNG_result',shot['draws']+direct*44+16)]
    if margin:
        changed=next(c for c in cases if raw[c['arena']+0x4796+((struct.unpack_from('<I',raw,c['arena']+0xf582)[0]-0x20004796)//446)*446+0x100]!=raw[c['world']+((struct.unpack_from('<I',raw,c['arena']+0xf582)[0]-0x20004796)//446)*446+0x100])
        subject=(struct.unpack_from('<I',raw,changed['arena']+0xf582)[0]-0x20004796)//446
        margin_case=next(c for c in cases if any(struct.unpack_from('<I',raw,c['draws']+44*j)[0]==0x711714 for j in range(c['values'][7])))
        margin_draw=next(j for j in range(margin_case['values'][7]) if struct.unpack_from('<I',raw,margin_case['draws']+44*j)[0]==0x711714)
        tests += [('margin_source100',changed['world']+subject*446+0x100),('margin_frame10',changed['after']+0x10),('margin_RNG_site',margin_case['draws']+44*margin_draw),('margin_RNG_bound',margin_case['draws']+44*margin_draw+12),('margin_RNG_result',margin_case['draws']+44*margin_draw+16)]
    if distance:
        power=next(c for c in cases if any(struct.unpack_from('<I',raw,c['draws']+44*j)[0]==0x7117bf for j in range(c['values'][7])))
        overlap=next(c for c in cases if any(struct.unpack_from('<I',raw,c['draws']+44*j)[0]==0x711896 for j in range(c['values'][7])))
        direct=next(j for j in range(overlap['values'][7]) if struct.unpack_from('<I',raw,overlap['draws']+44*j)[0]==0x711896)
        tests += [('distance_power_double',power['after']+0x9c),('distance_score14',power['after']+0x14),('distance_local20',power['after']+0x20),('distance_attribute_copy',power['after']+0x28),('distance_overlap_flag',overlap['after']+0x4c),('distance_RNG_site',overlap['draws']+44*direct),('distance_RNG_bound',overlap['draws']+44*direct+12),('distance_RNG_result',overlap['draws']+44*direct+16)]
    mutations={};bad=ROOT/'build/decision-choice-mutated.bin';bad.write_bytes(raw)
    for name,offset in tests:
        with bad.open('r+b') as f:f.seek(offset);f.write(bytes([raw[offset]^1]))
        try:
            result=subprocess.run([str(checker),str(bad),str(table),*check_args],capture_output=True,text=True);assert result.returncode==3,(name,result.stdout,result.stderr);mutations[name]=True
        finally:
            with bad.open('r+b') as f:f.seek(offset);f.write(raw[offset:offset+1])
    sites={}
    for c in cases:
        for j in range(c['values'][7]):
            site=struct.unpack_from('<I',raw,c['draws']+44*j)[0];key=f'{site:08X}';sites[key]=sites.get(key,0)+1
    assert all(sites.get(k,0)>0 for k in ('007111A9','006C6AC1','006C6AE3','006C82C2'))
    if action:assert all(sites.get(k,0)>0 for k in ('00711527','00711574','007115C2','007115F5','00700D30','0070149F','007013D4'))
    if distance:assert all(sites.get(s,0)>0 for s in ('007117BF','00711896','007118AF'))
    if margin:assert sites.get('00711714',0)>0
    sources=['tools/penalty_oracle/main.c','tools/penalty_oracle/choice_numeric_sites.inc','src/sim/geometry/decision_distance_adjust.odin','tools/penalty_oracle/decision_distance_relocations.inc','src/sim/geometry/decision_score_margin.odin','src/sim/geometry/decision_action_score.odin','src/sim/geometry/shot_score.odin','src/sim/geometry/shot_base.odin','src/sim/geometry/shot_selection.odin','src/sim/geometry/keeper_lookup.odin','src/sim/numeric/shot_binary.odin','src/sim/numeric/shot_base.odin','src/sim/numeric/shot_corrections.odin','tools/penalty_oracle/decision_action_relocations.inc','tools/penalty_oracle/shot_selection_relocations.inc','tools/penalty_oracle/shot_base_relocations.inc','tools/penalty_oracle/shot_score_relocations.inc','src/sim/geometry/decision_tactic_gate.odin','src/sim/geometry/decision_choice_followup.odin','src/sim/geometry/decision_step.odin','src/sim/geometry/pressure.odin','src/sim/geometry/score_context.odin','src/sim/geometry/corridor.odin','src/sim/geometry/choice_caller.odin','tools/check_decision_choice/main.odin','tools/check_choice_caller/full_replay.odin','tools/penalty_oracle/decision_choice.c','tools/penalty_oracle/choice_caller.c','tools/penalty_oracle/choice_relocations.inc','tools/penalty_oracle/pressure_relocations.inc','tools/penalty_oracle/run_decision_choice.py','research/functions/decision-followup-static.json','research/functions/decision-continuation-static.json']
    sources=sorted(set(sources+[str(p.relative_to(ROOT)) for folder in ('geometry','numeric','random','records') for p in (ROOT/'src/sim'/folder).glob('*.odin')]))
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,start='007110BB',end_exclusive='007118EA' if distance else '00711761' if margin else '007116A7' if action else '00711442' if gate else '00711370',cases=432,precision=[24,53,64],baseline_observer_mismatches=0,repeat_identical=True,independent_composed_dispatcher=True,checker_output=output.strip(),choice_sites={f'{site:08X}':sum(c['values'][13]==site for c in cases) for site in (0x711296,0x711309)},RNG_sites=sites,mutations_detected=mutations,corpus_sha256=digest(original),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['144 constructed fixture graphs under three PCs, selected from previously validated full-caller scenarios; no claim of all dispatcher branches.','Actual original pressure and HeapAlloc/list append calls are executed; list pointer identity is normalized, all appended record bytes are compared.','Original baseline/observer equality covers complete arena, normalized frame/list payloads, registers and RNG; all player and keeper-cache writes compared independently.' if action else 'Original baseline/observer equality covers complete arena, normalized frame/list payloads, registers and RNG; only source+29 and match+8EB2 arena writes are allowed.','Includes distance correction with original CRT power and all three RNG sites; stops at 007118EA.' if distance else 'Includes complete original action scoring and margin block; stops at 00711761.' if margin else 'Includes complete original shot helper and action scoring; stops at 007116A7.' if action else 'Includes original tactic gate, stops before shot/action scores at 00711442.' if gate else 'Stops before original tactic-dependent branch at 00711370.','This is isolated original-code replay with synthetic inputs, not a live-match trace or full-match validation.'])
    (ROOT/('research/experiments/'+label+'-result.json')).write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:v for k,v in report.items() if k not in ('sources_sha256','limitations')}))
if __name__=='__main__':main()
