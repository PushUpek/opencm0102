#!/usr/bin/env python3
"""Complete original post-risk loop: real helpers, registry and ordered RNG."""
import json,struct,subprocess,shutil
from collections import Counter
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from prepare_action_risk_loop import prepare
N=24576;ROW=4712;BASE=3344
u=lambda b,o=0:struct.unpack_from('<I',b,o)[0]
def main():
 audit=prepare();exe=ROOT/'build/action_risk_loop_oracle.exe'
 run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wno-unused-function','-Wl,--image-base,0x10000000','-Ibuild','-Itools/penalty_oracle','tools/penalty_oracle/action_risk_loop.c','-o',str(exe)])
 paths=[ROOT/'build'/f'action-risk-loop-{s}.bin' for s in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
 for path in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(exe),win(ROOT/'game/cm0102.exe'),win(path)]);print('acquired '+path.name,flush=True)
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==BASE+N*ROW
 run([ODIN,'build','tools/check_action_risk_loop','-o:none','-out:build/check_action_risk_loop']);checker=ROOT/'build/check_action_risk_loop';table=ROOT/'build/random-table.bin';assert digest(table)=='e5e9bb21dfc27395f936a62d5dc2f3977b83f764a4d399fd8bbe0c8547a9e7c0'
 output,_=run([str(checker),str(paths[0]),str(table)]);print(output,flush=True)
 counts=Counter();codes=Counter();sites=Counter();rngsites=Counter();selected={}
 for k in range(N):
  row_at=BASE+k*ROW;rb=raw[row_at:row_at+896];at=row_at+896;b=raw[at:row_at+ROW];n=u(b,1896);nd=u(b,1928);entered=u(b,1900);new=u(b,1916)
  counts['events']+=n;counts['admitted']+=entered;counts['registrations']+=u(b,1908);counts['setter_calls']+=u(b,1904);counts['iterator_steps']+=u(b,1912);counts['allocations']+=new;counts['frees']+=u(b,1924);counts['RNG']+=nd;counts['risk_RNG']+=u(rb,412);counts['link_'+str(u(rb,8))]+=1;counts['two_events']+=n==2;counts['no_event']+=n==0;counts['null_first_present_second']+=not u(b,40) and bool(u(b,44));counts['same_player_cases']+=bool(u(b,40) and u(b,40)==u(b,44));counts['empty_players']+=not u(b,40) and not u(b,44);counts['negative_severity_calls']+=sum(struct.unpack_from('<i',b,1932+j*302+8)[0]<0 for j in range(n));counts['wrapped_registry_count']+=u(b,3180)==65535 and u(b,3438)==0
  counts['max_draws']=max(counts['max_draws'],nd);assert nd<=16 and n<=2 and entered==u(b,1908)
  if n:selected.setdefault('event',at)
  else:selected.setdefault('none',at)
  if entered:selected.setdefault('admitted',at)
  if new:selected.setdefault('allocated',at)
  if u(b,1904):selected.setdefault('setter',at)
  if u(b,40) and u(b,40)==u(b,44) and entered:selected.setdefault('alias',at);assert b[1004:1450]==b[1450:1896]
  if n==2:
   selected.setdefault('two',at);e1=b[1932:2234];e2=b[2234:2536]
   if u(e1)==0x6d04c5:
    selected.setdefault('double',at);counts['double_2_then_5']+=1;assert u(e1,4)==2 and u(e2,4)==5 and e1[32:44]==e2[20:32]
    counts['double_first_changed_RNG']+=e1[20:32]!=e1[32:44];counts['double_first_changed_registry']+=b[3176:3434]!=e1[44:302]
  for j in range(n):
   off=1932+j*302;codes[str(u(b,off+4))]+=1;sites[f'{u(b,off):08X}']+=1
  for j in range(nd):rngsites[f'{u(b,2536+j*40):08X}']+=1
 assert len(codes)==11 and all(counts[k] for k in ['double_2_then_5','double_first_changed_RNG','double_first_changed_registry','same_player_cases','allocations']);assert all(counts['link_'+str(i)]==6144 for i in range(4))
 a=selected['admitted'];al=selected['allocated'];d=selected['double'];t=selected['two'];s=selected['setter'];alias=selected['alias'];z=selected['none']
 tests=[('counter',a+76),('match_flag',a+84),('final_CRT',a+100),('final_index',a+104),('final_bias',a+108),('event_count',d+1896),('admitted_count',a+1900),('setter_count',s+1904),('registration_count',a+1908),('iterator_steps',a+1912),('new_count',al+1916),('HeapAlloc_count',al+1920),('free_count',a+1924),('draw_count',d+1928),('source_flag',a+1004+0x1c),('source_field4D',a+1004+0x4d),('source_D5',a+1004+0xd5),('other_word31',alias+1450+0x31),('alias_source31',alias+1004+0x31),('setter_field2b',s+1004+0x2b),('noevent_preserved_player',z+1004+0x4d),('final_owner_count',a+3438),('final_owner_cursor',a+3450),('allocation_site',al+3692),('allocation_size',al+3696),('allocation_identity',al+3700),('HeapAlloc_size',al+3728),('free_order',a+3740)]
 tests += [('risk_boundary_RNG',a-896+212),('first_risk_factor',a-896+348),('risk_severity',a-896+332),('first_recovery_row',a-896+75),('second_recovery_row',a-896+169),('shared_scratch',a-896+240),('risk_draw_count',a-896+412)]
 tests += [(f'event_{j}_{name}',d+1932+j*302+off) for j in range(2) for name,off in [('site',0),('code',4),('severity',8),('source',12),('other',16),('before_CRT',20),('before_index',24),('before_bias',28),('after_CRT',32),('after_index',36),('after_bias',40),('registry_present',44),('registry_count',48),('registry_cursor',60),('registry_payload',44+24+26+20),('registry_severity',44+24+26+25)]]
 tests += [(f'global_draw_{j}_{name}',d+2536+j*40+off) for j in range(min(3,u(raw,d+1928))) for name,off in [('site',0),('depth',4),('bound',8),('result',12),('before_CRT',16),('before_index',20),('before_bias',24),('after_CRT',28),('after_index',32),('after_bias',36)]]
 bad=ROOT/'build/action-risk-loop-mutated.bin';shutil.copyfile(paths[0],bad);mutations={}
 with bad.open('r+b') as f:
  for name,off in tests:
   f.seek(off);f.write(bytes([raw[off]^1]));f.flush();p=subprocess.run([str(checker),str(bad),str(table)],capture_output=True,text=True);f.seek(off);f.write(raw[off:off+1]);f.flush();assert p.returncode==3,(name,p.stdout,p.stderr);mutations[name]=True
  for name,off,size in [('event_order_swap',d+1932,302),('RNG_order_swap',d+2536,40)]:
   f.seek(off);f.write(raw[off+size:off+size*2]+raw[off:off+size]);f.flush();p=subprocess.run([str(checker),str(bad),str(table)],capture_output=True,text=True);f.seek(off);f.write(raw[off:off+size*2]);f.flush();assert p.returncode==3;mutations[name]=True
 sources=set()
 for name in ['action-loop-events','action-pair-risk','action-low-event','action-single-event']:
  sources.update(json.loads((ROOT/'research/experiments'/f'{name}-result.json').read_text())['sources_sha256'])
 sources.update(['src/sim/geometry/action_risk_loop.odin','tools/check_action_risk_loop/main.odin','tools/event_registry_check/support.odin','tools/penalty_oracle/event_registration.inc','tools/penalty_oracle/action_risk_loop.c','tools/penalty_oracle/action_risk_loop_relocations.inc','tools/penalty_oracle/prepare_action_risk_loop.py','tools/penalty_oracle/run_action_risk_loop.py'])
 counts['loop_RNG']=counts['RNG'];counts['total_RNG']=counts['risk_RNG']+counts['loop_RNG']
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,cases=N,mismatches=0,precision=[24,53,64],counts=dict(counts),outgoing_codes=dict(codes),actual_event_sites=dict(sites),actual_RNG_sites=dict(rngsites),repeat_identical=True,baseline_observed_full_arena_registry_rng_allocations_identical=True,native_ESP_nonvolatile_CW_TOP_SEH_preserved=True,real_event_registration_setter_alloc_free_and_original_returns=True,no_helper_answers_stubbed=True,per_event_registry_checkpoints_verified=True,checker_output=output,mutations_detected=mutations,corpus_sha256=digest(paths[0]),table_sha256=digest(table),audit_sha256=digest(ROOT/'research/experiments/action-risk-loop-audit.json'),generated_sha256={p:digest(ROOT/'build'/p) for p in ['action_risk_loop_support.inc','action_risk_loop_main.inc','action_low_event_shared.inc']},sources_sha256={p:digest(ROOT/p) for p in sorted(sources)},limitations=audit['limitations']+['Continuous first-present flag-zero branch only, no first-null prefix/risk proof.','Acyclic owned graph, successful allocations, no partial raw pointer overlaps; inherited reached numeric domains.'])
 (ROOT/'research/experiments/action-risk-loop-result.json').write_text(json.dumps(report,indent=2)+'\n');paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k not in ['sources_sha256','generated_sha256','mutations_detected','checker_output']}),flush=True)
if __name__=='__main__':main()
