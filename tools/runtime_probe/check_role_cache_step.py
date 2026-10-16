#!/usr/bin/env python3
"""Compare original decision corpus, stateful Odin replay and v2 traces."""
import copy,json,struct,subprocess,sys
from datetime import datetime,timezone
from role_cache_trace import PLAYER_FIELDS,validate_cases,validate_trace,net_changes,first_difference
from run import ROOT,TARGET,digest,run

def decode(b):
    precision,subject,c0,c1=struct.unpack_from('<IIii',b)
    tactics=struct.unpack_from('<22H',b,16)
    players=[dict(zip(PLAYER_FIELDS,struct.unpack_from('<bbbbBbbB',b,60+i*8))) for i in range(40)]
    before=dict(players=players,tactics=[list(tactics[:11]),list(tactics[11:])],cached=[c0,c1])
    bits,weight,selected,a0,a1=struct.unpack_from('<IBiii',b,380)
    after=copy.deepcopy(before);after['cached']=[a0,a1]
    for i,p in enumerate(after['players']):p['slot'],p['alternate_slot']=struct.unpack_from('<bb',b,397+i*2)
    return precision,dict(subject_index=subject,state=before),dict(distance_bits=bits,weight=weight,selected=selected,local_49=0,local_4c=0),after

def expected_record(index,b,rng):
    precision,entry,output,after=decode(b)
    return dict(id=index,precision=precision,input=entry,
        events=[dict(site=0x711069,kind='minimum',value=output['distance_bits']),dict(site=0x711091,kind='weighted-nearby',value=output['weight']),dict(site=0x7110b6,kind='role-cache',value=output['selected'])],
        rng=dict(before=rng,calls=[],after=rng),changes=net_changes(entry['state'],after),output=output,after=after)

def main():
    original_path=ROOT/'research/experiments/role-cache-step-original-result.json';original=json.loads(original_path.read_text())
    corpus=ROOT/'build/role-cache-step-original.bin';raw=corpus.read_bytes()
    assert original['target_sha256']==TARGET and original['output_sha256']==digest(corpus) and original['repeat_identical']
    for p,h in original['sources_sha256'].items():assert digest(ROOT/p)==h,p
    assert len(raw)==8+12288*477
    run(['/opt/homebrew/bin/odin','build','tools/check_role_cache_step','-o:speed','-out:build/check_role_cache_step'])
    checker=str(ROOT/'build/check_role_cache_step');output=run([checker,str(corpus)]).strip()
    assert output=='cases=12288 comparisons=1044480 mismatches=0 changed_players=246',output
    binary_mutations={}
    for name,offset in (('distance',380),('weight',384),('selected',385),('cache',389),('slot',397),('alternate',398)):
        bad=bytearray(raw);bad[8+offset]^=1;path=ROOT/f'build/role-cache-{name}-mutated.bin';path.write_bytes(bad)
        result=subprocess.run([checker,str(path)],capture_output=True,text=True)
        assert result.returncode==3 and 'case=0 ' in result.stderr;binary_mutations[name]=True
    indices=[mode*4096+n for mode in range(3) for n in range(80)]
    records=[expected_record(i,raw[8+i*477:8+(i+1)*477],original['private_pe_rng_raw']) for i in indices]
    cases=[dict(id=r['id'],precision=r['precision'],input=r['input'],rng_before=r['rng']['before']) for r in records];validate_cases(cases)
    trace=dict(schema_version=2,target_sha256=TARGET,entry='0x00711046',exit_before='0x007110BB',records=records);validate_trace(trace)
    input_path=ROOT/'build/role-cache-step-input.json';expected_path=ROOT/'build/role-cache-step-original.json';actual_path=ROOT/'build/role-cache-step-odin.json';repeat_path=ROOT/'build/role-cache-step-odin-repeat.json'
    for p,v in ((input_path,cases),(expected_path,trace)):p.write_text(json.dumps(v,separators=(',',':'))+'\n')
    run(['/opt/homebrew/bin/odin','build','tools/run_role_cache_step','-o:speed','-out:build/run_role_cache_step'])
    for p in (actual_path,repeat_path):assert run([str(ROOT/'build/run_role_cache_step'),str(input_path),str(p)]).strip()=='role_records=240'
    assert actual_path.read_bytes()==repeat_path.read_bytes()
    actual=json.loads(actual_path.read_text());validate_trace(actual);assert first_difference(trace,actual) is None,first_difference(trace,actual)
    assert any(r['changes'] for r in records)
    mutations={
      'event':lambda r:r['events'][2].update(value=39),
      'output':lambda r:r['output'].update(weight=r['output']['weight']^1),
      'rng_state':lambda r:r['rng']['after'].__setitem__(0,r['rng']['after'][0]^1),
      'rng_call':lambda r:r['rng']['calls'].append(dict(site=0x90cfc0,bound=2,result=0)),
      'state':lambda r:r['after']['players'][0].update(slot=7),
      'change':lambda r:r['changes'].append(dict(area='match-byte',offset=0x47af,before=0,after=1)),
    };detections={}
    for name,mutate in mutations.items():
        bad=copy.deepcopy(actual);mutate(bad['records'][1]);validate_trace(bad)
        found=first_difference(trace,bad);assert found and found['path'].startswith('records[1].'),(name,found);detections[name]=found
    twice=copy.deepcopy(actual);twice['records'][7]['output']['weight']^=1;twice['records'][1]['rng']['after'][0]^=1
    assert first_difference(trace,twice)['path']=='records[1].rng.after[0]'
    bad=copy.deepcopy(actual);bad['records'][0],bad['records'][1]=bad['records'][1],bad['records'][0];validate_trace(bad)
    assert first_difference(trace,bad)['path']=='records[0].id'
    missing=[]
    paths=[('input','state','players',0,f) for f in PLAYER_FIELDS]+[('input','state','cached'),('after',),('changes',),('rng','after'),('output','local_4c')]
    for keys in paths:
        bad=copy.deepcopy(actual);node=bad['records'][0]
        for key in keys[:-1]:node=node[key]
        del node[keys[-1]]
        try:validate_trace(bad)
        except ValueError:missing.append('.'.join(map(str,keys)))
        else:raise AssertionError(keys)
    cli=[sys.executable,str(ROOT/'tools/runtime_probe/role_cache_trace.py'),str(expected_path)]
    assert subprocess.run(cli+[str(actual_path)],capture_output=True).returncode==0
    bad_path=ROOT/'build/role-cache-step-mutated.json';bad=copy.deepcopy(actual);bad['records'][1]['output']['weight']^=1;bad_path.write_text(json.dumps(bad))
    assert subprocess.run(cli+[str(bad_path)],capture_output=True).returncode==1
    del bad['records'][0]['after'];bad_path.write_text(json.dumps(bad));assert subprocess.run(cli+[str(bad_path)],capture_output=True).returncode==2
    v1_path=ROOT/'build/spatial-step-original.json';v1=json.loads(v1_path.read_text());validate_trace(v1)
    assert subprocess.run([sys.executable,str(ROOT/'tools/runtime_probe/role_cache_trace.py'),str(v1_path),str(ROOT/'build/spatial-step-odin.json')],capture_output=True).returncode==0
    sources=['src/sim/geometry/spatial_preparation.odin','src/sim/geometry/minimum_distance.odin','src/sim/geometry/distance.odin','tools/runtime_probe/spatial_step_trace.py','src/sim/geometry/role_cache_step.odin','tools/check_role_cache_step/main.odin','tools/run_role_cache_step/main.odin','tools/runtime_probe/role_cache_trace.py','tools/runtime_probe/check_role_cache_step.py']
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,original_cases=12288,comparisons=1044480,mismatches=0,changed_player_observations=246,
        domain_rejections_without_mutation=6,trace_schema_version=2,trace_records=240,trace_mismatches=0,original_repeat_identical=True,odin_repeat_identical=True,
        binary_mutations_detected=binary_mutations,first_difference_mutations=detections,missing_fields_rejected=missing,
        earliest_of_two_differences_detected=True,reordered_records_detected=True,v1_compatibility=True,cli_exit_codes=dict(equal=0,difference=1,invalid=2),
        original_report_sha256=digest(original_path),corpus_sha256=digest(corpus),sources_sha256={p:digest(ROOT/p) for p in sources},
        limitations=['Net changes sorted by offset, not an instruction-level write journal',
            'Query and role-cache events derived from original outputs and statically verified call order',
            'Zero RNG calls in closure, no simulation-clock reads; no executing RNG branch tested',
            'Both cache updates and slot effects, not a full action/event or full match',
            'Synthetic private PE corpus; live replay remains a separate gate',
            'Strict Python validation required before internal Odin JSON runner'])
    (ROOT/'research/experiments/role-cache-step-port-result.json').write_text(json.dumps(report,indent=2)+'\n')
    print(output+'; trace_records=240 trace_mismatches=0 mutation_groups=6 missing_fields_rejected=13 v1_compatible=true')
if __name__=='__main__':main()
