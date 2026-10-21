#!/usr/bin/env python3
"""Real registration and positive-event integration, original CRT heap and Odin."""
import json,struct,subprocess
from collections import Counter
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 run(['python3','tools/choice_audit/event_registration.py']);run(['python3','tools/choice_audit/action_event.py'])
 configs=[('event-registration','event_registration','check_event_registration',16384,680,40,298,28,36,556,592,604),('action-event-registered','action_event_registered','check_action_event_registered',12288,1804,1164,1422,1152,1160,1680,1716,1728)]
 results={};mutations={};temporary=[]
 for name,stem,check,n,size,before,after,alloc_count,free_count,allocs,heap_sizes,frees in configs:
  exe=ROOT/'build'/f'{stem}_oracle.exe'
  run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wno-unused-function','-Wl,--image-base,0x10000000',f'tools/penalty_oracle/{stem}.c','-o',str(exe)])
  run([ODIN,'build',f'tools/{check}','-o:none',f'-out:build/{check}']);checker=ROOT/'build'/check
  paths=[ROOT/'build'/f'{name}-{x}.bin' for x in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
  for path in paths:
   run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(exe),win(ROOT/'game/cm0102.exe'),win(path)]);print(f'acquired {path.name}',flush=True)
  raw=paths[0].read_bytes();assert raw==paths[1].read_bytes();temporary.append(paths[1])
  args=[str(checker),str(paths[0])]+([str(ROOT/'build/random-table.bin')] if size==1804 else []);output,_=run(args);print(output,flush=True)
  counts=Counter();selected={};rng=0
  for k in range(n):
   start=12+k*size;b=raw[start:start+size];a=struct.unpack_from('<I',b,alloc_count)[0];f=struct.unpack_from('<I',b,free_count)[0];bn,an=struct.unpack_from('<I',b,before+20)[0],struct.unpack_from('<I',b,after+20)[0]
   counts['allocations']+=a;counts['frees']+=f;counts['append']+=an>bn;counts['allocation_count_'+str(a)]+=1
   counts['new_header']+=not struct.unpack_from('<I',b,before)[0] and bool(struct.unpack_from('<I',b,after)[0]);counts['existing_empty_header']+=struct.unpack_from('<I',b,before)[0]!=0 and bn==0
   counts['count_wrap']+=struct.unpack_from('<I',b,before+4)[0]==65535 and struct.unpack_from('<I',b,after+4)[0]==0
   if a:selected.setdefault('allocation',start)
   if an:selected.setdefault('node',start)
   if f:selected.setdefault('free',start)
   if an>bn:selected.setdefault('append',start)
   if size==680:
    steps=struct.unpack_from('<I',b,24)[0];counts['iterator_calls']+=steps
    if a==0:
     counts['merge']+=1;selected.setdefault('merge',start)
     # Determine the first matching ID, including duplicates, from raw input.
     target=struct.unpack_from('<I',b,20)[0];matches=[i for i in range(bn) if struct.unpack_from('<I',b,before+24+i*26+20)[0]==target];assert matches
     idx=matches[0];old=b[before+24+idx*26+25];incoming=b[8];old=old-256 if old>127 else old;incoming=incoming-256 if incoming>127 else incoming
     same=b[before+24+idx*26+24]==b[4]
     counts['duplicate_first_match']+=len(matches)>1;counts['signed_sum_underflow']+=same and old+incoming< -128;counts['upper_cap']+=same and old+incoming>100;counts['different_code_tie']+=not same and old==incoming
   else:
    called,steps=struct.unpack_from('<II',b,1144);counts['registrations']+=called;counts['iterator_calls']+=steps
    rng+=struct.unpack_from('<I',b,84)[0]
    if called:selected.setdefault('called',start)
    else:selected.setdefault('early',start)
  assert counts['append'] and counts['new_header'] and counts['existing_empty_header'] and counts['allocation_count_0'] and counts['allocation_count_2'] and counts['allocation_count_3']
  if size==680:assert counts['duplicate_first_match'] and counts['signed_sum_underflow'] and counts['upper_cap'] and counts['different_code_tie'] and counts['count_wrap']
  row=selected['node'];al=selected['allocation'];fr=selected['free'];ap=selected['append']
  tests=[('count',row+after+4),('head',row+after+8),('tail',row+after+12),('cursor',row+after+16),('payload_id',row+after+44),('payload_code',row+after+48),('payload_severity',row+after+49),('node_next',row+after+36),('node_previous',row+after+40),('allocation_count',al+alloc_count),('allocation_site',al+allocs),('allocation_size',al+allocs+4),('allocation_identity',al+allocs+8),('HeapAlloc_size',al+heap_sizes),('free_count',fr+free_count),('free_order',fr+frees),('append_shape',ap+after+20)]
  if size==680:tests += [('code_out',selected['merge']+12),('severity_out',selected['merge']+16),('steps',selected['merge']+24)]
  else:
   c=selected['called'];early=selected['early'];tests += [('registered_calls',c+1144),('steps',c+1148),('player4d',c+534+0x4d),('player55',c+534+0x55),('match_flag',c+40),('counter',c+32),('RNG_state',c+68),('RNG_site',c+980),('early_registry',early+after+16)]
  bad=ROOT/'build'/f'{name}-mutated.bin';temporary.append(bad)
  for label,offset in tests:
   changed=bytearray(raw);changed[offset]^=1;bad.write_bytes(changed);p=subprocess.run([str(checker),str(bad)]+args[2:],capture_output=True,text=True);assert p.returncode==3,(name,label,p.stderr);mutations[name+':'+label]=True
  results[name]=dict(cases=n,mismatches=0,counts=dict(counts),RNG_events=rng,repeat_identical=True,baseline_observed_identical=True,checker_output=output,corpus_sha256=digest(paths[0]))
 sources=['src/sim/records/event_registry.odin','src/sim/records/owned_list.odin','src/sim/records/recovery_refresh.odin','src/sim/geometry/action_event.odin','src/sim/geometry/choice_caller.odin','src/sim/numeric/dyadic.odin','src/sim/numeric/neighbor_score.odin','src/sim/random/stream.odin','src/sim/random/traced.odin','tools/event_registry_check/support.odin','tools/check_event_registration/main.odin','tools/check_action_event_registered/main.odin','tools/choice_audit/event_registration.py','research/functions/event-registration-static.json','tools/penalty_oracle/event_registration.c','tools/penalty_oracle/event_registration.inc','tools/penalty_oracle/event_registration_relocations.inc','tools/penalty_oracle/action_event_registered.c','tools/penalty_oracle/action_event.c','tools/penalty_oracle/action_event_relocations.inc','tools/penalty_oracle/choice_relocations.inc','tools/penalty_oracle/main.c','tools/penalty_oracle/run_event_registration.py']
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,results=results,mismatches=0,original_CRT_new_malloc_free=True,heap_mode=0,real_HeapAlloc_and_HeapFree_forwarded=True,native_ABI_nonvolatile_stack_CW_TOP_SEH=True,actual_Odin_allocations_and_frees=True,mutations_detected=mutations,table_sha256=digest(ROOT/'build/random-table.bin'),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Successful allocations and CRT mode=0; modes2/3, new-handler recovery and exceptions excluded.','Acyclic owned nodes with six-byte payloads; initial count zero iff empty, tail/links agree. Overflow tested as a single call, not a subsequent count-zero/nonempty call.','Distinct external code/severity pointers; pointer aliases into owned storage excluded.','Native packed 14-byte nodes/headers versus logical pointer-width-independent Odin structs: compare allocation kind/order/ownership, not identical host allocation sizes.','Positive admitted event requires valid +69/+6D and finite +4D/+D5 in the bounded numeric domain before mutating the graph.','No full 006CFE10/action integration or live.'])
 (ROOT/'research/experiments/event-registration-result.json').write_text(json.dumps(report,indent=2)+'\n')
 for p in temporary:p.unlink()
 print(json.dumps({k:v for k,v in report.items() if k not in ('sources_sha256','mutations_detected','results')}),flush=True)
if __name__=='__main__':main()
