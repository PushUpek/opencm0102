#!/usr/bin/env python3
"""Actual 006CFE10 prefix/empty return and 0062EC00 against independent Odin."""
import hashlib,json,struct,subprocess
from collections import Counter
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
BASE=16+3328+1024*8;N=24576;ROW=484
def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 run(['python3','tools/choice_audit/action_severity.py'])
 exe=ROOT/'build/action_severity_oracle.exe'
 run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wno-unused-function','-Wl,--image-base,0x10000000','tools/penalty_oracle/action_severity.c','-o',str(exe)])
 paths=[ROOT/'build'/f'action-severity-{v}.bin' for v in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
 for path in paths:
  run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(exe),win(ROOT/'game/cm0102.exe'),win(path)]);print(f'acquired {path.name}',flush=True)
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==BASE+N*ROW
 audit=json.loads((ROOT/'research/experiments/action-severity-audit.json').read_text());assert hashlib.sha256(raw[16:16+3328]).hexdigest()==audit['class_table']['sha256']
 run([ODIN,'build','tools/check_action_severity','-o:none','-out:build/check_action_severity']);checker=ROOT/'build/check_action_severity';table=ROOT/'build/random-table.bin'
 assert digest(table)=='e5e9bb21dfc27395f936a62d5dc2f3977b83f764a4d399fd8bbe0c8547a9e7c0'
 output,_=run([str(checker),str(paths[0]),str(table)]);print(output,flush=True)
 counts=Counter();sites=Counter();selected={};total=0
 for k in range(N):
  at=BASE+k*ROW;b=raw[at:at+ROW];n=struct.unpack_from('<I',b,80)[0];full=struct.unpack_from('<I',b,8)[0];counts['full_empty_returns']+=full;counts['prefix_stops']+=not full;counts['draws_'+str(n)]+=1;total+=n
  selected.setdefault('full' if full else 'prefix',at)
  if n==10:selected.setdefault('both_rerolls',at)
  for j in range(n):
   off=84+j*40;site,depth,bound,result=struct.unpack_from('<IIii',b,off);assert depth==0;sites[f'{site:08X}']+=1
   if bound==0:
    assert b[off+16:off+28]==b[off+28:off+40] and result==0;counts['zero_bounds']+=1;selected.setdefault('zero',(at,off))
   counts['index_wraps']+=struct.unpack_from('<I',b,off+20)[0]==50999 and struct.unpack_from('<I',b,off+32)[0]==0
  if k%3:
   prev=raw[at-ROW:at];assert b[44:]==prev[44:],'precision-sensitive integer prefix'
 assert set(sites)==set(audit['rng_sites']) and all(counts[f'draws_{n}'] for n in [4,5,6,7,8,10]) and counts['zero_bounds'] and counts['index_wraps']
 a=selected['prefix'];f=selected['full'];d=selected['both_rerolls'];z,zo=selected['zero']
 tests=[('severity_first',a+56),('severity_second',a+60),('injury_kind_first',a+64),('injury_kind_second',a+68),('factor_first',a+72),('factor_second',a+76),('RNG_final_crt',d+44),('RNG_final_index',d+48),('RNG_final_bias',d+52),('draw_count',d+80),('full_empty_player',f+12),('zero_bound_result',z+zo+12),('zero_bound_state',z+zo+28),('class_signed_index',16+3328+128*8),('class_result',16+3328+128*8+4),('class_raw_table',16+128*13)]
 tests += [(f'trace_{name}',d+84+off) for name,off in [('site',0),('depth',4),('bound',8),('result',12),('before_crt',16),('before_index',20),('before_bias',24),('after_crt',28),('after_index',32),('after_bias',36)]]
 bad=ROOT/'build/action-severity-mutated.bin';mutations={}
 for name,off in tests:
  changed=bytearray(raw);changed[off]^=1;bad.write_bytes(changed);p=subprocess.run([str(checker),str(bad),str(table)],capture_output=True,text=True);assert p.returncode==3,(name,p.stderr);mutations[name]=True
 changed=bytearray(raw);changed[d+84:d+124],changed[d+124:d+164]=raw[d+124:d+164],raw[d+84:d+124];bad.write_bytes(changed)
 p=subprocess.run([str(checker),str(bad),str(table)],capture_output=True,text=True);assert p.returncode==3,p.stderr;mutations['RNG_order_swap']=True
 sources=['src/sim/geometry/action_severity.odin','src/sim/records/injury_class.odin','src/sim/random/stream.odin','src/sim/numeric/dyadic.odin','tools/check_action_severity/main.odin','tools/choice_audit/action_severity.py','tools/penalty_oracle/action_severity.c','tools/penalty_oracle/main.c','tools/penalty_oracle/choice_relocations.inc','tools/penalty_oracle/run_action_severity.py','research/functions/action-event-selection-static.json','research/functions/injury-class-static.json']
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,cases=N,classification_cases=1024,mismatches=0,counts=dict(counts),RNG_events=total,RNG_sites=dict(sites),precision=[24,53,64],precision_triplets_identical=True,repeat_identical=True,baseline_observed_rng_identical=True,prefix_baseline_observed_locals_identical=True,native_ABI_CW_TOP_preserved=True,null_path_original_RET20=True,match_pointer_is_invalid_unread_value=1,prefix_nonnull_player_pointers_are_unread_poison=True,class_all_signed_bytes_and_upper_argument_variants=True,mutations_detected=mutations,corpus_sha256=digest(paths[0]),table_sha256=digest(table),class_table_sha256=audit['class_table']['sha256'],checker_output=output,sources_sha256={s:digest(ROOT/s) for s in sources},limitations=audit['limitations']+['Prefix stops at private unwind at 006CFEAC, before player lookup; only both-null cases execute full original function return.','Only initialized stack locals are compared; arbitrary scratch registers/flags, x87 status bits and complete stack bytes are not contractual.'])
 (ROOT/'research/experiments/action-severity-result.json').write_text(json.dumps(report,indent=2)+'\n');paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k not in ('sources_sha256','mutations_detected','checker_output')}),flush=True)
if __name__=='__main__':main()
