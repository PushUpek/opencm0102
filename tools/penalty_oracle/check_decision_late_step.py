#!/usr/bin/env python3
"""Verify a fingerprinted native acquisition, run current Odin and mutations."""
import json,re,struct,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,ODIN,digest,run
from run_decision_late_step import parse,prepare

def main():
 acquisition=ROOT/'research/experiments/decision-late-step-acquisition.json';captured=json.loads(acquisition.read_text())
 assert captured['target_sha256']==TARGET==digest(ROOT/'game/cm0102.exe')
 assert digest(ROOT/'build/decision-late-step-oracle.exe')==captured['oracle_exe_sha256']
 # Capture provenance concerns native sources, not the current Odin checker.
 for p,sha in captured['sources_sha256'].items():
  if p.endswith(('.c','.inc')):assert digest(ROOT/p)==sha,p
 prepare();assert digest(ROOT/'build/decision_late_pipeline.inc')==captured['generated_pipeline_sha256']
 original=ROOT/'build/decision-late-step-original.bin';repeat=ROOT/'build/decision-late-step-repeat.bin';assert digest(original)==captured['corpus_sha256'] and digest(original)==digest(repeat)
 raw=original.read_bytes();cases=parse(raw);table=ROOT/'build/random-table.bin'
 assert digest(table)=='e5e9bb21dfc27395f936a62d5dc2f3977b83f764a4d399fd8bbe0c8547a9e7c0'
 run(['python3','tools/choice_audit/decision_late_gate.py']);run(['python3','tools/choice_audit/decision_late_join.py'])
 package=ROOT/'build/check_decision_late_step_sources';package.mkdir(exist_ok=True)
 (package/'main.odin').write_text((ROOT/'tools/check_decision_choice/main.odin').read_text());(package/'fixture.odin').write_text((ROOT/'tools/check_choice_caller/full_replay.odin').read_text())
 run([ODIN,'build',str(package),'-out:build/check_decision_late_step']);checker=ROOT/'build/check_decision_late_step';args=[str(checker),str(original),str(table),'late'];output,_=run(args);print(output,flush=True)
 stats={name:int(value) for name,value in re.findall(r'(adjusted|contexts|early)=(\d+)',output.splitlines()[0])};assert all(stats.values())
 normal=next(c for c in cases if c['values'][13] and c['values'][7]);appended=next(c for c in cases if c['values'][12]);early=next(c for c in cases if c['late'][0]==0x7139cb);context=next(c for c in cases if c['late'][4]);adjusted=next(c for c in cases if c['late'][4] and raw[c['after']+0x5f]==1 and raw[c['before']+0x5f]!=1);known=next(c for c in cases if c['late'][6]==0xffffffff);skipped=next(c for c in cases if c['late'][6]==255)
 late_draw=next(c['draws']+j*44 for c in cases for j in range(c['values'][7]) if struct.unpack_from('<I',raw,c['draws']+j*44)[0]==0x7119b5)
 tests=[('player_word',normal['result']),('BL',normal['result']+8),('cached_identity',normal['result']+12),('RNG_final',normal['result']+16),('frame_score',normal['after']+0x28),('choice_pointer',normal['after']+0x58),('choice_action',normal['after']+0x8c),('choice_site',normal['result']+52),('list_payload',appended['payload']+0x2b),('prefix_RNG_bound',normal['draws']+12),('prefix_RNG_result',normal['draws']+16),('pressure_input',appended['arena']+0x4796+0x107),('late_exit',early['metadata']),('late_stack_delta',early['metadata']+4),('late_pushed_argument',early['metadata']+8),('fixture_call',context['metadata']+12),('context_call',context['metadata']+16),('late_EBX_low',known['metadata']+20),('late_EBX_high_known',known['metadata']+23),('late_EBX_mask',known['metadata']+24),('register_probe',known['metadata']+28),('late_frame14',adjusted['after']+0x14),('late_frame5f',adjusted['after']+0x5f),('context4a',context['after']+0x4a),('context6f',context['after']+0x6f),('late_RNG_site',late_draw),('late_RNG_bound',late_draw+12),('late_RNG_result',late_draw+16),('late_RNG_before',late_draw+20),('late_RNG_after',late_draw+32)]
 # Persistent writes from the shot/margin prefix remain part of the new result.
 shot=next(c for c in cases if any(struct.unpack_from('<I',raw,c['draws']+44*j)[0]==0x700d30 for j in range(c['values'][7])))
 subject=(struct.unpack_from('<I',raw,shot['arena']+0xf582)[0]-0x20004796)//446
 tests.extend([('shot_word39',shot['world']+subject*446+0x39),('keeper_cache',shot['world']+17840)])
 margin=next(c for c in cases if any(struct.unpack_from('<I',raw,c['draws']+44*j)[0]==0x711714 for j in range(c['values'][7])))
 subject=(struct.unpack_from('<I',raw,margin['arena']+0xf582)[0]-0x20004796)//446;tests.append(('margin_source100',margin['world']+subject*446+0x100))
 power=next(c for c in cases if any(struct.unpack_from('<I',raw,c['draws']+44*j)[0]==0x7117bf for j in range(c['values'][7])));overlap=next(c for c in cases if any(struct.unpack_from('<I',raw,c['draws']+44*j)[0]==0x711896 for j in range(c['values'][7])))
 tests.extend([('power_double',power['after']+0x9c),('overlap_flag',overlap['after']+0x4c)])
 bad=ROOT/'build/decision-late-step-mutated.bin';bad.write_bytes(raw);mutations={}
 for name,offset in tests:
  with bad.open('r+b') as f:f.seek(offset);f.write(bytes([raw[offset]^1]))
  try:
   p=subprocess.run([str(checker),str(bad),str(table),'late'],capture_output=True,text=True);assert p.returncode==3,(name,p.stdout,p.stderr);mutations[name]=True
  finally:
   with bad.open('r+b') as f:f.seek(offset);f.write(raw[offset:offset+1])
 # Zero a required pointer: the adapter must reject missing data, not use zero defaults.
 generated=next(c for c in cases if c['row'][1] in (164,165) and c['late'][3]);missing={}
 for name,offset in [('calendar',generated['arena']+0x18000),('source_record',context['arena']+(struct.unpack_from('<I',raw,context['arena']+0xf582)[0]-0x20000000)+0x69)]:
  with bad.open('r+b') as f:f.seek(offset);f.write(b'\0'*4)
  try:
   p=subprocess.run([str(checker),str(bad),str(table),'late'],capture_output=True,text=True);assert p.returncode==3,(name,p.stdout,p.stderr);missing[name]=True
  finally:
   with bad.open('r+b') as f:f.seek(offset);f.write(raw[offset:offset+4])
 with bad.open('r+b') as f:f.truncate(len(raw)-1)
 p=subprocess.run([str(checker),str(bad),str(table),'late'],capture_output=True,text=True);assert p.returncode in (2,3);missing['truncated_trace']=True
 # Deliberately undefined high EBX on a skipped path is outside the contract.
 bad.write_bytes(raw);offset=skipped['metadata']+23
 with bad.open('r+b') as f:f.seek(offset);f.write(bytes([raw[offset]^1]))
 p=subprocess.run([str(checker),str(bad),str(table),'late'],capture_output=True,text=True);assert p.returncode==0,(p.stdout,p.stderr)
 coverage={'helper_sides':{},'helper_calls_with_competition':0,'early_sides':{},'calendar_blocked_calls':0,'clock_draws':0,'new_draws':0}
 for c in cases:
  a=c['arena'];subject=struct.unpack_from('<I',raw,a+0xf582)[0]-0x20000000;side=raw[a+subject+0x27];meta=struct.unpack_from('<I',raw,a+0x4792)[0]-0x20000000
  if c['late'][3]:
   coverage['helper_sides'][str(side)]=coverage['helper_sides'].get(str(side),0)+1;club=struct.unpack_from('<I',raw,a+meta+0x1c+side*4)[0]-0x20000000
   if struct.unpack_from('<I',raw,a+club+0xcf)[0]:
    coverage['helper_calls_with_competition']+=1
    calendar=struct.unpack_from('<I',raw,a+0x18000)[0]-0x20000000
    if any(struct.unpack_from('<I',raw,a+calendar+i*0xa6ef+0x9ace)[0] or struct.unpack_from('<I',raw,a+calendar+i*0xa6ef+0x9a01)[0] for i in range(17)):coverage['calendar_blocked_calls']+=1
  if c['late'][0]==0x7139cb:coverage['early_sides'][str(side)]=coverage['early_sides'].get(str(side),0)+1
  for j in range(c['values'][7]):
   site=struct.unpack_from('<I',raw,c['draws']+44*j)[0]
   if site in (0x711921,0x7119b5,0x7119be):coverage['new_draws']+=1
   if site==0x711921:coverage['clock_draws']+=1
 assert set(coverage['helper_sides'])==set(coverage['early_sides'])=={'0','1'} and coverage['helper_calls_with_competition'] and coverage['calendar_blocked_calls']
 # Relevant preceding modes are checked against their saved original corpora.
 regressions={}
 for label,mode,path in [('distance_step','distance','decision-distance-step-original.bin'),('margin_step','margin','decision-score-margin-step-original.bin')]:
  text,_=run([str(checker),str(ROOT/'build'/path),str(table),mode]);assert 'mismatches=0' in text;regressions[label]=text
 sources=set(captured['sources_sha256'])|{'tools/penalty_oracle/check_decision_late_step.py','tools/penalty_oracle/run_decision_late_step.py','tools/choice_audit/decision_late_join.py','tools/choice_audit/decision_late_gate.py','research/functions/decision-late-gate-static.json','research/functions/decision-late-helper-static.json'}
 sources.update(str(p.relative_to(ROOT)) for p in (ROOT/'tools/penalty_oracle').glob('*relocations.inc'))
 report=dict(captured);report.update(date=datetime.now(timezone.utc).isoformat(),capture_date=captured['date'],acquisition_manifest_sha256=digest(acquisition),checker_output=output,mutations_detected=mutations,missing_data_rejected=missing,undefined_high_EBX_positive_control=True,coverage=coverage,late_adjustments=stats['adjusted'],regressions=regressions,table_sha256=digest(table),sources_sha256={p:digest(ROOT/p) for p in sorted(sources)})
 (ROOT/'research/experiments/decision-late-step-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(dict(cases=576,mismatches=0,mutations=len(mutations),missing_data_rejected=missing,coverage=coverage,late_adjustments=stats['adjusted'],regressions=list(regressions))))
if __name__=='__main__':main()
