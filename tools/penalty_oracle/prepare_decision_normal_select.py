"""Extend the continuous low-event oracle to the normal loop's first event CALL."""
from run import ROOT
from prepare_decision_low_event import prepare as prepare_low
from run_decision_late_step import replace_once as once

def prepare():
 prepare_low()
 hooks=(ROOT/'tools/penalty_oracle/decision_low_event_hooks.inc').read_text()
 hooks=once(hooks,'static void low_setup(void){',(ROOT/'tools/penalty_oracle/decision_normal_select_hooks.inc').read_text()+'\nstatic void low_setup(void){')
 hooks=once(hooks,'movl $1,_low_normal_hit\\n jmp *_low_return_epilogue','movl $1,_low_normal_hit\\n jmp *_low_normal_resume')
 hooks=once(hooks,'*low_admit_resume;','*low_admit_resume,*low_normal_resume;')
 hooks=once(hooks,'late_stop(0x6d0107,(unsigned char[]){0x8a,0x44,0x24,0x3c,0x84},low_normal_stop);','low_normal_resume=entry_hook(0x6d0107,(unsigned char[]){0x8a,0x44,0x24,0x3c,0x84,0xc0},6,low_normal_stop);normal_setup();')
 code=(ROOT/'build/decision_execution_low_event.inc').read_text()
 code=once(code,(ROOT/'tools/penalty_oracle/decision_low_event_hooks.inc').read_text(),hooks)
 code=once(code,'base_late_begin(pass);','base_late_begin(pass);memset(normal_meta,0,sizeof(normal_meta));')
 code=once(code,'fwrite(low,4,12,out);}','fwrite(low,4,12,out);fwrite(normal_meta,4,19,out);}')
 # Safe dyadic operands for reached source/opponent corrections.
 marker=' const uint32_t fields[]='
 at=code.index(marker)
 code=code[:at]+''' for(unsigned j=0;j<40;j++){unsigned char*p=arena+0x4796+j*446;if(cell_pattern==2)((unsigned char*)get32(p+0x6d))[0x2d]=127;put32(p+0x79,(uint32_t[]){0x3f800000,0x40000000,0x40000001,0x41000000}[v%4]);put32(p+0xd9,(uint32_t[]){0x3f800000,0x41800000,0x44800000,0x47000000}[cell_pattern%4]);}
'''+code[at:]
 (ROOT/'build/decision_execution_normal_select.inc').write_text(code)
 pipeline=(ROOT/'build/decision_execution_low_event_pipeline.inc').read_text()
 pipeline=once(pipeline,'"decision_execution_low_event.inc"','"decision_execution_normal_select.inc"')
 pipeline=once(pipeline,'0x4c504344','0x4e504344')
 (ROOT/'build/decision_execution_normal_select_pipeline.inc').write_text(pipeline)
 package=ROOT/'build/check_decision_execution_normal_select_sources';package.mkdir(exist_ok=True)
 (package/'main.odin').write_text((ROOT/'tools/check_decision_execution_normal_select/main.odin').read_text())
 (package/'fixture.odin').write_text((ROOT/'tools/check_choice_caller/full_replay.odin').read_text())
 return package
