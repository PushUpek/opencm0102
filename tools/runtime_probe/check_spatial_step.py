#!/usr/bin/env python3
"""Compare the bounded original dispatcher span, port and strict versioned traces."""
import copy,json,struct,subprocess,sys
from datetime import datetime,timezone
from spatial_step_trace import validate_cases,validate_trace,first_difference
from run import ROOT,TARGET,digest,run

def fixture(side,scenario,sx,sy,tx,ty):
    sides=[[dict(slot=-1,tactical_word=0,busy=0,x=0,y=0) for _ in range(20)] for _ in range(2)]
    other=1-side;c=sides[other][19 if scenario==9 else 0]
    c.update(slot=0,x=sx,y=sy)
    if scenario==0:c['slot']=-1
    if scenario in (2,3,4,6,7):c['tactical_word']={2:1,3:2,4:3,6:256,7:257}[scenario]
    if scenario==5:c['busy']=1
    if scenario==8:sides[other][1].update(slot=1,x=tx,y=ty)
    if scenario==10:c['slot']=11
    if scenario==11:c['tactical_word']=0
    if scenario==12:
        for c in sides[other]:c.update(slot=0,x=tx,y=ty)
    return dict(subject_side=side,subject_x=tx,subject_y=ty,sides=sides)

def main():
    report_path=ROOT/'research/experiments/spatial-preparation-original-result.json'
    original=json.loads(report_path.read_text());corpus=ROOT/'build/spatial-preparation-original.bin'
    assert original['target_sha256']==TARGET and original['output_sha256']==digest(corpus) and original['repeat_identical']
    assert original['original_cases']==909792 and original['no_match_or_tactic_or_rng_global_changes']
    for p,h in original['sources_sha256'].items():assert digest(ROOT/p)==h,(p,'changed since original measurement')
    run(['/opt/homebrew/bin/odin','build','tools/check_spatial_preparation','-o:speed','-out:build/check_spatial_preparation'])
    checker=str(ROOT/'build/check_spatial_preparation');raw=corpus.read_bytes()
    output=run([checker,str(corpus)]).strip();assert output=='cases=909792 comparisons=1819584 mismatches=0'
    for name,offset in (('float',0),('weight',4)):
        mutation=bytearray(raw);mutation[offset]^=1
        path=ROOT/f'build/spatial-preparation-{name}-mutated.bin';path.write_bytes(mutation)
        result=subprocess.run([checker,str(path)],capture_output=True,text=True)
        assert result.returncode==3 and 'spatial mismatch case=0' in result.stderr
    cases=[];records=[]
    for mode,precision in enumerate((24,53,64)):
        for side in (0,1):
            for scenario in range(13):
                for sx,sy,tx,ty in ((4,5,4,5),(3,4,4,5),(0,0,8,11)):
                    index=((((((mode*2+side)*13+scenario)*12+sy)*9+sx)*12+ty)*9+tx)
                    bits,weight=struct.unpack_from('<IB',raw,index*5)
                    entry=fixture(side,scenario,sx,sy,tx,ty);before=original['private_pe_rng_raw']
                    cases.append(dict(id=index,precision=precision,input=entry,rng_before=before))
                    records.append(dict(id=index,precision=precision,input=entry,
                        events=[dict(site=0x711069,kind='minimum',value=bits),dict(site=0x711091,kind='weighted-nearby',value=weight)],
                        rng=dict(before=before,calls=[],after=before),changes=[],output=dict(distance_bits=bits,weight=weight)))
    validate_cases(cases)
    expected=dict(schema_version=1,target_sha256=TARGET,entry='0x00711046',exit_before='0x00711096',records=records)
    validate_trace(expected)
    input_path=ROOT/'build/spatial-step-input.json';input_path.write_text(json.dumps(cases,separators=(',',':'))+'\n')
    expected_path=ROOT/'build/spatial-step-original.json';expected_path.write_text(json.dumps(expected,separators=(',',':'))+'\n')
    run(['/opt/homebrew/bin/odin','build','tools/run_spatial_step','-o:speed','-out:build/run_spatial_step'])
    actual_path=ROOT/'build/spatial-step-odin.json';repeat_path=ROOT/'build/spatial-step-odin-repeat.json'
    for path in (actual_path,repeat_path):assert run([str(ROOT/'build/run_spatial_step'),str(input_path),str(path)]).strip()=='step_records=234'
    assert actual_path.read_bytes()==repeat_path.read_bytes()
    actual=json.loads(actual_path.read_text());validate_trace(actual)
    difference=first_difference(expected,actual);assert difference is None,difference
    cli=[sys.executable,str(ROOT/'tools/runtime_probe/spatial_step_trace.py'),str(expected_path)]
    good=subprocess.run(cli+[str(actual_path)],capture_output=True,text=True)
    assert good.returncode==0 and json.loads(good.stdout)==dict(first_difference=None)
    detections={}
    mutations={
        'event':lambda r:r['events'][0].update(value=r['events'][0]['value']^1),
        'output':lambda r:r['output'].update(weight=r['output']['weight']^1),
        'rng_state':lambda r:r['rng']['after'].__setitem__(0,r['rng']['after'][0]^1),
        'rng_call':lambda r:r['rng']['calls'].append(dict(site=0x90cfc0,bound=2,result=0)),
        'state_change':lambda r:r['changes'].append(dict(area='match',offset=0x8eb2,before=0,after=1)),
    }
    for name,mutate in mutations.items():
        bad=copy.deepcopy(actual);mutate(bad['records'][1]);validate_trace(bad)
        found=first_difference(expected,bad);assert found and found['path'].startswith('records[1].'),found
        detections[name]=found
        if name=='event':
            cli_bad_path=ROOT/'build/spatial-step-event-mutated.json';cli_bad_path.write_text(json.dumps(bad))
            cli_bad=subprocess.run(cli+[str(cli_bad_path)],capture_output=True,text=True)
            assert cli_bad.returncode==1 and json.loads(cli_bad.stdout)['first_difference']==found
    reordered=copy.deepcopy(actual);reordered['records'][0],reordered['records'][1]=reordered['records'][1],reordered['records'][0]
    validate_trace(reordered);assert first_difference(expected,reordered)['path']=='records[0].id'
    twice=copy.deepcopy(actual);twice['records'][7]['events'][0]['value']^=1;twice['records'][1]['rng']['after'][0]^=1
    validate_trace(twice);assert first_difference(expected,twice)['path']=='records[1].rng.after[0]'
    rejected=[]
    for field in ('slot','tactical_word','busy','x','y'):
        bad=copy.deepcopy(cases);del bad[0]['input']['sides'][0][0][field]
        try:validate_cases(bad)
        except ValueError as error:rejected.append(str(error))
        else:raise AssertionError('Missing field accepted: '+field)
    missing=copy.deepcopy(actual);del missing['records'][0]['rng']['after']
    try:validate_trace(missing)
    except ValueError as error:rejected.append(str(error))
    else:raise AssertionError('Missing state accepted')
    missing_path=ROOT/'build/spatial-step-missing-state.json';missing_path.write_text(json.dumps(missing))
    cli_missing=subprocess.run(cli+[str(missing_path)],capture_output=True,text=True)
    assert cli_missing.returncode==2 and 'required fields' in cli_missing.stderr
    source_paths=['tools/runtime_probe/check_spatial_step.py','tools/runtime_probe/spatial_step_trace.py',
        'tools/run_spatial_step/main.odin','tools/check_spatial_preparation/main.odin',
        'src/sim/geometry/spatial_preparation.odin','src/sim/geometry/minimum_distance.odin','src/sim/geometry/distance.odin']
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,
        original_cases=909792,comparisons=1819584,mismatches=0,trace_schema_version=1,trace_records=234,
        trace_mismatches=0,original_repeat_identical=True,odin_repeat_identical=True,
        float_and_weight_mutations_detected=True,first_difference_mutations=detections,
        reordered_steps_detected=True,earliest_of_two_differences_detected=True,missing_fields_rejected=rejected,
        comparator_cli_exit_codes=dict(equal=0,difference=1,invalid=2),
        original_report_sha256=digest(report_path),corpus_sha256=digest(corpus),
        trace_artifacts_sha256={p.name:digest(p) for p in (input_path,expected_path,actual_path)},
        sources_sha256={p:digest(ROOT/p) for p in source_paths},
        limitations=['Prepares spatial data only, not a complete action or state-machine step',
            'Original trace query events derived from captured outputs and verified straight-line original call order',
            'Original whole-buffer/tactic/PRNG-global invariance checked by native harness for every case',
            'Zero RNG calls in this complete bounded dependency graph; nonempty RNG execution needs a later extension',
            'Synthetic private PE inputs, not a live compound-step capture; earlier live minimum trace is separate',
            'Raw private PE PRNG globals are not an initialized game stream; their unchanged bytes are recorded',
            'Strict Python front end is required before the internal Odin trace runner'])
    (ROOT/'research/experiments/spatial-preparation-port-result.json').write_text(json.dumps(report,indent=2)+'\n')
    print(output+f'; trace_records={len(records)} trace_mismatches=0 mutation_groups={len(detections)} missing_fields_rejected={len(rejected)}')

if __name__=='__main__':main()
