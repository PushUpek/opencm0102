#!/usr/bin/env python3
"""Compare complete actual choice invocations with independent Odin generation."""
import argparse,copy,json,struct,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,digest

def state(v):return dict(zip(('crt','index','bias'),v))
def compare(actual,entry,exit,k):
    after=bytes.fromhex(exit['match_hex'])
    selected=0
    if exit['selected']:
        delta=exit['selected']-entry['match']-0x4796;assert delta>=0 and delta%446==0 and delta//446<40;selected=delta//446+1
    assert actual['best']==dict(score=exit['score'],outputs=exit['outputs'],candidate_token=selected),('full choice output',k,actual['best'],exit['score'],exit['outputs'],selected)
    assert actual['random']==state(exit['rng']),('full final RNG',k)
    entered=[bool(v) for v in bytes.fromhex(exit['entered_hex'])];assert actual['entered']==entered,('candidate eligibility',k)
    proposals=[];data=bytes.fromhex(exit['proposals_hex'])
    for offset in range(0,len(data),16):
        candidate,outputs,old_score,score=struct.unpack_from('<IIii',data,offset);proposals.append(dict(candidate=candidate,outputs=list(struct.pack('<I',outputs)),old_score=old_score,score=score))
    assert actual['proposal_count']==len(proposals)
    assert actual['proposals'][:len(proposals)]==proposals,('full proposals',k,actual['proposals'][:len(proposals)],proposals)
    data=bytes.fromhex(exit['draws_hex']);draws=[]
    for offset in range(0,len(data),44):
        site,depth,candidate,bound,result,*states=struct.unpack_from('<IIIii6I',data,offset)
        draws.append(dict(candidate=candidate,record=dict(site=site,depth=depth,bound=bound,result=result,before=state(states[:3]),after=state(states[3:]))))
    assert actual['draw_count']==len(draws),('full RNG event count',k,actual['draw_count'],len(draws))
    for j,(got,want) in enumerate(zip(actual['draws'],draws)):assert got==want,('first full RNG difference',k,j,got,want)
    # Original caller resets match+8EB2 even when no winner is selected.
    expected_flag=actual['match_flag']
    assert expected_flag==after[0x8eb2],('match flag',k,expected_flag,after[0x8eb2])
    return draws,proposals,selected

def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('label');a=p.parse_args();assert a.label.replace('-','').isalnum()
    prefix=ROOT/'build'/a.label;rows=[json.loads(x) for x in prefix.with_suffix('.jsonl').read_text().splitlines()]
    assert rows[-1]['event']=='finished' and rows[-1]['error']==0
    entries=[r for r in rows if r['event']=='choice_entry'];exits=[r for r in rows if r['event']=='choice_exit'];assert len(entries)==len(exits)==rows[-1]['completed']>0
    subprocess.run(['/opt/homebrew/bin/odin','build','tools/run_choice_caller','-out:build/run_choice_caller'],cwd=ROOT,check=True)
    counts=dict(calls=len(entries),draws=0,proposals=0,winners=0)
    artifacts={};mutations={}
    for k,(entry,exit) in enumerate(zip(entries,exits)):
        assert entry['call']==exit['call']==k and entry['args']==exit['args']
        assert entry['match']==exit['match'] and entry['cw']==exit['cw'] and (entry['status']^exit['status'])&0x3800==0
        assert entry['cw']&0xc00==0
        snapshot=ROOT/'build'/f'{a.label}-{k}.snapshot.json';bundle=json.loads(snapshot.read_text());model=bundle['model']
        args=entry['args'];model.update(source_x=struct.unpack('<b',bytes([args[1]&255]))[0],source_y=struct.unpack('<b',bytes([args[2]&255]))[0],selector=struct.unpack('<b',bytes([args[8]&255]))[0],random=state(entry['rng']),precision={0:24,2:53,3:64}[(entry['cw']>>8)&3],initial_outputs=entry['outputs'])
        before=bytes.fromhex(entry['match_hex']);after=bytes.fromhex(exit['match_hex']);expected=bytearray(before);expected[0x8eb2]=after[0x8eb2];assert expected==after,'unexpected full-choice match write'
        original=b''.join(bytes.fromhex(r['hex']) for r in bundle['records'] if r['label'].startswith('match-'))
        assert original==before,'held snapshot does not equal tracer entry'
        inp=ROOT/'build'/f'{a.label}-{k}.input.json';out=ROOT/'build'/f'{a.label}-{k}.odin.json';repeat=ROOT/'build'/f'{a.label}-{k}.repeat.json';table=ROOT/'build'/f'{a.label}-{k}.table.bin'
        inp.write_text(json.dumps(model,separators=(',',':'))+'\n')
        for path in (out,repeat):subprocess.run([str(ROOT/'build/run_choice_caller'),str(inp),str(path),str(table)],cwd=ROOT,check=True)
        assert out.read_bytes()==repeat.read_bytes();actual=json.loads(out.read_text())
        draws,proposals,selected=compare(actual,entry,exit,k)
        changes=[('score',lambda v:v['best'].__setitem__('score',v['best']['score']^1)),('output_byte',lambda v:v['best']['outputs'].__setitem__(0,v['best']['outputs'][0]^1)),('selected_identity',lambda v:v['best'].__setitem__('candidate_token',v['best']['candidate_token']^1)),('RNG_final',lambda v:v['random'].__setitem__('crt',v['random']['crt']^1)),('candidate_checkpoint',lambda v:v['entered'].__setitem__(0,not v['entered'][0])),('match_write',lambda v:v.__setitem__('match_flag',v['match_flag']^1)),('RNG_count',lambda v:v.__setitem__('draw_count',v['draw_count']+1))]
        if draws:
            changes += [('RNG_bound',lambda v:v['draws'][0]['record'].__setitem__('bound',v['draws'][0]['record']['bound']^1)),('RNG_result',lambda v:v['draws'][0]['record'].__setitem__('result',v['draws'][0]['record']['result']^1)),('RNG_candidate',lambda v:v['draws'][0].__setitem__('candidate',v['draws'][0]['candidate']^1))]
        if len(draws)>1:changes += [('RNG_order',lambda v:v['draws'].__setitem__(slice(0,2),list(reversed(v['draws'][:2]))))]
        if proposals:changes += [('proposal_score',lambda v:v['proposals'][0].__setitem__('score',v['proposals'][0]['score']^1)),('proposal_candidate',lambda v:v['proposals'][0].__setitem__('candidate',v['proposals'][0]['candidate']^1))]
        for name,change in changes:
            altered=copy.deepcopy(actual);change(altered)
            try:compare(altered,entry,exit,k)
            except AssertionError:mutations[name]=mutations.get(name,0)+1
            else:raise AssertionError(('undetected capture mutation',name,k))
        counts['draws']+=len(draws);counts['proposals']+=len(proposals);counts['winners']+=bool(selected)
        for path in (snapshot,inp,out,table):artifacts[str(path.relative_to(ROOT))]=digest(path)
    sources=['tools/runtime_probe/trace_choice.c','tools/runtime_probe/run_choice_capture.py','tools/runtime_probe/capture_choice_input.py','tools/runtime_probe/check_choice_capture.py','tools/run_choice_caller/main.odin']+[str(p.relative_to(ROOT)) for d in ('src/sim/geometry','src/sim/numeric','src/sim/random','src/sim/records') for p in sorted((ROOT/d).glob('*.odin'))]
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,live=not rows[0]['self_test'],entry='006C6A30',full_independent_caller=True,mismatches=0,repeat_identical=True,counts=counts,mutations_detected=mutations,sources_sha256={s:digest(ROOT/s) for s in sources},artifacts_sha256=artifacts,trace_sha256=digest(prefix.with_suffix('.jsonl')),limitations=['Only measured actual invocations; not every branch or full match.','Dependencies read while the entry debug event holds game threads; native trace includes proposals, candidate entries and full ordered RNG.','Only net match writes compared; no instruction-level write trace.'])
    (ROOT/'research/experiments'/f'{a.label}-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:v for k,v in report.items() if k not in ('sources_sha256','artifacts_sha256')}))
if __name__=='__main__':main()
