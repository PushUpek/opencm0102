#!/usr/bin/env python3
"""Replay full entry-held dispatcher captures; compare every net write and RNG."""
import argparse,copy,json,struct,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,digest
from check_decision_capture import frame,payload,index,u32,i16

def rng(v):return dict(zip(('crt','index','bias'),v))
def normalize_margin(model):
    old=model['previous'];margin=model['margin']
    old['action'].update(frame=margin['frame'],players=model['players'],random=margin['random'])
    old['margin_draws']=margin['draws']
    return old

def normalize_distance(model):
    old=normalize_margin(model['previous']);distance=model['distance']
    old['action'].update(frame=distance['frame'],bl=distance['bl'],random=distance['random'])
    old['distance_draws']=distance['draws'];old['distance_power_called']=distance['power_called'];old['distance_overlap_adjusted']=distance['overlap_adjusted']
    return old

def normalize_late(model):
    old=normalize_distance(model['previous']);late=model['late']
    old['action'].update(frame=late['frame'],bl=late['ebx']&255,random=late['random'])
    old['late_draws']=late['draws'];old['late_contract']=late;old['ebx_known_mask']=model['ebx_known_mask']
    return old

def traces(model):
    prior=model['previous']['step'];gate=model['previous']['gate'];action=model['action'];follow=prior['followup'];decision=prior['decision'];events=[]
    events += [dict(candidate=0xffffffff,record=r) for r in decision['draws']['records'][:decision['draws']['count']]]
    events += follow['choice']['draws'][:follow['choice']['draw_count']]
    events += [dict(candidate=0xffffffff,record=r) for r in gate['draws']['records'][:gate['draws']['count']]]
    direct=action['draws'][:action['draw_count']];split=action['before_shot_count'] if action['shot_called'] else len(direct)
    events += [dict(candidate=0xffffffff,record=r) for r in direct[:split]]
    events += [dict(candidate=0xffffffff,record=r) for r in action['shot']['selection']['draws'][:action['shot']['selection']['draw_count']]]
    events += [dict(candidate=0xffffffff,record=r) for r in direct[split:]]
    extra=model.get('margin_draws',dict(records=[],count=0));events += [dict(candidate=0xffffffff,record=r) for r in extra['records'][:extra['count']]]
    extra=model.get('distance_draws',dict(records=[],count=0));events += [dict(candidate=0xffffffff,record=r) for r in extra['records'][:extra['count']]]
    extra=model.get('late_draws',dict(records=[],count=0));events += [dict(candidate=0xffffffff,record=r) for r in extra['records'][:extra['count']]]
    return events

def compare(model,entry,exit,k):
    match=entry['match'];before=bytearray.fromhex(entry['match_hex']);after=bytes.fromhex(exit['match_hex']);action=model['action'];decision=model['previous']['step']['decision'];follow=model['previous']['step']['followup']
    expected_frame=frame(exit['frame_hex']);assert action['frame']==expected_frame,('frame',k,next((j,a,b) for j,(a,b) in enumerate(zip(action['frame'],expected_frame)) if a!=b))
    assert action['bl']==exit['bl'] and action['random']==rng(exit['rng']),('BL/final RNG',k)
    if 'late_contract' in model:
        late=model['late_contract'];mask=model['ebx_known_mask']
        assert exit['trace_version']==entry['trace_version']==4
        assert exit['exit_address']==late['exit_address'] and exit['stack_delta']==late['stack_delta'] and exit['pushed_argument']==late['pushed_argument'],('exit/stack/argument',k)
        assert exit['esp']==entry['esp']+late['stack_delta'] and exit['frame_esp']==entry['esp']==entry['frame_esp'],('logical frame ESP',k)
        assert exit['ebx_known_mask']==mask and (exit['ebx']&mask)==(late['ebx']&mask),('known EBX',k)
        assert exit['fixture_calls']==int(late['fixture_called']) and exit['context_calls']==int(late['context_called']),('late helper calls',k)
    expected_cached=entry['cached'];assert exit['cached']==expected_cached,('EBP cached identity',k)
    for j,player in enumerate(action['players']):before[0x4796+j*446:0x4796+(j+1)*446]=bytes(player)
    if follow['choice_called']:before[0x8eb2]=follow['choice']['match_flag']
    for side,token in enumerate(action['cached']):struct.pack_into('<I',before,0xf59e+side*4,match+0x4796+(token-1)*446 if token else 0)
    assert bytes(before)==after,('match write',k,next((j,a,b) for j,(a,b) in enumerate(zip(before,after)) if a!=b))
    initial=[payload(bytes.fromhex(p),match) for p in entry['list']];actual=[payload(bytes.fromhex(p),match) for p in exit['list']]
    count=decision['appended_count'];assert actual==initial+decision['payloads'][:count],('pressure copied list',k)
    expected=traces(model);data=bytes.fromhex(exit['draws_hex']);observed=[]
    for offset in range(0,len(data),44):
        site,depth,candidate,bound,result,*states=struct.unpack_from('<IIIii6I',data,offset)
        observed.append(dict(candidate=candidate,record=dict(site=site,depth=depth,bound=bound,result=result,before=rng(states[:3]),after=rng(states[3:]))))
    assert len(expected)==len(observed)==exit['draw_count'],('RNG count',k,len(expected),len(observed))
    for j,(a,b) in enumerate(zip(expected,observed)):assert a==b,('first RNG difference',k,j,a,b)
    subject=index(entry['subject'],match);raw_before=bytes.fromhex(entry['match_hex']);word=0x4796+subject*446+0x39
    return dict(late_draws=sum(d['record']['site'] in (0x711921,0x7119b5,0x7119be) for d in observed),late_fixture_calls=int(model.get('late_contract',{}).get('fixture_called',False)),late_context_calls=int(model.get('late_contract',{}).get('context_called',False)),late_early_exits=int(model.get('late_contract',{}).get('stack_delta',0)==-4),late_adjustments=int(model.get('late_contract',{}).get('adjusted',False)),draws=len(expected),appends=count,shots=int(action['shot_called']),choices=int(follow['choice_called']),source39_changes=int(raw_before[word:word+2]!=after[word:word+2]),keeper_cache_changes=sum(raw_before[0xf59e+t*4:0xf5a2+t*4]!=after[0xf59e+t*4:0xf5a2+t*4] for t in range(2)),source100_changes=int(raw_before[0x4796+subject*446+0x100]!=after[0x4796+subject*446+0x100]),margin_draws=sum(d['record']['site']==0x711714 for d in observed),distance_draws=sum(d['record']['site'] in (0x7117bf,0x711896,0x7118af) for d in observed),power_calls=int(model.get('distance_power_called',False)),overlap_adjustments=int(model.get('distance_overlap_adjusted',False)),zero_bound_draws=sum(d['record']['bound']==0 for d in observed))

def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('label');p.add_argument('--completed-prefix',action='store_true');p.add_argument('--score-margin',action='store_true');p.add_argument('--distance-adjust',action='store_true');p.add_argument('--late-gate',action='store_true');a=p.parse_args();a.distance_adjust=a.distance_adjust or a.late_gate;a.score_margin=a.score_margin or a.distance_adjust;assert a.label.replace('-','').isalnum()
    prefix=ROOT/'build'/a.label;rows=[json.loads(s) for s in prefix.with_suffix('.jsonl').read_text().splitlines()]
    if not a.completed_prefix:assert rows[-1]['event']=='finished' and rows[-1]['error']==0
    entries=[r for r in rows if r['event']=='decision_entry'];exits=[r for r in rows if r['event']=='decision_exit']
    if a.completed_prefix:entries=entries[:len(exits)];assert len(entries)==len(exits)>0
    else:assert len(entries)==len(exits)==rows[-1]['completed']>0
    acquisition_path=ROOT/'research/experiments'/(('decision-late-tracer-self-test.json' if a.late_gate else 'decision-distance-tracer-self-test.json' if a.distance_adjust else 'decision-margin-tracer-self-test.json' if a.score_margin else 'decision-full-tracer-self-test.json') if rows[0]['self_test'] else f'{a.label}-capture-result.json')
    acquisition=json.loads(acquisition_path.read_text()) if acquisition_path.exists() else {}
    if not a.completed_prefix:
        assert acquisition['target_sha256']==TARGET
        assert acquisition.get('end_exclusive','007116A7')==('00711A87' if a.late_gate else '007118EA' if a.distance_adjust else '00711761' if a.score_margin else '007116A7')
    if not a.completed_prefix:assert acquisition['trace_sha256']==digest(prefix.with_suffix('.jsonl'))
    changed_capture_sources=[s for s,h in acquisition.get('sources_sha256',{}).items() if not (ROOT/s).exists() or digest(ROOT/s)!=h]
    cleanup_sha=None
    if not rows[0]['self_test'] and not a.completed_prefix:
        identity=json.loads(prefix.with_suffix('.identity.json').read_text());cleanup=json.loads(prefix.with_suffix('.cleanup.json').read_text())
        assert identity['target_sha256']==TARGET and identity['probe']['pid']==rows[0]['pid']
        assert identity['instruction_bytes_before']==cleanup['restored_instructions'] and len(cleanup['restored_instructions'])==(87 if a.late_gate else 81 if a.distance_adjust else 78 if a.score_margin else 77)
        cleanup_sha=digest(prefix.with_suffix('.cleanup.json'))
    subprocess.run(['/opt/homebrew/bin/odin','build','tools/run_decision_action','-out:build/run_decision_action'],cwd=ROOT,check=True)
    counts=dict(calls=len(entries),late_draws=0,late_fixture_calls=0,late_context_calls=0,late_early_exits=0,late_adjustments=0,draws=0,appends=0,shots=0,choices=0,source39_changes=0,keeper_cache_changes=0,zero_bound_draws=0,source100_changes=0,margin_draws=0,distance_draws=0,power_calls=0,overlap_adjustments=0);artifacts={};mutations={}
    for k,(entry,exit) in enumerate(zip(entries,exits)):
        assert all(entry[key]==exit[key] for key in (('call','subject','match','cw') if a.late_gate else ('call','esp','subject','match','cw'))) and entry['call']==k
        assert entry['cw']&0xc00==0 and (entry['status']^exit['status'])&0x3800==0
        snapshot=ROOT/'build'/f'{a.label}-{k}.snapshot.json';bundle=json.loads(snapshot.read_text());choice=bundle['model'];before=bytes.fromhex(entry['match_hex']);subject=index(entry['subject'],entry['match']);assert choice['subject']==subject
        held=b''.join(bytes.fromhex(r['hex']) for r in bundle['records'] if r['label'].startswith('match-'));assert held==before
        choice.update(random=rng(entry['rng']),precision={0:24,2:53,3:64}[(entry['cw']>>8)&3])
        fixture=bytes.fromhex(bundle['dispatcher_fixture_hex']);s=choice['players'][subject]['data'];side=s[0x27]
        decision=dict(cached=index(entry['cached'],entry['match']),frame=frame(entry['frame_hex']),pressure=dict(roles=[list(before[0x9796+t*0x18e3:0x9796+t*0x18e3+128]) for t in range(2)]),score=dict(side=side,home=before[0xf5bd],away=before[0xf5f3],previous_home=fixture[0x4b],previous_away=fixture[0x4c],fixture_type=i16(fixture,0x30),flags=struct.unpack_from('<H',fixture,0x38)[0],period=i16(before,0x8ed4)))
        model_input=dict(previous=dict(decision=decision,choice=choice,roster_base=entry['match']+0x4796),cached=[index(u32(before,0xf59e+t*4),entry['match'])+1 for t in range(2)],weather=struct.unpack_from('<b',before,0x4756)[0],pitch=struct.unpack_from('<b',before,1)[0])
        if a.score_margin:model_input=dict(previous=model_input,match_bytes=list(before[0x1ab:0x1ad]),record5b=choice['source_trait'])
        if a.distance_adjust:model_input=dict(previous=model_input)
        if a.late_gate:model_input=dict(previous=model_input,clock=i16(before,0x8ed0),record5c=bundle['late_record5c'],fixture_type=fixture[0x3a],fixture_byte=fixture[0x40],calendar_blocks=bundle['late_calendar_blocks'])
        inp=ROOT/'build'/f'{a.label}-{k}.input.json';out=ROOT/'build'/f'{a.label}-{k}.odin.json';repeat=ROOT/'build'/f'{a.label}-{k}.repeat.json';table=ROOT/'build'/f'{a.label}-{k}.table.bin';inp.write_text(json.dumps(model_input,separators=(',',':'))+'\n')
        for path in (out,repeat):subprocess.run([str(ROOT/'build/run_decision_action'),str(inp),str(path),str(table),*(['late'] if a.late_gate else ['distance'] if a.distance_adjust else ['margin'] if a.score_margin else [])],cwd=ROOT,check=True)
        assert out.read_bytes()==repeat.read_bytes();model=json.loads(out.read_text());model=normalize_late(model) if a.late_gate else normalize_distance(model) if a.distance_adjust else normalize_margin(model) if a.score_margin else model;c=compare(model,entry,exit,k)
        for key,value in c.items():counts[key]+=value
        tests=[('frame',lambda m:m['action']['frame'].__setitem__(0x10,m['action']['frame'][0x10]^1)),('BL',lambda m:m['action'].__setitem__('bl',m['action']['bl']^1)),('RNG_final',lambda m:m['action']['random'].__setitem__('crt',m['action']['random']['crt']^1)),('player_word39',lambda m:m['action']['players'][subject].__setitem__(0x39,m['action']['players'][subject][0x39]^1)),('keeper_cache',lambda m:m['action']['cached'].__setitem__(0,m['action']['cached'][0]^1))]
        if a.score_margin:tests += [('source100',lambda m:m['action']['players'][subject].__setitem__(0x100,m['action']['players'][subject][0x100]^1))]
        if traces(model):
            tests += [('RNG_bound',lambda m:traces(m)[0]['record'].__setitem__('bound',traces(m)[0]['record']['bound']^1)),('RNG_result',lambda m:traces(m)[0]['record'].__setitem__('result',traces(m)[0]['record']['result']^1)),('RNG_site',lambda m:traces(m)[0]['record'].__setitem__('site',traces(m)[0]['record']['site']^1))]
        if model.get('margin_draws',{}).get('count',0):
            for field in ('site','bound','result'):
                tests.append(('margin_RNG_'+field,lambda m,f=field:m['margin_draws']['records'][0].__setitem__(f,m['margin_draws']['records'][0][f]^1)))
        if a.distance_adjust:tests += [('stored_power_double',lambda m:m['action']['frame'].__setitem__(0x9c,m['action']['frame'][0x9c]^1)),('distance_score',lambda m:m['action']['frame'].__setitem__(0x14,m['action']['frame'][0x14]^1))]
        if model.get('distance_draws',{}).get('count',0):
            for field in ('site','bound','result'):tests.append(('distance_RNG_'+field,lambda m,f=field:m['distance_draws']['records'][0].__setitem__(f,m['distance_draws']['records'][0][f]^1)))
        if a.late_gate:
            for field in ('exit_address','stack_delta','pushed_argument','ebx'):
                tests.append(('late_'+field,lambda m,f=field:m['late_contract'].__setitem__(f,m['late_contract'][f]^1)))
            for field in ('fixture_called','context_called'):
                tests.append(('late_'+field,lambda m,f=field:m['late_contract'].__setitem__(f,not m['late_contract'][f])))
            tests.append(('late_EBX_mask',lambda m:m.__setitem__('ebx_known_mask',m['ebx_known_mask']^1)))
            if model['late_draws']['count']:
                for field in ('site','bound','result'):tests.append(('late_RNG_'+field,lambda m,f=field:m['late_draws']['records'][0].__setitem__(f,m['late_draws']['records'][0][f]^1)))
        for name,change in tests:
            altered=copy.deepcopy(model);change(altered)
            try:compare(altered,entry,exit,k)
            except AssertionError:mutations[name]=mutations.get(name,0)+1
            else:raise AssertionError(('undetected mutation',name,k))
        for path in (snapshot,inp,out,table):artifacts[str(path.relative_to(ROOT))]=digest(path)
    sources=['tools/runtime_probe/trace_decision_full.c','tools/runtime_probe/run_decision_full_capture.py','tools/runtime_probe/check_decision_full_capture.py','tools/runtime_probe/capture_choice_input.py','tools/run_decision_action/main.odin']+[str(p.relative_to(ROOT)) for d in ('src/sim/geometry','src/sim/numeric','src/sim/random','src/sim/records') for p in sorted((ROOT/d).glob('*.odin'))]
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,start='007110BB',end_exclusive='00711A87' if a.late_gate else '007118EA' if a.distance_adjust else '00711761' if a.score_margin else '007116A7',live=not rows[0]['self_test'],mismatches=0,repeat_identical=True,counts=counts,mutations_detected=mutations,trace_sha256=digest(prefix.with_suffix('.jsonl')),capture_manifest_sha256=digest(acquisition_path) if acquisition_path.exists() else None,cleanup_sha256=cleanup_sha,capture_sources_changed_since_acquisition=changed_capture_sources,sources_sha256={s:digest(ROOT/s) for s in sources},artifacts_sha256=artifacts,limitations=['Only measured invocations, not all dispatcher paths or a full match.','Entry-held raw graph capture, independent composed Odin, full frame/list/net match writes and ordered RNG compared.','No instruction-level write trace or general CRT pow/f80 residue equality claimed.'])
    if not a.completed_prefix:(ROOT/'research/experiments'/f'{a.label}-result.json').write_text(json.dumps(report,indent=2)+'\n')
    else:report['partial_completed_prefix']=True
    print(json.dumps({k:v for k,v in report.items() if k not in ('sources_sha256','artifacts_sha256')}))
if __name__=='__main__':main()
