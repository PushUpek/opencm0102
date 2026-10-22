#!/usr/bin/env python3
"""Original post-correction selector and ordered outgoing event boundaries."""
import json,struct,subprocess,shutil
from collections import Counter
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from prepare_action_loop_selection import prepare
N=49152;ROW=200
u=lambda b,o=0:struct.unpack_from('<I',b,o)[0]
def main():
 audit=prepare();exe=ROOT/'build/action_loop_selection_oracle.exe'
 run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wno-unused-function','-Wl,--image-base,0x10000000','tools/penalty_oracle/action_loop_selection.c','-o',str(exe)])
 paths=[ROOT/'build'/f'action-loop-selection-{s}.bin' for s in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
 for path in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(exe),win(ROOT/'game/cm0102.exe'),win(path)]);print('acquired '+path.name,flush=True)
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==16+N*ROW
 run([ODIN,'build','tools/check_action_loop_selection','-o:none','-out:build/check_action_loop_selection']);checker=ROOT/'build/check_action_loop_selection';table=ROOT/'build/random-table.bin';assert digest(table)=='e5e9bb21dfc27395f936a62d5dc2f3977b83f764a4d399fd8bbe0c8547a9e7c0'
 output,_=run([str(checker),str(paths[0]),str(table)]);print(output,flush=True)
 counts=Counter();codes=Counter();sites=Counter();selected={};choices={5:Counter(),9:Counter(),11:Counter()}
 for k in range(N):
  at=16+k*ROW;b=raw[at:at+ROW];n=u(b,72);nd=u(b,76);side=u(b,8);early=u(b,68)
  counts['events']+=n;counts['early_returns']+=early;counts['loop_continuations']+=not early;counts['double_calls']+=n==2;counts['RNG']+=nd;counts['side_'+str(side)]+=1;counts['no_event']+=not n;counts['self_partner_events']+=sum(u(b,80+i*20+12)==u(b,80+i*20+16) for i in range(n));counts['negative_severity_calls']+=sum(struct.unpack_from('<i',b,80+i*20+8)[0]<0 for i in range(n))
  if n:selected.setdefault('event',at)
  else:selected.setdefault('none',at)
  if early:selected.setdefault('early',at)
  if n==2:
   assert u(b,84)==2 and u(b,104)==5 and not early;selected.setdefault('double',at)
  if nd==2:
   bound=u(b,168);choices[bound][str(u(b,172))]+=1;selected.setdefault('choice',at)
  for j in range(n):
   off=80+j*20;codes[str(u(b,off+4))]+=1;sites[f'{u(b,off):08X}']+=1
  if k%3==0:
   if len({struct.unpack_from('<i',raw,at+i*ROW+64)[0] for i in range(3)})>1:counts['PC_sensitive_threshold_triplets']+=1
 assert len(codes)==11 and len(sites)==19 and all(len(choices[n])==n for n in [5,9,11]) and counts['double_calls'] and counts['self_partner_events'] and counts['PC_sensitive_threshold_triplets']
 a=selected['event'];d=selected['double'];c=selected['choice'];z=selected['none'];e=selected['early']
 tests=[('threshold',a+64),('early_return',e+68),('continue_exit',z+68),('event_count',d+72),('draw_count',c+76),('final_CRT',c+52),('final_index',c+56),('final_bias',c+60)]
 tests += [(f'event_{j}_{name}',d+80+j*20+off) for j in range(2) for name,off in [('site',0),('code',4),('severity',8),('source',12),('other',16)]]
 tests += [(f'draw_{j}_{name}',c+120+j*40+off) for j in range(2) for name,off in [('site',0),('depth',4),('bound',8),('result',12),('before_CRT',16),('before_index',20),('before_bias',24),('after_CRT',28),('after_index',32),('after_bias',36)]]
 bad=ROOT/'build/action-loop-selection-mutated.bin';shutil.copyfile(paths[0],bad);mutations={}
 with bad.open('r+b') as f:
  for name,off in tests:
   f.seek(off);f.write(bytes([raw[off]^1]));f.flush();p=subprocess.run([str(checker),str(bad),str(table)],capture_output=True,text=True);f.seek(off);f.write(raw[off:off+1]);f.flush();assert p.returncode==3,(name,p.stdout,p.stderr);mutations[name]=True
  for name,off,size in [('event_order_swap',d+80,20),('RNG_order_swap',c+120,40)]:
   f.seek(off);f.write(raw[off+size:off+size*2]+raw[off:off+size]);f.flush();p=subprocess.run([str(checker),str(bad),str(table)],capture_output=True,text=True);f.seek(off);f.write(raw[off:off+size*2]);f.flush();assert p.returncode==3;mutations[name]=True
 sources=['src/sim/geometry/action_loop_selection.odin','src/sim/numeric/action_event_threshold.odin','src/sim/numeric/decision_distance_cube.odin','src/sim/numeric/shot_binary.odin','src/sim/random/stream.odin','src/sim/random/traced.odin','tools/check_action_loop_selection/main.odin','tools/penalty_oracle/action_loop_selection.c','tools/penalty_oracle/action_loop_selection_relocations.inc','tools/penalty_oracle/action_severity.c','tools/penalty_oracle/main.c','tools/penalty_oracle/choice_relocations.inc','tools/penalty_oracle/run.py','tools/penalty_oracle/prepare_action_loop_selection.py','tools/penalty_oracle/run_action_loop_selection.py','research/functions/action-event-selection-static.json']
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,cases=N,mismatches=0,precision=[24,53,64],counts=dict(counts),outgoing_codes=dict(codes),event_call_sites=dict(sites),random_choices={str(k):dict(v) for k,v in choices.items()},repeat_identical=True,baseline_and_observed_outputs_identical=True,native_ESP_nonvolatile_CW_TOP_SEH_preserved=True,arena_unchanged=True,actual_original_RNG_ftol_dispatch_and_early_epilogues=True,checker_output=output,mutations_detected=mutations,corpus_sha256=digest(paths[0]),table_sha256=digest(table),audit_sha256=digest(ROOT/'research/experiments/action-loop-selection-audit.json'),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=audit['limitations']+['Factors use the previously checked threshold domain (finite signed zero/normal magnitude <=2^58); nearest-even PC24/53/64.','Outgoing event boundary consumes no RNG and performs no helper effects. This is not continuous event/registry equivalence.'])
 (ROOT/'research/experiments/action-loop-selection-result.json').write_text(json.dumps(report,indent=2)+'\n');paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k not in ['sources_sha256','mutations_detected','random_choices','checker_output']}),flush=True)
if __name__=='__main__':main()
