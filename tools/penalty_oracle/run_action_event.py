#!/usr/bin/env python3
"""Original event writes, player aliases, actual ordered RNG and independent port."""
import json,struct,subprocess
from collections import Counter
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
N=24576;ROW=1140
def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 run(['python3','tools/choice_audit/action_event.py'])
 exe=ROOT/'build/action_event_oracle.exe'
 run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wno-unused-function','-Wl,--image-base,0x10000000','tools/penalty_oracle/action_event.c','-o',str(exe)])
 paths=[ROOT/'build'/f'action-event-{v}.bin' for v in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
 for path in paths:
  run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(exe),win(ROOT/'game/cm0102.exe'),win(path)])
  print(f'acquired {path.name}',flush=True)
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes()
 run([ODIN,'build','tools/check_action_event','-o:none','-out:build/check_action_event'])
 checker=ROOT/'build/check_action_event';table=ROOT/'build/random-table.bin';args=[str(checker),str(paths[0]),str(table)];output,_=run(args);print(output,flush=True)
 counts=Counter();selected={};controls=set();sites=Counter();total_rng=0
 for k in range(N):
  start=12+k*ROW;b=raw[start:start+ROW];precision,code,severity,source,other=struct.unpack_from('<5I',b,4);entered,setters,n=struct.unpack_from('<III',b,76)
  controls.add((precision,severity&255));counts['entries']+=entered;counts['early_returns']+=not entered;counts['draws_'+str(n)]+=1;total_rng+=n
  if entered:
   selected.setdefault('entry',start);counts['source_alias']+=other==source;counts['external_other']+=bool(other) and other!=source;counts['null_other']+=not other
   if other==source:selected.setdefault('alias',start)
   if other and other!=source:selected.setdefault('external',start)
   counts['other_word_wraps']+=bool(other) and struct.unpack_from('<i',b,44)[0]<-32758
   counts['inherited_flag']+=b[36]==255 and b[40]==255
   if setters:counts['setter_'+str(b[534+0x2b])]+=1;selected.setdefault('setter',start)
  else:selected.setdefault('early',start)
  if n==4:selected.setdefault('four_draws',start)
  for j in range(n):
   off=980+j*40;site,depth,bound,result=struct.unpack_from('<4I',b,off);assert depth==0;sites[f'{site:08X}']+=1
   if site==0x6d09ae and result==0:counts['second_guard_zero']+=1
   if bound==0:counts['zero_bounds']+=1;selected.setdefault('zero_bound',(start,off))
   counts['index_wraps']+=struct.unpack_from('<I',b,off+20)[0]==50999 and struct.unpack_from('<I',b,off+32)[0]==0
 assert len(controls)==3*256 and set(sites)=={'006D099D','006D09AE','006D0A41','006D0A6C'}
 assert all(counts[k] for k in ['entries','early_returns','source_alias','external_other','null_other','other_word_wraps','inherited_flag','setter_3','setter_5','second_guard_zero','zero_bounds','index_wraps','draws_0','draws_1','draws_2','draws_3','draws_4'])
 a=selected['entry'];e=selected['early'];d=selected['four_draws'];s=selected['setter'];alias=selected['alias'];other=selected['external'];z,zo=selected['zero_bound']
 tests=[('player4d',a+534+0x4d),('player55',a+534+0x55),('player59',a+534+0x59),('playerd5',a+534+0xd5),('player1c',a+534+0x1c),('player1d',a+534+0x1d),('setter_byte',s+534+0x2b),('source_alias31',alias+534+0x31),('external_other31',other+48),('counter',a+32),('match_flag',a+40),('RNG_crt',d+64),('RNG_index',d+68),('RNG_bias',d+72),('entered',a+76),('setter_count',s+80),('draw_count',d+84),('early_unchanged',e+534+0x55),('zero_bound_result',z+zo+12),('zero_bound_state',z+zo+28)]
 tests += [(f'trace_{name}',d+980+off) for name,off in [('site',0),('depth',4),('bound',8),('result',12),('before_crt',16),('before_index',20),('before_bias',24),('after_crt',28),('after_index',32),('after_bias',36)]]
 bad=ROOT/'build/action-event-mutated.bin';mutations={}
 for name,off in tests:
  changed=bytearray(raw);changed[off]^=1;bad.write_bytes(changed)
  p=subprocess.run([str(checker),str(bad),str(table)],capture_output=True,text=True);assert p.returncode==3,(name,p.stderr);mutations[name]=True
 changed=bytearray(raw);changed[d+980:d+1020],changed[d+1020:d+1060]=raw[d+1020:d+1060],raw[d+980:d+1020];bad.write_bytes(changed)
 p=subprocess.run([str(checker),str(bad),str(table)],capture_output=True,text=True);assert p.returncode==3,p.stderr;mutations['RNG_order_swap']=True
 sources=['src/sim/records/event_registry.odin','src/sim/records/owned_list.odin','src/sim/records/recovery_refresh.odin','src/sim/geometry/action_event.odin','src/sim/geometry/choice_caller.odin','src/sim/numeric/neighbor_score.odin','src/sim/numeric/dyadic.odin','src/sim/random/stream.odin','src/sim/random/traced.odin','tools/check_action_event/main.odin','tools/choice_audit/action_event.py','tools/penalty_oracle/action_event.c','tools/penalty_oracle/action_event_relocations.inc','tools/penalty_oracle/choice_relocations.inc','tools/penalty_oracle/main.c','tools/penalty_oracle/run_action_event.py','research/functions/action-event-static.json']
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,cases=N,mismatches=0,RNG_events=total_rng,RNG_sites=dict(sites),counts=dict(counts),precision=[24,53,64],all_signed_severity_bytes=True,baseline_observed_identical=True,repeat_identical=True,native_full_RET16=True,native_stack_nonvolatile_cw_top_preserved=True,arena_write_footprint_checked=True,positive_code_registration_is_fatal=True,mutations_detected=mutations,checker_output=output,corpus_sha256=digest(paths[0]),table_sha256=digest(table),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Reached code byte negative; positive-code registration is outside this standalone API; the registered extension has a separate oracle. Early returns may ignore positive code.','Reached +4D, and +D5 only on small-severity path: finite zero or absolute magnitude 2^-16..32768. Nonfinite values allowed only when ignored.','Aliasing domain: other=null, source, or distinct nonoverlapping object; shared info block read-only.','Constructed standalone cases; no parent 006CFE10/full action integration or live.'])
 (ROOT/'research/experiments/action-event-result.json').write_text(json.dumps(report,indent=2)+'\n');paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k not in ('sources_sha256','checker_output')}),flush=True)
if __name__=='__main__':main()
