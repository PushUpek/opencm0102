#!/usr/bin/env python3
"""Five bounded milestones: lost queues, full parent, action/diagnostics, pools, delivery/live."""
import json,struct,subprocess,ast
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_crt_heap import FLAGS,REGRESSIONS
SPECS=[
 ('queue_after_loss','queue-after-loss','queue_after_loss',640,9404,12,[]),
 ('parent_event_native_heap','parent-event-native-heap-base','parent_event_grown',9600,13031,204012,['base']),
 ('parent_event_native_heap','parent-event-native-heap-edges','parent_event_grown',9600,13031,204012,['edges']),
 ('parent_event_native_failure','parent-event-native-failure','parent_event_native_failure',9600,13107,204012,['edges']),
 ('diagnostic_text','diagnostic-text','diagnostic_text',256,1804,12,[]),
 ('notify_queue_post_3013','notify-queue-post-3013','notify_queue_post_3013',4096,1167,12,[]),
 ('crt_small','crt-small','crt_small',450,44,12,[]),
 ('notify_reaction_delivered','notify-reaction-delivered','notify_reaction_delivered',12800,3528,204012,[]),
 ('recovery_expiry_native_heap','recovery-expiry-native-heap','recovery_expiry_routed',2624,1259,12,['HISTORY']),
]
def win(p):return 'Z:'+str(p).replace('/','\\')
def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    def build_native(name):run([CC,*FLAGS,f'tools/penalty_oracle/{name}.c','-o',f'build/{name}_oracle.exe'])
    def build_checker(name):run([ODIN,'build',f'tools/check_{name}','-o:none',f'-out:build/check_{name}'])
    with ThreadPoolExecutor(max_workers=3) as p:list(p.map(build_native,sorted({s[0] for s in SPECS})))
    with ThreadPoolExecutor(max_workers=3) as p:list(p.map(build_checker,sorted({s[2] for s in SPECS})))
    results={}
    for native,stem,check,count,row,prefix,arguments in SPECS:
        paths=[ROOT/'build'/f'{stem}-{suffix}.bin' for suffix in ['original','repeat']]
        for path in paths:
            args=[win(ROOT/'build/stem')] if False else [win(ROOT/'build'/f'{stem}-history-temp.dat') if a=='HISTORY' else a for a in arguments]
            run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',f'build/{native}_oracle.exe',win(ROOT/'game/cm0102.exe'),win(path),*args])
        raw=paths[0].read_bytes();assert len(raw)==prefix+count*row and raw==paths[1].read_bytes() and struct.unpack_from('<2I',raw,4)==(count,row)
        checker=ROOT/f'build/check_{check}';output,_=run([str(checker),str(paths[0])]);c=Counter()
        for k in range(count):
            b=raw[prefix+k*row:prefix+(k+1)*row]
            if native=='queue_after_loss':
                c['recoveries']+=k<320;c['native_access_violations']+=k>=320;c['live_heap_owners']+=struct.unpack_from('<I',b,9400)[0]
                assert struct.unpack_from('<3I',b,9380)==((0,0,0) if k<320 else (0xc0000005,0x785f43,214))
            elif native.startswith('parent_event_native'):
                c['queue_writes']+=sum(struct.unpack_from('<2I',b,5539));c['allocations_attempted']+=struct.unpack_from('<I',b,12895)[0];c['list_node_failure_inputs']+=bool(struct.unpack_from('<I',b,4666)[0])
                if native=='parent_event_native_failure':
                    ordinal,lost,allocated=struct.unpack_from('<3I',b,13031);c['queue_failures']+=lost
                    text=b[13043:13107].split(b'\0')[0];assert text==(b'v3.9.68 news..cpp 8045' if lost else b'');c['actual_diagnostic_texts']+=bool(text)
            elif native=='notify_queue_post_3013':c['actual_action_handler_calls']+=struct.unpack_from('<I',b,44)[0]
            elif native=='crt_small':
                v=struct.unpack('<11I',b);c[f'mode{v[1]}']+=1;c[f'class_{v[4]}_to_{v[5]}']+=1;c['preserved_bytes']+=v[7]
            elif native=='notify_reaction_delivered':c['final_notifications_written']+=struct.unpack_from('<I',b,3524)[0]
            elif native=='recovery_expiry_native_heap':c['archives']+=struct.unpack_from('<I',b,36)[0];c['native_queue_allocations']+=struct.unpack_from('<I',b,905)[0]
        baseline=None
        if native=='parent_event_native_heap':baseline=ROOT/f"build/parent-event-grown-{arguments[0]}-original.bin"
        if native=='recovery_expiry_native_heap':baseline=ROOT/'build/recovery-expiry-routed-original.bin'
        if baseline:assert raw==baseline.read_bytes()
        # Outputs from independent native execution must be rejected when corrupted.
        if native=='queue_after_loss':
            offsets=[24+step*4678+off for step in range(2) for off in list(range(494,790,4))+[271,275,485,489,493]+list(range(4358,4678,4))]+list(range(9380,9404,4));tests=[((j*17)%count,off) for j,off in enumerate(offsets)]
        elif native.startswith('parent_event_native'):
            offsets=[488,680,3880,4516,4578,4584,4638,4690,4738,4770,4798,4818,4858,5080,5104,5172,5395,5523,5531,5539,5547,5555,5559,5751,12895,12899,12963,13027]
            tests=[(k,off) for k in [0,192,9599] for off in offsets]
            if native=='parent_event_native_failure':tests += [(0,off) for off in [13035,13039]+list(range(13043,13107))]
        elif native=='diagnostic_text':tests=[(k,off) for k in [0,32,127,255] for off in [8,268,524,780,1036,1292,1300,1325,1803]]
        elif native=='notify_queue_post_3013':tests=[(k,off) for k in [0,1,99,100,400,800,1600,3200] for off in [16,20,24,28,44,48,725,949,1166]]
        elif native=='crt_small':tests=[(k,off) for k in [0,6,7,224,225,449] for off in range(16,44,4)]
        elif native=='notify_reaction_delivered':tests=[((j*37)%count,off) for j,off in enumerate([52,56,60,64,68,72,392,614,1546,1654,1782,1862,2102,2342,2390,3062,3285,3289,3293,3297]+list(range(3301,3528)))]
        else:tests=[(k,off) for k in [0,100,1000,2623] for off in [32,36,85,91,150,406,666,670,674,678,687,904,905,909,913,917,921,1029,1255]]
        mutation=ROOT/'build'/f'{stem}-mutated.bin';mutation.write_bytes(raw)
        selected_supported=native not in ['notify_queue_post_3013','recovery_expiry_native_heap']
        for k,off in tests:
            pos=prefix+k*row+off
            with mutation.open('r+b') as f:f.seek(pos);f.write(bytes([raw[pos]^1]))
            p=subprocess.run([str(checker),str(mutation),*([str(k)] if selected_supported else [])],capture_output=True)
            assert p.returncode==3,(stem,k,off,p.returncode,p.stdout,p.stderr)
            with mutation.open('r+b') as f:f.seek(pos);f.write(raw[pos:pos+1])
        mutation.unlink();paths[1].unlink()
        results[stem]=dict(cases=count,mismatches=0,repeat_identical=True,mutations_detected=len(tests),checker_output=output,counts=dict(c),corpus_sha256=digest(paths[0]),identical_to_previous_adapter_corpus=bool(baseline))
        print(stem,output,'mutations',len(tests),flush=True)
    regressions=REGRESSIONS+[('crt_heap','crt-heap'),('queue_heap_failure','queue-heap-failure'),('queue_heap_late','queue-heap-late'),('parent_queue_failure','parent-queue-failure'),('notify_queue_post','notify-queue-post')]
    unique=sorted({name for name,stem in regressions})
    def build_regression(name):run([ODIN,'build',f'tools/check_{name}','-o:none',f'-out:build/regression-{name}'])
    with ThreadPoolExecutor(max_workers=3) as p:list(p.map(build_regression,unique))
    def verify(item):
        name,stem=item;return dict(checker=name,corpus=stem,output=run([str(ROOT/f'build/regression-{name}'),str(ROOT/f'build/{stem}-original.bin')])[0])
    with ThreadPoolExecutor(max_workers=2) as p:old_results=list(p.map(verify,regressions))
    run([ODIN,'check','src/sim/records','-no-entry-point'])
    live=json.loads((ROOT/'research/experiments/notify-queue-live-replay-result.json').read_text());capture=json.loads((ROOT/'research/experiments/notify-queue-live-result.json').read_text());assert live['snapshot_sha256']==capture['corpus_sha256']==digest(ROOT/'build/notify-queue-live.bin') and live['mismatches']==0
    source_set=set(json.loads((ROOT/'research/experiments/queue-heap-late-result.json').read_text())['sources_sha256'])
    for folder in ['src/sim/records','src/sim/random','src/sim/numeric']:
        source_set.update(str(p.relative_to(ROOT)) for p in (ROOT/folder).glob('*.odin'))
    source_set.update(f'tools/penalty_oracle/{name}.c' for name in {s[0] for s in SPECS});source_set.update(f'tools/check_{name}/main.odin' for name in {s[2] for s in SPECS})
    source_set.update(['tools/penalty_oracle/run_stage5_next_five.py','tools/penalty_oracle/diagnostic_text_relocations.inc','tools/penalty_oracle/crt_small_relocations.inc','tools/penalty_oracle/crt_memcpy_relocations.inc','tools/penalty_oracle/notify_queue_post_relocations.inc','tools/ghidra/CMReadDecompile.java'])
    report=dict(target_sha256=TARGET,requested_points=[1,2,3,4,5],bounded_results=results,total_cases=sum(r['cases'] for r in results.values()),mismatches=0,mutations_detected=sum(r['mutations_detected'] for r in results.values()),regressions=old_results,live=dict(cases=live['cases'],mismatches=0,snapshot_sha256=live['snapshot_sha256'],message2001_slots=capture['queue']['message2001_slots'],pid=capture['queue']['pid'],scope=live['origin']),ghidra=dict(gui_port=8089,plugin_version='7.0.0',plugin_decompile_error='SleighLanguageDescription',read_only_copied_project_decompilation_succeeded=True),sources_sha256={p:digest(ROOT/p) for p in sorted(source_set)},limitations=['Point1: one failed allocation followed by a second distribution; fresh buffer seededA5. Existing-party fault is captured only in the private oracle; no game fault induced.','Point2: canonical full419840 domains; failed queue allocations use a single broadcast. Successful two-route V/W domains use realCRT, including original list allocation and controlled node failures.','Point3:784100 is an action handler, not the3013 body renderer. Its3013 selector782B70 returns0; actual headline/body419C60 remains separate and unported. Diagnostic splitpath/version/sprintf execute natively; only displaying the error window is captured.','Point4: initialized CRT2/3 with one malloc/realloc/free, boundary sizes and small/large transitions. Pool exhaustion, fragmentation, and allocation-failure paths are not closed.','Point5: route4 active81 plus final distribution shares queue with nested events. Expiry/history/queue realCRT is a separate continuous path. The live snapshot/replay does not observe end-to-end expiry or reaction81 execution.','No full-match equivalence, no whole stage5 closure, no invented count of major TODO milestones.'])
    (ROOT/'research/experiments/stage5-next-five-result.json').write_text(json.dumps(report,indent=2)+'\n')
    ast.parse((ROOT/'tools/penalty_oracle/run_stage5_next_five.py').read_text());assert digest(ROOT/'game/cm0102.exe')==TARGET
    print('total_cases=',report['total_cases'],'mutations=',report['mutations_detected'],'fresh_regressions=',len(old_results),flush=True)
if __name__=='__main__':main()
