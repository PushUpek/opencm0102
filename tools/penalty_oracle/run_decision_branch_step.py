#!/usr/bin/env python3
"""Both real decision edges: normal continuation or first action prefix."""
import json,struct,subprocess,sys
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_decision_execution_prefix import prepare as prepare_prefix
from run_decision_late_step import replace_once
N=52

def prepare():
 prepare_prefix();text=(ROOT/'build/decision_execution_pipeline.inc').read_text()
 text=replace_once(text,'#include "decision_execution_prefix.inc"','#include "decision_execution_prefix.inc"\n#include "decision_normal_step.inc"')
 text=replace_once(text,'late_setup();','late_setup();normal_setup();')
 text=replace_once(text,'late_begin(pass);','late_begin(pass);normal_begin();')
 text=replace_once(text,'exec_verify(pass);','exec_verify(pass);normal_verify(pass);')
 text=replace_once(text,'exec_write(out);','exec_write(out);normal_write(out);')
 text=replace_once(text,'0x33504344,52,768,44','0x34504344,52,768,44')
 (ROOT/'build/decision_branch_pipeline.inc').write_text(text)
 package=ROOT/'build/check_decision_branch_step_sources';package.mkdir(exist_ok=True)
 checker=(ROOT/'tools/check_decision_execution_prefix/main.odin').read_text().replace('os.args[3]!="execute"','os.args[3]!="branch"').replace('0x33504344','0x34504344')
 checker=replace_once(checker,'em:=raw[pos:pos+104];pos+=104','em:=raw[pos:pos+104];pos+=104;nm:=raw[pos:pos+26];pos+=26')
 checker=replace_once(checker,'execution,valid:=g.decision_execution_prefix(config,table[:]);if !valid {fail(k,"domain")}','branched,valid:=g.decision_branch_step(config,table[:]);if !valid {fail(k,"domain")};execution:=branched.previous\n  if u32(branched.normal_called)!=u32le(nm) || u32(branched.normal.role_called)!=u32le(nm[4:]) || u32(branched.normal.numeric_called)!=u32le(nm[8:]) || u32le(nm[12:])!=1 {fail(k,"normal helpers")}\n  if branched.normal.numeric_called {v,ok:=fixed(nm[16:26]);if !ok || v!=branched.normal.numeric_raw {fail(k,"normal raw x87")}}')
 checker=replace_once(checker,'for v,j in late.frame {','final_frame:=late.frame;if branched.normal_called {final_frame=branched.normal.frame}\n  for v,j in final_frame {')
 f=(ROOT/'tools/check_decision_normal_continuation/main.odin').read_text();fixed=f[f.index('fixed :: proc'):f.index('fail :: proc')]
 checker+='\n'+fixed
 (package/'main.odin').write_text(checker);(package/'fixture.odin').write_text((ROOT/'tools/check_choice_caller/full_replay.odin').read_text());return package

def parse(raw):
 assert struct.unpack_from('<4I',raw)==(0x34504344,N,768,44);pos=16;cases=[]
 for k in range(N):
  start=pos;assert struct.unpack_from('<I',raw,start)[0]==k;pos+=32;arena=pos;pos+=1048576;before=pos;pos+=768;result=pos;values=struct.unpack_from('<14I',raw,pos);pos+=56;after=pos;pos+=768+892;world=pos;pos+=17848;late=pos;pos+=32;execution=pos;pos+=104;normal=pos;pos+=26;draws=pos;pos+=values[7]*44
  cases.append(dict(start=start,arena=arena,before=before,result=result,after=after,world=world,late=late,execution=execution,normal=normal,draws=draws,values=values))
 assert pos==len(raw);return cases

def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET;package=prepare();exe=ROOT/'build/decision-branch-step-oracle.exe'
 if '--replay-existing' not in sys.argv:run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Ibuild','-Itools/penalty_oracle','-Wl,--image-base,0x10000000','tools/penalty_oracle/decision_branch_step.c','-o',str(exe)])
 wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];win=lambda p:'Z:'+str(p).replace('/','\\');paths=[ROOT/'build'/f'decision-branch-step-{v}.bin' for v in ['original','repeat']]
 acquisition=ROOT/'research/experiments/decision-branch-step-acquisition.json'
 native_sources=['tools/penalty_oracle/decision_branch_step.c','tools/penalty_oracle/decision_normal_step.inc','tools/penalty_oracle/decision_execution_prefix.inc','tools/penalty_oracle/decision_late_step.inc','tools/penalty_oracle/decision_choice.c','tools/penalty_oracle/choice_caller.c','tools/penalty_oracle/main.c','tools/penalty_oracle/choice_numeric_sites.inc','build/decision_branch_pipeline.inc']+[str(p.relative_to(ROOT)) for p in (ROOT/'tools/penalty_oracle').glob('*relocations.inc')]
 if '--replay-existing' in sys.argv:
  saved=json.loads(acquisition.read_text());assert saved['target_sha256']==TARGET and saved['corpus_sha256']==digest(paths[0]) and saved['oracle_exe_sha256']==digest(exe)
  assert saved['native_source_hashes']=={p:digest(ROOT/p) for p in native_sources}
 else:
  for path in paths:run(wine+[str(exe),win(ROOT/'game/cm0102.exe'),win(path)])
  assert paths[0].read_bytes()==paths[1].read_bytes()
  acquisition.write_text(json.dumps(dict(target_sha256=TARGET,corpus_sha256=digest(paths[0]),oracle_exe_sha256=digest(exe),native_source_hashes={p:digest(ROOT/p) for p in native_sources},repeat_identical=True,baseline_observed_identical=True),indent=2)+'\n')
 raw=paths[0].read_bytes();cases=parse(raw)
 run([ODIN,'build',str(package),'-o:none','-out:build/check_decision_branch_step']);checker=ROOT/'build/check_decision_branch_step';table=ROOT/'build/random-table.bin';output,_=run([str(checker),str(paths[0]),str(table),'branch']);print(output,flush=True)
 counts=dict(normal=0,role_calls=0,numeric_calls=0,action_prefix=0);masks={};sites={};normal_case=numeric_case=early_case=None
 for c in cases:
  m=struct.unpack_from('<4I',raw,c['normal']);e=struct.unpack_from('<12I',raw,c['execution']);counts['normal']+=m[0];counts['role_calls']+=m[1];counts['numeric_calls']+=m[2];counts['action_prefix']+=e[0];assert m[0]+e[0]==1
  if m[0]:
   key=f'{struct.unpack_from("<I",raw,c["late"]+24)[0]:08X}';masks[key]=masks.get(key,0)+1
   if normal_case is None:normal_case=c
  if m[2] and numeric_case is None:numeric_case=c
  if e[0] and early_case is None:early_case=c
  for j in range(c['values'][7]):site=struct.unpack_from('<I',raw,c['draws']+j*44)[0];sites[f'{site:08X}']=sites.get(f'{site:08X}',0)+1
 assert all(counts.values()) and all(masks.get(s) for s in ['000000FF','FFFFFFFF']) and all(x is not None for x in [normal_case,numeric_case,early_case])
 a=normal_case;n=numeric_case;e=early_case
 tests=[('normal_called',a['normal']),('role_called',n['normal']+4),('numeric_called',n['normal']+8),('numeric_raw',n['normal']+16),('frame44',a['after']+0x44),('frame14',n['after']+0x14),('frame10',n['after']+0x10),('EBX_mask',a['late']+24),('late_EBX',a['late']+20),('action_prefix_call',e['execution']),('prefix_stack',e['execution']+8),('counter',e['execution']+36),('RNG_final',n['result']+16)]
 bad=ROOT/'build/decision-branch-step-mutated.bin';bad.write_bytes(raw);mutations={}
 for name,off in tests:
  with bad.open('r+b') as f:f.seek(off);f.write(bytes([raw[off]^1]))
  p=subprocess.run([str(checker),str(bad),str(table),'branch'],capture_output=True,text=True)
  with bad.open('r+b') as f:f.seek(off);f.write(raw[off:off+1])
  assert p.returncode==3,(name,p.stdout,p.stderr);mutations[name]=True
 sources=['tools/penalty_oracle/decision_branch_step.c','tools/penalty_oracle/decision_normal_step.inc','tools/penalty_oracle/decision_execution_prefix.inc','tools/penalty_oracle/decision_late_step.inc','tools/penalty_oracle/decision_choice.c','tools/penalty_oracle/choice_caller.c','tools/penalty_oracle/main.c','tools/penalty_oracle/choice_numeric_sites.inc','tools/penalty_oracle/run_decision_branch_step.py','tools/penalty_oracle/run_decision_execution_prefix.py','tools/penalty_oracle/run_decision_late_step.py','tools/check_decision_execution_prefix/main.odin','tools/check_decision_normal_continuation/main.odin','tools/check_choice_caller/full_replay.odin']
 sources += [str(p.relative_to(ROOT)) for folder in ['geometry','numeric','random','records'] for p in (ROOT/'src/sim'/folder).glob('*.odin')];sources += [str(p.relative_to(ROOT)) for p in (ROOT/'tools/penalty_oracle').glob('*relocations.inc')]
 report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,start='007110BB',exits=['00711B1A','0070ED1F'],cases=N,counts=counts,normal_ebx_masks=masks,RNG_events=sum(sites.values()),RNG_sites=sites,mismatches=0,baseline_observed_identical=True,repeat_identical=True,scratch_perturbation_cases=N,physical_stack_contract_checked=True,normal_rng_calls=0,checker_optimization='none',mutations_detected=mutations,checker_output=output,corpus_sha256=digest(paths[0]),table_sha256=digest(table),sources_sha256={p:digest(ROOT/p) for p in sources},generated_sha256={str(p.relative_to(ROOT)):digest(p) for p in [ROOT/'build/decision_branch_pipeline.inc',package/'main.odin',package/'fixture.odin']},limitations=['52 constructed original entries and both prior EBX masks; not live or a full match.','Early action stopped at prefix ED1F, unwound to parent stop before source+198 store; remaining action helpers and list destruction outside boundary.','Normal continuation stops before TEST EBP at 00711B1A.','Standalone 24576-case normal corpus supplies broader numeric/NaN/role coverage; integrated fixture selection is intentionally smaller.'])
 (ROOT/'research/experiments/decision-branch-step-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:v for k,v in report.items() if k not in ['sources_sha256','generated_sha256','checker_output']}))
 paths[1].unlink(missing_ok=True);bad.unlink()
if __name__=='__main__':main()
