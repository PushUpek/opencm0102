#!/usr/bin/env python3
"""Reproduce bounded progress on the next five scopes; never claims stage closure."""
import json,struct,subprocess
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_crt_heap import FLAGS
SPECS=[('render3013','render3013',16384,96),('crt_pool_stress','crt-pool-stress',32,56),('queue_loss_sequence','queue-loss-sequence',128,6216),('localization_plain','localization-plain',96,1100),('render3013_text','render3013-text',3360,1120)]
def win(path):return 'Z:'+str(path).replace('/','\\')
def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 results={}
 for name,stem,count,size in SPECS:
  run([CC,*FLAGS,f'tools/penalty_oracle/{name}.c','-o',f'build/{name}_oracle.exe'])
  run([ODIN,'build',f'tools/check_{name}',f'-out:build/check_{name}'])
  paths=[ROOT/f'build/{stem}-{suffix}.bin' for suffix in ['original','repeat']]
  for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',f'build/{name}_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p)])
  raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==12+count*size
  output,_=run([str(ROOT/f'build/check_{name}'),str(paths[0])])
  if name=='render3013':tests=[(k,j*4) for k in [0,1,64,127,511,4095,8192,16383] for j in range(10,24)]
  elif name=='crt_pool_stress':tests=[(k,j*4)for k in [0,8,12,23,24,26,27,29]for j in range(5,14)]
  elif name=='localization_plain':tests=[(k,off)for k in [0,1,7,47,48,95]for off in [4,8,12,76,82,200,700,1099]]
  elif name=='render3013_text':tests=[(k,off)for k in [0,1,100,500,2000,3359]for off in [40,48,52,60,64,88,92,96,101,200,1119]]
  else:tests=[(k,16+step*775+off)for k,step in [(0,0),(8,1),(24,2),(56,3),(120,6),(127,7)]for off in [0,214,222,223,227,231,235,239,243,247,251,255,259,263,455,519]]
  bad=ROOT/f'build/{stem}-mutated.bin';bad.write_bytes(raw)
  for k,off in tests:
   pos=12+k*size+off
   with bad.open('r+b')as f:f.seek(pos);f.write(bytes([raw[pos]^1]))
   p=subprocess.run([str(ROOT/f'build/check_{name}'),str(bad),*([str(k)]if name=='queue_loss_sequence'else[])],capture_output=True)
   assert p.returncode==3,(name,k,off,p.returncode,p.stdout,p.stderr)
   with bad.open('r+b')as f:f.seek(pos);f.write(raw[pos:pos+1])
  bad.unlink();paths[1].unlink()
  results[name]=dict(cases=count,mismatches=0,repeat_identical=True,mutations_detected=len(tests),checker_output=output,sha256=digest(paths[0]))
  if name=='crt_pool_stress':
   rows=list(struct.iter_unpack('<14I',raw[12:]));results[name]['initial_blocks']=sum(r[3]for r in rows[:24]);results[name]['preserved_bytes']=sum(r[12]for r in rows);results[name]['init_failures']=sum(not r[5]for r in rows[24:])
  elif name=='render3013':results[name]['template_counts']=dict(Counter(f'{struct.unpack_from("<I",raw,12+k*size+48)[0]:08x}'for k in range(count)))
  elif name=='queue_loss_sequence':
   results[name]['steps']=count*8;results[name]['failed_steps']=sum(struct.unpack_from('<I',raw,12+k*size+16+j*775+251)[0]for k in range(count)for j in range(8))
  print(name,output,'mutations',len(tests),flush=True)
 # Region workload is native invariant validation, deliberately not an Odin port comparison.
 name='crt_region_failure';run([CC,*FLAGS,'-Wno-unused-variable',f'tools/penalty_oracle/{name}.c','-o',f'build/{name}_oracle.exe'])
 region_paths=[ROOT/f'build/crt-region-failure-{suffix}.bin'for suffix in ['original','repeat']]
 for path in region_paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',f'build/{name}_oracle.exe',win(ROOT/'game/cm0102.exe'),win(path)])
 region_raw=region_paths[0].read_bytes();assert region_raw==region_paths[1].read_bytes()and len(region_raw)==12+8*48
 region_rows=list(struct.iter_unpack('<12I',region_raw[12:]))
 for row in region_rows:
  assert row[4]==32768 and row[5]+row[6]==32768 and row[7]>0 and row[8]>=row[7]and row[9]==row[2]*32768 and row[10]==32768
 region_result=dict(cases=8,validation='native invariant checks; no Odin allocator comparison',repeat_identical=True,sha256=digest(region_paths[0]),live_blocks_per_case=32768,bytes_checked=sum(r[9]for r in region_rows),controlled_OS_failures=sum(r[7]for r in region_rows),rows=region_rows)
 region_paths[1].unlink()
 print('region failures:8 native workloads, repeat identical',flush=True)
 regressions=[]
 for checker,stem in [('crt_small','crt-small'),('crt_heap','crt-heap'),('queue_after_loss','queue-after-loss'),('parent_event_native_failure','parent-event-native-failure'),('notify_queue_post_3013','notify-queue-post-3013'),('notify_reaction_delivered','notify-reaction-delivered'),('recovery_expiry_routed','recovery-expiry-native-heap')]:
  run([ODIN,'build',f'tools/check_{checker}',f'-out:build/regression-{checker}'])
  out,_=run([str(ROOT/f'build/regression-{checker}'),str(ROOT/f'build/{stem}-original.bin')]);regressions.append(dict(checker=checker,output=out))
 run([ODIN,'check','src/sim/records','-no-entry-point'])
 sources=[f'tools/penalty_oracle/{name}.c'for name,*_ in SPECS]+[f'tools/check_{name}/main.odin'for name,*_ in SPECS]+['src/sim/records/render3013.odin','src/sim/records/crt_heap.odin','src/sim/records/parent_event_growing_queue.odin','tools/penalty_oracle/render3013_relocations.inc','tools/penalty_oracle/crt_small_relocations.inc','tools/penalty_oracle/crt_memcpy_relocations.inc','tools/penalty_oracle/crt_memmove_relocations.inc','tools/penalty_oracle/queue_heap_late.c','tools/penalty_oracle/crt_heap.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_stage5_render_pools.py','tools/runtime_probe/trace_recovery.c','tools/penalty_oracle/crt_region_failure.c','tools/penalty_oracle/localization_relocations.inc','tools/penalty_oracle/render3013_format_calls.inc','tools/penalty_oracle/diagnostic_text_relocations.inc','src/sim/records/localization_plain.odin']
 report=dict(native_region_workloads=region_result,target_sha256=TARGET,bounded_results=results,total_cases=sum(r['cases']for r in results.values()),mismatches=0,mutations_detected=sum(r['mutations_detected']for r in results.values()),regressions=regressions,sources_sha256={p:digest(ROOT/p)for p in sources},limitations=['419C60 and785830 run natively; name resolution, localization66F4E0 and GUI text/link construction are capture boundaries. Six plain English fallback templates also have96 full-buffer cases and3360 continuous renderer/formatter cases. Grammatical braces and translated resource expansion remain open.','CRT:24 successful multi-block fragmentation workloads and8 fresh init failure profiles. No complete allocator implementation; Eight native workloads now cover reserve/commit failure after pool use with heap fallback and byte guards; a full Odin pool implementation remains open.','Queue:128 eight-step sequences, new distinct recipient pairs, controlled OS failures, A5 fresh memory; retained leaked owners checked. No full parent continuation or arbitrary alias sequences.','Live trace and full-match acceptance are separate; none of these corpus results closes them.'])
 (ROOT/'research/experiments/stage5-render-pools-result.json').write_text(json.dumps(report,indent=2)+'\n')
 print('cases',report['total_cases'],'mutations',report['mutations_detected'],flush=True)
if __name__=='__main__':main()
