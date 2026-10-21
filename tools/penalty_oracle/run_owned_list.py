#!/usr/bin/env python3
"""Acquire a repeated native heap oracle; compare real Odin releases."""
import json,struct,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 run(['python3','tools/choice_audit/owned_list.py'])
 exe=ROOT/'build/owned_list_oracle.exe'
 run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wno-unused-function','-Wl,--image-base,0x10000000','tools/penalty_oracle/owned_list.c','-o',str(exe)])
 paths=[ROOT/'build'/f'owned-list-{name}.bin' for name in ['original','repeat']]
 win=lambda p:'Z:'+str(p).replace('/','\\')
 for path in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(exe),win(ROOT/'game/cm0102.exe'),win(path)])
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes()
 run([ODIN,'build','tools/check_owned_list','-o:none','-out:build/check_owned_list'])
 checker=ROOT/'build/check_owned_list';output,_=run([str(checker),str(paths[0])]);print(output)
 releases=logical=empty=nulls=0
 for k in range(4096):
  b=raw[12+k*280:];n,count,actual=struct.unpack_from('<I8xII',b,4)
  assert n==k%33 and count==2*n
  releases+=actual;logical+=count;empty+=n==0;nulls+=2*n-actual
 assert releases==117860 and nulls>0 and empty>0
 mutations={};bad=ROOT/'build/owned-list-mutated.bin'
 for name,off in [('count',12+280+16),('actual_count',12+280+20),('order',12+2*280+24),('unused_journal',12+24),('input_count',12+8),('input_extra',12+12)]:
  changed=bytearray(raw);changed[off]^=1;bad.write_bytes(changed)
  p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);assert p.returncode==3,(name,p.stderr);mutations[name]=True
 sources=['src/sim/records/owned_list.odin','tools/check_owned_list/main.odin','tools/penalty_oracle/owned_list.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_owned_list.py','tools/choice_audit/owned_list.py']
 report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,cases=4096,list_lengths=list(range(33)),empty_lists=empty,logical_free_calls=logical,actual_releases=releases,null_payloads=nulls,mismatches=0,repeat_identical=True,baseline_and_observed_passes=True,actual_heap_free_forwarded=True,native_header_and_guards_checked=True,native_nonvolatile_stack_cw_top_preserved=True,heap_validate_and_walk_registered_blocks=True,odin_actual_backing_allocator_frees=True,odin_all_allocations_released=True,odin_second_destruction_noop=True,mutations_detected=mutations,checker_output=output,corpus_sha256=digest(paths[0]),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Standalone destructor only; no full action/dispatcher integration or live.','CRT mode=0; modes 2/3 are outside this oracle.','HeapWalk rejects busy registered user blocks; Wine internal/LFH bookkeeping blocks are permitted. Actual HeapFree observer additionally checks every release.','Valid distinct owned allocations, acyclic list, successful frees. Odin layout is logical and pointer-width-independent; tail intentionally remains stale.'])
 (ROOT/'research/experiments/owned-list-result.json').write_text(json.dumps(report,indent=2)+'\n')
 paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k not in ('sources_sha256','checker_output')}))
if __name__=='__main__':main()
