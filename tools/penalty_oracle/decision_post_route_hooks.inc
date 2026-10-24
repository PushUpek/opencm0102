/* Original caller routing; unknown helper CALLs are explicit bounded exits. */
__attribute__((used))static uint32_t post_values[19];
__attribute__((used))static uint32_t post_prefix_counters;
__attribute__((used,noinline))static void post_mark_entry(void){post_values[0]=1;post_prefix_counters=arena[0x8d46]|((uint32_t)arena[0x8d47]<<8);}
__attribute__((used))static void *post_entry_resume,*post_epilogue_resume,*post_store_resume;
static void*post_permanent(uint32_t address,const unsigned char*expected,unsigned length,void*observer){
 void*t=entry_hook(address,expected,length,observer);Patch*p=patches+(--patch_count);memcpy(p->site,p->after,p->length);return t;
}
__attribute__((used,noinline))static void post_capture(const unsigned char*frame,uint32_t site,unsigned argc,uint32_t context,uint32_t bp){
 post_values[1]=site;post_values[4]=arena[0x8eab];post_values[5]=arena[0x8d46]|((uint32_t)arena[0x8d47]<<8);post_values[6]=frame[0x14];post_values[7]=get32(frame+0x30);post_values[8]=argc;post_values[9]=context;post_values[17]=bp;
 for(unsigned j=0;j<argc;j++){post_values[10+j]=get32(frame-argc*4+j*4);if(site==0x70ee2e&&j>=4)post_values[10+j]-=(uint32_t)frame;}
}
#define POST_STOP(NAME,SITE,COUNT) \
__attribute__((naked))static void NAME(void){__asm__ volatile("pushfl\n pushal\n leal " #COUNT "*4+36(%esp),%eax\n pushl %ebp\n pushl %ecx\n pushl $" #COUNT "\n pushl $" #SITE "\n pushl %eax\n call _post_capture\n addl $20,%esp\n popal\n popfl\n addl $" #COUNT "*4,%esp\n jmp *_exec_epilogue");}
POST_STOP(post_direction_stop,0x70ee2e,7)
POST_STOP(post_role_stop,0x70f7d4,1)
POST_STOP(post_energy_message_stop,0x7100ce,7)
POST_STOP(post_tail_message_stop,0x71024e,7)
POST_STOP(post_zero_argument_stop,0x71019a,0)
__attribute__((naked))static void post_before_return(void){__asm__ volatile("cmpl $0,_post_values+4\n jne 1f\n pushfl\n pushal\n leal 36(%esp),%eax\n pushl %ebp\n pushl %ecx\n pushl $0\n pushl $0\n pushl %eax\n call _post_capture\n addl $20,%esp\n popal\n popfl\n 1: jmp *_post_epilogue_resume");}
__attribute__((naked))static void post_dispatch_store(void){__asm__ volatile("cmpl $0,_post_values+4\n jne 1f\n pushl %eax\n leal 4(%esp),%eax\n subl _exec_entry_sp,%eax\n movl %eax,_post_values+72\n popl %eax\n movl $1,_post_values+8\n movl $1,_post_values+12\n jmp *_post_store_resume\n 1: ret");}
static void post_setup(void){
 apply_extra(0x710057,0x96d3b8);apply_extra(0x710096,0x9688a8);
 post_epilogue_resume=entry_hook(0x710260,(unsigned char[]){0x5f,0x5e,0x5d,0x5b,0x83,0xc4,0x28},7,post_before_return);
 post_store_resume=post_permanent(0x7139d2,(unsigned char[]){0x66,0xc7,0x86,0x98,1,0,0,0x10,0},9,post_dispatch_store);
 late_stop(0x7139db,(unsigned char[]){0xe9,0xe5,2,0,0},exec_done);
 late_stop(0x70ee2e,(unsigned char[]){0xe8,0x2d,0x0e,0xfc,0xff},post_direction_stop);
 late_stop(0x70f7d4,(unsigned char[]){0xe8,0xe7,0x40,0xfb,0xff},post_role_stop);
 late_stop(0x7100ce,(unsigned char[]){0xe8,0x9d,0x6e,0xfc,0xff},post_energy_message_stop);
 late_stop(0x71024e,(unsigned char[]){0xe8,0x1d,0x6d,0xfc,0xff},post_tail_message_stop);
 late_stop(0x71019a,(unsigned char[]){0x85,0xff,0x74,0x25,0x8a},post_zero_argument_stop);
 call_hook(0x70edb7,0x90cfc0,observe_tactic_rng);call_hook(0x71003e,0x90cfc0,observe_tactic_rng);
}
