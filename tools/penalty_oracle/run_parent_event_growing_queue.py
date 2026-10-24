#!/usr/bin/env python3
"""T1-T50 direct3013 creation; U1-U50 multiple recipients and buffer moves."""
import ast,json,struct
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_parent_event_distribution import audit,NAMES
from run_parent_event_registered import mutate
OLD_TOTALS=[0,100,200,800,1600]
ABSENT=['none_forced','all','even','odd','selected_only','all_except_selected','first_half','second_half','moving_four','cyclic_four']
ROW,CASES=4518,12800

def main():
    a=audit();a['queue_existing_only']=False;a['allocator_boundary']='945667 adapter: allocate new guarded host buffer, copy old bytes, free old; fresh bytesA5. Original CRT realloc not executed.'
    run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/parent_event_growing_queue.c','-o','build/parent_event_growing_queue_oracle.exe'])
    run([ODIN,'build','tools/check_parent_event_growing_queue','-o:none','-out:build/check_parent_event_growing_queue']);checker=ROOT/'build/check_parent_event_growing_queue';reports=[]
    for mode,series in [('single','T'),('multi','U')]:
        paths=[ROOT/'build'/f'parent-event-growing-queue-{mode}-{s}.bin' for s in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
        for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/parent_event_growing_queue_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p),mode])
        raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==12+CASES*ROW
        output,_=run([str(checker),str(paths[0])]);groups=[Counter() for _ in range(50)];old_totals=set();max_alloc=0;staff=set();sizes=set();positions=set()
        for k in range(CASES):
            b=raw[12+k*ROW:12+(k+1)*ROW];v=struct.unpack_from('<12I',b);out=struct.unpack_from('<5I',b,606);alloc=struct.unpack_from('<I',b,4386)[0];journal=struct.unpack_from('<16I',b,4390);c=groups[k//256];assert v[0]==k and v[1]==k//256;c['cases']+=1;c['selected']+=out[0];c['queue_writes']+=out[4];c['deduplicated']+=out[0]-out[4];c['allocations']+=alloc;c['diagnostics']+=out[3];c['counter_wrap_fixtures']+=out[2]<v[5];c['multi_allocation_fixtures']+=alloc>1;old_totals.add(v[8]);max_alloc=max(max_alloc,alloc)
            selected=struct.unpack_from('<16I',b,542)[:out[0]];staff.update(selected);assert list(selected)==sorted(set(selected)) or mode=='single'
            if mode=='single':assert out[0]==1 and selected==(v[10],) and out[1]==1
            else:
                if not v[2] and not v[3]:assert out[0]==alloc==0 and out[3]==4
            assert journal[:alloc]==tuple((v[8]+(j+1)*100)*223 for j in range(alloc)) and not any(journal[alloc:]);sizes.update(journal[:alloc])
            if alloc:c['moving_resizes']+=alloc-int(v[8]==0)
            created=0
            for j in range(16):
                base,next_pos,unread=struct.unpack_from('<3I',b,626+j*12);existing=j*100<v[8] and not(v[9]&(1<<j));positions.add(((k%256)*13+j*7)%100)
                if base==0xffffffff:assert not existing and next_pos==0xffffffff and unread==0 and not any(b[818+j*223:818+(j+1)*223]) and struct.unpack_from('<I',b,4454+j*4)[0]==0
                else:
                    assert base%100==0 and base<=next_pos<base+100
                    if not existing:
                        created+=1;assert base>=v[8];c['created_but_deduplicated']+=next_pos==base
                    else:assert base==j*100
            assert created==alloc
        assert old_totals==set(OLD_TOTALS) and staff==set(range(16)) and positions==set(range(100)) and max_alloc==(1 if mode=='single' else 16)
        totals={key:sum(c[key] for c in groups) for key in ['cases','selected','queue_writes','deduplicated','allocations','diagnostics','counter_wrap_fixtures','multi_allocation_fixtures','moving_resizes','created_but_deduplicated']}
        assert totals['created_but_deduplicated']>0 and totals['moving_resizes']>0
        tests=[((j%50)*256+(j*13)%256,off) for j,off in enumerate(range(319,4518,4))]+[((j%50)*256+255,319+j) for j in range(223)]+[(g*256+255,off) for g in range(50) for off in [319,541,606,614,818,4386,4390,4454]]
        mutate(paths,raw,checker,12,ROW,tests)
        report=dict(target_sha256=TARGET,series=f'{series}1-{series}50',cases=CASES,mismatches=0,completed_bounded_substeps=50,checker_output=output,repeat_identical=True,mutations_detected=len(tests),real3013_785D40_partition_initialization_and_copy=True,real_distributors=mode=='multi',real_classification_and5FD210=True,ABI_CW_TOP_SEH_recipient_and_allocation_guards=True,observed_unobserved_full_ring_partitions_message_counter_allocations_identical=True,counts=totals,max_allocations_per_fixture=max_alloc,old_totals=sorted(old_totals),allocation_sizes=sorted(sizes),scenarios=[dict(number=g+1,old_total=OLD_TOTALS[g//10] if mode=='single' else None,absent_profile=ABSENT[g%10] if mode=='single' else 'every_third',recipient_profile=None if mode=='single' else NAMES[g%25],distribution=None if mode=='single' else ('broadcast' if g//25 else 'targeted'),counts=dict(groups[g])) for g in range(50)],corpus_sha256=digest(paths[0]),audit=a,limitations=['Standalone3013 direct enqueue or distribution, not yet composed with419840/419AD0 parent and dynamic queues.','945667 realloc adapter always succeeds and moves buffer; real CRT allocator/failure path not executed. Fresh allocation bytes fixedA5.','Old capacity0/100/200/800/1600 and canonical16 staff/count32; no repeated multi-event delivery in this corpus.','Actual human9A01==0/DD6BEC==0 suppresses formatter784100; diagnostic formatting remains adapter. No live/full-match proof.','Per-partition full block FNV hash compared; all fresh slots1..99 checked bytewise in native harness and old bytes guarded outside destination.'])
        reports.append((mode,report))
    run([ODIN,'check','src/sim/records','-no-entry-point'])
    old=json.loads((ROOT/'research/experiments/parent-event-distribution-queue-result.json').read_text())['sources_sha256'];sources=set(old)|{'src/sim/records/parent_event_growing_queue.odin','tools/check_parent_event_growing_queue/main.odin','tools/penalty_oracle/parent_event_growing_queue.c','tools/penalty_oracle/run_parent_event_growing_queue.py'}
    manifest={s:digest(ROOT/s) for s in sorted(sources)}
    for mode,report in reports:
        report['sources_sha256']=manifest;(ROOT/f'research/experiments/parent-event-growing-queue-{mode}-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:v for k,v in report.items() if k not in ['sources_sha256','scenarios','audit','allocation_sizes']},indent=2))
    ast.parse((ROOT/'tools/penalty_oracle/run_parent_event_growing_queue.py').read_text());assert digest(ROOT/'game/cm0102.exe')==TARGET
if __name__=='__main__':main()
