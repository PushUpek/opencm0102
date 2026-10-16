#!/usr/bin/env python3
"""Replay captured original 006C3010 calls in Odin and report bounded branch evidence."""
import argparse,json,struct,subprocess
from collections import Counter
from datetime import datetime,timezone
from capture_match import isolated_paths
from run import ROOT,TARGET,digest,run

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--label',default='selector-live-01');parser.add_argument('--gui',required=True,nargs='+')
    args=parser.parse_args();prefix=ROOT/'build'/args.label
    trace=prefix.with_suffix('.jsonl');rows=[json.loads(x) for x in trace.read_text().splitlines()]
    identity=json.loads(prefix.with_suffix('.identity.json').read_text());cleanup=json.loads(prefix.with_suffix('.cleanup.json').read_text())
    assert rows[0]['event']=='started' and not rows[0]['self_test']
    assert rows[-1]==dict(event='finished',error=0,completed=identity['calls_limit'],exit_code=0)
    assert rows[0]['pid']==identity['probe']['pid']==cleanup['probe']['pid'] and isolated_paths(cleanup['probe'],'cm-analysis')
    assert identity['target_sha256']==TARGET
    assert identity['instruction_bytes_before']==cleanup['restored_instructions']
    bits=json.loads((ROOT/'research/structures/pitch-distance-table.json').read_text())['float32_bits']
    table=[struct.unpack('<f',struct.pack('<I',int(x,16)))[0] for x in bits]
    def distance(p,x,y):
        assert 0<=p['x']<=8 and 0<=p['y']<=11 and 0<=x<=8 and 0<=y<=11
        return table[abs(p['y']-y)*9+abs(p['x']-x)]
    cases=[];active=None;callsites=Counter();branches=Counter();words=Counter();sides=Counter();samples=Counter();clocks=[]
    for row in rows:
        if 'cw' in row:samples[row['cw']]+=1;assert row['cw']==0x27f
        if row['event']=='selection_entry':
            assert active is None and row['call']==len(cases) and len(row['candidates'])==20
            assert row['return'] in (0x6ba0c9,0x6ba0ee,0x6ba653,0x6ba678)
            assert row['side'] in (0,1) and row['clock'][2] in (495,990) and 0<=row['clock'][0]<=1100
            expected=[row['match']+0x4796+row['side']*0x22d8+i*0x1be for i in range(20)]
            assert [c['identity'] for c in row['candidates']]==expected
            active=row;clocks.append(row['clock']);callsites[f"0x{row['return']:08X}"]+=1
            words[row['tactical_word']]+=1;sides[row['side']]+=1
        elif row['event']=='selection_exit':
            assert active and row['call']==len(cases) and row['state']==active['state'] and row['result'] in (0,1)
            subject={k:active['subject'][k] for k in ('identity','x','y')};subject['tactical_word']=active['tactical_word']
            case=dict(subject=subject,candidates=active['candidates'],target_x=active['target_x'],target_y=active['target_y'],result=row['result'])
            d=distance(subject,case['target_x'],case['target_y']);branch='scan accepts'
            if d==0 and subject['tactical_word']!=1:branch='zero-distance early accept'
            else:
                for c in case['candidates']:
                    if c['slot']<0 or c['identity']==subject['identity'] or c['busy']!=0:continue
                    other=distance(c,case['target_x'],case['target_y'])
                    if other<d:branch='closer candidate rejects';break
                    if subject['tactical_word']==1 and other==d:branch='word-1 tie rejects';break
            assert row['result']==int(branch in ('scan accepts','zero-distance early accept'))
            branches[branch]+=1;cases.append(case);active=None
        else:assert row['event'] in ('started','armed','finished')
    assert active is None and len(cases)==identity['calls_limit']
    path=prefix.with_suffix('.cases.json');path.write_text(json.dumps(cases,separators=(',',':'))+'\n')
    run(['/opt/homebrew/bin/odin','build','tools/check_live_selector','-o:speed','-out:build/check_live_selector'])
    command=[str(ROOT/'build/check_live_selector'),str(path)]
    output=run(command).strip();assert output==f'live_calls={len(cases)} mismatches=0'
    cases[0]['result']^=1;mutated=prefix.with_suffix('.mutated.json');mutated.write_text(json.dumps(cases))
    bad=subprocess.run([command[0],str(mutated)],capture_output=True,text=True)
    assert bad.returncode==3 and 'live selector mismatch case=0' in bad.stderr
    sources=['tools/runtime_probe/check_selector_trace.py','tools/check_live_selector/main.odin',
             'src/sim/geometry/nearest_candidate.odin','src/sim/geometry/distance.odin']
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,calls=len(cases),mismatches=0,
        prng_unchanged_inside_every_call=True,x87_samples=dict(samples),callsites=dict(callsites),
        inferred_branch_witnesses=dict(branches),tactical_words=dict(words),sides=dict(sides),
        entry_clock_range=[min(c[0] for c in clocks),max(c[0] for c in clocks)],period_boundaries=sorted({c[2] for c in clocks}),
        single_bit_mutation_detected=True,restored_instructions=cleanup['restored_instructions'],
        artifacts_sha256={s:digest(prefix.with_suffix(s)) for s in ('.jsonl','.identity.json','.cleanup.json','.cases.json')},
        measured_sources_sha256=identity['sources_sha256'],sources_sha256={p:digest(ROOT/p) for p in sources},
        gui_evidence_sha256={name:digest(ROOT/'build'/name) for name in args.gui},
        limitations=['Bounded primary-thread calls; software breakpoints alter timing',
          'Branch witnesses inferred from captured inputs and observed AL, not internal branch breakpoints',
          'Tactical-word pointer traversal resolved by original-memory capture; Odin consumes the resulting word',
          'Only reported callers, words and branches are live evidence; no complete match coverage'])
    (ROOT/'research/experiments'/f'{args.label}-result.json').write_text(json.dumps(report,indent=2)+'\n')
    print(output);print(json.dumps(dict(branches=branches,callsites=callsites,words=words,sides=sides)))

if __name__=='__main__':main()
