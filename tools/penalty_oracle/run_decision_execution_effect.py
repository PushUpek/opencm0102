#!/usr/bin/env python3
"""Fingerprint-generated continuous original decision -> action-prefix oracle."""
import json,struct,subprocess,sys
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_decision_late_step import prepare as prepare_late,replace_once
N=52

def prepare():
 prepare_late();text=(ROOT/'build/decision_late_pipeline.inc').read_text()
 text=replace_once(text,'#include "decision_late_step.inc"','#include "decision_execution_effect.inc"')
 text=replace_once(text,'0x32504344,576,768,44','0x43504344,52,768,44')
 text=replace_once(text,'for(unsigned k=0;k<576;k++){','unsigned emitted=0;for(unsigned k=0;k<576;k++){if(!(k==15||k==86||k==480||k==489||(k>=432&&k<480)))continue;')
 text=replace_once(text,'if(cw!=modes[pc]','exec_verify(pass);\n   if(cw!=modes[pc]')
 text=replace_once(text,'if(memcmp(input,arena,1048576))die("pipeline unexpected arena write");','unsigned char saved_counters[2];memcpy(saved_counters,input+0x8d46,2);memcpy(input+0x8d46,arena+0x8d46,2);\n if(memcmp(input,arena,1048576))die("pipeline unexpected arena write");\n memcpy(input+0x8d46,saved_counters,2);')
 text=replace_once(text,'if(memcmp(input,arena,1048576))die("pipeline unexpected arena write");','unsigned effect_offset=exec_tail_player?exec_tail_player-(uint32_t)arena+0x4d:0;uint32_t effect_before=0;if(effect_offset){effect_before=get32(input+effect_offset);put32(input+effect_offset,get32(arena+effect_offset));}if(memcmp(input,arena,1048576))die("pipeline unexpected arena write");if(effect_offset)put32(input+effect_offset,effect_before);')
 text=replace_once(text,'uint32_t row[]={k,id,','uint32_t row[]={emitted++,id,')
 text=replace_once(text,'fwrite(late_metadata,4,8,out);','fwrite(late_metadata,4,8,out);exec_write(out);')
 (ROOT/'build/decision_execution_effect_pipeline.inc').write_text(text)
 package=ROOT/'build/check_decision_execution_effect_sources';package.mkdir(exist_ok=True)
 (package/'main.odin').write_text((ROOT/'tools/check_decision_execution_effect/main.odin').read_text())
 (package/'fixture.odin').write_text((ROOT/'tools/check_choice_caller/full_replay.odin').read_text())
 return package

def parse(raw):
 assert struct.unpack_from('<4I',raw)==(0x43504344,N,768,44);pos=16;cases=[]
 for k in range(N):
  start=pos;assert struct.unpack_from('<I',raw,start)[0]==k;pos+=32;arena=pos;pos+=1048576;before=pos;pos+=768;result=pos;values=struct.unpack_from('<14I',raw,pos);pos+=56+768+892;world=pos;pos+=17848;late=pos;pos+=32;execution=pos;pos+=220;draws=pos;pos+=values[7]*44
  cases.append(dict(start=start,arena=arena,before=before,result=result,world=world,late=late,execution=execution,draws=draws,values=values))
 assert pos==len(raw);return cases

def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET;package=prepare();exe=ROOT/'build/decision-execution-effect-oracle.exe'
 if '--replay-existing' not in sys.argv:run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Ibuild','-Itools/penalty_oracle','-Wl,--image-base,0x10000000','tools/penalty_oracle/decision_execution_effect.c','-o',str(exe)])
 wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];win=lambda p:'Z:'+str(p).replace('/','\\')
 paths=[ROOT/'build'/f'decision-execution-effect-{v}.bin' for v in ['original','repeat']]
 acquisition=ROOT/'research/experiments/decision-execution-effect-acquisition.json'
 native_sources=['tools/penalty_oracle/action_selection_effect_relocations.inc','tools/penalty_oracle/decision_execution_effect.c','tools/penalty_oracle/decision_execution_effect.inc','tools/penalty_oracle/decision_late_step.inc','tools/penalty_oracle/decision_choice.c','tools/penalty_oracle/choice_caller.c','tools/penalty_oracle/main.c','tools/penalty_oracle/choice_numeric_sites.inc','build/decision_execution_effect_pipeline.inc']+[str(p.relative_to(ROOT)) for p in (ROOT/'tools/penalty_oracle').glob('*relocations.inc')]
 if '--replay-existing' in sys.argv:
  saved=json.loads(acquisition.read_text());assert saved['target_sha256']==TARGET and saved['corpus_sha256']==digest(paths[0]) and saved['oracle_exe_sha256']==digest(exe)
  assert saved['native_source_hashes']=={p:digest(ROOT/p) for p in native_sources}
 else:
  for path in paths:run(wine+[str(exe),win(ROOT/'game/cm0102.exe'),win(path)])
  assert paths[0].read_bytes()==paths[1].read_bytes()
  acquisition.write_text(json.dumps(dict(target_sha256=TARGET,corpus_sha256=digest(paths[0]),oracle_exe_sha256=digest(exe),native_source_hashes={p:digest(ROOT/p) for p in native_sources},baseline_observed_identical=True,repeat_identical=True),indent=2)+'\n')
 raw=paths[0].read_bytes();cases=parse(raw)
 run([ODIN,'build',str(package),'-o:none','-extra-linker-flags:-Wl,-stack_size,0x4000000','-out:build/check_decision_execution_effect']);checker=ROOT/'build/check_decision_execution_effect';table=ROOT/'build/random-table.bin';output,_=run([str(checker),str(paths[0]),str(table),'execute']);print(output,flush=True)
 sites={};entered=continuations=side_calls=wraps=0;active=None;new_draw=None
 for c in cases:
  m=struct.unpack_from('<12I',raw,c['execution']);entered+=m[0];continuations+=m[1];side_calls+=m[8]
  if m[0]:
   if active is None:active=c
   wraps+=1 if m[9]!=65535 else 0
  for j in range(c['values'][7]):
   off=c['draws']+j*44;site=struct.unpack_from('<I',raw,off)[0];sites[f'{site:08X}']=sites.get(f'{site:08X}',0)+1
   if site==0x70ecb8 and new_draw is None:new_draw=off
 assert active and new_draw and entered==continuations==side_calls==wraps and entered>0
 m=active['execution'];tests=[('action_called',m),('prefix_exit',m+4),('prefix_stack',m+8),('argument',m+12),('EBX',m+16),('EBP',m+20),('EDI',m+24),('ESI',m+28),('side_helper',m+32),('counter',m+36),('entry_EBX_high',m+42),('local_frame',m+48+0x20),('target_output',m+48+0x2c),('factor',m+104),('factor_distance',m+108),('factor_hit',m+112),('factor_helpers',m+116),('gate_base',m+120),('gate_threshold',m+124),('gate_bound',m+128),('gate_result',m+132),('gate_accepted',m+136),('variant',m+140),('commands',m+144),('cover_value',m+148),('ahead_count',m+152),('common_cached',m+156),('flag_byte',m+160),('flag_called',m+164),('wide_calls',m+168),('deep_calls',m+172),('score_called',m+176),('score_value',m+180),('score_command',m+184),('score_factor',m+188),('winner_player',m+192),('winner_score',m+196),('winner_command',m+200),('winner_out1',m+204),('winner_out2',m+208),('winner_hit',m+212),('selection_effect',m+216),('new_RNG_site',new_draw),('new_RNG_bound',new_draw+12),('new_RNG_result',new_draw+16),('new_RNG_before',new_draw+20),('new_RNG_after',new_draw+32)]
 for site in [0x70ed3c,0x70ed55,0x6c8a66,0x6c8a7c,0x6c8dc6,0x6c8dec,0x6c9569,0x6c96bc,0x70d789,0x70d79c,0x70d89f,0x6c97ad]:
  offset=next(c['draws']+j*44 for c in cases for j in range(c['values'][7]) if struct.unpack_from('<I',raw,c['draws']+j*44)[0]==site)
  for suffix,field in [('site',0),('bound',12),('result',16),('before',20),('after',32)]:tests.append((f'{site:08x}_{suffix}',offset+field))
 bad=ROOT/'build/decision-execution-effect-mutated.bin';bad.write_bytes(raw);mutations={}
 for name,off in tests:
  with bad.open('r+b') as f:f.seek(off);f.write(bytes([raw[off]^1]))
  p=subprocess.run([str(checker),str(bad),str(table),'execute'],capture_output=True,text=True)
  with bad.open('r+b') as f:f.seek(off);f.write(raw[off:off+1])
  assert p.returncode==3,(name,p.stdout,p.stderr);mutations[name]=True
 sources=['tools/penalty_oracle/run_decision_execution_effect.py','tools/penalty_oracle/decision_execution_effect.inc','tools/penalty_oracle/decision_execution_effect.c','tools/penalty_oracle/run_decision_late_step.py','tools/penalty_oracle/decision_late_step.inc','tools/penalty_oracle/decision_choice.c','tools/penalty_oracle/choice_caller.c','tools/penalty_oracle/main.c','tools/penalty_oracle/choice_numeric_sites.inc','tools/check_decision_choice/main.odin','tools/check_decision_execution_effect/main.odin','tools/check_choice_caller/full_replay.odin']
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
 report=dict(winner_cases=winner_cases,common_counts=common_counts,gate_counts=gate_counts,date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,start='007110BB',exits=['00711A87','006C98AB'],unwind_observer='0070ED8E',factor_calls=sum(struct.unpack_from('<I',raw,c['execution']+112)[0]for c in cases),cases=N,action_prefix_calls=entered,prefix_continuations=continuations,side_helper_calls=side_calls,counter_wraps=wraps,RNG_sites=sites,RNG_events=sum(sites.values()),mismatches=0,baseline_observed_identical=True,repeat_identical=True,scratch_perturbation_cases=N,physical_stack_contract_checked=True,missing_record_rejected=True,checker_optimization='none',mutations_detected=mutations,checker_output=output,corpus_sha256=digest(paths[0]),table_sha256=digest(table),sources_sha256={p:digest(ROOT/p) for p in sources},generated_sha256={str(p.relative_to(ROOT)):digest(p) for p in [ROOT/'build/decision_execution_effect_pipeline.inc',package/'main.odin',package/'fixture.odin']},limitations=['Actual original caller reaches prefix through original 007139CB/007139CD; after prefix stop its epilogue unwinds to an instrumented parent stop at 007139D2.','Original first candidate passes selector, role helper and admission RNG; accepted path performs RNG(4) and executes006CB780 and common source-side scan, executes flags, base score, classification and actual0070D690, returns the selected candidate through original iterator to0070ED8E. Actual post-selection006F56C0 executes and writes only winner+4D;006CFE10 and remaining action/source+198=0x10 store are not executed; normal dispatcher continuation beyond 00711A87 also outside boundary.','52 constructed entries from earlier fixture families; isolated original execution, not live or full match.','Rejected action source and nested/negative RNG covered by separate12288-case action-random oracle; continuous selected entries use current source.'])
 (ROOT/'research/experiments/decision-execution-effect-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:v for k,v in report.items() if k not in ['sources_sha256','generated_sha256','checker_output']}))
 paths[1].unlink(missing_ok=True);bad.unlink()
if __name__=='__main__':main()
