#!/usr/bin/env python3
"""Acquire complete original choice calls. This does not claim a full Odin score port."""
import json,struct,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,digest,run

def parse(raw):
    assert struct.unpack_from('<8I',raw)==(0x34484343,588,1048576,44,26,16,36,20)
    pos=32;cases=[]
    for k in range(588):
        start=pos;row=struct.unpack_from('<24I',raw,pos);pos+=96
        assert row[0]==k and row[20] in (131072,1048576)
        arena=raw[pos:pos+row[20]];pos+=row[20]
        draws=[struct.unpack_from('<11I',raw,pos+j*44) for j in range(row[18])];pos+=row[18]*44
        nums=[raw[pos+j*26:pos+(j+1)*26] for j in range(row[19])];pos+=row[19]*26
        props=[struct.unpack_from('<IIii',raw,pos+j*16) for j in range(row[21])];pos+=row[21]*16
        external=[struct.unpack_from('<9I',raw,pos+j*36) for j in range(row[22])];pos+=row[22]*36
        initial=[struct.unpack_from('<IIIii',raw,pos+j*20) for j in range(row[23])];pos+=row[23]*20
        cases.append(dict(offset=start,row=row,arena=arena,draws=draws,numeric=nums,proposals=props,external=external,initial=initial))
    assert pos==len(raw)
    return cases

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    run(['python3','tools/choice_audit/build_relocations.py'])
    exe=ROOT/'build/choice_caller_oracle.exe'
    run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/choice_caller.c','-o',str(exe)])
    wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];win=lambda p:'Z:'+str(p).replace('/','\\')
    original=ROOT/'build/choice-caller-original.bin';repeat=ROOT/'build/choice-caller-repeat.bin'
    for path in (original,repeat):run(wine+[str(exe),win(ROOT/'game/cm0102.exe'),win(path)])
    raw=original.read_bytes();assert raw==repeat.read_bytes()
    run(['/opt/homebrew/bin/odin','build','tools/check_choice_caller','-out:build/check_choice_caller']);checker=ROOT/'build/check_choice_caller';table=ROOT/'build/random-table.bin'
    output,_=run([str(checker),str(original),str(table)]);print(output)
    cases=parse(raw);draws=[d for c in cases for d in c['draws']];nums=[n for c in cases for n in c['numeric']]
    mutations={};bad=ROOT/'build/choice-caller-mutated.bin';first=cases[0];numeric_case=next(c for c in cases if c['numeric'])
    tests=[('final_rng',first['offset']+40),('no_winner_output',first['offset']+56),('RNG_result',first['offset']+96+131072+16),('RNG_before',first['offset']+96+131072+20),('RNG_site',first['offset']+96+131072),('RNG_depth',first['offset']+96+131072+4),('ftol_result',numeric_case['offset']+96+131072+numeric_case['row'][18]*44+18),('ftol_value',numeric_case['offset']+96+131072+numeric_case['row'][18]*44+15)]
    proposal_case=next(c for c in cases if c['proposals'] and c['proposals'][0][3]>c['proposals'][0][2]);proposal_offset=proposal_case['offset']+96+131072+proposal_case['row'][18]*44+proposal_case['row'][19]*26
    tests.extend([('proposal_old_score',proposal_offset+8),('proposal_candidate',proposal_offset),('proposal_outputs',proposal_offset+4)])
    external_case=next(c for c in cases[492:] if c['external'] and any(e[6] for e in c['external']));external_offset=external_case['offset']+96+external_case['row'][20]+external_case['row'][18]*44+external_case['row'][19]*26+external_case['row'][21]*16
    tests.extend([('external_result',external_offset+20),('external_selector',external_offset+12),('external_mode',external_offset+16)])
    calendar_case=next(c for c in cases[492:] if any(e[4]==1 and e[8] for e in c['external']) and struct.unpack_from('<i',c['arena'],0x18388)[0]>=400 and c['arena'][0x30000+0x9a06]==0)
    parent_case=next(c for c in cases[492:] if any(e[4]==1 and e[5]==0 and e[6] for e in c['external']))
    tests.extend([('availability_input',calendar_case['offset']+96+0x30000+0x9a06),('parent_reference_input',parent_case['offset']+96+0x18400)])
    initial_case=next(c for c in cases if c['initial']);initial_offset=initial_case['offset']+96+initial_case['row'][20]+initial_case['row'][18]*44+initial_case['row'][19]*26+initial_case['row'][21]*16+initial_case['row'][22]*36
    tests.extend([('initial_distance',initial_offset+4),('initial_bound',initial_offset+12),('initial_quality',initial_offset+16)])
    for name,offset in tests:
        changed=bytearray(raw);changed[offset]^=1;bad.write_bytes(changed);p=subprocess.run([str(checker),str(bad),str(table)],capture_output=True,text=True);assert p.returncode==3,(name,p.stdout,p.stderr);mutations[name]=True
    audit=json.loads((ROOT/'research/experiments/choice-caller-audit.json').read_text())
    sites=sorted({d[0] for d in draws});numeric_sites=sorted({struct.unpack_from('<I',n)[0] for n in nums});winners=sum(c['row'][13]!=0 for c in cases)
    assert winners>0 and winners<len(cases) and max(c['row'][18] for c in cases)>8 and any(d[1] for d in draws)
    uncovered_rng=sorted({c['site'].upper() for c in audit['calls'] if c['target']=='0090cfc0'}-{f'{a:08X}' for a in sites})
    uncovered_numeric=sorted({c['site'].upper() for c in audit['calls'] if c['target']=='00945640'}-{f'{a:08X}' for a in numeric_sites})
    proposal_events=sum(len(c['proposals']) for c in cases);ties=sum(p[2]==p[3] for c in cases for p in c['proposals']);updates=[sum(p[3]>p[2] for p in c['proposals']) for c in cases]
    assert not uncovered_rng and not uncovered_numeric and ties>0 and max(updates)>1
    external_events=[e for c in cases for e in c['external']];generated_events=[e for c in cases[492:] for e in c['external']]
    helper_calls={name:sum(e[6+i] for e in generated_events) for i,name in enumerate(('parent','available05','available06'))}
    assert all(helper_calls.values()) and {e[4] for e in generated_events}=={0,1} and any(e[5]==0 for e in generated_events) and any(e[5]!=0 for e in generated_events)
    sources=['research/functions/corridor-choice-static.json','research/functions/external-lookup-static.json','research/experiments/choice-caller-audit.json','src/sim/numeric/dyadic.odin','src/sim/geometry/choice_reduction.odin','src/sim/records/external_lookup.odin','tools/check_choice_caller/external_replay.odin','tools/check_choice_caller/initial_replay.odin','src/sim/geometry/choice_initial.odin','src/sim/numeric/choice_initial.odin','src/sim/numeric/neighbor_score.odin','src/sim/numeric/angle_threshold.odin','tools/penalty_oracle/choice_caller.c','tools/penalty_oracle/choice_numeric_sites.inc','tools/penalty_oracle/choice_relocations.inc','tools/penalty_oracle/run_choice_caller.py','tools/check_choice_caller/main.odin','tools/choice_audit/build_relocations.py','tools/penalty_oracle/main.c','research/functions/choice-caller-relocations.json','research/functions/choice-caller-helper-static.json','research/functions/choice-angle-lookup-static.json','src/sim/random/traced.odin','src/sim/random/stream.odin']
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,function='006C6A30',scope='Complete original function acquisition, baseline/observation equality, Odin RNG replay, ftol validation, independent initial scores, external-query replay and winner reduction from captured scores; full score port remains open',cases=588,precision=[24,53,64],baseline_vs_observed_invocations=1176,baseline_vs_observed_mismatches=0,repeat_identical=True,selected_candidate_cases=winners,no_winner_cases=588-winners,RNG_events=len(draws),recursive_events=sum(d[1]>0 for d in draws),maximum_events_per_call=max(c['row'][18] for c in cases),RNG_sites=[f'{a:08X}' for a in sites],uncovered_direct_RNG_sites=uncovered_rng,uncovered_numeric_sites=uncovered_numeric,initial_score_checkpoints=sum(len(c["initial"]) for c in cases),independent_initial_sequences=["006C6E5B","006C6ECD"],external_queries=len(external_events),generated_fixture_cases=96,generated_root_cases=72,generated_fixture_queries=len(generated_events),generated_helper_calls=helper_calls,proposal_events=proposal_events,tied_proposals=ties,accepted_proposals=sum(updates),maximum_winner_updates=max(updates),numeric_events=len(nums),numeric_sites=[f'{a:08X}' for a in numeric_sites],mutations_detected=mutations,relocations=269,input_arena_preserved_except_match_8eb2=True,original_control_and_stack_preserved=True,corpus_sha256=digest(original),random_table_sha256=digest(table),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Synthetic 196-fixture matrix, each under three x87 precisions; covers finite pitch/attribute inputs, not all caller branches.','All direct RNG/ftol sites are observed; this does not establish all branch combinations.','Full-caller fixtures now include ordinary/reserve/generated roots, one-to-three parent transitions, retained old competition identities, both availability helpers, scores 399/400 and both query modes; not all record graph shapes are covered.','Arena contains actual fixed-address pointer identities; module global setup is supplied by the fixture constructor and exact EXE, not a live process capture.','Native observation equals baseline final candidate, output bytes, score, RNG and complete arena; Only first candidate scores/nearest-opponent search and final winner reduction are ported; later score generation and independent selection remain open.','Shared PE loader patches an unrelated unused penalty fragment; no applicable helper is mocked.','No dispatcher extension or live equality claimed.'])
    (ROOT/'research/experiments/choice-caller-acquisition-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:v for k,v in report.items() if k not in ('sources_sha256','limitations')}))
if __name__=='__main__':main()
