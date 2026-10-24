"""Complete the continuous normal loop with real owned event registration."""
from run import ROOT
from prepare_decision_normal_select import prepare as prepare_normal
from run_decision_late_step import replace_once as once

def prepare():
 prepare_normal()
 registry=(ROOT/'tools/penalty_oracle/event_registration.inc').read_text()
 old='if(get32(va(relocs[i][0]))!=relocs[i][1])die("registration relocation");put32(va(relocs[i][0]),(uint32_t)va(relocs[i][1]));'
 registry=once(registry,old,'apply_extra(relocs[i][0],relocs[i][1]);')
 registry=once(registry,'static void reg_fixture(','static void __attribute__((unused)) reg_fixture(')
 (ROOT/'build/decision_registered_registry.inc').write_text(registry)
 code=(ROOT/'build/decision_execution_normal_select.inc').read_text()
 at=code.index('static void normal_setup(void){')
 code=code[:at]+(ROOT/'tools/penalty_oracle/decision_registered_loop_hooks.inc').read_text()+'\n'+code[at:]
 code=once(code,'static void normal_setup(void){','static void normal_setup(void){registered_setup();')
 old='put32(p+1,(uint32_t)normal_event_stop-(uint32_t)(p+5));'
 code=once(code,old,'call_hook(calls[j],0x6d0980,registered_event);')
 code=once(code,'movl $1,_low_entered\\n jmp *_low_admit_resume','cmpl $0,_registered_extra\\n je 1f\\n incl _registered_extra+4\\n jmp 2f\\n 1: movl $1,_low_entered\\n 2: jmp *_low_admit_resume')
 code=once(code,'static void normal_event_stop(void)','static void __attribute__((unused)) normal_event_stop(void)')
 # Initialize a real four-node seed, with update and append on natural selected cases.
 at=code.index('\nstatic void exec_write(FILE *out)');left=code[:at];end=left.rindex('\n}')
 left=left[:end]+'''
 RegSnap seed={0};seed.present=1;seed.count=4;seed.head=100;seed.tail=103;seed.cursor=100+v%4;seed.n=4;
 uint32_t source_id=get32((void*)get32(subject+0x69));unsigned side=subject[0x27]==0;uint32_t candidate_id=get32((void*)get32(arena+0x4796+side*20*446+0x69));
 for(unsigned j=0;j<4;j++){RegNode*n=seed.nodes+j;n->token=100+j;n->payload=200+j;n->size=6;n->next=j<3?101+j:0;n->previous=j?99+j:0;put32(n->data,j==1&&v%4==1?source_id:j==2?candidate_id:900+j);n->data[4]=(unsigned char[]){1,2,5,6}[(v+j)%4];n->data[5]=(unsigned char)(int8_t[]){-1,0,50,99}[(v+j)%4];if(j==1&&v%4==1){n->data[4]=1;n->data[5]=99;}}
 memcpy(arena+0x1e000,&seed,sizeof(seed));put32(arena+0x1c028,1);if(cell_pattern==2)put16(arena+0xf639,3);
'''+left[end:];code=left+code[at:]
 code=once(code,'fwrite(normal_meta,4,19,out);}','fwrite(normal_meta,4,19,out);fwrite(&registered_extra,sizeof(registered_extra),1,out);}')
 # Seed before execution, switch real CRT owner only at the actual action CALL.
 code=once(code,'exec_effect_after=exec_tail_player?get32((unsigned char*)exec_tail_player+0x4d):0;','exec_effect_after=registered_effect_field;')
 # late_begin resets execution globals; only after that can registry setup take place.
 pipeline=(ROOT/'build/decision_execution_normal_select_pipeline.inc').read_text()
 pipeline=once(pipeline,'hooks(pass);late_begin(pass);','hooks(pass);late_begin(pass);registered_begin(pass);')
 pipeline=once(pipeline,'normalize_pipeline_list(heap);','normalize_pipeline_list(heap);registered_finish(pass);')
 pipeline=once(pipeline,'0x4e504344,416,768,44','0x52504344,422,768,44')
 pipeline=once(pipeline,'unsigned emitted=0;for(cell_pattern=0;', 'unsigned emitted=0;for(unsigned reject_fixture=0;reject_fixture<2;reject_fixture++)for(cell_pattern=0;')
 pipeline=once(pipeline,'for(unsigned k=0;k<576;k++){if(!(', 'for(unsigned k=0;k<576;k++){if(reject_fixture&&(cell_pattern!=2||!((k>=435&&k<=437)||(k>=441&&k<=443))))continue;if(!(')
 pipeline=once(pipeline,'late_fixture(variant,id,subject,meta);', 'late_fixture(variant,id,subject,meta);if(reject_fixture){put16(arena+0xf639,7);put32(subject+0xd5,0x7fc12345);}')
 pipeline=once(pipeline,'"decision_execution_normal_select.inc"','"decision_execution_registered_loop.inc"')
 (ROOT/'build/decision_execution_registered_loop.inc').write_text(code)
 (ROOT/'build/decision_execution_registered_loop_pipeline.inc').write_text(pipeline)
 package=ROOT/'build/check_decision_execution_registered_loop_sources';package.mkdir(exist_ok=True)
 (package/'main.odin').write_text((ROOT/'tools/check_decision_execution_registered_loop/main.odin').read_text())
 (package/'fixture.odin').write_text((ROOT/'tools/check_choice_caller/full_replay.odin').read_text())
 return package
