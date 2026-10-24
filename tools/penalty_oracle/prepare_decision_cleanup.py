"""Continue the actual dispatcher through destruction, SEH and RET4."""
from run import ROOT
from prepare_decision_commentary import prepare as previous
from run_decision_late_step import replace_once as once

def prepare():
 previous()
 code=(ROOT/'build/decision_execution_commentary.inc').read_text()
 late=(ROOT/'tools/penalty_oracle/decision_late_step.inc').read_text().replace('ret\\n','jmp _clean_finish\\n').replace('ret\"','jmp _clean_finish\"')
 (ROOT/'build/decision_cleanup_late.inc').write_text(late)
 code=code.replace('decision_late_step.inc','decision_cleanup_late.inc')
 code=once(code,'1: ret\n");}', '1: jmp _clean_finish\n");}') if False else code
 code=once(code,' 1: ret");}', ' 1: jmp _clean_finish");}') if False else code
 # Only the two dispatcher-level bounded returns use controlled finish.
 start=code.index('__attribute__((naked)) static void exec_done')
 end=code.index('__attribute__((naked)) static void exec_observe_side',start)
 code=code[:start]+code[start:end].replace('1: ret','1: jmp _clean_finish')+code[end:]
 start=code.index('__attribute__((naked))static void post_dispatch_store')
 end=code.index('\n',start)
 code=code[:start]+code[start:end].replace('1: ret','1: jmp _clean_finish')+code[end:]
 code=once(code,'late_stop(0x7139db,(unsigned char[]){0xe9,0xe5,2,0,0},exec_done);','clean_setup();')
 code=once(code,'commentary_calls=0;','commentary_calls=0;memset(clean_meta,0,sizeof(clean_meta));')
 code=once(code,'commentary_write(out);','commentary_write(out);fwrite(clean_meta,4,16,out);')
 pipeline=(ROOT/'build/decision_execution_commentary_pipeline.inc').read_text()
 start=pipeline.index('__attribute__((naked)) static void execute_pipeline')
 end=pipeline.index('static void normalize_pipeline_list',start)
 wrapper=(ROOT/'tools/penalty_oracle/decision_cleanup_wrapper.inc').read_text()
 pipeline=pipeline[:start]+wrapper+'\n'+pipeline[end:]
 pipeline=once(pipeline,'for(unsigned i=0;i<count;i++){unsigned char *p=(void*)node;uint32_t data=get32(p),next=get32(p+6);if(!HeapFree(heap,0,(void*)data)||!HeapFree(heap,0,p))die("pipeline free");node=next;}','if(!clean_meta[0])for(unsigned i=0;i<count;i++){unsigned char *p=(void*)node;uint32_t data=get32(p),next=get32(p+6);if(!HeapFree(heap,0,(void*)data)||!HeapFree(heap,0,p))die("pipeline free");node=next;}')
 pipeline=once(pipeline,'uint16_t count;memcpy','if(clean_meta[1])return;uint16_t count;memcpy')
 for address in ('711442','711761','7116a7','711370'):
  pipeline=pipeline.replace(f'*(unsigned char*)va(0x{address})=0xc3;',f'*(unsigned char*)va(0x{address})=0xe9;put32(va(0x{address}+1),(uint32_t)clean_finish-(uint32_t)va(0x{address}+5));')
 pipeline=pipeline.replace('"decision_execution_commentary.inc"','"decision_execution_cleanup.inc"').replace('0x43504344','0x4c504344')
 pipeline=once(pipeline,'execute_pipeline();','clean_seed_initial(heap,emitted);execute_pipeline();')
 pipeline=once(pipeline,'fwrite(bridge_before,768,1,out);','unsigned char disk_before[768];memcpy(disk_before,bridge_before,768);unsigned initial_count=*(uint16_t*)(disk_before+0x78);put32(disk_before+0x7a,initial_count?1:0);put32(disk_before+0x7e,initial_count);fwrite(disk_before,768,1,out);')
 marker='#include "decision_execution_cleanup.inc"'
 pipeline=once(pipeline,marker,marker+'\n')
 # Definitions need registration symbols and post_permanent, so insert after that include, with forward declarations above it.
 pipeline=once(pipeline,marker,marker+'\n'+(ROOT/'tools/penalty_oracle/decision_cleanup_hooks.inc').read_text())
 (ROOT/'build/decision_execution_cleanup.inc').write_text(code)
 (ROOT/'build/decision_execution_cleanup_pipeline.inc').write_text(pipeline)
 package=ROOT/'build/check_decision_execution_cleanup_sources';package.mkdir(exist_ok=True)
 (package/'main.odin').write_text((ROOT/'tools/check_decision_execution_cleanup/main.odin').read_text())
 (package/'fixture.odin').write_text((ROOT/'tools/check_choice_caller/full_replay.odin').read_text())
 return package
if __name__=='__main__':print(prepare())
