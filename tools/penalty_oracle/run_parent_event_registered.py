#!/usr/bin/env python3
"""L1-L50 date helper; M1-M50 complete419840 body until419AD0 capture."""
import ast,json,re,struct,subprocess
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_notify_reaction_club import read_va
from run_parent_event_combined import audit as audit_previous
from run_parent_event_club import TOPOLOGIES,PATTERNS
YEARS=[0,1,4,100,400,1900,1999,2000,2100,65535]
DAYS=[0,58,59,364,365]

def audit():
    a=audit_previous();a.pop('checkpoint');pe=(ROOT/'game/cm0102.exe').read_bytes();counts={}
    for name in ['date','list']:
        d=json.loads((ROOT/f'research/functions/parent-event-{name}-static.json').read_text());rel=set()
        for start,block in d['functions'].items():
            decoded=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','-Mintel','--insn-width=16',f'--start-address=0x{start}',f"--stop-address={block['end']:#x}",str(ROOT/'game/cm0102.exe')],text=True)
            actual={int(m[1],16):m[2].replace(' ','') for line in decoded.splitlines() if(m:=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t',line))}
            assert actual=={i['address']:i['bytes'] for i in block['items']};counts[start]=len(actual)
            for i in block['items']:
                raw=bytes.fromhex(i['bytes']);assert read_va(pe,i['address'],len(raw))==raw
                if i['instruction'].startswith(('call','j')):continue
                for t in re.findall(r'0x([0-9a-f]+)',i['instruction']):
                    v=int(t,16)
                    if 0x400000<=v<0xe00000:
                        off=raw.find(v.to_bytes(4,'little'))
                        if off>=0:rel.add((i['address']+off,v))
        text=''.join('{0x%08x,0x%08x},\n'%r for r in sorted(rel));assert text==(ROOT/f'tools/penalty_oracle/parent_event_{name}_relocations.inc').read_text()
    return dict(previous_instruction_audits=a,date_list_instructions=counts,actual_boundary='419AD0 captured, not executed',allocator_boundary='944CF1 uses guarded Windows HeapAlloc adapter; original CRT allocator not executed',atexit_boundary='94627A callback registration captured, no host registration')

def build_native(stem,cases,row):
    run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Wl,--image-base,0x10000000',f'tools/penalty_oracle/{stem}.c','-o',f'build/{stem}_oracle.exe'])
    paths=[ROOT/'build'/f"{stem.replace('_','-')}-{s}.bin" for s in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
    for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',f'build/{stem}_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p)])
    raw=paths[0].read_bytes();assert raw==paths[1].read_bytes();assert len(raw)==(12 if stem=='parent_event_date' else 204012)+cases*row
    run([ODIN,'build',f'tools/check_{stem}','-o:none',f'-out:build/check_{stem}'])
    checker=ROOT/f'build/check_{stem}';output,_=run([str(checker),str(paths[0])]);return paths,raw,checker,output

def mutate(paths,raw,checker,prefix,row,tests):
    bad=paths[0].with_name(paths[0].name.replace('original','mutated'));bad.write_bytes(raw)
    with bad.open('r+b',buffering=0) as f:
        for k,off in tests:
            at=prefix+k*row+off;f.seek(at);f.write(bytes([raw[at]^1]))
            try:
                p=subprocess.run([str(checker),str(bad),str(k)],capture_output=True,text=True);assert p.returncode==3,(k,off,p.stdout,p.stderr)
            finally:f.seek(at);f.write(raw[at:at+1])
    paths[1].unlink();bad.unlink()

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET;a=audit()
    sources=['src/sim/records/parent_event_registered.odin','src/sim/records/parent_event_date.odin','src/sim/records/parent_event_combined.odin','src/sim/records/parent_event_prefix.odin','src/sim/records/parent_event_club.odin','src/sim/numeric/parent_event_decay.odin','src/sim/numeric/shot_binary.odin','src/sim/numeric/dyadic.odin','src/sim/random/stream.odin','src/sim/random/traced.odin','tools/check_parent_event_date/main.odin','tools/check_parent_event_registered/main.odin','tools/penalty_oracle/parent_event_date.c','tools/penalty_oracle/parent_event_registered.c','tools/penalty_oracle/run_parent_event_registered.py','tools/penalty_oracle/run_parent_event_combined.py','tools/penalty_oracle/run_parent_event_prefix.py','tools/penalty_oracle/run_parent_event_club.py','tools/penalty_oracle/run_notify_reaction_club.py','tools/penalty_oracle/parent_event_prefix_relocations.inc','tools/penalty_oracle/club_notify_relocations.inc','tools/penalty_oracle/parent_event_date_relocations.inc','tools/penalty_oracle/parent_event_list_relocations.inc','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','research/functions/parent-event-prefix-static.json','research/functions/parent-event-club-static.json','research/functions/parent-event-date-static.json','research/functions/parent-event-list-static.json']
    paths,raw,checker,output=build_native('parent_event_date',12800,80);groups=[Counter() for _ in range(50)]
    for k in range(12800):
        v=struct.unpack_from('<20I',raw,12+k*80);c=groups[k//256];assert v[0]==k and v[1]==k//256;c['cases']+=1;c['cold_initialization']+=v[19];c[f'alias_{v[7]}']+=1;c['year_changed']+=(v[12]>>16)!=v[3];c['negative_result_day']+=bool(v[12]&32768)
        assert v[18]==v[6]|1 and v[19]==int(not(v[6]&1))
    tests=[((off%50)*256+(off*13)%256,off) for off in range(48,80)]+[(g*256+255,off) for g in range(50) for off in range(48,80,4)]
    mutate(paths,raw,checker,12,80,tests)
    date_report=dict(target_sha256=TARGET,series='L1-L50',completed_bounded_substeps=50,cases=12800,mismatches=0,repeat_identical=True,checker_output=output,mutations_detected=len(tests),real_54C5B0_positive_path=True,ABI_CW_TOP_SEH_and_buffer_guards=True,counts={key:sum(c[key] for c in groups) for key in ['cases','cold_initialization','year_changed','negative_result_day']},scenarios=[dict(number=g+1,year=YEARS[g//5],day=DAYS[g%5],counts=dict(groups[g])) for g in range(50)],corpus_sha256=digest(paths[0]),audit=a,limitations=['Positive signed16 low-word delta only; negative branch54C8E0 excluded.','Source day0/58/59/364/365; year0..65535 selected boundaries; real low-word day/year wrap.','Five alias arrangements; real static initialization, atexit registration captured only.'])
    paths,raw,checker,output=build_native('parent_event_registered',9600,4834);assert raw[12:204012]==read_va((ROOT/'game/cm0102.exe').read_bytes(),0xaa2454,204000)
    groups=[Counter() for _ in range(50)];draw_sites=Counter();refills=set();routes=Counter();list_counts=set();duration_ranges={31:set(),150:set()};repeat_four=0;fail_empty=fail_nonempty=0
    for k in range(9600):
        b=raw[204012+k*4834:204012+(k+1)*4834];v=struct.unpack_from('<12I',b);p=struct.unpack_from('<8I',b,4540);x=struct.unpack_from('<12I',b,4642);o=struct.unpack_from('<6I',b,4516);tail=struct.unpack_from('<16I',b,4770);c=groups[k//192];active=p[7]==3
        assert v[0]==k and v[1]==k//192;c['cases']+=1;c[f'precision_{[24,53,64][p[0]]}']+=1;c['updates']+=active;c['draws']+=o[0];c['relation_calls']+=o[1];c['policy_calls']+=o[2];c['repeated_calls']+=p[6]==2;c['cold_initialization']+=tail[15];c['allocations_attempted']+=tail[6];c['followup_captures']+=tail[7]
        assert tail[7]==active and tail[6]==(1 if x[6] else 2)*active
        assert tail[0]==x[4]+int(active and not x[6]);assert tail[3]==x[5]
        if active:
            list_counts.add(x[4]);routes[tail[9]]+=1;c['node_allocation_failures']+=bool(x[6]);c['appends']+=not x[6]
            assert tail[8]==(x[3] if x[3] else int(bool(v[2])))
            assert tail[9]==(4 if x[2]==4 else 2 if x[2]==1 else 1)
            if x[6]:fail_empty+=x[4]==0;fail_nonempty+=x[4]!=0
            if p[6]==2 and tail[0]==4:repeat_four+=1
        for j in range(o[0]):
            site,bound,value,before,after=struct.unpack_from('<IiiII',b,680+j*20);draw_sites[site]+=1
            if before==50999 and after==0:refills.add(site)
            if site in [0x419a20,0x419a34]:duration_ranges[bound].add(value);assert j==o[0]-1
        if k%3==0:
            triple=[raw[204012+(k+j)*4834:204012+(k+j+1)*4834] for j in range(3)]
            assert len({t[4:4540] for t in triple})==1 and len({t[4642:] for t in triple})==1
    assert list_counts=={0,1,2,3} and set(routes)=={1,2,4} and repeat_four>0
    assert duration_ranges[31]==set(range(31)) and duration_ranges[150]==set(range(150))
    assert fail_empty>0 and fail_nonempty>0
    assert refills==set(draw_sites)
    fields=list(range(488,4540,4))+[44,4568]+list(range(4578,4642))+list(range(4690,4834))
    tests=[((j%50)*192+(j%64)*3+(j%3),off) for j,off in enumerate(fields)]
    tests += [(g*192+63*3+pc,off) for g in range(50) for pc in range(3) for off in [488,680,4578,4690,4770,4814]]
    mutate(paths,raw,checker,204012,4834,tests)
    run([ODIN,'check','src/sim/records','-no-entry-point'])
    manifest={s:digest(ROOT/s) for s in sources}
    registered_report=dict(target_sha256=TARGET,series='M1-M50',completed_bounded_substeps=50,cases=9600,logical_fixtures=3200,precisions=[24,53,64],mismatches=0,repeat_identical=True,checker_output=output,mutations_detected=len(tests),real_419840_body_dates_and_list_append=True,real_419AD0_executed=False,original_4199FB_unpatched=True,observed_unobserved_full_state_identical=True,ABI_CW_TOP_SEH_and_allocation_guards=True,counts={key:sum(c[key] for c in groups) for key in ['cases','updates','draws','relation_calls','policy_calls','repeated_calls','cold_initialization','allocations_attempted','followup_captures','node_allocation_failures','appends']},draw_sites={f'{s:08x}':n for s,n in draw_sites.items()},refill_sites=[f'{s:08x}' for s in sorted(refills)],followup_routes=dict(routes),initial_list_counts=sorted(list_counts),repeat_with_four_node_list=repeat_four,allocation_failures_empty=fail_empty,allocation_failures_nonempty=fail_nonempty,duration_draw_values={str(k):sorted(v) for k,v in duration_ranges.items()},scenarios=[dict(number=g+1,topology=TOPOLOGIES[g//5],relations=PATTERNS[g%5],year=YEARS[g//5],day=DAYS[g%5],counts=dict(groups[g])) for g in range(50)],corpus_sha256=digest(paths[0]),audit=a,limitations=['Actual419840 through final call to419AD0;419AD0 is an explicit thiscall capture boundary, not performed.','Original68D0D0/68CFC0 writes and payload copy run;944CF1 allocator replaced by guarded WindowsHeap adapter, original CRT allocator not executed.','Node-allocation failure supported; payload-allocation failure/crash excluded.','Atexit registration captured; positive durations only. Canonical K source/club/manager policy domain retained.','No parent-reaction composition, outer-message/expiry/live/full-match proof.'])
    for stem,report in [('date',date_report),('registered',registered_report)]:
        report['sources_sha256']=manifest;(ROOT/f'research/experiments/parent-event-{stem}-result.json').write_text(json.dumps(report,indent=2)+'\n')
        print(json.dumps({k:v for k,v in report.items() if k not in ['sources_sha256','scenarios','duration_draw_values','audit']},indent=2))
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    ast.parse((ROOT/'tools/penalty_oracle/run_parent_event_registered.py').read_text())
if __name__=='__main__':main()
