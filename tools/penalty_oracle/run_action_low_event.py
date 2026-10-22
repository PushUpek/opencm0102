#!/usr/bin/env python3
"""Continuous risk -> actual negative event -> original RET20, plus normal edge."""
import json,struct,subprocess
from collections import Counter
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from prepare_action_low_event import prepare
BASE=3344;N=24576;ROW=2912
def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 run(['python3','tools/choice_audit/action_low_event.py']);prepare()
 exe=ROOT/'build/action_low_event_oracle.exe'
 run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wno-unused-function','-Ibuild','-Itools/penalty_oracle','-Wl,--image-base,0x10000000','tools/penalty_oracle/action_low_event.c','-o',str(exe)])
 paths=[ROOT/'build'/f'action-low-event-{s}.bin' for s in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
 for path in paths:
  run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(exe),win(ROOT/'game/cm0102.exe'),win(path)]);print(f'acquired {path.name}',flush=True)
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==BASE+N*ROW
 run([ODIN,'build','tools/check_action_low_event','-o:none','-out:build/check_action_low_event']);checker=ROOT/'build/check_action_low_event';table=ROOT/'build/random-table.bin'
 assert digest(table)=='e5e9bb21dfc27395f936a62d5dc2f3977b83f764a4d399fd8bbe0c8547a9e7c0'
 output,_=run([str(checker),str(paths[0]),str(table)]);print(output,flush=True)
 counts=Counter();sites=Counter();selected={};risk_rng=event_rng=0
 for k in range(N):
  at=BASE+k*ROW;b=raw[at:at+ROW];e=b[896:];link=struct.unpack_from('<I',b,8)[0];full,calls,entered=struct.unpack_from('<3I',e);nr=struct.unpack_from('<I',b,412)[0];ne=struct.unpack_from('<I',e,68)[0];risk_rng+=nr;event_rng+=ne
  assert full==calls and full in [0,1] and entered<=full
  counts['full_original_RET20']+=full;counts['normal_private_stops']+=not full;counts['event_entries']+=entered;counts['event_rejected']+=bool(full and not entered);counts['event_draws_'+str(ne)]+=1;counts['link_'+str(link)]+=1
  if full:selected.setdefault('full',at)
  else:selected.setdefault('normal',at)
  if entered:selected.setdefault('entry',at)
  if full and not entered:selected.setdefault('rejected',at)
  if entered and link==2:selected.setdefault('alias',at);counts['same_player_event_entries']+=1;assert e[1124:1570]==e[1570:2016]
  counts['ignored_nan_D5']+=struct.unpack_from('<I',e,232+0xd5)[0]==0x7fc12345 and not entered
  field=struct.unpack_from('<I',b,12)[0]
  if field in [0x4579ffff,0x457a0000,0x457a0001]:counts[f'threshold_{field:08X}_full']+=full;counts[f'threshold_{field:08X}_normal']+=not full
  for j in range(nr):sites[f'{struct.unpack_from("<I",b,416+j*40)[0]:08X}']+=1
  if ne:
   assert e[44:56]==e[88:100]
  else:assert e[44:56]==e[56:68]
  if ne==4:selected.setdefault('four',at)
  for j in range(ne):
   off=72+j*40;site,depth,bound,result=struct.unpack_from('<IIii',e,off);assert depth==0;sites[f'{site:08X}']+=1
   if bound==0:assert result==0 and e[off+16:off+28]==e[off+28:off+40];counts['event_zero_bounds']+=1;selected.setdefault('zero',(at,off))
   counts['second_guard_zero']+=site==0x6d09ae and result==0
   counts['event_index_wraps']+=struct.unpack_from('<I',e,off+20)[0]==50999 and struct.unpack_from('<I',e,off+32)[0]==0
 assert all(counts['event_draws_'+str(n)] for n in range(5)) and all(counts['link_'+str(n)]==6144 for n in range(4))
 assert counts['threshold_4579FFFF_full']==768 and counts['threshold_457A0000_normal']==768 and counts['threshold_457A0001_normal']==768
 assert counts['same_player_event_entries'] and counts['ignored_nan_D5'] and counts['second_guard_zero']
 a=selected['entry'];f=selected['full'];normal=selected['normal'];rej=selected['rejected'];alias=selected['alias'];d=selected['four'];z,zo=selected['zero'];E=896
 tests=[('full_exit',f+E),('normal_exit',normal+E),('event_calls',f+E+4),('event_entered',a+E+8),('rejected_entered',rej+E+8),('code_argument',f+E+12),('severity_argument',f+E+16),('source_argument',f+E+20),('other_argument',f+E+24),('counter_after',a+E+32),('flag_after',a+E+40),('pair_to_event_rng',d+E+44),('final_crt',d+E+56),('final_index',d+E+60),('final_bias',d+E+64),('draw_count',d+E+68),('source_flag1c',a+E+1124+0x1c),('source_flag1d',a+E+1124+0x1d),('source_field4d',a+E+1124+0x4d),('source_other55',a+E+1124+0x55),('source_field59',a+E+1124+0x59),('source_D5',a+E+1124+0xd5),('alias_second_D5',alias+E+1570+0xd5),('alias_second_flag',alias+E+1570+0x1c),('normal_preserved_player',normal+E+1124+0x4d),('rejected_preserved_D5',rej+E+1124+0xd5),('zero_result',z+E+zo+12),('zero_state',z+E+zo+28),('risk_factor',a+348),('risk_seam_rng',a+281),('recovery_row',a+75)]
 tests += [(f'event_trace_{name}',d+E+72+off) for name,off in [('site',0),('depth',4),('bound',8),('result',12),('before_crt',16),('before_index',20),('before_bias',24),('after_crt',28),('after_index',32),('after_bias',36)]]
 bad=ROOT/'build/action-low-event-mutated.bin';mutations={}
 for name,off in tests:
  changed=bytearray(raw);changed[off]^=1;bad.write_bytes(changed);p=subprocess.run([str(checker),str(bad),str(table)],capture_output=True,text=True);assert p.returncode==3,(name,p.stderr);mutations[name]=True
 changed=bytearray(raw);at=d+E+72;changed[at:at+40],changed[at+40:at+80]=raw[at+40:at+80],raw[at:at+40];bad.write_bytes(changed)
 p=subprocess.run([str(checker),str(bad),str(table)],capture_output=True,text=True);assert p.returncode==3,p.stderr;mutations['event_RNG_order_swap']=True
 previous=json.loads((ROOT/'research/experiments/action-pair-risk-result.json').read_text())['sources_sha256']
 sources=list(previous)+['src/sim/geometry/action_low_event.odin','src/sim/geometry/action_event.odin','src/sim/geometry/choice_caller.odin','src/sim/numeric/neighbor_score.odin','src/sim/random/traced.odin','src/sim/records/event_registry.odin','src/sim/records/owned_list.odin','tools/check_action_low_event/main.odin','tools/choice_audit/action_low_event.py','tools/choice_audit/action_event.py','tools/penalty_oracle/action_low_event.c','tools/penalty_oracle/action_event_relocations.inc','tools/penalty_oracle/action_low_event_relocations.inc','tools/penalty_oracle/prepare_action_low_event.py','tools/penalty_oracle/run_action_low_event.py','research/functions/action-event-static.json']
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,start='006CFE10',normal_boundary='006D0107',low_actual_RET20='006D0104',cases=N,mismatches=0,counts=dict(counts),risk_RNG=risk_rng,event_RNG=event_rng,total_RNG=risk_rng+event_rng,RNG_sites=dict(sites),precision=[24,53,64],repeat_identical=True,baseline_observed_arena_locals_rng_scratch_seams_identical=True,native_ESP_nonvolatile_CW_TOP_SEH_preserved=True,actual_negative_event_RET16_and_low_parent_RET20=True,no_answers_stubbed=True,mutations_detected=mutations,corpus_sha256=digest(paths[0]),table_sha256=digest(table),checker_output=output,generated_sha256={s:digest(ROOT/'build'/s) for s in ['action_low_event_shared.inc','action_low_event_main.inc']},sources_sha256={s:digest(ROOT/s) for s in dict.fromkeys(sources)},limitations=['Only low-field cases execute complete original RET20; other cases privately stop at 006D0107.','Inherited first-present pair alias/refresh domains; reached event fields finite zero or magnitude 2^-16..32768.','Negative code and severity zero only; other=null even when the risk second pointer aliases source. No positive registration, normal event selection, caller epilogue or live.'])
 (ROOT/'research/experiments/action-low-event-result.json').write_text(json.dumps(report,indent=2)+'\n');paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k not in ['sources_sha256','generated_sha256','mutations_detected','checker_output']}),flush=True)
if __name__=='__main__':main()
