#!/usr/bin/env python3
"""Decode observed native decision corpus and verify strict v3 Odin replay."""
import copy,hashlib,json,struct,subprocess
from pathlib import Path
from decision_step_trace import validate_cases,validate_trace,first_difference,events,changes
ROOT=Path(__file__).resolve().parents[2]
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def state(b,o):return dict(zip(('crt','index','bias'),struct.unpack_from('<III',b,o)))
def decode(b,ident):
    players=[list(b[4+i*446:4+(i+1)*446]) for i in range(12)]+[[0]*446 for _ in range(28)]
    existing=b[5658]
    pressure=dict(players=players,subject_index=0,candidates=list(b[5659:5670]),existing_count=existing,tactics=[list(struct.unpack_from('<11H',b,5356+s*22)) for s in range(2)],roles=[list(b[5400+s*128:5528+s*128]) for s in range(2)],count=struct.unpack_from('<b',b,5656)[0],list_present=bool(b[5657]),precision=struct.unpack_from('<I',b)[0])
    score=dict(zip(('side','mode','home','away','previous_home','previous_away','fixture_type','flags','period'),struct.unpack_from('<6BhHh',b,5670)))
    inp=dict(pressure=pressure,score=score,match_flag=b[5682],cached=struct.unpack_from('<i',b,5683)[0],frame=list(b[5699:6467]),random=state(b,5687))
    o=b[6467:];count=struct.unpack_from('<H',o,1119)[0]
    payloads=[list(o[1121+i*446:1121+(i+1)*446]) for i in range(3)]
    draws=[]
    for i in range(8):
        at=799+i*40;site,depth,bound,result=struct.unpack_from('<IIii',o,at)
        draws.append(dict(site=site,depth=depth,bound=bound,result=result,before=state(o,at+16),after=state(o,at+28)))
    out=dict(exit_id=struct.unpack_from('<I',o)[0],player_29=struct.unpack_from('<H',o,4)[0],cached_after=struct.unpack_from('<i',o,6)[0],bl=o[10],pressure_called=bool(o[11]),pressure_count=struct.unpack_from('<b',o,12)[0],pressure_sum=struct.unpack_from('<h',o,13)[0],frame=list(o[15:783]),random=state(o,783),draws=dict(count=struct.unpack_from('<I',o,795)[0],records=draws),list_count=count,appended_count=count-existing,payloads=(payloads[existing:count]+[[0]*446]*2)[:2])
    before=[players[11]] if existing else []
    return dict(id=ident,input=inp,before_list=before,events=events(inp,out),changes=changes(inp,out),output=out,after_list=payloads[:count])
def main():
    report=json.loads((ROOT/'research/experiments/decision-step-result.json').read_text());corpus=ROOT/'build/decision-step-original.bin';table=ROOT/'build/random-table.bin'
    assert digest(corpus)==report['corpus_sha256'] and digest(table)==report['table_sha256']
    for p,h in report['sources_sha256'].items():assert digest(ROOT/p)==h,p
    raw=corpus.read_bytes();magic,total=struct.unpack_from('<II',raw);assert magic==0x32545344 and len(raw)==8+total*8926
    indices=list(range(16))+list(range(32,48))+list(range(48,56))+list(range(256,264))
    records=[decode(raw[8+i*8926:8+(i+1)*8926],i) for base in (0,1024,2048) for n in indices for i in [base+n]]
    expected=dict(schema_version=3,target_sha256=report['target_sha256'],entry='0x007110BB',exits_before=report['exclusive_exits'],records=records)
    cases=[{k:r[k] for k in ('id','input','before_list')} for r in records];validate_cases(cases);validate_trace(expected)
    build=ROOT/'build';input_path=build/'decision-step-input.json';original=build/'decision-step-trace-original.json';actual_path=build/'decision-step-trace-odin.json';repeat=build/'decision-step-trace-repeat.json'
    input_path.write_text(json.dumps(cases));original.write_text(json.dumps(expected))
    subprocess.run(['/opt/homebrew/bin/odin','build','tools/run_decision_step','-out:build/run_decision_step'],cwd=ROOT,check=True)
    for path in (actual_path,repeat):subprocess.run([str(build/'run_decision_step'),str(input_path),str(path),str(table)],cwd=ROOT,check=True)
    actual=json.loads(actual_path.read_text());validate_trace(actual);difference=first_difference(expected,actual);assert difference is None,difference
    assert actual_path.read_bytes()==repeat.read_bytes()
    mutations={}
    def mutated(name,index,edit,invalid=False):
        trace=dict(actual);trace['records']=list(actual['records']);trace['records'][index]=copy.deepcopy(actual['records'][index]);edit(trace['records'][index])
        if invalid:
            try:validate_trace(trace)
            except ValueError:mutations[name]=True;return
            raise AssertionError(name)
        validate_trace(trace);found=first_difference(actual,trace);assert found and found['path'].startswith(f'records[{index}].'),(name,found);mutations[name]=True
    nested=next(i for i,r in enumerate(records) if r['output']['draws']['count']>1)
    for name,edit in [('word',lambda r:r['output'].__setitem__('player_29',r['output']['player_29']^1)),('frame',lambda r:r['output']['frame'].__setitem__(0x73,r['output']['frame'][0x73]^1)),('bound',lambda r:r['output']['draws']['records'][0].__setitem__('bound',0)),('nested_state',lambda r:r['output']['draws']['records'][1]['after'].__setitem__('crt',0)),('list_payload',lambda r:r['output']['payloads'][0].__setitem__(0,123)),('event',lambda r:r['events'][0]['values'].__setitem__(0,123)),('changes',lambda r:r['changes'].clear())]:mutated(name,nested,edit)
    for name,edit in [('missing_frame',lambda r:r['input'].pop('frame')),('missing_players',lambda r:r['input']['pressure'].pop('players')),('missing_before_list',lambda r:r.pop('before_list')),('missing_after_list',lambda r:r.pop('after_list')),('missing_pressure_sum',lambda r:r['output'].pop('pressure_sum')),('missing_rng_after',lambda r:r['output']['draws']['records'][1].pop('after'))]:mutated(name,nested,edit,True)
    cli=ROOT/'tools/runtime_probe/decision_step_trace.py'
    assert subprocess.run(['python3',str(cli),str(original),str(actual_path)],capture_output=True).returncode==0
    bad=build/'decision-step-trace-invalid.json';bad.write_text('{}');assert subprocess.run(['python3',str(cli),str(original),str(bad)],capture_output=True).returncode==2
    reordered=dict(actual);reordered['records']=list(reversed(actual['records']));bad.write_text(json.dumps(reordered));assert subprocess.run(['python3',str(cli),str(original),str(bad)],capture_output=True).returncode==1
    assert {r['input']['pressure']['precision'] for r in records}=={24,53,64}
    assert any(r['before_list'] for r in records) and any(r['output']['appended_count'] for r in records)
    earliest=dict(actual);earliest['records']=list(actual['records'])
    for index in (1,3):
        earliest['records'][index]=copy.deepcopy(actual['records'][index]);earliest['records'][index]['output']['player_29']^=1
    assert first_difference(actual,earliest)['path']=='records[1].output.player_29'
    assert first_difference(actual,reordered)['path']=='records[0].id'
    result=dict(first_difference_order_checked=True,records=len(records),mismatches=0,repeat_identical=True,recursive_calls=sum(d['depth']>0 for r in records for d in r['output']['draws']['records'][:r['output']['draws']['count']]),mode4=sum(r['output']['exit_id']==1 for r in records),mutations_detected=mutations,cli_exit_codes=[0,1,2],corpus_sha256=digest(corpus),sources_sha256={p:digest(ROOT/p) for p in ('tools/runtime_probe/check_decision_step_trace.py','tools/runtime_probe/decision_step_trace.py','tools/run_decision_step/main.odin')},limitations=['Synthetic native fixtures, not live match capture.','Events other than RNG derived from observed outputs and static instruction order.','Changes are net deltas, not an instruction store journal.','Trailing 28 roster records are explicitly zero in the native fixture.'])
    (ROOT/'research/experiments/decision-step-trace-result.json').write_text(json.dumps(result,indent=2)+'\n');print(json.dumps(result))
if __name__=='__main__':main()
