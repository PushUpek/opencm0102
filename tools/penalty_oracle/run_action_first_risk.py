#!/usr/bin/env python3
"""Continuous original first-player injury risk and independent composed replay."""
import hashlib,json,struct,subprocess
from collections import Counter
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
BASE=16+3328;N=24576;ROW=659
def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 run(['python3','tools/choice_audit/action_first_risk.py'])
 exe=ROOT/'build/action_first_risk_oracle.exe'
 run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wno-unused-function','-Wl,--image-base,0x10000000','tools/penalty_oracle/action_first_risk.c','-o',str(exe)])
 paths=[ROOT/'build'/f'action-first-risk-{v}.bin' for v in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
 for path in paths:
  run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(exe),win(ROOT/'game/cm0102.exe'),win(path)]);print(f'acquired {path.name}',flush=True)
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==BASE+N*ROW
 class_audit=json.loads((ROOT/'research/experiments/action-severity-audit.json').read_text());assert hashlib.sha256(raw[16:BASE]).hexdigest()==class_audit['class_table']['sha256']
 run([ODIN,'build','tools/check_action_first_risk','-o:none','-out:build/check_action_first_risk']);checker=ROOT/'build/check_action_first_risk';table=ROOT/'build/random-table.bin'
 assert digest(table)=='e5e9bb21dfc27395f936a62d5dc2f3977b83f764a4d399fd8bbe0c8547a9e7c0'
 output,_=run([str(checker),str(paths[0]),str(table)]);print(output,flush=True)
 counts=Counter();sites=Counter();selected={};kinds=set();hint_values=set();total=0;precision_sensitive=0
 for k in range(N):
  at=BASE+k*ROW;b=raw[at:at+ROW];severity0,severity1,kind0,kind1,factor0,factor1,token,hint,lookup,kind_calls,hint_calls,copies,elapsed,n=struct.unpack_from('<14I',b,163)
  assert lookup==1 and kind_calls==bool(token) and hint_calls==1+bool(hint) and factor1==0x40800000 and kind1==0xffffffff
  counts['updates']+=copies;counts['active_injuries']+=bool(token);counts['hint_nonzero']+=bool(hint);counts['draws_'+str(n)]+=1;total+=n
  counts['normalized_indexes']+=b[82:86]!=b[113:117];counts['cold_clubless']+=copies!=0;counts['warm_club_pointer']+=bool(struct.unpack_from('<I',b,36)[0] or struct.unpack_from('<I',b,40)[0]);counts['missing_metadata_info']+=not struct.unpack_from('<I',b,28)[0];counts['record_id_outside_global_count']+=struct.unpack_from('<I',b,24)[0]>=8
  counts['nonzero_factor']+=factor0&0x7fffffff!=0;counts['negative_factor']+=factor0>>31;counts['zero_factor']+=factor0&0x7fffffff==0
  selected.setdefault('any',at);hint_values.add(hint)
  if copies:selected.setdefault('updated',at)
  if hint:selected.setdefault('hint',at)
  if b[82:86]!=b[113:117]:selected.setdefault('normalized',at)
  if token:
   selected.setdefault('active',at);kinds.add(kind0)
   idx=token-1;argument=b[154+idx];selected.setdefault('class',(at,argument))
   counts['negative_severity_wrap']+=struct.unpack_from('<i',b,163)[0]<0
  if n==11:selected.setdefault('max_draws',at)
  if k%3==0:
   patterns=[raw[at+i*ROW+179:at+i*ROW+183] for i in range(3)];precision_sensitive+=len(set(patterns))>1
  for j in range(n):
   off=219+j*40;site,depth,bound,result=struct.unpack_from('<IIii',b,off);assert depth==0;sites[f'{site:08X}']+=1
   if bound==0:assert result==0 and b[off+16:off+28]==b[off+28:off+40];counts['zero_bounds']+=1;selected.setdefault('zero',(at,off))
   counts['index_wraps']+=struct.unpack_from('<I',b,off+20)[0]==50999 and struct.unpack_from('<I',b,off+32)[0]==0
   if site==0x6cfee7:counts['injury_draw_zero' if result==0 else 'injury_severity_doubled']+=1
 audit=json.loads((ROOT/'research/experiments/action-first-risk-audit.json').read_text())
 assert set(sites)==set(audit['rng_sites']) and all(counts[f'draws_{n}'] for n in range(4,12)) and precision_sensitive
 assert all(counts[x] for x in ['updates','active_injuries','hint_nonzero','normalized_indexes','warm_club_pointer','missing_metadata_info','record_id_outside_global_count','zero_factor','negative_factor','negative_severity_wrap','zero_bounds','index_wraps','injury_draw_zero','injury_severity_doubled'])
 a=selected['any'];u=selected['updated'];h=selected['hint'];act=selected['active'];nm=selected['normalized'];d=selected['max_draws'];z,zo=selected['zero'];cl,arg=selected['class'];class_index=(arg if arg<128 else arg-256)+128
 tests=[('severity_first',act+163),('severity_second',a+167),('class_kind',act+171),('kind_second',a+175),('factor_first',h+179),('factor_second',a+183),('lookup_token',act+187),('hint',h+191),('lookup_calls',a+195),('class_calls',act+199),('hint_calls',h+203),('date_copy_calls',u+207),('elapsed',u+211),('draw_count',d+215),('updated_date',u+99),('updated_word8',u+107),('updated_wordA',u+109),('normalized_index',nm+113),('date_scratch',u+146),('date_scratch_preserved_aux',u+150),('final_crt',d+56),('final_index',d+60),('final_bias',d+64),('zero_result',z+zo+12),('zero_state',z+zo+28),('raw_class_table',16+class_index*13),('injury_row_byte',cl+154+struct.unpack_from('<I',raw,cl+187)[0]-1)]
 tests += [(f'trace_{name}',d+219+off) for name,off in [('site',0),('depth',4),('bound',8),('result',12),('before_crt',16),('before_index',20),('before_bias',24),('after_crt',28),('after_index',32),('after_bias',36)]]
 bad=ROOT/'build/action-first-risk-mutated.bin';mutations={}
 for name,off in tests:
  changed=bytearray(raw);changed[off]^=1;bad.write_bytes(changed);p=subprocess.run([str(checker),str(bad),str(table)],capture_output=True,text=True);assert p.returncode==3,(name,p.stderr);mutations[name]=True
 changed=bytearray(raw);changed[d+219:d+259],changed[d+259:d+299]=raw[d+259:d+299],raw[d+219:d+259];bad.write_bytes(changed)
 p=subprocess.run([str(checker),str(bad),str(table)],capture_output=True,text=True);assert p.returncode==3,p.stderr;mutations['RNG_order_swap']=True
 sources=['src/sim/geometry/action_first_risk.odin','src/sim/geometry/action_severity.odin','src/sim/numeric/action_injury_risk.odin','src/sim/numeric/shot_binary.odin','src/sim/numeric/dyadic.odin','src/sim/numeric/recovery_clubless.odin','src/sim/records/recovery_refresh.odin','src/sim/records/injury_class.odin','src/sim/random/stream.odin','tools/check_action_first_risk/main.odin','tools/choice_audit/action_first_risk.py','tools/choice_audit/action_severity.py','tools/choice_audit/recovery_refresh.py','tools/penalty_oracle/action_first_risk.c','tools/penalty_oracle/action_severity.c','tools/penalty_oracle/action_risk_relocations.inc','tools/penalty_oracle/recovery_relocations.inc','tools/penalty_oracle/choice_relocations.inc','tools/penalty_oracle/main.c','tools/penalty_oracle/run_action_first_risk.py','research/functions/action-event-selection-static.json','research/functions/injury-class-static.json','research/functions/recovery-refresh-static.json']
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,start='006CFE10',end_exclusive='006CFFBE',cases=N,mismatches=0,counts=dict(counts),RNG_events=total,RNG_sites=dict(sites),distinct_class_bytes=len(kinds),distinct_hint_values=len(hint_values),precision_sensitive_f32_triplets=precision_sensitive,precision=[24,53,64],repeat_identical=True,baseline_observed_arena_locals_rng_scratch_identical=True,native_ESP_nonvolatile_CW_TOP_SEH_preserved=True,actual_lookup_refresh_classification_hint=True,full_arena_write_footprint_checked=True,no_answers_stubbed=True,mutations_detected=mutations,corpus_sha256=digest(paths[0]),table_sha256=digest(table),class_table_sha256=class_audit['class_table']['sha256'],checker_output=output,sources_sha256={s:digest(ROOT/s) for s in sources},limitations=audit['limitations']+['Private unwind at 006CFFBE, before reading the second player; no original full function RET for a present player.','Only initialized locals and bounded write footprints are contractual; scratch registers/flags, entire x87 status and temporary extended residuals are not compared.','Injury rows are read only at their first byte; alias graph uses distinct player/metadata/table allocations with a shared read-only info block.'])
 (ROOT/'research/experiments/action-first-risk-result.json').write_text(json.dumps(report,indent=2)+'\n');paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k not in ('sources_sha256','mutations_detected','checker_output')}),flush=True)
if __name__=='__main__':main()
