#!/usr/bin/env python3
"""Later native CRT failures, successful growth, and419AD0 propagation."""
import ast,json,struct,subprocess
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_crt_heap import FLAGS,REGRESSIONS
from run_parent_event_complete import audit as parent_audit
from run_parent_event_distribution import audit as queue_audit

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    audits=dict(parent=parent_audit(),queue=queue_audit())
    audits['parent']['previous_audit_boundary']=audits['parent'].pop('actual_boundary')
    audits['queue']['queue_existing_only']=False
    reports={}
    for name,count,size,magic in [('queue_heap_late',10880,4678,0x314c4851),('parent_queue_failure',4080,5036,0x31465051)]:
        run([CC,*FLAGS,f'tools/penalty_oracle/{name}.c','-o',f'build/{name}_oracle.exe'])
        run([ODIN,'build',f'tools/check_{name}','-o:none',f'-out:build/check_{name}'])
        stem=name.replace('_','-');paths=[ROOT/'build'/f'{stem}-{suffix}.bin' for suffix in ['original','repeat']]
        for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',f'build/{name}_oracle.exe','Z:'+str(ROOT/'game/cm0102.exe').replace('/','\\'),'Z:'+str(p).replace('/','\\')])
        raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==12+count*size and struct.unpack_from('<3I',raw)==(magic,count,size)
        checker=ROOT/f'build/check_{name}';output,_=run([str(checker),str(paths[0])]);totals=Counter();groups=[Counter() for _ in range(count//8)];fail_sites=set();failed_ordinals=set();failed_staff=set();success_lengths=set();wrapped=0
        for k in range(count):
            b=raw[12+k*size:12+(k+1)*size];v=struct.unpack_from('<12I',b);out=struct.unpack_from('<10I',b,494);selected,result,counter,diag,writes,total,allocated,lost,global_flag,allocations=out
            c=groups[k//8];c['cases']+=1;c['selected']+=selected;c['writes']+=writes;c['dedup']+=selected-writes-int(lost);c['allocations']+=allocations;c['failed_fixtures']+=lost;c['success_fixtures']+=not lost;c['later_failures']+=bool(lost and allocations>1);c['prior_writes_before_failure']+=writes if lost else 0;c['diagnostic_calls']+=diag;c['counter_wrap_fixtures']+=counter<v[5];c['old_allocation_at_failure']+=bool(lost and allocated);c['empty_allocation_at_failure']+=bool(lost and not allocated)
            assert v[0]==k and total==v[3]+allocations*100 and allocated==total-100*lost
            assert 0<=selected<=16 and 0<=writes<=selected-int(lost) and lost==(allocations==v[2]) and (global_flag==0 if lost else global_flag in [0,0x12345678])
            for j in range(16):
                kind,requested,os_size,success=struct.unpack_from('<4I',b,4422+j*16)
                if j<allocations:
                    assert kind==(1 if v[3]==0 and j==0 else 2) and requested==(v[3]+100*(j+1))*223 and os_size==(requested+15)&0xfffffff0 and success==(not(lost and j==allocations-1))
                    c['real_HeapAlloc_calls' if kind==1 else 'real_HeapReAlloc_calls']+=success;c['injected_OS_failures']+=not success
                    if not success:failed_ordinals.add(j+1);fail_sites.add(kind)
                else:assert kind==requested==os_size==success==0
                start,pos,unread=struct.unpack_from('<3I',b,598+j*12)
                if start!=0xffffffff and start+100>allocated:
                    assert lost and start==pos==allocated;failed_staff.add(j);assert not any(b[790+j*223:790+(j+1)*223]) and struct.unpack_from('<I',b,4358+j*4)[0]==0
            if not lost:success_lengths.add(allocations)
            if name=='parent_queue_failure':
                call_count,completed=struct.unpack_from('<2I',b,5028);assert completed==1 and call_count in [1,2]
                c['completed_parents']+=1;c['two_route_parents']+=call_count==2;c['second_routes_after_failure']+=bool(lost and call_count==2)
                calls=[struct.unpack_from('<6I',b,4980+j*24) for j in range(call_count)]
                assert sum(t[4] for t in calls)==selected and sum(t[5] for t in calls)==writes
                if call_count==2:
                    assert calls[0][0]==0x419c26 and calls[1][0]==0x419c42 and calls[1][4]==calls[1][5]==0
                    if lost:c['post_failure_NULL_routes' if calls[1][2]==0 else 'post_failure_no_recipient_routes']+=1
                    if calls[1][2]==0:c['NULL_route_clears_global_without_allocation_failure']+=not lost;assert global_flag==0
                assert diag==4*lost+4*sum(t[1]==2 and t[2]==0 for t in calls)
            else:assert diag==4*lost
        for c in groups:totals.update(c)
        assert failed_ordinals==set(range(1,17)) and fail_sites=={1,2} and totals['later_failures']>0 and totals['prior_writes_before_failure']>0
        if name=='queue_heap_late':assert failed_staff==set(range(16))
        else:assert totals['second_routes_after_failure']>0 and totals['NULL_route_clears_global_without_allocation_failure']>0
        # Every output byte/word family; per-domain mutation plus boundary fixtures
        # for all16 failed allocation ordinals. Selected-fixture checks keep cost bounded.
        fields=list(range(494,790,4))+list(range(271,494))+list(range(4358,4678,4))
        fields += [790+j*223+off for j in range(16) for off in [0,4,5,213,214,218,222]]
        if name=='parent_queue_failure':fields+=list(range(4758,4980))+list(range(4980,5036,4))
        tests=[(g*8,5028 if name=='parent_queue_failure' else 514) for g in range(len(groups))]
        tests += [((j*37)%count,off) for j,off in enumerate(fields)]
        mutation=ROOT/f'build/{stem}-mutated.bin';mutation.write_bytes(raw)
        for k,off in tests:
            pos=12+k*size+off
            with mutation.open('r+b') as f:f.seek(pos);f.write(bytes([raw[pos]^1]))
            p=subprocess.run([str(checker),str(mutation),str(k)],capture_output=True)
            assert p.returncode==3,(name,k,off,p.returncode,p.stdout,p.stderr)
            with mutation.open('r+b') as f:f.seek(pos);f.write(raw[pos:pos+1])
        mutation.unlink();paths[1].unlink()
        reports[name]=dict(cases=count,mismatches=0,combinations=len(groups),combinations_are_not_TODO_milestones=True,checker_output=output,repeat_identical=True,mutations_detected=len(tests),counts=dict(totals),failed_allocation_ordinals=sorted(failed_ordinals),failed_staff=sorted(failed_staff),successful_allocation_counts=sorted(success_lengths),corpus_sha256=digest(paths[0]),ABI_CW_TOP_SEH_and_heap_ownership_checked=True,groups=[dict(number=g+1,counts=dict(c)) for g,c in enumerate(groups)])
        print(name,output,'mutations',len(tests),flush=True)
    regressions=REGRESSIONS+[('crt_heap','crt-heap'),('queue_heap_failure','queue-heap-failure')]
    unique=sorted({x[0] for x in regressions})
    def build(checker):run([ODIN,'build',f'tools/check_{checker}','-o:none',f'-out:build/regression-{checker}'])
    with ThreadPoolExecutor(max_workers=4) as pool:list(pool.map(build,unique))
    def regression(item):
        checker,stem=item
        return dict(checker=checker,corpus=stem,output=run([str(ROOT/f'build/regression-{checker}'),str(ROOT/f'build/{stem}-original.bin')])[0])
    with ThreadPoolExecutor(max_workers=2) as pool:regression_results=list(pool.map(regression,regressions))
    run([ODIN,'check','src/sim/records','-no-entry-point'])
    sources=set(json.loads((ROOT/'research/experiments/crt-heap-result.json').read_text())['sources_sha256'])|set(json.loads((ROOT/'research/experiments/parent-event-grown-base-result.json').read_text())['sources_sha256'])
    sources|={'src/sim/records/parent_event_followup_queue.odin','src/sim/records/parent_event_followup.odin','tools/check_queue_heap_late/main.odin','tools/check_parent_queue_failure/main.odin','tools/penalty_oracle/queue_heap_late.c','tools/penalty_oracle/parent_queue_failure.c','tools/penalty_oracle/run_queue_heap_late.py'}
    report=dict(target_sha256=TARGET,completed_contracts=['later queue allocation failures with original mode0 CRT','419AD0 propagation with NULL/no-recipient second routes'],completed_stage5=False,results=reports,regressions=regression_results,static_audits=audits,sources_sha256={p:digest(ROOT/p) for p in sorted(sources)},limitations=['Original heap mode0 only; OS failure is injected at one chosen call. Successful calls use real HeapAlloc/HeapReAlloc; new bytes are seededA5 by the OS import wrapper.','Native diagnostics are counted adapters; formatter784100 is not executed because actual human flags suppress it.','419AD0 is executed to return;419840 prefix and its list allocation are not part of the new continuous oracle.','Post-loss second routes are limited to NULL or no matching recipients. A route selecting a recipient after loss is rejected by the model as unsupported, not claimed to match native recovery/fault behavior.','No unobserved-versus-observed equivalence claim for the new instrumentation. Inputs, non-destination old bytes, fresh untouched slots, ABI/CW/TOP/SEH and native heap ownership are checked.','No reaction81/expiry/live/full-match equivalence. Previous V/W allocation adapter boundaries remain unchanged.'])
    (ROOT/'research/experiments/queue-heap-late-result.json').write_text(json.dumps(report,indent=2)+'\n')
    ast.parse((ROOT/'tools/penalty_oracle/run_queue_heap_late.py').read_text());assert digest(ROOT/'game/cm0102.exe')==TARGET
    print(f'fresh_regressions={len(regression_results)} mismatches=0',flush=True)
if __name__=='__main__':main()
