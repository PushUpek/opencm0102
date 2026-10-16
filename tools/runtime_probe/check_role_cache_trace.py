#!/usr/bin/env python3
"""Replay complete live entry/exit pairs of the bounded dispatcher decision."""
import argparse,copy,json,struct,subprocess
from collections import Counter
from datetime import datetime,timezone
from capture_match import isolated_paths
from check_role_cache_step import expected_record
from role_cache_trace import validate_cases,validate_trace,first_difference
from run import ROOT,TARGET,digest,run

def main():
    parser=argparse.ArgumentParser(description=__doc__);parser.add_argument('--label',default='role-cache-live-01');parser.add_argument('--gui',nargs='+',required=True);args=parser.parse_args()
    assert args.label.replace('-','').isalnum();prefix=ROOT/'build'/args.label
    rows=[json.loads(x) for x in prefix.with_suffix('.jsonl').read_text().splitlines()]
    identity=json.loads(prefix.with_suffix('.identity.json').read_text());cleanup=json.loads(prefix.with_suffix('.cleanup.json').read_text())
    assert rows[0]['event']=='started' and not rows[0]['self_test']
    assert rows[-1]==dict(event='finished',error=0,completed=identity['calls_limit'],exit_code=0)
    assert rows[0]['pid']==identity['probe']['pid']==cleanup['probe']['pid'] and isolated_paths(cleanup['probe'],'cm-analysis')
    assert identity['target_sha256']==TARGET and identity['instruction_bytes_before']==cleanup['restored_instructions']
    fixture_path=ROOT/'research/experiments/role-cache-tracer-self-test.json';fixture=json.loads(fixture_path.read_text())
    assert fixture['sources_sha256']==identity['sources_sha256'] and fixture['exe_sha256']==identity['exe_sha256']
    assert fixture['calls']==16 and fixture['fixed_breakpoints']==2
    records=[];binary=[];active=None;clocks=[];sides=Counter();results=Counter();changes=Counter();cw_samples=Counter();tops=Counter();cache_branches=Counter()
    for row in rows:
        if 'cw' in row:
            assert row['cw']==0x27f;cw_samples[row['cw']]+=1;tops[(row['status']>>11)&7]+=1
        if row['event']=='role_entry':
            assert active is None and row['call']==len(records) and len(bytes.fromhex(row['input_hex']))==376
            assert row['clock'][2] in (495,990) and 0<=row['clock'][0]<=1100
            active=row;clocks.append(row['clock'])
        elif row['event']=='role_exit':
            assert active and row['call']==len(records) and len(bytes.fromhex(row['output_hex']))==97
            assert row['esp']==active['esp'] and row['rng']==active['rng'] and (row['status']^active['status'])&0x3800==0
            b=struct.pack('<I',53)+bytes.fromhex(active['input_hex'])+bytes.fromhex(row['output_hex']);binary.append(b)
            record=expected_record(len(records),b,active['rng']);records.append(record)
            before=record['input']['state'];after=record['after'];subject=before['players'][record['input']['subject_index']]
            for side,cached in enumerate(before['cached']):
                if cached>=0 and before['players'][cached]['slot']>=0 and after['cached'][side]==cached:cache_branches['preserved_valid']+=1
                elif after['cached'][side]>=0:cache_branches['selected_after_empty_or_invalid']+=1
                else:cache_branches['empty_after_scan']+=1
            sides[subject['side']]+=1;results[str(record['output']['selected'])]+=1
            for change in record['changes']:changes[change['area']]+=1
            active=None
        else:assert row['event'] in ('started','armed','finished')
    assert active is None and len(records)==identity['calls_limit']
    trace=dict(schema_version=2,target_sha256=TARGET,entry='0x00711046',exit_before='0x007110BB',records=records);validate_trace(trace)
    cases=[dict(id=r['id'],precision=r['precision'],input=r['input'],rng_before=r['rng']['before']) for r in records];validate_cases(cases)
    expected_path=prefix.with_suffix('.original.json');input_path=prefix.with_suffix('.input.json');actual_path=prefix.with_suffix('.odin.json');repeat_path=prefix.with_suffix('.odin-repeat.json');corpus=prefix.with_suffix('.bin')
    expected_path.write_text(json.dumps(trace,separators=(',',':'))+'\n');input_path.write_text(json.dumps(cases,separators=(',',':'))+'\n')
    corpus.write_bytes(struct.pack('<II',0x32534352,len(records))+b''.join(binary))
    run(['/opt/homebrew/bin/odin','build','tools/check_role_cache_step','-o:speed','-out:build/check_role_cache_step'])
    output=run([str(ROOT/'build/check_role_cache_step'),str(corpus)]).strip();assert f'cases={len(records)} comparisons={len(records)*85} mismatches=0 ' in output,output
    run(['/opt/homebrew/bin/odin','build','tools/run_role_cache_step','-o:speed','-out:build/run_role_cache_step'])
    for path in (actual_path,repeat_path):assert run([str(ROOT/'build/run_role_cache_step'),str(input_path),str(path)]).strip()==f'role_records={len(records)}'
    assert actual_path.read_bytes()==repeat_path.read_bytes();actual=json.loads(actual_path.read_text());validate_trace(actual)
    found=first_difference(trace,actual);assert found is None,found
    mutations={}
    for name,mutate in (
      ('decision',lambda r:r['output'].update(selected=-1 if r['output']['selected']!=-1 else 0)),
      ('slot',lambda r:r['after']['players'][0].update(slot=r['after']['players'][0]['slot']^1)),
      ('rng',lambda r:r['rng']['after'].__setitem__(0,r['rng']['after'][0]^1))):
        bad=copy.deepcopy(actual);mutate(bad['records'][0]);validate_trace(bad);found=first_difference(trace,bad);assert found and found['path'].startswith('records[0].');mutations[name]=found
    assert digest(ROOT/'game/cm0102.exe')==digest(ROOT/'build/runtime-game/cm0102.exe')==TARGET
    sources=['src/sim/geometry/spatial_preparation.odin','src/sim/geometry/minimum_distance.odin','src/sim/geometry/distance.odin','tools/runtime_probe/spatial_step_trace.py','tools/runtime_probe/check_role_cache_trace.py','tools/runtime_probe/check_role_cache_step.py','tools/runtime_probe/role_cache_trace.py','tools/check_role_cache_step/main.odin','tools/run_role_cache_step/main.odin','src/sim/geometry/role_cache_step.odin']
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,entry='0x00711046',exit_before='0x007110BB',calls=len(records),comparisons=len(records)*85,mismatches=0,
        trace_schema_version=2,trace_mismatches=0,odin_repeat_identical=True,
        prng_unchanged_each_call=True,whole_match_unchanged_outside_allowed_writes=True,scratch_zeros_checked=True,
        observed_cache_branches=dict(cache_branches),sides=dict(sides),selected_indices=dict(results),net_changes=dict(changes),entry_clock_range=[min(c[0] for c in clocks),max(c[0] for c in clocks)],periods=sorted(set(c[1] for c in clocks)),clock_thresholds=sorted(set(c[2] for c in clocks)),x87_samples=dict(cw_samples),x87_tops=dict(tops),
        mutations_detected=mutations,artifacts_sha256={s:digest(prefix.with_suffix(s)) for s in ('.jsonl','.identity.json','.cleanup.json','.input.json','.original.json','.odin.json','.bin')},
        fixture_sha256=digest(fixture_path),measured_sources_sha256=identity['sources_sha256'],sources_sha256={p:digest(ROOT/p) for p in sources},restored_instructions=cleanup['restored_instructions'],gui_evidence_sha256={p:digest(ROOT/'build'/p) for p in args.gui},
        limitations=['Live primary-thread bounded span, each invocation independently replayed from its captured state',
            'Other dispatcher work between these calls is not ported or replayed',
            'Net changes sorted by offset, not individual instruction writes; unchanged stores omitted',
            'Only branches observed in these live inputs are covered; synthetic corpus reported separately',
            'No RNG calls in this closure; identical state is not evidence for an executing RNG branch',
            'Software breakpoints alter timing; isolated copy only; original files unchanged',
            'No full action/event, score update or full-match equality claim'])
    (ROOT/f'research/experiments/{args.label}-result.json').write_text(json.dumps(report,indent=2)+'\n')
    print(output+f'; trace_mismatches=0 net_changes={dict(changes)}')
if __name__=='__main__':main()
