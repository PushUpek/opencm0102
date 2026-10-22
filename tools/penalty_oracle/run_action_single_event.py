#!/usr/bin/env python3
"""Continuous original risk -> normal flagged selection -> real registered event."""
import json,struct,subprocess,shutil
from collections import Counter
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from prepare_action_single_event import prepare
BASE=3344;N=24576;ROW=3668
u=lambda b,o=0:struct.unpack_from('<I',b,o)[0]

def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 prepare();run(['python3','tools/choice_audit/action_single_event.py'])
 exe=ROOT/'build/action_single_event_oracle.exe'
 run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wno-unused-function','-Ibuild','-Itools/penalty_oracle','-Wl,--image-base,0x10000000','tools/penalty_oracle/action_single_event.c','-o',str(exe)])
 paths=[ROOT/'build'/f'action-single-event-{s}.bin' for s in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
 for path in paths:
  run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(exe),win(ROOT/'game/cm0102.exe'),win(path)]);print('acquired '+path.name,flush=True)
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==BASE+N*ROW
 run([ODIN,'build','tools/check_action_single_event','-o:none','-out:build/check_action_single_event']);checker=ROOT/'build/check_action_single_event';table=ROOT/'build/random-table.bin'
 assert digest(table)=='e5e9bb21dfc27395f936a62d5dc2f3977b83f764a4d399fd8bbe0c8547a9e7c0'
 output,_=run([str(checker),str(paths[0]),str(table)]);print(output,flush=True)
 counts=Counter();codes=Counter();registered_codes=Counter();sites=Counter();selected={}
 for k in range(N):
  at=BASE+k*ROW;b=raw[at:at+ROW];e=b[896:2912];s=b[2912:];link=u(b,8);called=u(e,4);entered=u(e,8);reg=u(s,92);na=u(s,100);n=u(s,136);nr=u(b,412);ns=u(s,8);ne=u(e,68)
  assert u(e)==1 and called<=1 and entered==reg and entered<=called and 1<=ns<=2 and na<=3
  counts['original_RET20']+=1;counts['selected_event_calls']+=called;counts['no_event_returns']+=not called;counts['event_admission_rejected']+=called and not entered;counts['registrations']+=reg;counts['allocations']+=na;counts['frees']+=u(s,108);counts['setter_calls']+=u(s,112);counts['iterator_steps']+=u(s,96);counts['risk_RNG']+=nr;counts['selection_RNG']+=ns;counts['event_RNG']+=ne;counts['link_'+str(link)]+=1;counts['event_draws_'+str(ne)]+=1;counts['direct_selection']+=called and ns==1;counts['random_selection']+=ns==2
  if called:codes[str(u(e,12))]+=1;selected.setdefault('called',at)
  else:selected.setdefault('noevent',at)
  if called and not entered:selected.setdefault('rejected',at)
  if ns==2:selected.setdefault('random',at)
  if ne: selected.setdefault('event_draw',at)
  if ne==4:selected.setdefault('four',at)
  if u(s,112):selected.setdefault('setter',at)
  if reg:
   registered_codes[str(u(e,12))]+=1;selected.setdefault('registered',at);counts['registered_link_'+str(link)]+=1
   counts['append']+=bool(na);counts['merge']+=not na;counts['nil_owner_created']+=not u(s,116);counts['empty_owner_appended']+=bool(u(s,116) and not n)
   if na:selected.setdefault('allocated',at)
   if not u(s,116):selected.setdefault('nilowner',at)
   if not na:
    selected.setdefault('merged',at);before=s[116:374];after=s[374:632];matches=[i for i in range(n) if u(before,24+i*26+20)==u(b,24)];assert matches
    i=matches[0];off=24+i*26;old_code=before[off+24];new_code=after[off+24]
    counts['same_code_merge']+=old_code==u(e,12);counts['different_code_replaced']+=old_code!=u(e,12) and old_code!=new_code;counts['different_code_retained']+=old_code!=u(e,12) and old_code==new_code;counts['duplicate_first_match']+=len(matches)>1;counts['last_match']+=i==n-1 and n>1;counts['negative_effective_severity']+=after[off+25]>=128;counts['merge_changed_severity']+=e[16]!=after[off+25]
    if len(matches)>1:selected.setdefault('duplicate',at)
    selected.setdefault('merge_payload',(at,off))
  assert e[44:56]==b[212:224] and e[44:56]==s[28:40]
  if ne:assert e[88:100]==s[12+(ns-1)*40+28:12+(ns-1)*40+40]
  else:assert e[56:68]==s[12+(ns-1)*40+28:12+(ns-1)*40+40]
  if link==2:assert e[1124:1570]==e[1570:2016]
  for start,num in [(416,nr),(2912+12,ns),(896+72,ne)]:
   for j in range(num):sites[f'{u(b,start+j*40):08X}']+=1
 assert len(registered_codes)==5 and all(counts['registered_link_'+str(i)] for i in range(4)) and all(counts['link_'+str(i)]==6144 for i in range(4))
 assert all(counts[k] for k in ['same_code_merge','different_code_replaced','different_code_retained','duplicate_first_match','last_match','nil_owner_created','empty_owner_appended','setter_calls','direct_selection','event_admission_rejected','negative_effective_severity'])
 assert 'merge_effect_witnesses=27' in output
 a=selected['registered'];x=selected['random'];z=selected['noevent'];rej=selected['rejected'];al=selected['allocated'];nil=selected['nilowner'];ed=selected['event_draw'];st=selected['setter'];m,mo=selected['merge_payload'];E=896;S=2912
 tests=[('normal_return',z+E),('event_call',a+E+4),('event_entry',a+E+8),('helper_rejected',rej+E+8),('outgoing_code',a+E+12),('outgoing_severity',a+E+16),('source',a+E+20),('other',a+E+24),('counter',a+E+32),('flag',a+E+40),('risk_to_selection_rng',a+E+44),('final_rng',a+E+56),('player_flag1c',a+E+1124+0x1c),('player_field4d',a+E+1124+0x4d),('player_D5',a+E+1124+0xd5),('setter_player2b',st+E+1124+0x2b),('severity_factor',a+348),('selection_threshold',x+S+4),('selection_count',x+S+8),('registration_calls',a+S+92),('iterator_steps',m+S+96),('new_count',al+S+100),('heap_count',al+S+104),('free_count',a+S+108),('setter_count',st+S+112),('created_owner',nil+S+374),('registry_count',al+S+378),('registry_head',a+S+382),('registry_tail',a+S+386),('registry_cursor',m+S+390),('registry_node_count',a+S+394),('merged_payload_code',m+S+374+mo+24),('merged_payload_severity',m+S+374+mo+25),('allocation_site',al+S+632),('allocation_size',al+S+636),('allocation_identity',al+S+640),('HeapAlloc_size',al+S+668),('free_order',a+S+680)]
 for phase,at,base,count in [('selection',x,S+12,2),('event',ed,E+72,1)]:
  tests += [(f'{phase}_{j}_{name}',at+base+j*40+off) for j in range(count) for name,off in [('site',0),('depth',4),('bound',8),('result',12),('before_CRT',16),('before_index',20),('before_bias',24),('after_CRT',28),('after_index',32),('after_bias',36)]]
 bad=ROOT/'build/action-single-event-mutated.bin';shutil.copyfile(paths[0],bad);mutations={}
 with bad.open('r+b') as f:
  for name,off in tests:
   f.seek(off);f.write(bytes([raw[off]^1]));f.flush()
   p=subprocess.run([str(checker),str(bad),str(table)],capture_output=True,text=True)
   f.seek(off);f.write(raw[off:off+1]);f.flush()
   assert p.returncode==3,(name,p.stdout,p.stderr);mutations[name]=True
  off=x+S+12;f.seek(off);f.write(raw[off+40:off+80]+raw[off:off+40]);f.flush();p=subprocess.run([str(checker),str(bad),str(table)],capture_output=True,text=True);assert p.returncode==3;mutations['selection_RNG_order_swap']=True
 sources=set(json.loads((ROOT/'research/experiments/action-low-event-result.json').read_text())['sources_sha256'])
 sources.update(json.loads((ROOT/'research/experiments/action-single-selection-result.json').read_text())['sources_sha256'])
 sources.update(json.loads((ROOT/'research/experiments/event-registration-result.json').read_text())['sources_sha256'])
 sources.update(['src/sim/geometry/action_single_event.odin','tools/check_action_single_event/main.odin','tools/event_registry_check/support.odin','tools/penalty_oracle/event_registration.inc','tools/penalty_oracle/event_registration_relocations.inc','tools/penalty_oracle/action_single_event.c','tools/penalty_oracle/action_single_event_relocations.inc','tools/penalty_oracle/prepare_action_single_event.py','tools/penalty_oracle/run_action_single_event.py','tools/choice_audit/action_single_event.py'])
 counts['total_RNG']=counts['risk_RNG']+counts['selection_RNG']+counts['event_RNG']
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,cases=N,mismatches=0,precision=[24,53,64],counts=dict(counts),selected_codes=dict(codes),registered_codes=dict(registered_codes),RNG_sites=dict(sites),merge_effect_witnesses=27,repeat_identical=True,baseline_observed_arena_registry_allocations_locals_rng_scratch_identical=True,native_ESP_nonvolatile_CW_TOP_SEH_preserved=True,actual_original_selector_event_registration_setter_RET20=True,real_private_HeapAlloc_HeapFree_and_cleanup=True,no_helper_answers_stubbed=True,checker_output=output,mutations_detected=mutations,corpus_sha256=digest(paths[0]),table_sha256=digest(table),generated_sha256={p:digest(ROOT/'build'/p) for p in ['action_low_event_shared.inc','action_single_event_support.inc','action_single_event_main.inc']},sources_sha256={p:digest(ROOT/p) for p in sorted(sources)},limitations=['First present, first field>=4000, flag low byte nonzero; four pair identity shapes and inherited refresh domains.','Successful allocations and CRT heap mode zero only. Partial raw pointer overlaps and aliases of caller bytes into list payload excluded.','No flag-zero two-player loop, other cold refresh paths, full caller action/epilogue, integration or live.'])
 (ROOT/'research/experiments/action-single-event-result.json').write_text(json.dumps(report,indent=2)+'\n');paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k not in ['sources_sha256','generated_sha256','mutations_detected','checker_output']}),flush=True)
if __name__=='__main__':main()
