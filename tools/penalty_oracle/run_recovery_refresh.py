#!/usr/bin/env python3
"""Whole original refresh + lazy lookup, bounded cold domain, no fake answers."""
import json,struct,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
N=24576;ROW=232
def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 run(['python3','tools/choice_audit/recovery_refresh.py'])
 exe=ROOT/'build/recovery_refresh_oracle.exe'
 run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wno-unused-function','-Wl,--image-base,0x10000000','tools/penalty_oracle/recovery_refresh.c','-o',str(exe)])
 run([ODIN,'build','tools/check_recovery_refresh','-o:none','-out:build/check_recovery_refresh'])
 checker=ROOT/'build/check_recovery_refresh';win=lambda p:'Z:'+str(p).replace('/','\\')
 results={};selected={};corpora={};temporary=[]
 for kind in ['refresh','lookup']:
  paths=[ROOT/'build'/f'recovery-{kind}-{label}.bin' for label in ['original','repeat']]
  for path in paths:
   run([WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(exe),win(ROOT/'game/cm0102.exe'),win(path),kind])
   print(f'acquired {path.name}',flush=True)
  raw=paths[0].read_bytes();assert raw==paths[1].read_bytes();temporary.append(paths[1]);corpora[kind]=raw
  output,_=run([str(checker),str(paths[0])]);print(output,flush=True)
  counts=dict(updates=0,cache_hits=0,no_info=0,id_out_of_range=0,null_record=0,index_normalized=0,non_null_results=0,cached_index_above_limit=0,cached_index_equal_limit=0,hint_zero=0,hint_positive=0,word8_changes=0,worda_changes=0)
  controls=set();limits=set();elapsed_values=set();hint_values=set()
  for k in range(N):
   start=12+k*ROW;b=raw[start:start+ROW];pc,scenario,ability=struct.unpack_from('<3I',b,4);elapsed,updated,limit,token,hint=struct.unpack_from('<5I',b,212)
   controls.add((pc,scenario,ability));limits.add(limit);elapsed_values.add(elapsed);hint_values.add(hint)
   counts['updates']+=updated;counts['cache_hits']+=scenario==1;counts['no_info']+=scenario==2;counts['id_out_of_range']+=scenario==3 or (kind=='lookup' and scenario==4);counts['null_record']+=kind=='refresh' and scenario==4
   normalized=b[140:144]!=b[171:175];counts['index_normalized']+=normalized;counts['non_null_results']+=token!=0
   if token and scenario==1:
    index=token-1;counts['cached_index_above_limit']+=index>limit;counts['cached_index_equal_limit']+=index==limit
   counts['hint_zero']+=hint==0;counts['hint_positive']+=hint!=0
   counts['word8_changes']+=b[134:136]!=b[165:167];counts['worda_changes']+=b[136:138]!=b[167:169]
   if updated:selected.setdefault(kind+'_update',start)
   if normalized:selected.setdefault(kind+'_index',start)
   if token:selected.setdefault(kind+'_token',start)
   if hint:selected.setdefault(kind+'_hint',start)
  assert len(controls)==3*8*256 and limits==set(range(9)) and counts['updates'] and counts['index_normalized'] and counts['word8_changes'] and counts['worda_changes']
  if kind=='lookup':assert counts['non_null_results'] and counts['cached_index_above_limit'] and counts['cached_index_equal_limit']
  results[kind]=dict(cases=N,mismatches=0,counts=counts,distinct_elapsed=len(elapsed_values),elapsed_min=min(elapsed_values),elapsed_max=max(elapsed_values),hint_values=sorted(hint_values),repeat_identical=True,baseline_observed_identical=True,checker_output=output,corpus_sha256=digest(paths[0]))
 mutations={};bad=ROOT/'build/recovery-mutated.bin';temporary.append(bad)
 tests=[]
 for kind in ['refresh','lookup']:
  u=selected[kind+'_update'];ix=selected[kind+'_index'];h=selected[kind+'_hint']
  tests.extend((kind,name,off) for name,off in [('row_date',u+157),('word8',u+165),('worda',u+167),('preserved_row',u+175),('date_scratch',u+204),('scratch_aux',u+208),('elapsed',u+212),('updated',u+216),('normalized_index',ix+171),('hint',h+228)])
 tests.append(('lookup','returned_row',selected['lookup_token']+224))
 for kind,name,off in tests:
  changed=bytearray(corpora[kind]);changed[off]^=1;bad.write_bytes(changed)
  p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);assert p.returncode==3,(kind,name,p.stderr);mutations[kind+'_'+name]=True
 sources=['src/sim/records/recovery_refresh.odin','src/sim/numeric/recovery_clubless.odin','src/sim/numeric/shot_binary.odin','tools/check_recovery_refresh/main.odin','tools/choice_audit/recovery_refresh.py','tools/penalty_oracle/recovery_refresh.c','tools/penalty_oracle/recovery_relocations.inc','tools/penalty_oracle/run_recovery_refresh.py','tools/penalty_oracle/main.c','research/functions/recovery-refresh-static.json']
 report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,cases=2*N,mismatches=0,precision=[24,53,64],results=results,RNG_events=0,unexpected_RNG_is_fatal=True,native_original_whole_functions=['0062C680','0062ED70','0062ECE0','0054CC30','00417C10','00945640'],native_abi_stack_nonvolatile_cw_top_seh_preserved=True,native_table_guards_and_reachable_globals_checked=True,mutations_detected=mutations,sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Initialized statics only; no initial atexit registration.','Cold refresh: null clubs +24/+39 and injury index -1 after original normalization; active injury/club RNG paths rejected.','Dates day 0..365, year 1800..2200, encoded absolute gap <=4096. Numeric inputs raw signed words/bytes.','Lookup null-record diagnostic and negative ids excluded. Returned tokens refer to valid allocated 48-byte rows.','No full 006CFE10, full action integration or live.'])
 (ROOT/'research/experiments/recovery-refresh-result.json').write_text(json.dumps(report,indent=2)+'\n')
 for path in temporary:path.unlink()
 print(json.dumps({k:v for k,v in report.items() if k not in ('sources_sha256','results')}),flush=True)
if __name__=='__main__':main()
