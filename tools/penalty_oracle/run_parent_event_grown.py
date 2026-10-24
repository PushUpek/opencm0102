#!/usr/bin/env python3
"""V1-V50 and W1-W50: full parent, two distributions and moving queues."""
import ast,json,struct
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_notify_reaction_club import read_va
from run_parent_event_registered import mutate
from run_parent_event_complete import audit as parent_audit
from run_parent_event_distribution import audit as distribution_audit,NAMES
from run_parent_event_club import TOPOLOGIES,PATTERNS
ROW,PREFIX,CASES=13031,204012,9600

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    pa=parent_audit();pa.pop('actual_boundary');da=distribution_audit();da['queue_existing_only']=False
    a=dict(parent=pa,distribution=da,actual_boundary='Real419840/419AD0/distributors/785D40 with dynamic partition creation;945667 moving realloc adapter succeeds, formatter not executed')
    run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/parent_event_grown.c','-o','build/parent_event_grown_oracle.exe'])
    run([ODIN,'build','tools/check_parent_event_grown','-o:none','-out:build/check_parent_event_grown']);checker=ROOT/'build/check_parent_event_grown';reports=[]
    for mode,series in [('base','V'),('edges','W')]:
        paths=[ROOT/'build'/f'parent-event-grown-{mode}-{s}.bin' for s in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
        for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/parent_event_grown_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p),mode])
        raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==PREFIX+CASES*ROW
        assert raw[12:PREFIX]==read_va((ROOT/'game/cm0102.exe').read_bytes(),0xaa2454,204000)
        output,_=run([str(checker),str(paths[0])]);groups=[Counter() for _ in range(50)];staff=set();sites=set();refills=set();max_alloc=0;totals_seen=set()
        for k in range(CASES):
            b=raw[PREFIX+k*ROW:PREFIX+(k+1)*ROW];p=struct.unpack_from('<8I',b,4540);o=struct.unpack_from('<6I',b,4516);tail=struct.unpack_from('<16I',b,4770);extra=struct.unpack_from('<12I',b,4642);qi=struct.unpack_from('<4I',b,5108);calls=struct.unpack_from('<I',b,5104)[0];counts=struct.unpack_from('<2I',b,5523);writes=struct.unpack_from('<2I',b,5539);diag=struct.unpack_from('<2I',b,5547);counter=struct.unpack_from('<I',b,5555)[0];old,missing=struct.unpack_from('<2I',b,12887);alloc=struct.unpack_from('<I',b,12895)[0];sizes=struct.unpack_from('<16I',b,12899);total=struct.unpack_from('<I',b,13027)[0];c=groups[k//192]
            assert struct.unpack_from('<2I',b)==(k,k//192) and p[0]==k%3 and qi[3]==(mode=='edges');totals_seen.add(old);max_alloc=max(max_alloc,alloc)
            c['cases']+=1;c[f'precision_{[24,53,64][p[0]]}']+=1;c['updates']+=p[7]==3;c['draws']+=o[0];c['relation_calls']+=o[1];c['appends']+=tail[0]>extra[4];c['node_failures']+=bool(tail[7] and extra[6]);c['attempts']+=calls;c['selected']+=sum(counts);c['queue_writes']+=sum(writes);c['deduplicated']+=sum(counts)-sum(writes);c['diagnostics']+=sum(diag);c['allocations']+=alloc;c['moving_resizes']+=alloc-int(old==0 and alloc>0);c['multi_allocation_fixtures']+=alloc>1;c['two_attempt_fixtures']+=calls==2;c['counter_wrap_fixtures']+=counter<qi[0];c['repeated_calls']+=p[6]==2;c['second_call_writes']+=writes[1]
            selections=[]
            for j in range(2):
                selected=list(struct.unpack_from('<16I',b,5395+j*64))[:counts[j]];assert selected==sorted(set(selected));staff.update(selected);selections.append(selected)
                if j>=calls:assert counts[j]==writes[j]==diag[j]==0
                else:
                    site,kind,target=struct.unpack_from('<3I',b,5080+j*12)
                    if kind==2 and target==0:assert counts[j]==writes[j]==0 and diag[j]==4
            initially_missing={j for j in range(16) if j*100>=old or missing&(1<<j)}
            first=[j for j in selections[0] if j in initially_missing];second=[j for j in selections[1] if j in initially_missing and j not in selections[0]];created=first+second
            assert len(created)==alloc and len(set(created))==alloc
            c['first_call_allocations']+=len(first);c['second_call_allocations']+=len(second);c['second_call_reuses_new_partition']+=len(set(first)&set(selections[1]));c['overlapping_recipient_fixtures']+=bool(set(selections[0])&set(selections[1]))
            assert total==old+alloc*100 and sizes[:alloc]==tuple((old+(j+1)*100)*223 for j in range(alloc)) and not any(sizes[alloc:])
            for j in range(16):
                base,pos,unread=struct.unpack_from('<3I',b,5559+j*12)
                if j in initially_missing:
                    if j not in created:assert base==pos==0xffffffff and unread==0 and not any(b[5751+j*446:5751+(j+1)*446]) and struct.unpack_from('<I',b,12963+j*4)[0]==0;continue
                    assert base==old+created.index(j)*100;initial=0;c['fresh_without_record_copy']+=pos==base
                else:assert base==j*100;initial=(((k//3)%64)*13+j*7)%100
                assert base<=pos<base+100;advance=(pos-base-initial)%100;assert advance<=2;c['double_write_partitions']+=advance==2;c['position_wraps']+=pos-base<initial
            if not p[7]:assert alloc==sum(counts)==sum(writes)==0 and total==old
            for j in range(o[0]):
                site,bound,value,before,after=struct.unpack_from('<IiiII',b,680+j*20);sites.add(site)
                if before==50999 and after==0:refills.add(site)
            if k%3==0:
                triple=[raw[PREFIX+(k+j)*ROW:PREFIX+(k+j+1)*ROW] for j in range(3)]
                assert len({t[4:4540] for t in triple})==1 and len({t[4642:] for t in triple})==1
        keys=['cases','updates','draws','relation_calls','appends','node_failures','attempts','selected','queue_writes','deduplicated','diagnostics','allocations','moving_resizes','multi_allocation_fixtures','two_attempt_fixtures','counter_wrap_fixtures','repeated_calls','second_call_writes','first_call_allocations','second_call_allocations','second_call_reuses_new_partition','overlapping_recipient_fixtures','fresh_without_record_copy','double_write_partitions','position_wraps']
        totals={key:sum(c[key] for c in groups) for key in keys}
        assert staff==set(range(16)) and totals_seen=={0,100,200,800,1600} and refills==sites
        assert totals['allocations']>0 and totals['second_call_allocations']>0 and totals['second_call_reuses_new_partition']>0 and totals['moving_resizes']>0
        fields=[488,680,3880,4516,4578,4584,4638,4690,4738,4770,4798,4818,4858,5080,5104]+list(range(5172,5395))+list(range(5395,5751,4))+list(range(12895,13031,4))
        fields += [5751+j*446+q*223+off for j in range(16) for q in range(2) for off in [0,4,5,213,214,218,222]]
        tests=[((j%50)*192+(j%64)*3+(j%3),off) for j,off in enumerate(fields)]+[(g*192+63*3+pc,off) for g in range(50) for pc in range(3) for off in [488,680,5172,5395,5539,5555,5751]]
        mutate(paths,raw,checker,PREFIX,ROW,tests)
        report=dict(target_sha256=TARGET,series=f'{series}1-{series}50',cases=CASES,logical_fixtures=3200,precisions=[24,53,64],mismatches=0,completed_bounded_substeps=50,checker_output=output,repeat_identical=True,mutations_detected=len(tests),real_parent_followup_distribution_growth_and_ring_writes=True,shared_message_counter_and_relocated_queue_across_both_calls=True,observed_unobserved_full_state_identical=True,ABI_CW_TOP_SEH_input_and_old_new_allocation_guards=True,counts=totals,max_allocations_per_fixture=max_alloc,old_totals=sorted(totals_seen),draw_sites=[f'{s:08x}' for s in sorted(sites)],refill_sites=[f'{s:08x}' for s in sorted(refills)],scenarios=[dict(number=g+1,topology=TOPOLOGIES[g//5] if mode=='base' else None,relations=PATTERNS[g%5],recipient_profile=NAMES[g%25],forced_aux_domain=('high' if g//25 else 'low') if mode=='edges' else None,counts=dict(groups[g])) for g in range(50)],corpus_sha256=digest(paths[0]),audit=a,limitations=['945667 realloc and parent944CF1 allocator are successful guarded host-memory adapters; original CRT allocators/failures not executed.','Actual human9A01==0/DD6BEC==0 suppresses formatter784100; atexit and diagnostic formatting remain adapter boundaries.','Canonical parent sourceID0/clubID0/manager15 or16/count32 except early guards; separate auxiliary and names; capacities0/100/200/800/1600.','One parent event with idempotent repeat and up to two distributions; no multi-day reaction81/expiry/history/live/full-match proof.','Exact two destination records per party compared, FNV for each whole block; native old bytes and fresh slots2..99 guarded bytewise.'])
        reports.append((mode,report))
    run([ODIN,'check','src/sim/records','-no-entry-point'])
    sources=set(json.loads((ROOT/'research/experiments/parent-event-delivered-base-result.json').read_text())['sources_sha256'])|set(json.loads((ROOT/'research/experiments/parent-event-growing-queue-multi-result.json').read_text())['sources_sha256'])
    sources|={'src/sim/records/parent_event_grown.odin','tools/check_parent_event_grown/main.odin','tools/penalty_oracle/parent_event_grown.c','tools/penalty_oracle/run_parent_event_grown.py'}
    manifest={s:digest(ROOT/s) for s in sorted(sources)}
    for mode,report in reports:
        report['sources_sha256']=manifest;(ROOT/f'research/experiments/parent-event-grown-{mode}-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:v for k,v in report.items() if k not in ['sources_sha256','scenarios','audit']},indent=2))
    ast.parse((ROOT/'tools/penalty_oracle/run_parent_event_grown.py').read_text());assert digest(ROOT/'game/cm0102.exe')==TARGET
if __name__=='__main__':main()
