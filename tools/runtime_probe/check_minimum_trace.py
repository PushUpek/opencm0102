#!/usr/bin/env python3
"""Replay live 006C3950 calls with exact float32 results decoded from verified x87 slots."""
import argparse,json,subprocess
from collections import Counter
from datetime import datetime,timezone
from run_minimum_trace import captured_st0_bits,POINTS
from capture_match import isolated_paths
from run import ROOT,TARGET,digest,run

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--label',default='minimum-live-01');parser.add_argument('--gui',nargs='+',required=True)
    args=parser.parse_args();prefix=ROOT/'build'/args.label
    rows=[json.loads(x) for x in prefix.with_suffix('.jsonl').read_text().splitlines()]
    identity=json.loads(prefix.with_suffix('.identity.json').read_text());cleanup=json.loads(prefix.with_suffix('.cleanup.json').read_text())
    assert rows[0]['event']=='started' and not rows[0]['self_test']
    assert rows[-1]==dict(event='finished',error=0,completed=identity['calls_limit'],exit_code=0)
    assert rows[0]['pid']==identity['probe']['pid']==cleanup['probe']['pid'] and isolated_paths(cleanup['probe'],'cm-analysis')
    assert identity['target_sha256']==TARGET and identity['instruction_bytes_before']==cleanup['restored_instructions']
    fixture_path=ROOT/'research/experiments/minimum-tracer-self-test.json'
    fixture=json.loads(fixture_path.read_text())
    assert fixture['sources_sha256']==identity['sources_sha256'] and fixture['exe_sha256']==identity['exe_sha256']
    assert fixture['observed_top']==[6,7]
    cases=[];active=None;callsites=Counter();sides=Counter();flags=Counter();samples=Counter();results=Counter();tops=Counter();clocks=[]
    for row in rows:
        if 'cw' in row:samples[row['cw']]+=1;assert row['cw']==0x27f
        if row['event']=='selection_entry':
            assert active is None and row['call']==len(cases) and len(row['candidates'])==20
            assert row['return'] in POINTS[1:] and row['side'] in (0,1)
            assert row['clock'][2] in (495,990) and 0<=row['clock'][0]<=1100
            assert [c['identity'] for c in row['candidates']]==[row['match']+0x4796+row['side']*0x22d8+i*0x1be for i in range(20)]
            active=row;callsites[f"0x{row['return']:08X}"]+=1;sides[row['side']]+=1;flags[row['include_busy']]+=1;clocks.append(row['clock'])
        elif row['event']=='selection_exit':
            assert active and row['call']==len(cases) and row['state']==active['state']
            bits=captured_st0_bits(row);results[f'0x{bits:08X}']+=1;tops[(row['status']>>11)&7]+=1
            candidates=[{k:c[k] for k in ('slot','tactical_word','busy','x','y')} for c in active['candidates']]
            cases.append(dict(candidates=candidates,target_x=active['target_x'],target_y=active['target_y'],include_busy=active['include_busy'],result_bits=bits));active=None
        else:assert row['event'] in ('started','armed','finished')
    assert active is None and len(cases)==identity['calls_limit']
    path=prefix.with_suffix('.cases.json');path.write_text(json.dumps(cases,separators=(',',':'))+'\n')
    run(['/opt/homebrew/bin/odin','build','tools/check_live_minimum','-o:speed','-out:build/check_live_minimum'])
    command=[str(ROOT/'build/check_live_minimum'),str(path)];output=run(command).strip()
    assert output==f'live_calls={len(cases)} mismatches=0'
    cases[0]['result_bits']^=1;mutated=prefix.with_suffix('.mutated.json');mutated.write_text(json.dumps(cases))
    bad=subprocess.run([command[0],str(mutated)],capture_output=True,text=True)
    assert bad.returncode==3 and 'live minimum mismatch case=0' in bad.stderr
    sources=['tools/runtime_probe/check_minimum_trace.py','tools/check_live_minimum/main.odin',
             'src/sim/geometry/minimum_distance.odin','src/sim/geometry/distance.odin']
    result=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,function='0x006C3950',
        calls=len(cases),mismatches=0,prng_unchanged_inside_every_call=True,single_bit_mutation_detected=True,
        x87_samples=dict(samples),top_values=dict(tops),callsites=dict(callsites),sides=dict(sides),
        include_busy_bytes=dict(flags),result_bits=dict(results),entry_clock_range=[min(c[0] for c in clocks),max(c[0] for c in clocks)],
        artifacts_sha256={s:digest(prefix.with_suffix(s)) for s in ('.jsonl','.identity.json','.cleanup.json','.cases.json')},
        fixture_sha256=digest(fixture_path),measured_sources_sha256=identity['sources_sha256'],
        sources_sha256={p:digest(ROOT/p) for p in sources},restored_instructions=cleanup['restored_instructions'],
        gui_evidence_sha256={p:digest(ROOT/'build'/p) for p in args.gui},
        limitations=['Bounded primary-thread helper calls; no whole-action or full-match equality claim',
            'Wine physical x87 register layout indexed by observed TOP, verified on controlled known-value fixture',
            'Only zero/normal exact float32 ST0 values supported; unexpected representations rejected',
            'Candidate tactical words resolved from captured original pointers; API consumes explicit values',
            'Software breakpoints affect timing; only reported callers and flags observed'])
    (ROOT/'research/experiments'/f'{args.label}-result.json').write_text(json.dumps(result,indent=2)+'\n')
    print(output);print(json.dumps(dict(callsites=callsites,flags=flags,sides=sides,results=results)))

if __name__=='__main__':main()
