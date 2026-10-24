"""Continue the real caller through known routing and explicit helper boundaries."""
from run import ROOT
from prepare_decision_registered_loop import prepare as prepare_registered
from run_decision_late_step import replace_once as once

def prepare():
 prepare_registered()
 code=(ROOT/'build/decision_execution_registered_loop.inc').read_text()
 at=code.index('static void late_setup(void){')
 code=code[:at]+(ROOT/'tools/penalty_oracle/decision_post_route_hooks.inc').read_text()+'\n'+code[at:]
 code=once(code,'popal\\n jmp *_exec_epilogue");}', 'popal\\n pushfl\\n pushal\\n call _post_mark_entry\\n popal\\n popfl\\n jmp *_post_entry_resume");}')
 code=once(code,'late_stop(0x70eda6,(unsigned char[]){0x85,0xff,0x0f,0x84,0x48},exec_normal);','post_entry_resume=post_permanent(0x70eda6,(unsigned char[]){0x85,0xff,0x0f,0x84,0x48,0x12,0,0},8,exec_normal);put32((unsigned char*)post_entry_resume+4,(uint32_t)va(0x70fff6)-(uint32_t)((unsigned char*)post_entry_resume+8));')
 code=once(code,'late_stop(0x7139d2,(unsigned char[]){0x66,0xc7,0x86,0x98,0x01},exec_done);','post_setup();')
 code=once(code,'base_late_begin(pass);','base_late_begin(pass);memset(post_values,0,sizeof(post_values));post_prefix_counters=0;')
 code=once(code,'(uint32_t)arena[0x8d46]|((uint32_t)arena[0x8d47]<<8)','post_values[0]?post_prefix_counters:((uint32_t)arena[0x8d46]|((uint32_t)arena[0x8d47]<<8))')
 code=once(code,'fwrite(&registered_extra,sizeof(registered_extra),1,out);}','fwrite(&registered_extra,sizeof(registered_extra),1,out);fwrite(post_values,4,19,out);}')
 at=code.index('\nstatic void exec_write(FILE *out)');left=code[:at];end=left.rindex('\n}')
 left=left[:end]+'''
 const unsigned char counts[]={255,127,128,0,1,9,10,42};arena[0x8d46]=counts[cell_pattern];arena[0x8d47]=counts[(cell_pattern+1)%8];
 put16(subject+0x198,cell_pattern%2?16:0);if(cell_pattern==0)put16(subject+0x31,0x8000);if(cell_pattern==1){put16(subject+0x13a,0x7fff);put16(subject+0x19c,0x7fff);}
'''+left[end:];code=left+code[at:]
 pipeline=(ROOT/'build/decision_execution_registered_loop_pipeline.inc').read_text()
 pipeline=once(pipeline,'"decision_execution_registered_loop.inc"','"decision_execution_post_route.inc"')
 pipeline=once(pipeline,'0x52504344','0x53504344')
 pipeline=once(pipeline,'late_fixture(variant,id,subject,meta);','if(cell_pattern==1&&(variant==145||variant==147))before[0]+=0x10000000;late_fixture(variant,id,subject,meta);')
 pipeline=once(pipeline,'if(memcmp(input,arena,1048576))die("pipeline unexpected arena write");','unsigned char old_match_side=input[0x8eab];input[0x8eab]=arena[0x8eab];if(memcmp(input,arena,1048576))die("pipeline unexpected arena write");input[0x8eab]=old_match_side;')
 (ROOT/'build/decision_execution_post_route.inc').write_text(code)
 (ROOT/'build/decision_execution_post_route_pipeline.inc').write_text(pipeline)
 package=ROOT/'build/check_decision_execution_post_route_sources';package.mkdir(exist_ok=True)
 (package/'main.odin').write_text((ROOT/'tools/check_decision_execution_post_route/main.odin').read_text())
 (package/'fixture.odin').write_text((ROOT/'tools/check_choice_caller/full_replay.odin').read_text())
 return package
