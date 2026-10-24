#!/usr/bin/env python3
"""Original mode0 CRT and first failed queue allocation; 1000 test domains."""
import ast,json,struct,subprocess,hashlib
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_parent_event_distribution import audit as queue_audit
from run_notify_reaction_club import read_va
FLAGS=['-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Wl,--image-base,0x10000000']
SIZES=[0,1,15,16,17,223,22300,44600,0xffffffe0,0xffffffe1]
OLD=[1,15,16,17,223,22300,44600,65535]
REGRESSIONS=[('parent_event_complete','parent-event-complete'),('parent_event_followup','parent-event-followup'),('parent_event_registered','parent-event-registered'),('parent_event_date','parent-event-date'),('parent_event_combined','parent-event-combined'),('parent_event_club','parent-event-club'),('parent_event_prefix','parent-event-prefix'),('notify_reaction_full','notify-reaction-full'),('player_update_full','player-update-full'),('player_event_post','player-event-post'),('notify_reaction_active','notify-reaction-active'),('player_update_veto','player-update-veto'),('player_record_gate','player-record-gate'),('recovery_expiry_routed','recovery-expiry-routed'),('notify_reaction_batch','notify-reaction-batch')]
REGRESSIONS += [(checker,f'parent-event-{name}-{mode}') for checker,name,modes in [('parent_event_distribution','distribution',['route','queue']),('parent_event_delivered','delivered',['base','edges']),('parent_event_growing_queue','growing-queue',['single','multi']),('parent_event_grown','grown',['base','edges'])] for mode in modes]

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    qa=queue_audit();raw_exe=(ROOT/'game/cm0102.exe').read_bytes()
    blocks={f'{lo:08x}-{hi:08x}':hashlib.sha256(read_va(raw_exe,lo,hi-lo)).hexdigest() for lo,hi in [(0x944cf1,0x944cff),(0x944e46,0x944ef8),(0x9452ca,0x945333),(0x945667,0x945907),(0x94895b,0x948976)]}
    reports={}
    for name,count,row_size,magic in [('crt_heap',8000,236,0x31485443),('queue_heap_failure',1920,710,0x31464851)]:
        run([CC,*FLAGS,f'tools/penalty_oracle/{name}.c','-o',f'build/{name}_oracle.exe'])
        run([ODIN,'build',f'tools/check_{name}','-o:none',f'-out:build/check_{name}'])
        stem=name.replace('_','-');paths=[ROOT/'build'/f'{stem}-{suffix}.bin' for suffix in ['original','repeat']]
        for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',f'build/{name}_oracle.exe','Z:'+str(ROOT/'game/cm0102.exe').replace('/','\\'),'Z:'+str(p).replace('/','\\')])
        raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==12+count*row_size and struct.unpack_from('<3I',raw)==(magic,count,row_size)
        checker=ROOT/f'build/check_{name}';output,_=run([str(checker),str(paths[0])]);totals=Counter();domains=[]
        for k in range(count):
            b=raw[12+k*row_size:12+(k+1)*row_size]
            if name=='crt_heap':
                v=struct.unpack('<59I',b);g=k//8
                expected=(k,g,g//250,SIZES[g//25%10],OLD[k%8],[0,1,2,3,0xffffffff][g%25//5],g%5)
                assert v[:7]==expected
                totals['success']+=v[7];totals['old_allocation_retained']+=v[8];totals['preserved_bytes']+=v[9];totals['events']+=v[10]
                events=[tuple(v[11+j*3:14+j*3]) for j in range(v[10])]
                for kind,size,result in events:
                    totals[{1:'heap_alloc_calls',2:'heap_realloc_calls',3:'heap_free_calls',4:'handler_calls'}[kind]]+=1
                    if kind in [1,2]:totals['successful_OS_calls']+=bool(result);totals['injected_OS_failures']+=not result
                    if kind==4:totals['negative_handler_returns']+=result==0xfffffff9
                if k%8==0:domains.append(dict(number=g+1,entry=['malloc944E46','new944CF1','realloc_null945667','realloc_existing945667'][g//250],size=v[3],initial_failures=v[5],handler_profile=v[6],cases=8))
            else:
                v=struct.unpack_from('<18I',b);assert v[0]==k and v[1]==k//640 and v[2]==k//8%16 and v[3]==[0,100,200,800,1600][k//128%5]
                assert v[8]==v[12]==0 and v[9]==v[3]+100 and v[10]==v[4] and v[11]==1 and v[13]==4 and v[14]==(2 if v[3] else 1) and v[16]==bool(v[3])
                totals['lost_queue_buffers']+=1;totals['old_allocations_retained']+=v[16];totals['diagnostic_adapter_calls']+=v[13];totals[['direct','broadcast','targeted'][v[1]]]+=1
        # Corrupt actual observable outputs, including every journal word,
        # each message byte, every partition word, and one output in each CRT domain.
        tests=([(g*8,28) for g in range(1000)]+[(7992,off) for off in range(28,236,4)]) if name=='crt_heap' else ([(j%count,off) for j,off in enumerate(list(range(32,72,4))+list(range(295,518))+list(range(518,710,4)))])
        mutation=ROOT/f'build/{stem}-mutated.bin';changed=bytearray(raw);mutation.write_bytes(changed)
        for k,off in tests:
            pos=12+k*row_size+off
            with mutation.open('r+b') as f:f.seek(pos);f.write(bytes([raw[pos]^1]))
            p=subprocess.run([str(checker),str(mutation),str(k)],capture_output=True)
            assert p.returncode==3,(name,k,off,p.returncode,p.stdout,p.stderr)
            with mutation.open('r+b') as f:f.seek(pos);f.write(raw[pos:pos+1])
        mutation.unlink();paths[1].unlink()
        reports[name]=dict(cases=count,mismatches=0,checker_output=output,repeat_identical=True,mutations_detected=len(tests),counts=dict(totals),corpus_sha256=digest(paths[0]),test_domains=domains,ABI_CW_TOP_SEH_verified=True)
        print(name,output,'mutations',len(tests),flush=True)
    def regression(item):
        checker,stem=item
        return dict(checker=checker,corpus=stem,output=run([str(ROOT/f'build/regression-{checker}'),str(ROOT/f'build/{stem}-original.bin')])[0])
    unique=sorted({x[0] for x in REGRESSIONS})
    def build(checker):run([ODIN,'build',f'tools/check_{checker}','-o:none',f'-out:build/regression-{checker}'])
    with ThreadPoolExecutor(max_workers=4) as pool:list(pool.map(build,unique))
    # Queue checkers use large buffers; bound concurrency to limit memory.
    with ThreadPoolExecutor(max_workers=2) as pool:regressions=list(pool.map(regression,REGRESSIONS))
    assert len(regressions)==23
    run([ODIN,'check','src/sim/records','-no-entry-point'])
    sources=['src/sim/records/crt_heap.odin','src/sim/records/parent_event_growing_queue.odin','tools/check_crt_heap/main.odin','tools/check_queue_heap_failure/main.odin','tools/penalty_oracle/crt_heap.c','tools/penalty_oracle/queue_heap_failure.c','tools/penalty_oracle/run_crt_heap.py','tools/penalty_oracle/main.c','tools/penalty_oracle/parent_event_distribution_relocations.inc']
    report=dict(target_sha256=TARGET,completed_major_TODO_items=0,completed_contracts=['CRT mode0 allocation/retry/ownership','queue first-allocation-failure state'],test_domains=1000,test_domains_are_not_1000_TODO_milestones=True,results=reports,regressions=regressions,static_original_CRT_blocks_sha256=blocks,queue_audit=qa,sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['CRT modes2/3 and native OS out-of-memory are not claimed. Windows API NULL results are injected; successful small calls use a real private Windows heap.','Requests over1000000 bytes are failed at the API boundary even under the success profile; no multi-gigabyte allocation is attempted.','User new-handler is an explicit scripted callback; original94895B dispatch and retry control flow are executed.','Queue corpus always fails its first allocation; previous successful writes and failure on later allocations remain open.','Diagnostic functions944CFF/90D130/944C9F/5E8290 are counted adapters. Formatter, full parent failure propagation and live/full-match equivalence remain open.','buffer_lost and rejecting a subsequent model invocation expose terminal state; this is a model API guard, not a claimed extra guard in native code.'])
    (ROOT/'research/experiments/crt-heap-result.json').write_text(json.dumps(report,indent=2)+'\n')
    ast.parse((ROOT/'tools/penalty_oracle/run_crt_heap.py').read_text());assert digest(ROOT/'game/cm0102.exe')==TARGET
    print('fresh_regressions=23 mismatches=0',flush=True)
if __name__=='__main__':main()
