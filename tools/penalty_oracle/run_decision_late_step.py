#!/usr/bin/env python3
"""Continuous original dispatcher through late gate, vs independent Odin."""
import json,struct,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run

def replace_once(text,old,new):
 assert text.count(old)==1,old
 return text.replace(old,new,1)
def prepare():
 shared=(ROOT/'tools/penalty_oracle/choice_caller.c').read_text().split('int main(int argc,char **argv){',1)[0].replace('static Patch patches[128];','static Patch patches[192];').replace('if(patch_count>128)','if(patch_count>192)')
 (ROOT/'build/decision_choice_shared.h').write_text(shared)
 pipeline=(ROOT/'tools/penalty_oracle/decision_choice.c').read_text()
 pipeline=replace_once(pipeline,'#ifndef DECISION_PIPELINE_NO_MAIN\nint main','#include "decision_late_step.inc"\n#ifndef DECISION_PIPELINE_NO_MAIN\nint main')
 pipeline=replace_once(pipeline,'const unsigned char distance_exit[]={0x8a,0x44,0x24,0x68};if(memcmp(va(0x7118ea),distance_exit,4))die("distance pipeline exit");*(unsigned char*)va(0x7118ea)=0xc3;','late_setup();')
 pipeline=replace_once(pipeline,'memcpy(input,arena,1048576);uint32_t baseline_regs[5],baseline_rng[3],rng_after[3];','late_fixture(variant,id,subject,meta);\n memcpy(input,arena,1048576);uint32_t baseline_regs[5],baseline_rng[3],rng_after[3],baseline_exit[3],observed_calls[2];')
 pipeline=replace_once(pipeline,'for(unsigned pass=0;pass<2;pass++){','for(unsigned pass=0;pass<3;pass++){')
 pipeline=replace_once(pipeline,'reset_rng(before);hooks(pass);','reset_rng(before);hooks(pass);late_begin(pass);')
 pipeline=replace_once(pipeline,'memcpy(baseline_regs,(const void*)bridge_regs,20);','memcpy(baseline_regs,(const void*)bridge_regs,20);baseline_exit[0]=late_exit;baseline_exit[1]=late_delta;baseline_exit[2]=late_argument;')
 pipeline=replace_once(pipeline,'memcmp(baseline_regs,(const void*)bridge_regs,20)','late_register_mismatch(baseline_regs,bridge_regs,pass)')
 marker='die("pipeline observer changed result");'
 pipeline=replace_once(pipeline,marker,marker+'\n   if(baseline_exit[0]!=late_exit||baseline_exit[1]!=late_delta||baseline_exit[2]!=late_argument)die("late exit observer difference");\n   if(pass==1){observed_calls[0]=late_fixture_calls;observed_calls[1]=late_context_calls;}\n   if(pass==2&&(observed_calls[0]!=late_fixture_calls||observed_calls[1]!=late_context_calls||late_exit_sp-late_entry_sp!=late_delta))die("late register/stack probe difference");')
 pipeline=replace_once(pipeline,'fwrite(draws,sizeof(Draw),draw_count,out);','uint32_t late_metadata[]={late_exit,late_delta,late_argument,late_fixture_calls,late_context_calls,baseline_regs[1],late_mask(),1};fwrite(late_metadata,4,8,out);\n fwrite(draws,sizeof(Draw),draw_count,out);')
 pipeline=replace_once(pipeline,'0x31504344,432,768,44','0x32504344,576,768,44')
 pipeline=replace_once(pipeline,'k<432;k++','k<576;k++')
 pipeline=replace_once(pipeline,'id=groups[variant/8]+variant%8','id=variant<144?groups[variant/8]+variant%8:164+(variant-144)%2')
 (ROOT/'build/decision_late_pipeline.inc').write_text(pipeline)

def parse(raw):
 assert struct.unpack_from('<4I',raw)==(0x32504344,576,768,44)
 pos=16;cases=[]
 for k in range(576):
  start=pos;row=struct.unpack_from('<8I',raw,pos);pos+=32;assert row[0]==k and row[3]==1048576
  arena=pos;pos+=1048576;before=pos;pos+=768;result=pos;values=struct.unpack_from('<14I',raw,pos);pos+=56;after=pos;pos+=768;payload=pos;pos+=892;world=pos;pos+=17848;metadata=pos;pos+=32;draws=pos;pos+=values[7]*44
  cases.append(dict(start=start,row=row,arena=arena,before=before,result=result,values=values,after=after,payload=payload,world=world,metadata=metadata,late=struct.unpack_from('<8I',raw,metadata),draws=draws))
 assert pos==len(raw);return cases

def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET;prepare()
 exe=ROOT/'build/decision-late-step-oracle.exe'
 run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Ibuild','-Itools/penalty_oracle','-Wl,--image-base,0x10000000','tools/penalty_oracle/decision_late_step.c','-o',str(exe)])
 wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];win=lambda p:'Z:'+str(p).replace('/','\\')
 paths=[ROOT/f'build/decision-late-step-{label}.bin' for label in ('original','repeat')]
 for path in paths:run(wine+[str(exe),win(ROOT/'game/cm0102.exe'),win(path)])
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes();cases=parse(raw)
 package=ROOT/'build/check_decision_late_step_sources';package.mkdir(exist_ok=True)
 (package/'main.odin').write_text((ROOT/'tools/check_decision_choice/main.odin').read_text())
 (package/'fixture.odin').write_text((ROOT/'tools/check_choice_caller/full_replay.odin').read_text())
 run([ODIN,'build',str(package),'-out:build/check_decision_late_step']);checker=ROOT/'build/check_decision_late_step';table=ROOT/'build/random-table.bin'
 output,_=run([str(checker),str(paths[0]),str(table),'late']);print(output,flush=True)
 # Coverage/mutations/report are filled only after comparison succeeds.
 sites={};exits={};helper_calls=[0,0];mask_counts={}
 for c in cases:
  m=c['late'];assert m[7]==1;exits[f'{m[0]:08X}']=exits.get(f'{m[0]:08X}',0)+1;mask_counts[f'{m[6]:08X}']=mask_counts.get(f'{m[6]:08X}',0)+1
  helper_calls[0]+=m[3];helper_calls[1]+=m[4]
  for j in range(c['values'][7]):
   site=struct.unpack_from('<I',raw,c['draws']+j*44)[0];sites[f'{site:08X}']=sites.get(f'{site:08X}',0)+1
 assert all(sites.get(s) for s in ['00711921','007119B5','007119BE']) and exits.get('007139CB') and all(helper_calls)
 sources=['tools/penalty_oracle/decision_late_step.c','tools/penalty_oracle/decision_late_step.inc','tools/penalty_oracle/run_decision_late_step.py','tools/penalty_oracle/decision_choice.c','tools/penalty_oracle/choice_caller.c','tools/penalty_oracle/main.c','tools/check_decision_choice/main.odin','tools/check_choice_caller/full_replay.odin']
 sources+= ['tools/penalty_oracle/'+name for name in ['choice_relocations.inc','pressure_relocations.inc','decision_action_relocations.inc','shot_selection_relocations.inc','shot_base_relocations.inc','shot_score_relocations.inc','decision_distance_relocations.inc','choice_numeric_sites.inc']]
 sources+= [str(p.relative_to(ROOT)) for folder in ('geometry','numeric','random','records') for p in (ROOT/'src/sim'/folder).glob('*.odin')]
 report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,start='007110BB',end_exclusive='00711A87',early_exit='007139CB',cases=576,precision=[24,53,64],mismatches=0,baseline_observer_identical=True,register_poison_cases=576,actual_stack_delta_verified_cases=576,repeat_identical=True,exits=exits,ebx_mask_cases=mask_counts,helper_calls=helper_calls,RNG_sites=sites,checker_output=output,corpus_sha256=digest(paths[0]),table_sha256=digest(table),oracle_exe_sha256=digest(exe),generated_pipeline_sha256=digest(ROOT/'build/decision_late_pipeline.inc'),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Isolated constructed original-code inputs; not live or full-match equivalence.','BL always exported; upper EBX bits only promised after clock RNG, with explicit output mask.','Stops before downstream action 007139CB / 0070EC80.'])
 (ROOT/'research/experiments/decision-late-step-acquisition.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:v for k,v in report.items() if k!='sources_sha256'}));run(['python3','tools/penalty_oracle/check_decision_late_step.py'])
if __name__=='__main__':main()
