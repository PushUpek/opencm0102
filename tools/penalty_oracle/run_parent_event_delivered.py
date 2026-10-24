#!/usr/bin/env python3
"""R1-R50 complete-parent delivery; S1-S50 continuous queue edge profiles."""
import ast,json,struct
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_notify_reaction_club import read_va
from run_parent_event_registered import mutate
from run_parent_event_complete import audit as parent_audit
from run_parent_event_distribution import audit as distribution_audit,NAMES
from run_parent_event_club import TOPOLOGIES,PATTERNS
ROW,PREFIX,CASES=12887,204012,9600

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    pa=parent_audit();pa.pop('actual_boundary');a=dict(parent=pa,distribution=distribution_audit(),composition=True,actual_boundary='Real419840/419AD0/786780/7863F0/785D40; formatting and queue creation remain excluded')
    run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/parent_event_delivered.c','-o','build/parent_event_delivered_oracle.exe'])
    run([ODIN,'build','tools/check_parent_event_delivered','-o:none','-out:build/check_parent_event_delivered']);checker=ROOT/'build/check_parent_event_delivered';reports=[]
    for mode,series in [('base','R'),('edges','S')]:
        paths=[ROOT/'build'/f'parent-event-delivered-{mode}-{s}.bin' for s in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
        for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/parent_event_delivered_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p),mode])
        raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==PREFIX+CASES*ROW
        assert raw[12:PREFIX]==read_va((ROOT/'game/cm0102.exe').read_bytes(),0xaa2454,204000)
        output,_=run([str(checker),str(paths[0])]);groups=[Counter() for _ in range(50)];sites=set();refills=set();selected_staff=set();broadcasts=targeted=0
        for k in range(CASES):
            b=raw[PREFIX+k*ROW:PREFIX+(k+1)*ROW];v=struct.unpack_from('<12I',b);p=struct.unpack_from('<8I',b,4540);old=struct.unpack_from('<6I',b,4516);extra=struct.unpack_from('<12I',b,4642);tail=struct.unpack_from('<16I',b,4770);qi=struct.unpack_from('<4I',b,5108);calls=struct.unpack_from('<I',b,5104)[0];counts=struct.unpack_from('<2I',b,5523);writes=struct.unpack_from('<2I',b,5539);diag=struct.unpack_from('<2I',b,5547);counter=struct.unpack_from('<I',b,5555)[0];c=groups[k//192]
            assert v[0]==k and v[1]==k//192 and qi[3]==(mode=='edges')
            c['cases']+=1;c[f'precision_{[24,53,64][p[0]]}']+=1;c['updates']+=p[7]==3;c['draws']+=old[0];c['relation_calls']+=old[1];c['appends']+=tail[0]>extra[4];c['node_failures']+=bool(tail[7] and extra[6]);c['attempts']+=calls;c['selected']+=sum(counts);c['queue_writes']+=sum(writes);c['deduplicated']+=sum(counts)-sum(writes);c['diagnostic_calls']+=sum(diag);c['two_attempt_fixtures']+=calls==2;c['counter_wrap_fixtures']+=counter<qi[0];c['repeated_calls']+=p[6]==2
            selections=[]
            for j in range(2):
                selection=list(struct.unpack_from('<16I',b,5395+j*64))[:counts[j]];assert selection==sorted(set(selection));selected_staff.update(selection);selections.append(set(selection));c['second_call_writes']+=writes[j] if j==1 else 0
                if j<calls:
                    site,kind,target=struct.unpack_from('<3I',b,5080+j*12);broadcasts+=kind==1;targeted+=kind==2
                    if kind==2 and target==0:assert counts[j]==writes[j]==0 and diag[j]==4
                else:assert counts[j]==writes[j]==diag[j]==0
            overlap=selections[0]&selections[1];c['overlapping_recipient_fixtures']+=bool(overlap)
            for j in range(16):
                initial=(((k//3)%64)*13+j*7)%100;base,position,unread=struct.unpack_from('<3I',b,5559+j*12);assert base==j*100 and base<=position<base+100
                advance=(position-base-initial)%100;assert advance<=2;c['double_write_partitions']+=advance==2;c['position_wraps']+=(position-base)<initial
            if mode=='edges':assert p[7]==3
            if not p[7]:assert sum(counts)==sum(writes)==0 and counter==qi[0]
            for j in range(old[0]):
                site,bound,value,before,after=struct.unpack_from('<IiiII',b,680+j*20);sites.add(site)
                if before==50999 and after==0:refills.add(site)
            if k%3==0:
                triple=[raw[PREFIX+(k+j)*ROW:PREFIX+(k+j+1)*ROW] for j in range(3)]
                assert len({t[4:4540] for t in triple})==1 and len({t[4642:] for t in triple})==1
        totals={key:sum(c[key] for c in groups) for key in ['cases','updates','draws','relation_calls','appends','node_failures','attempts','selected','queue_writes','deduplicated','diagnostic_calls','two_attempt_fixtures','counter_wrap_fixtures','repeated_calls','second_call_writes','overlapping_recipient_fixtures','double_write_partitions','position_wraps']}
        assert selected_staff==set(range(16)) and totals['queue_writes']>0 and totals['overlapping_recipient_fixtures']>0 and totals['deduplicated']>0
        if mode=='edges':assert totals['double_write_partitions']>0
        fields=[488,680,3880,4516,4578,4584,4638,4690,4738,4770,4798,4818,4858,5080,5104]+list(range(5172,5395))+list(range(5395,5751,4))
        fields += [5751+j*446+q*223+off for j in range(16) for q in range(2) for off in [0,4,5,213,214,218,222]]
        tests=[((j%50)*192+(j%64)*3+(j%3),off) for j,off in enumerate(fields)]+[(g*192+63*3+pc,off) for g in range(50) for pc in range(3) for off in [488,680,5172,5395,5539,5555,5751]]
        mutate(paths,raw,checker,PREFIX,ROW,tests)
        report=dict(target_sha256=TARGET,series=f'{series}1-{series}50',completed_bounded_substeps=50,cases=CASES,logical_fixtures=3200,precisions=[24,53,64],mismatches=0,checker_output=output,repeat_identical=True,mutations_detected=len(tests),real_parent_followup_distribution_and_ring_writes=True,shared_message_counter_positions_previous_records_between_calls=True,observed_unobserved_full_state_identical=True,ABI_CW_TOP_SEH_and_ring_recipient_guards_preserved=True,counts=totals,broadcast_calls=broadcasts,targeted_calls=targeted,draw_sites=[f'{s:08x}' for s in sorted(sites)],refill_sites=[f'{s:08x}' for s in sorted(refills)],scenarios=[dict(number=g+1,topology=TOPOLOGIES[g//5] if mode=='base' else None,relations=PATTERNS[g%5],recipient_profile=NAMES[g%25],forced_aux_domain=('high' if g//25 else 'low') if mode=='edges' else None,counts=dict(groups[g])) for g in range(50)],corpus_sha256=digest(paths[0]),audit=a,limitations=['Existing16x100 queues only; real3013 classification and5FD210 under actual human9A01==0/DD6BEC==0; no formatter/new queue allocation.','Parent allocator944CF1 remains guarded WindowsHeap adapter; atexit and diagnostic formatting are adapter boundaries.','Separate auxiliary/name records, canonical sourceID0/clubID0/count32 except early guards, manager15/16 and partitions8/32.','One parent event with idempotent repeat, up to two downstream calls; not continuous multi-day recovery/reaction81/expiry/live/full-match equivalence.'])
        reports.append((mode,report))
    run([ODIN,'check','src/sim/records','-no-entry-point'])
    sources=set(json.loads((ROOT/'research/experiments/parent-event-complete-result.json').read_text())['sources_sha256'])|set(json.loads((ROOT/'research/experiments/parent-event-distribution-queue-result.json').read_text())['sources_sha256'])
    sources|={'src/sim/records/parent_event_delivered.odin','tools/check_parent_event_delivered/main.odin','tools/penalty_oracle/parent_event_delivered.c','tools/penalty_oracle/run_parent_event_delivered.py'}
    manifest={s:digest(ROOT/s) for s in sorted(sources)}
    for mode,report in reports:
        report['sources_sha256']=manifest;(ROOT/f'research/experiments/parent-event-delivered-{mode}-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:v for k,v in report.items() if k not in ['sources_sha256','scenarios','audit']},indent=2))
    ast.parse((ROOT/'tools/penalty_oracle/run_parent_event_delivered.py').read_text());assert digest(ROOT/'game/cm0102.exe')==TARGET
if __name__=='__main__':main()
