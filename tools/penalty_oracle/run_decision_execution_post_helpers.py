#!/usr/bin/env python3
"""Continuous original registered loop through caller post-routing and true returns."""
import json,struct,subprocess,sys
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
N=422

from prepare_decision_post_helpers import prepare

def parse(raw):
 assert struct.unpack_from('<4I',raw)==(0x48504344,N,768,44);pos=3344;cases=[]
 for k in range(N):
  start=pos;assert struct.unpack_from('<I',raw,start)[0]==k;pos+=32;arena=pos;pos+=1048576;before=pos;pos+=768;result=pos;values=struct.unpack_from('<14I',raw,pos);pos+=56+768+892;world=pos;pos+=17848;late=pos;pos+=32;execution=pos;pos+=4090;draws=pos;pos+=values[7]*44
  cases.append(dict(start=start,arena=arena,before=before,result=result,world=world,late=late,execution=execution,draws=draws,values=values))
 assert pos==len(raw);return cases

def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET;package=prepare();exe=ROOT/'build/decision-execution-post-helpers-oracle.exe'
 if '--replay-existing' not in sys.argv:run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Ibuild','-Itools/penalty_oracle','-Wl,--image-base,0x10000000','tools/penalty_oracle/decision_execution_post_helpers.c','-o',str(exe)])
 wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];win=lambda p:'Z:'+str(p).replace('/','\\')
 paths=[ROOT/'build'/f'decision-execution-post-helpers-{v}.bin' for v in ['original','repeat']]
 acquisition=ROOT/'research/experiments/decision-execution-post-helpers-acquisition.json'
 native_sources=['tools/penalty_oracle/prepare_decision_post_route.py','tools/penalty_oracle/decision_post_route_hooks.inc','tools/penalty_oracle/prepare_decision_post_helpers.py','tools/penalty_oracle/action_selection_effect_relocations.inc','tools/penalty_oracle/decision_execution_post_helpers.c','build/decision_execution_post_helpers.inc','tools/penalty_oracle/decision_late_step.inc','tools/penalty_oracle/decision_choice.c','tools/penalty_oracle/choice_caller.c','tools/penalty_oracle/main.c','tools/penalty_oracle/choice_numeric_sites.inc','build/decision_execution_post_helpers_pipeline.inc','tools/penalty_oracle/prepare_decision_post_helpers.py','tools/penalty_oracle/decision_low_event_hooks.inc','tools/penalty_oracle/decision_normal_select_hooks.inc','tools/penalty_oracle/decision_registered_loop_hooks.inc','tools/penalty_oracle/decision_post_helpers_hooks.inc','tools/penalty_oracle/prepare_decision_registered_loop.py','tools/penalty_oracle/event_registration.inc','tools/penalty_oracle/prepare_decision_normal_select.py','build/decision_registered_registry.inc','tools/penalty_oracle/prepare_decision_low_event.py','tools/penalty_oracle/decision_execution_risk.inc','build/decision_risk_shared.h','build/decision_risk_choice_caller.inc']+[str(p.relative_to(ROOT)) for p in (ROOT/'tools/penalty_oracle').glob('*relocations.inc')]
 if '--replay-existing' in sys.argv:
  saved=json.loads(acquisition.read_text());assert saved['target_sha256']==TARGET and saved['corpus_sha256']==digest(paths[0]) and saved['oracle_exe_sha256']==digest(exe)
  assert saved['native_source_hashes']=={p:digest(ROOT/p) for p in native_sources}
 else:
  for path in paths:run(wine+[str(exe),win(ROOT/'game/cm0102.exe'),win(path)])
  assert paths[0].read_bytes()==paths[1].read_bytes()
  acquisition.write_text(json.dumps(dict(target_sha256=TARGET,corpus_sha256=digest(paths[0]),oracle_exe_sha256=digest(exe),native_source_hashes={p:digest(ROOT/p) for p in native_sources},baseline_observed_identical=True,repeat_identical=True),indent=2)+'\n')
 raw=paths[0].read_bytes();cases=parse(raw)
 run([ODIN,'build',str(package),'-o:none','-extra-linker-flags:-Wl,-stack_size,0x4000000','-out:build/check_decision_execution_post_helpers']);checker=ROOT/'build/check_decision_execution_post_helpers';table=ROOT/'build/random-table.bin';output,_=run([str(checker),str(paths[0]),str(table),'execute']);print(output,flush=True)
 sites={};entered=continuations=side_calls=wraps=0;active=None;new_draw=None
 for c in cases:
  m=struct.unpack_from('<12I',raw,c['execution']);entered+=m[0];continuations+=m[1];side_calls+=m[8]
  if m[0]:
   if active is None:active=c
   a=c['arena'];sp=struct.unpack_from('<I',raw,a+0xf582)[0]-0x20000000;wraps+=raw[a+0x8d46+raw[a+sp+0x27]]>245
  for j in range(c['values'][7]):
   off=c['draws']+j*44;site=struct.unpack_from('<I',raw,off)[0];sites[f'{site:08X}']=sites.get(f'{site:08X}',0)+1
   if site==0x70ecb8 and new_draw is None:new_draw=off
 assert active and new_draw and entered==continuations==side_calls and entered>0
 m=active['execution'];tests=[('winner_player',m+192),('winner_score',m+196),('winner_command',m+200),('out1',m+204),('out2',m+208),('effect',m+216),('first_risk_hit',m+276),('final_risk_hit',m+1564),('first_factor',m+296),('second_factor',m+1588),('first_row',m+324),('final_row',m+1600)]+[(f'severity_field_{j}',m+220+j*4)for j in range(14)]
 for site in [s for s in sorted(sites) if 0x6c8800<=int(s,16)<=0x70ffff or int(s,16)==0x90d06e][:10]:
  offset=next(c['draws']+j*44 for c in cases for j in range(c['values'][7]) if f"{struct.unpack_from('<I',raw,c['draws']+j*44)[0]:08X}"==site)
  for suffix,field in [('site',0),('depth',4),('candidate',8),('bound',12),('result',16),('before',20),('after',32)]:tests.append((site+'_'+suffix,offset+field))
 for site in [0x6cfe50,0x6cfe5e,0x6cfe64,0x6cfe74,0x6cfe7a,0x6cfe8c,0x6cfe9a,0x6cfea0]:
  offset=next(c['draws']+j*44 for c in cases for j in range(c['values'][7]) if struct.unpack_from('<I',raw,c['draws']+j*44)[0]==site)
  for suffix,field in [('bound',12),('result',16),('before',20),('after',32)]:tests.append((f'{site:08X}_'+suffix,offset+field))
 for site in [0x6cfee7,0x6cfff9]:
  offset=next(c['draws']+j*44 for c in cases for j in range(c['values'][7]) if struct.unpack_from('<I',raw,c['draws']+j*44)[0]==site)
  for suffix,field in [('site',0),('bound',12),('result',16),('before',20),('after',32)]:tests.append((f'{site:08X}_'+suffix,offset+field))
 for name,offset in [('first_seam_rng',m+304),('first_scratch',m+316),('final_scratch',m+1592)]:tests.append((name,offset))
 for case_index,c in enumerate(cases):
  winner=struct.unpack_from('<I',raw,c['execution']+192)[0]
  if winner:
   index=(winner-0x20004796)//446
   tests.append(('world_effect_'+str(case_index),c['world']+index*446+0x4d))
   if len([name for name,_ in tests if name.startswith('world_effect')])>=6:break
 bad=ROOT/'build/decision-execution-post-helpers-mutated.bin';bad.write_bytes(raw);mutations={}
 low_case=next(c for c in cases if struct.unpack_from('<I',raw,c['execution']+2848)[0])
 source_offset=struct.unpack_from('<I',raw,low_case['arena']+0xf582)[0]-0x20004796
 for off in [0x1c,0x1d,0x4d,0x55,0x59,0xd5]:tests.append(('low_player_'+str(off),low_case['world']+source_offset+off))
 for field in range(12):
  target=next(c for c in cases if struct.unpack_from('<I',raw,c['execution']+2848)[0])
  tests.append(('low_metadata_'+str(field),target['execution']+2840+field*4))
 for site in [0x6d099d,0x6d09ae,0x6d0a41,0x6d0a6c]:
  offset=next(c['draws']+j*44 for c in cases for j in range(c['values'][7]) if struct.unpack_from('<I',raw,c['draws']+j*44)[0]==site)
  for suffix,field in [('site',0),('bound',12),('result',16),('before',20),('after',32)]:tests.append((f'{site:08X}_'+suffix,offset+field))
 for side in range(2):
  c=next(c for c in cases if struct.unpack_from('<I',raw,c['execution']+2888+side*24)[0])
  for field in range(6):tests.append((f'normal_side{side}_{field}',c['execution']+2888+side*24+field*4))
 for field in range(7):
  c=next(c for c in cases if struct.unpack_from('<I',raw,c['execution']+2936)[0])
  # Only severity's low byte is semantically consumed by the future event.
  tests.append((f'normal_event_{field}',c['execution']+2936+field*4))
 for site in [0x6d0394,0x6d04e8,0x6d0474,0x6d03e0]:
  if f'{site:08X}' not in sites:continue
  offset=next(c['draws']+j*44 for c in cases for j in range(c['values'][7]) if struct.unpack_from('<I',raw,c['draws']+j*44)[0]==site)
  for suffix,field in [('site',0),('bound',12),('result',16),('before',20),('after',32)]:tests.append((f'{site:08X}_'+suffix,offset+field))
 for field in [0,4,8,12,16,20,24,28,636,640,644,648,652,656,894,898,902,930,942]:
  c=next(c for c in cases if struct.unpack_from('<I',raw,c['execution']+2964+12)[0])
  if field in [20,24,894,898,902,930]:c=next(c for c in cases if struct.unpack_from('<I',raw,c['execution']+2964+20)[0])
  tests.append(('registered_'+str(field),c['execution']+2964+field))
 for field in [0,4,8,12,16,20,32,44]:
  c=next(c for c in cases if struct.unpack_from('<I',raw,c['execution']+2964)[0])
  tests.append(('registered_event_'+str(field),c['execution']+2964+32+field))
 rejected=next(c for c in cases if struct.unpack_from('<I',raw,c['execution']+2964)[0] and not struct.unpack_from('<I',raw,c['execution']+2968)[0])
 for name,field in [('admission',4),('registry_cursor',652),('event_rng',64)]:tests.append(('rejected_'+name,rejected['execution']+2964+field))
 src=struct.unpack_from('<I',raw,rejected['arena']+0xf582)[0]-0x20004796
 tests.append(('rejected_ignored_nan',rejected['world']+src+0xd5))
 for field in [0,4,16,20,28,32,68]:
  c=next(c for c in cases if struct.unpack_from('<I',raw,c['execution']+3982+4)[0])
  tests.append(('post_'+str(field),c['execution']+3982+field))
 tests.append(('post_bp_high',c['execution']+3982+71))
 for field in [8,12,72]:
  c=next(c for c in cases if struct.unpack_from('<I',raw,c['execution']+3982+8)[0])
  tests.append(('post_store_'+str(field),c['execution']+3982+field))
 for site in [0x70edb7,0x71003e]:
  offset=next(c['draws']+j*44 for c in cases for j in range(c['values'][7]) if struct.unpack_from('<I',raw,c['draws']+j*44)[0]==site)
  for suffix,field in [('site',0),('bound',12),('result',16),('before',20),('after',32)]:tests.append((f'{site:08X}_'+suffix,offset+field))
 for site in [0x70f85b,0x7100ce,0x71024e]:
  c=next(c for c in cases if struct.unpack_from('<I',raw,c['execution']+3986)[0]==site);px=c['execution']+3982
  if struct.unpack_from('<I',raw,px+32)[0]:tests.append((f'post_context_{site:08X}',px+36))
  argc=struct.unpack_from('<I',raw,px+32)[0]
  for j in range(argc):tests.append((f'post_arg_{site:08X}_{j}',px+40+j*4))
  a=c['arena'];source=struct.unpack_from('<I',raw,a+0xf582)[0]-0x20004796
  if site==0x7100ce:tests.append(('post_source_energy',c['world']+source+0x1a2))
  if site==0x70f7d4:
   winner=struct.unpack_from('<I',raw,c['execution']+192)[0]-0x20004796
   tests.extend([('post_cleared14',px+24),('post_target198',c['world']+winner+0x198),('post_target4',c['world']+winner+4)])
 c=next(c for c in cases if struct.unpack_from('<I',raw,c['execution']+3990)[0]);source=struct.unpack_from('<I',raw,c['arena']+0xf582)[0]-0x20004796
 tests.extend([('post_source198',c['world']+source+0x198),('post_source19c',c['world']+source+0x19c)])
 for field in range(8):
  if field in [0,3,4,5,6,7]:c=next(c for c in cases if struct.unpack_from('<I',raw,c['execution']+4058)[0])
  else:c=next(c for c in cases if struct.unpack_from('<I',raw,c['execution']+4062)[0])
  tests.append(('helper_'+str(field),c['execution']+4058+field*4))
 role_case=next(c for c in cases if struct.unpack_from('<I',raw,c['execution']+4062)[0]);winner=struct.unpack_from('<I',raw,role_case['execution']+192)[0]-0x20004796
 for off in [0x35,0x198,4]:tests.append(('role_player_'+str(off),role_case['world']+winner+off))
 for site in [0x70f82b]:
  offset=next(c['draws']+j*44 for c in cases for j in range(c['values'][7]) if struct.unpack_from('<I',raw,c['draws']+j*44)[0]==site)
  for suffix,field in [('bound',12),('result',16),('before',20),('after',32)]:tests.append((f'{site:08X}_'+suffix,offset+field))
 for name,off in tests:
  with bad.open('r+b') as f:f.seek(off);f.write(bytes([raw[off]^1]))
  p=subprocess.run([str(checker),str(bad),str(table),'execute'],capture_output=True,text=True)
  with bad.open('r+b') as f:f.seek(off);f.write(raw[off:off+1])
  assert p.returncode==3,(name,p.stdout,p.stderr);mutations[name]=True
 sources=['tools/penalty_oracle/run_decision_execution_post_helpers.py','build/decision_execution_post_helpers.inc','tools/penalty_oracle/decision_execution_post_helpers.c','tools/penalty_oracle/run_decision_late_step.py','tools/penalty_oracle/decision_late_step.inc','tools/penalty_oracle/decision_choice.c','tools/penalty_oracle/choice_caller.c','tools/penalty_oracle/main.c','tools/penalty_oracle/choice_numeric_sites.inc','tools/check_decision_choice/main.odin','tools/check_decision_execution_post_helpers/main.odin','tools/check_choice_caller/full_replay.odin','tools/event_registry_check/support.odin']
 sources += ['tools/penalty_oracle/prepare_decision_post_helpers.py','tools/penalty_oracle/decision_post_helpers_hooks.inc','tools/penalty_oracle/prepare_decision_post_route.py','tools/penalty_oracle/decision_post_route_hooks.inc']
 sources += [str(p.relative_to(ROOT)) for folder in ['geometry','numeric','random','records'] for p in (ROOT/'src/sim'/folder).glob('*.odin')]
 sources += [str(p.relative_to(ROOT)) for p in (ROOT/'tools/penalty_oracle').glob('*relocations.inc')]
 gate_counts={"accepted":0,"rejected":0}
 for c in cases:
  at=c['execution'];base,_,_,_,accepted=struct.unpack_from('<5I',raw,at+120)
  if struct.unpack_from('<I',raw,at+112)[0]:gate_counts['accepted'if accepted else'rejected']+=1;gate_counts['base'+str(base)]=gate_counts.get('base'+str(base),0)+1
 common_counts={}
 for c in cases:
  at=c['execution'];value,ahead,cached=struct.unpack_from('<3I',raw,at+148)
  if cached:common_counts['value'+str(value)]=common_counts.get('value'+str(value),0)+1;common_counts['ahead'+str(ahead)]=common_counts.get('ahead'+str(ahead),0)+1
 winner_cases=sum(struct.unpack_from('<I',raw,c['execution']+192)[0]!=0 for c in cases);assert winner_cases>0
 risk_counts={'first_calls':0,'second_calls':0,'first_rows_changed':0,'second_rows_changed':0,'first_hint_enabled_inputs':0,'second_hint_enabled_inputs':0}
 for c in cases:
  em=c['execution'];arena=c['arena'];first_hit=struct.unpack_from('<I',raw,em+276)[0]
  if not first_hit:continue
  risk_counts['first_calls']+=1
  source=struct.unpack_from('<I',raw,arena+0xf582)[0]-0x20000000;meta=struct.unpack_from('<I',raw,arena+source+0x69)[0]-0x20000000;rid=struct.unpack_from('<I',raw,arena+meta)[0]
  before=raw[arena+0x1c100+rid*31:arena+0x1c100+(rid+1)*31];after=raw[em+324+rid*31:em+324+(rid+1)*31];risk_counts['first_rows_changed']+=before!=after;risk_counts['first_hint_enabled_inputs']+=after[18]<128
  winner=struct.unpack_from('<I',raw,em+192)[0]
  if winner:
   risk_counts['second_calls']+=1;wm=struct.unpack_from('<I',raw,arena+winner-0x20000000+0x69)[0]-0x20000000;wid=struct.unpack_from('<I',raw,arena+wm)[0]
   prior=raw[em+324+wid*31:em+324+(wid+1)*31];final=raw[em+1600+wid*31:em+1600+(wid+1)*31];risk_counts['second_rows_changed']+=prior!=final;risk_counts['second_hint_enabled_inputs']+=final[18]<128
 assert all(risk_counts[k]>0 for k in ['first_calls','second_calls','first_rows_changed','second_rows_changed','first_hint_enabled_inputs','second_hint_enabled_inputs'])
 low_counts={'normal_entries':0,'event_calls':0,'admitted':0,'rejected':0,'rejected_nan_d5':0}
 thresholds={}
 for c in cases:
  em=c['execution'];a=c['arena'];called=struct.unpack_from('<I',raw,em+220)[0]
  if not called:continue
  normal,calls,admitted=struct.unpack_from('<3I',raw,em+2840);low_counts['normal_entries']+=normal;low_counts['event_calls']+=calls;low_counts['admitted']+=admitted;low_counts['rejected']+=calls-admitted
  source=struct.unpack_from('<I',raw,a+0xf582)[0]-0x20000000;field=struct.unpack_from('<I',raw,a+source+0x4d)[0];low_counts['rejected_nan_d5']+=bool(calls and not admitted and struct.unpack_from('<I',raw,a+source+0xd5)[0]==0x7fc12345);key=f'{field:08X}';x=thresholds.setdefault(key,{'calls':0,'normal':0,'events':0});x['calls']+=1;x['normal']+=normal;x['events']+=calls
 assert all(low_counts[k]>0 for k in ['normal_entries','event_calls','admitted','rejected','rejected_nan_d5'])
 normal_counts={'entries':0,'first_visited':0,'second_visited':0,'event_cases':0,'original_loop_returns':0,'sites':{},'codes':{}}
 for c in cases:
  em=c['execution'];x,y=struct.unpack_from('<I',raw,em+2888)[0],struct.unpack_from('<I',raw,em+2912)[0];site=struct.unpack_from('<I',raw,em+2936)[0];normal_counts['entries']+=bool(x);normal_counts['first_visited']+=x;normal_counts['second_visited']+=y;normal_counts['original_loop_returns']+=struct.unpack_from('<I',raw,em+2960)[0]
  if site:
   normal_counts['event_cases']+=1;code=struct.unpack_from('<I',raw,em+2940)[0];normal_counts['sites'][f'{site:08X}']=normal_counts['sites'].get(f'{site:08X}',0)+1;normal_counts['codes'][str(code)]=normal_counts['codes'].get(str(code),0)+1
 assert all(normal_counts[k]>0 for k in ['entries','first_visited','second_visited','event_cases','original_loop_returns'])
 registered_counts={'events':0,'admitted':0,'setters':0,'registrations':0,'iterator_steps':0,'allocations':0,'heap_calls':0,'frees':0}
 for c in cases:
  fields=struct.unpack_from('<8I',raw,c['execution']+2964)
  for key,value in zip(registered_counts,fields):registered_counts[key]+=value
 registered_counts['rejected']=registered_counts['events']-registered_counts['admitted']
 assert registered_counts['events']>0 and registered_counts['registrations']>0 and registered_counts['allocations']>0 and registered_counts['rejected']>0

 helper_counts={'direction':0,'role_reads':0}
 for c in cases:
  d,roles=struct.unpack_from('<2I',raw,c['execution']+4058);helper_counts['direction']+=d;helper_counts['role_reads']+=roles
 post_counts={'entries':0,'returns':0,'stores':0,'boundaries':{}}
 for c in cases:
  em=c['execution'];called,boundary,stored,returned=struct.unpack_from('<4I',raw,em+3982);post_counts['entries']+=called;post_counts['returns']+=returned;post_counts['stores']+=stored
  if boundary:post_counts['boundaries'][f'{boundary:08X}']=post_counts['boundaries'].get(f'{boundary:08X}',0)+1
 assert post_counts['returns']>0 and post_counts['stores']==post_counts['returns']
 report=dict(helper_counts=helper_counts,post_counts=post_counts,registered_counts=registered_counts,normal_counts=normal_counts,low_counts=low_counts,source_thresholds=thresholds,low_boundary='006D0107',low_return='006D0104 original RET20',recovery_counts=risk_counts,risk_calls=sum(struct.unpack_from('<I',raw,c['execution']+220)[0]for c in cases),cell_patterns=8,pitch_coordinates=[[p*2%9,p*3%12]for p in range(8)],body_executions=sum(struct.unpack_from('<I',raw,c['execution']+112)[0]for c in cases),intermediate_metadata='last candidate only; not used as aggregate acceptance counters',winner_cases=winner_cases,last_candidate_common_summary=common_counts,last_candidate_gate_summary=gate_counts,date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,start='007110BB',exits=['00711A87','007139DB']+list(post_counts['boundaries']),unwind_observer='0070EDA6',severity_boundary='006CFEAC',risk_boundary='006D00DB',factor_calls=sum(struct.unpack_from('<I',raw,c['execution']+112)[0]for c in cases),cases=N,action_prefix_calls=entered,prefix_continuations=continuations,side_helper_calls=side_calls,counter_wraps=wraps,RNG_sites=sites,RNG_events=sum(sites.values()),mismatches=0,baseline_observed_identical=True,repeat_identical=True,scratch_perturbation_cases=N,physical_stack_contract_checked=True,missing_record_rejected=True,checker_optimization='none',mutations_detected=mutations,checker_output=output,corpus_sha256=digest(paths[0]),table_sha256=digest(table),sources_sha256={p:digest(ROOT/p) for p in sources},generated_sha256={str(p.relative_to(ROOT)):digest(p) for p in [ROOT/'build/decision_execution_post_helpers_pipeline.inc',ROOT/'build/decision_execution_post_helpers.inc',package/'main.odin',package/'fixture.odin']},limitations=['Continuous registered loop, null-context direction returns, original role reads and caller routing to explicit command-switch/commentary boundaries. All 57 direction contexts in this continuous corpus are null; active-context suffix is not covered.', 'Only naturally reached caller RET4 executes original dispatcher source+198=16; bounded helper paths skip that store in the private unwind.', 'Registry and inherited recovery/numeric domains retained. Constructed PC24/53/64 inputs, not live or full match.', 'Dispatcher cleanup at00713CC5 and later normal dispatcher continuation remain outside boundary.'])
 (ROOT/'research/experiments/decision-execution-post-helpers-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:v for k,v in report.items() if k not in ['sources_sha256','generated_sha256','checker_output']}))
 paths[1].unlink(missing_ok=True);bad.unlink()
if __name__=='__main__':main()
