#!/usr/bin/env python3
"""Continuous both-player risk with native identity aliases and shared refresh."""
import hashlib,json,re,struct,subprocess
from collections import Counter
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
BASE=16+3328;N=24576;ROW=896
def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 run(['python3','tools/choice_audit/action_pair_risk.py'])
 exe=ROOT/'build/action_pair_risk_oracle.exe'
 run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wno-unused-function','-Wl,--image-base,0x10000000','tools/penalty_oracle/action_pair_risk.c','-o',str(exe)])
 paths=[ROOT/'build'/f'action-pair-risk-{v}.bin' for v in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
 for path in paths:
  run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(exe),win(ROOT/'game/cm0102.exe'),win(path)]);print(f'acquired {path.name}',flush=True)
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==BASE+N*ROW
 class_audit=json.loads((ROOT/'research/experiments/action-severity-audit.json').read_text());assert hashlib.sha256(raw[16:BASE]).hexdigest()==class_audit['class_table']['sha256']
 run([ODIN,'build','tools/check_action_pair_risk','-o:none','-out:build/check_action_pair_risk']);checker=ROOT/'build/check_action_pair_risk';table=ROOT/'build/random-table.bin'
 assert digest(table)=='e5e9bb21dfc27395f936a62d5dc2f3977b83f764a4d399fd8bbe0c8547a9e7c0'
 output,_=run([str(checker),str(paths[0]),str(table)]);print(output,flush=True)
 witnesses=int(re.search(r'cross_branch_witnesses=(\d+)',output)[1]);assert witnesses>0
 counts=Counter();sites=Counter();selected={};total=0;precision_sensitive=0
 for k in range(N):
  at=BASE+k*ROW;b=raw[at:at+ROW];link=struct.unpack_from('<I',b,8)[0];tokens=struct.unpack_from('<2I',b,356);hints=struct.unpack_from('<2I',b,364);copies=struct.unpack_from('<2I',b,396);n=struct.unpack_from('<I',b,412)[0]
  counts['link_'+str(link)]+=1;counts['draws_'+str(n)]+=1;counts['updates_first']+=copies[0];counts['updates_second']+=copies[1];counts['active_first']+=bool(tokens[0]);counts['active_second']+=bool(tokens[1]);counts['hint_first']+=bool(hints[0]);counts['hint_second']+=bool(hints[1]);counts['both_updates']+=bool(copies[0] and copies[1]);total+=n
  selected.setdefault('any',at)
  if link==0:selected.setdefault('absent',at);assert tokens[1]==hints[1]==copies[1]==0
  if link>=2:
   assert copies[1]==0 and b[75:106]==b[169:200]
   counts['shared_second_cache_reuse_after_update']+=copies[0]!=0
   if copies[0]:selected.setdefault('shared',at)
  if link in [1,3]:counts['cross_attribute_branch_disagreement']+=(struct.unpack_from('<i',b,16)[0]>10)!=(struct.unpack_from('<i',b,110)[0]>10)
  if copies[1]:selected.setdefault('second_update',at)
  if tokens[1]:selected.setdefault('second_active',at)
  if hints[1]:selected.setdefault('second_hint',at)
  if n==12:selected.setdefault('max_draws',at)
  if k%3==0:precision_sensitive+=len({raw[at+i*ROW+352:at+i*ROW+356] for i in range(3)})>1
  for j in range(n):
   off=416+j*40;site,depth,bound,result=struct.unpack_from('<IIii',b,off);assert depth==0;sites[f'{site:08X}']+=1
   if bound==0:assert result==0 and b[off+16:off+28]==b[off+28:off+40];counts['zero_bounds']+=1;selected.setdefault('zero',(at,off))
   counts['index_wraps']+=struct.unpack_from('<I',b,off+20)[0]==50999 and struct.unpack_from('<I',b,off+32)[0]==0
   if site==0x6cfff9:
    counts['second_injury_zero' if result==0 else 'second_severity_doubled']+=1
    assert j==n-1 and b[281:293]==b[off+16:off+28]
  if not tokens[1]:assert b[281:293]==b[212:224]
  if link!=0:counts['second_negative_severity_wrap']+=struct.unpack_from('<i',b,336)[0]<0
 audit=json.loads((ROOT/'research/experiments/action-pair-risk-audit.json').read_text());assert set(sites)==set(audit['rng_sites']) and all(counts[f'draws_{n}'] for n in range(4,13)) and precision_sensitive
 assert all(counts['link_'+str(link)]==6144 for link in range(4))
 assert all(counts[x] for x in ['both_updates','shared_second_cache_reuse_after_update','cross_attribute_branch_disagreement','zero_bounds','index_wraps','second_injury_zero','second_severity_doubled','second_negative_severity_wrap'])
 a=selected['any'];u=selected['second_update'];act=selected['second_active'];h=selected['second_hint'];sh=selected['shared'];ab=selected['absent'];d=selected['max_draws'];z,zo=selected['zero']
 tests=[('second_severity',act+336),('second_kind',act+344),('second_factor',h+352),('second_token',act+360),('second_hint',h+368),('second_lookup_calls',act+376),('second_class_calls',act+384),('second_hint_calls',h+392),('second_copy_calls',u+400),('second_elapsed',u+408),('second_row_date',u+169),('second_row_word8',u+177),('second_row_wordA',u+179),('final_scratch',u+240),('final_scratch_aux',u+244),('first_seam_severity',a+257),('first_seam_factor',a+273),('first_seam_rng',d+281),('first_seam_scratch',sh+293),('first_seam_row',sh+301),('shared_final_first_row',sh+75),('shared_final_second_row',sh+169),('shared_second_copy_forbidden',sh+400),('absent_second_lookup_forbidden',ab+376),('absent_link_changed',ab+8),('final_crt',d+212),('final_index',d+216),('final_bias',d+220),('draw_count',d+412),('zero_result',z+zo+12),('zero_state',z+zo+28)]
 tests += [(f'trace_{name}',d+416+off) for name,off in [('site',0),('depth',4),('bound',8),('result',12),('before_crt',16),('before_index',20),('before_bias',24),('after_crt',28),('after_index',32),('after_bias',36)]]
 bad=ROOT/'build/action-pair-risk-mutated.bin';mutations={}
 for name,off in tests:
  changed=bytearray(raw);changed[off]^=1;bad.write_bytes(changed);p=subprocess.run([str(checker),str(bad),str(table)],capture_output=True,text=True);assert p.returncode==3,(name,p.stderr);mutations[name]=True
 changed=bytearray(raw);changed[d+416:d+456],changed[d+456:d+496]=raw[d+456:d+496],raw[d+416:d+456];bad.write_bytes(changed)
 p=subprocess.run([str(checker),str(bad),str(table)],capture_output=True,text=True);assert p.returncode==3,p.stderr;mutations['RNG_order_swap']=True
 sources=['src/sim/geometry/action_pair_risk.odin','src/sim/geometry/action_first_risk.odin','src/sim/geometry/action_severity.odin','src/sim/numeric/action_injury_risk.odin','src/sim/numeric/shot_binary.odin','src/sim/numeric/dyadic.odin','src/sim/numeric/recovery_clubless.odin','src/sim/records/recovery_refresh.odin','src/sim/records/injury_class.odin','src/sim/random/stream.odin','tools/check_action_pair_risk/main.odin','tools/choice_audit/action_pair_risk.py','tools/choice_audit/action_first_risk.py','tools/choice_audit/action_severity.py','tools/choice_audit/recovery_refresh.py','tools/penalty_oracle/action_pair_risk.c','tools/penalty_oracle/action_first_risk.c','tools/penalty_oracle/action_severity.c','tools/penalty_oracle/action_pair_risk_relocations.inc','tools/penalty_oracle/action_risk_relocations.inc','tools/penalty_oracle/recovery_relocations.inc','tools/penalty_oracle/choice_relocations.inc','tools/penalty_oracle/main.c','tools/penalty_oracle/run_action_pair_risk.py','research/functions/action-event-selection-static.json','research/functions/injury-class-static.json','research/functions/recovery-refresh-static.json']
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,start='006CFE10',end_exclusive='006D00DB',cases=N,mismatches=0,counts=dict(counts),RNG_events=total,RNG_sites=dict(sites),cross_player_branch_witnesses=witnesses,precision_sensitive_second_f32_triplets=precision_sensitive,precision=[24,53,64],repeat_identical=True,baseline_observed_arena_locals_rng_scratch_first_seam_identical=True,native_ESP_nonvolatile_CW_TOP_SEH_preserved=True,actual_lookup_refresh_classification_hint=True,first_seam_and_second_rng_continuity_verified=True,full_arena_write_footprint_checked=True,no_answers_stubbed=True,mutations_detected=mutations,corpus_sha256=digest(paths[0]),table_sha256=digest(table),class_table_sha256=class_audit['class_table']['sha256'],checker_output=output,sources_sha256={s:digest(ROOT/s) for s in sources},limitations=audit['limitations']+['Private unwind at 006D00DB, before low-field event; no full original return for a present first player.','Alias shapes: same player, shared metadata, or distinct players and distinct metadata IDs; partial object overlap and distinct metadata objects sharing a numeric ID are excluded.','Only initialized locals and bounded write footprints are contractual; scratch flags/registers, full x87 status and temporary extended residues are not compared.'])
 (ROOT/'research/experiments/action-pair-risk-result.json').write_text(json.dumps(report,indent=2)+'\n');paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k not in ('sources_sha256','mutations_detected','checker_output')}),flush=True)
if __name__=='__main__':main()
