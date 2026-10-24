/* Real 007139CB call into 0070EC80. Stop at ED1F, unwind only to the
 * caller's post-call boundary; never execute the rest of the action. */
#define late_setup base_late_setup
#define late_begin base_late_begin
#define late_fixture base_late_fixture
#include "decision_late_step.inc"
#undef late_setup
#undef late_begin
#undef late_fixture
__attribute__((used)) static uint32_t exec_called,exec_continuation,exec_delta,exec_argument,exec_side_calls,exec_entry_sp,exec_regs[4],exec_entry_ebx;
__attribute__((used)) static unsigned char exec_frame[56];
__attribute__((used)) static void *exec_entry_trampoline,*exec_epilogue,*exec_side_entry;
static unsigned exec_entry_patch;
__attribute__((naked)) static void exec_entry_observer(void){__asm__ volatile(
 "movl $1,_exec_called\n movl %esp,_exec_entry_sp\n movl %ebx,_exec_entry_ebx\n movl 4(%esp),%eax\n movl %eax,_exec_argument\n"
 "movl $0x7139cb,_late_exit\n movl $-4,_late_delta\n movl %eax,_late_argument\n leal 4(%esp),%eax\n movl %eax,_late_exit_sp\n jmp *_exec_entry_trampoline");}
__attribute__((used))static uint32_t severity_called,severity_args[5],severity_match,severity_sp,severity_delta,severity_values[6];
__attribute__((used))static void*severity_entry_resume,*severity_epilogue;
__attribute__((naked))static void severity_entry_observer(void){__asm__ volatile("pushal\n movl $1,_severity_called\n movl %ecx,_severity_match\n leal 32(%esp),%eax\n movl %eax,_severity_sp\n leal 36(%esp),%esi\n movl $_severity_args,%edi\n movl $5,%ecx\n rep movsl\n popal\n jmp *_severity_entry_resume");}
__attribute__((naked))static void severity_stop(void){__asm__ volatile("pushal\n movsbl 0x34(%esp),%eax\n movl %eax,_severity_values\n movsbl 0x35(%esp),%eax\n movl %eax,_severity_values+4\n movsbl 0x32(%esp),%eax\n movl %eax,_severity_values+8\n movsbl 0x33(%esp),%eax\n movl %eax,_severity_values+12\n movl 0x38(%esp),%eax\n movl %eax,_severity_values+16\n movl 0x3c(%esp),%eax\n movl %eax,_severity_values+20\n popal\n jmp *_severity_body_resume");}
__attribute__((used))static void*risk_first_resume;
static uint32_t risk_first_hit,risk_final_hit,risk_first_values[6],risk_final_values[6],risk_first_rng[3];
static unsigned char risk_first_rows[1240],risk_first_scratch[8];
__attribute__((used,noinline))static void risk_capture(unsigned first,const unsigned char*frame){
 uint32_t*v=first?risk_first_values:risk_final_values;v[0]=(uint32_t)(int32_t)(int8_t)frame[0x14];v[1]=(uint32_t)(int32_t)(int8_t)frame[0x15];v[2]=(uint32_t)(int32_t)(int8_t)frame[0x12];v[3]=(uint32_t)(int32_t)(int8_t)frame[0x13];v[4]=get32(frame+0x18);v[5]=get32(frame+0x1c);
 if(first){risk_first_hit=1;state(risk_first_rng);memcpy(risk_first_rows,arena+0x1c100,1240);memcpy(risk_first_scratch,va(0xae2428),8);}else risk_final_hit=1;
}
__attribute__((naked))static void risk_first_stop(void){__asm__ volatile("pushal\n leal 32(%esp),%eax\n pushl %eax\n pushl $1\n call _risk_capture\n addl $8,%esp\n popal\n jmp *_risk_first_resume");}
__attribute__((naked))static void risk_final_stop(void){__asm__ volatile("pushal\n leal 32(%esp),%eax\n pushl %eax\n pushl $0\n call _risk_capture\n addl $8,%esp\n popal\n jmp *_severity_epilogue");}
__attribute__((used))static void*severity_body_resume;
__attribute__((naked)) static void exec_normal(void){__asm__ volatile(
 "pushl %eax\n leal 4(%esp),%eax\n subl _severity_sp,%eax\n movl %eax,_severity_delta\n popl %eax\n movl $1,_exec_continuation\n movl %ebx,_exec_regs\n movl %ebp,_exec_regs+4\n movl %edi,_exec_regs+8\n movl %esi,_exec_regs+12\n"
 "pushal\n leal 32(%esp),%esi\n movl %esi,%eax\n subl _exec_entry_sp,%eax\n movl %eax,_exec_delta\n movl $_exec_frame,%edi\n movl $56,%ecx\n rep movsb\n popal\n jmp *_exec_epilogue");}
__attribute__((naked)) static void exec_done(void){__asm__ volatile(
 "cmpl $0,_exec_continuation\n jne 1f\n pushl %eax\n leal 4(%esp),%eax\n subl _exec_entry_sp,%eax\n movl %eax,_exec_delta\n popl %eax\n 1: ret");}
__attribute__((naked)) static void exec_observe_side(void){__asm__ volatile("pushfl\n incl _exec_side_calls\n popfl\n jmp *_exec_side_entry");}
__attribute__((used)) static uint32_t exec_score_called,exec_score_value,exec_score_command,exec_score_factor;
__attribute__((used)) static void *exec_score_resume,*exec_score_factor_entry,*exec_classify_resume;
__attribute__((used))static uint32_t exec_effect_after,exec_tail_player,exec_tail_score,exec_tail_command,exec_tail_out1,exec_tail_out2,exec_tail_hit;
__attribute__((used))static void*exec_tail_resume;
__attribute__((naked))static void tail_stop(void){__asm__ volatile("pushal\n movl 0x58(%esp),%eax\n movl %eax,_exec_tail_player\n movl 0x284(%esp),%eax\n movswl (%eax),%eax\n movl %eax,_exec_tail_score\n movl 0x288(%esp),%eax\n movzbl (%eax),%eax\n movl %eax,_exec_tail_command\n movl 0x27c(%esp),%eax\n movzbl (%eax),%eax\n movl %eax,_exec_tail_out1\n movl 0x280(%esp),%eax\n movzbl (%eax),%eax\n movl %eax,_exec_tail_out2\n movl $1,_exec_tail_hit\n popal\n jmp *_exec_tail_resume");}
__attribute__((naked)) static void score_stop(void){__asm__ volatile("movl $1,_exec_score_called\n movl %edi,_exec_score_value\n pushal\n movzbl 0x32(%esp),%eax\n movl %eax,_exec_score_command\n popal\n jmp *_exec_classify_resume");}
__attribute__((used)) static uint32_t exec_flag,exec_flags_called,exec_wide,exec_deep;
__attribute__((used)) static void *common_block_entry,*exec_wide_entry,*exec_deep_entry;
__attribute__((naked)) static void flags_stop(void){__asm__ volatile("pushal\n movl 0x28c(%esp),%eax\n movzbl (%eax),%eax\n movl %eax,_exec_flag\n movl $1,_exec_flags_called\n popal\n pushl %ebp\n movl %esi,%ecx\n call *_exec_score_factor_entry\n movl %eax,_exec_score_factor\n jmp *_exec_score_resume");}
__attribute__((naked)) static void wide_observer(void){__asm__ volatile("pushfl\n incl _exec_wide\n popfl\n jmp *_exec_wide_entry");}
__attribute__((naked)) static void deep_observer(void){__asm__ volatile("pushfl\n incl _exec_deep\n popfl\n jmp *_exec_deep_entry");}
__attribute__((used)) static uint32_t common_value,common_count,common_cached;
__attribute__((used)) static void*common_resume;
__attribute__((naked,used)) static void common_stop(void){__asm__ volatile("pushal\n movzbl 0x53(%esp),%eax\n movl %eax,_common_value\n movzbl 0x52(%esp),%eax\n movl %eax,_common_count\n movzbl 0x3b(%esp),%eax\n movl %eax,_common_cached\n popal\n jmp *_common_block_entry");}
__attribute__((used)) static uint32_t variant_value,variant_commands;
__attribute__((used)) static void *variant_resume;
__attribute__((naked)) static void variant_stop(void){__asm__ volatile("movl %eax,_variant_value\n pushal\n movl 0x31(%esp),%eax\n andl $0xffffff,%eax\n movl %eax,_variant_commands\n popal\n testl %ebp,%ebp\n jz _common_stop\n jmp *_common_resume");}
__attribute__((used)) static uint32_t admission_base,admission_threshold,admission_bound,admission_result,admission_accepted;
__attribute__((used)) static void *admission_resume,*admission_reject_resume,*admission_base_resume,*admission_rng_resume;
__attribute__((naked)) static void admission_base_observer(void){__asm__ volatile("movl %eax,_admission_base\n jmp *_admission_base_resume");}
__attribute__((naked)) static void admission_rng_observer(void){__asm__ volatile("movl %eax,_admission_result\n pushl %eax\n movl 4(%esp),%eax\n movl %eax,_admission_bound\n popl %eax\n jmp *_admission_rng_resume");}
__attribute__((naked)) static void admission_accept(void){__asm__ volatile("pushal\n movl 0x34(%esp),%eax\n movl %eax,_admission_threshold\n movl $1,_admission_accepted\n popal\n pushl $4\n movb $0x21,0x17(%esp)\n jmp *_variant_resume");}
__attribute__((naked)) static void admission_reject(void){__asm__ volatile("pushal\n movl 0x34(%esp),%eax\n movl %eax,_admission_threshold\n cmpl $0,_exec_score_called\n jne 1f\n movl $0,_admission_accepted\n 1: popal\n movl 0x3c(%esp),%edi\n movl 0x40(%esp),%ebx\n jmp *_admission_reject_resume");}
__attribute__((used)) static uint32_t exec_factor,exec_distance,exec_factor_hit,exec_flags_calls;
__attribute__((used)) static void*exec_factor_epilogue,*exec_flags_entry;
__attribute__((naked)) static void exec_factor_stop(void){__asm__ volatile("pushal\n movl 0x3c(%esp),%eax\n movl %eax,_exec_factor\n movl 0x48(%esp),%eax\n movl %eax,_exec_distance\n incl _exec_factor_hit\n popal\n movsbl 0x258(%esp),%eax\n jmp *_admission_resume");}
__attribute__((naked)) static void exec_flags_observer(void){__asm__ volatile("pushfl\n incl _exec_flags_calls\n popfl\n jmp *_exec_flags_entry");}
static void late_setup(void){
 base_late_setup();const uint32_t risk_reloc[][2]={
#include "action_pair_risk_relocations.inc"
};for(unsigned j=0;j<sizeof(risk_reloc)/sizeof(*risk_reloc);j++)apply_extra(risk_reloc[j][0],risk_reloc[j][1]);call_hook(0x6cfee7,0x90cfc0,observe_tactic_rng);call_hook(0x6cfff9,0x90cfc0,observe_tactic_rng);severity_entry_resume=entry_hook(0x6cfe10,(unsigned char[]){0x83,0xec,0x18,0x53,0x55},5,severity_entry_observer);severity_epilogue=va(0x6d0846);severity_body_resume=entry_hook(0x6cfeac,(unsigned char[]){0x8b,0x74,0x24,0x2c,0x85,0xf6},6,severity_stop);risk_first_resume=entry_hook(0x6cffbe,(unsigned char[]){0x8b,0x5c,0x24,0x34,0x85,0xdb},6,risk_first_stop);late_stop(0x6d00db,(unsigned char[]){0x85,0xf6,0x74,0x28,0xd9},risk_final_stop);const uint32_t severity_sites[]={0x6cfe35,0x6cfe3b,0x6cfe50,0x6cfe5e,0x6cfe64,0x6cfe74,0x6cfe7a,0x6cfe8c,0x6cfe9a,0x6cfea0};for(unsigned z=0;z<10;z++)call_hook(severity_sites[z],0x90cfc0,observe_tactic_rng);const uint32_t effect_reloc[][2]={
#include "action_selection_effect_relocations.inc"
};for(unsigned j=0;j<sizeof(effect_reloc)/sizeof(*effect_reloc);j++)apply_extra(effect_reloc[j][0],effect_reloc[j][1]);for(unsigned j=0;j<3;j++)put32(va(0x6f57dc+j*4),(uint32_t)va(get32(va(0x6f57dc+j*4))));const uint32_t target_relocs[][2]={
#include "action_target_factor_relocations.inc"
#include "action_target_cover_relocations.inc"
};for(unsigned j=0;j<sizeof(target_relocs)/sizeof(*target_relocs);j++)apply_extra(target_relocs[j][0],target_relocs[j][1]);memcpy(va(0x7139cb),(unsigned char[]){0x8b,0xce,0xe8,0xae,0xb2},5);
 const uint32_t score_reloc[][2]={{0x7165cf,0x967898},{0x7165dc,0x969040},{0x7165e8,0x968e18},{0x716603,0x967898},{0x71660d,0x969040},{0x716619,0x9688a0},{0x71661f,0x968968}};for(unsigned j=0;j<7;j++)apply_extra(score_reloc[j][0],score_reloc[j][1]);apply_extra(0x716495,0x9688a8);exec_epilogue=va(0x710260);exec_side_entry=va(0x6bb950);
 exec_factor_epilogue=va(0x6c98ab);const uint32_t final_extra[][2]={{0x70d772,0xa15e44},{0x70d77f,0x9689a8},{0x70d982,0x70de54},{0x70d989,0x70de18},{0x70db56,0x70debc},{0x70db5d,0x70de7c}};for(unsigned j=0;j<6;j++){apply_extra(final_extra[j][0],final_extra[j][1]);}
for(unsigned j=0;j<15;j++)put32(va(0x70de18+j*4),(uint32_t)va(get32(va(0x70de18+j*4))));for(unsigned j=0;j<16;j++)put32(va(0x70de7c+j*4),(uint32_t)va(get32(va(0x70de7c+j*4))));
apply_extra(0x6c975f,0x968950);const uint32_t tail_rng[]={0x6c9651,0x6c96bc,0x6c9729,0x6c97ad,0x6c97e1,0x6c982d,0x70d789,0x70d79c,0x70d89f,0x70d909,0x70da05,0x70da48,0x70da8b,0x70db63,0x70db92,0x70dbef,0x70dc8a,0x70dcdb,0x70dd24};for(unsigned z=0;z<sizeof(tail_rng)/sizeof(*tail_rng);z++)call_hook(tail_rng[z],0x90cfc0,observe_tactic_rng);
 common_resume=va(0x6c8cd4);common_block_entry=entry_hook(0x6c949b,(unsigned char[]){0x8a,0x44,0x24,0x33,0x84,0xc0},6,common_stop);late_stop(0x6c955d,(unsigned char[]){0x55,0x8b,0xce,0xe8,0x4b},flags_stop);exec_score_resume=va(0x6c9565);exec_score_factor_entry=va(0x7165b0);exec_classify_resume=entry_hook(0x6c9613,(unsigned char[]){0x80,0xbc,0x24,0x58,0x02,0,0,0x15},8,score_stop);exec_tail_resume=entry_hook(0x6c9889,(unsigned char[]){0x8b,0x44,0x24,0x38,0x85,0xc0},6,tail_stop);call_hook(0x6c9569,0x90cfc0,observe_tactic_rng);exec_wide_entry=va(0x70df20);exec_deep_entry=va(0x70def0);call_hook(0x6c953f,0x70df20,wide_observer);call_hook(0x6c954a,0x70def0,deep_observer);call_hook(0x6c94fb,0x90cfc0,observe_tactic_rng);call_hook(0x6c9529,0x90cfc0,observe_tactic_rng);variant_resume=va(0x6c8dec);apply_extra(0x6c8e00,0x6c9c70);for(unsigned j=0;j<4;j++){uint32_t addr=0x6c9c70+j*4;put32(va(addr),(uint32_t)va(get32(va(addr))));}
 late_stop(0x6c8ccc,(unsigned char[]){0x85,0xed,0x0f,0x84,0xc7},variant_stop);call_hook(0x6c8dec,0x90cfc0,observe_tactic_rng);
 admission_resume=va(0x6c8b44);admission_reject_resume=va(0x6c9873);
 apply_extra(0x6c8b54,0x6c9c0c);apply_extra(0x6c8b5b,0x6c9be8);
 for(unsigned j=0;j<9;j++){uint32_t addr=0x6c9be8+j*4;put32(va(addr),(uint32_t)va(get32(va(addr))));}
 late_stop(0x6c8de5,(unsigned char[]){0x6a,4,0xc6,0x44,0x24},admission_accept);
 late_stop(0x6c986b,(unsigned char[]){0x8b,0x7c,0x24,0x3c,0x8b},admission_reject);
 admission_base_resume=entry_hook(0x6c8d8f,(unsigned char[]){0x8a,0x8e,0x0a,1,0,0},6,admission_base_observer);
 admission_rng_resume=entry_hook(0x6c8dcb,(unsigned char[]){0x89,0x44,0x24,0x24,0x83,0xc4,4},7,admission_rng_observer);
 call_hook(0x6c8dc6,0x90cfc0,observe_tactic_rng);
exec_flags_entry=va(0x7163c0);late_stop(0x6c8b3c,(unsigned char[]){0x0f,0xbe,0x84,0x24,0x58},exec_factor_stop);
 exec_entry_trampoline=entry_hook(0x70ec80,(unsigned char[]){0x83,0xec,0x28,0x53,0x55},5,exec_entry_observer);exec_entry_patch=patch_count-1;
 late_stop(0x70eda6,(unsigned char[]){0x85,0xff,0x0f,0x84,0x48},exec_normal);
 late_stop(0x7139d2,(unsigned char[]){0x66,0xc7,0x86,0x98,0x01},exec_done);
 call_hook(0x70ecb8,0x90cfc0,observe_tactic_rng);call_hook(0x70ed3c,0x90cfc0,observe_tactic_rng);call_hook(0x70ed55,0x90cfc0,observe_tactic_rng);call_hook(0x70ed04,0x6bb950,exec_observe_side);call_hook(0x6c8a66,0x90cfc0,observe_tactic_rng);call_hook(0x6c8a7c,0x90cfc0,observe_tactic_rng);
 const unsigned sites[]={0x6c897b,0x6c89c0,0x6c89da};for(unsigned j=0;j<3;j++)call_hook(sites[j],0x7163c0,exec_flags_observer);
}
static void late_begin(unsigned pass){
 base_late_begin(pass);risk_first_hit=risk_final_hit=0;memset(risk_first_values,0,24);memset(risk_final_values,0,24);memset(risk_first_rng,0,12);memset(risk_first_rows,0,1240);memset(risk_first_scratch,0,8);
 *(unsigned char*)va(0xb63d10)=7;*(unsigned char*)va(0xae249d)=1;put32(va(0xb63d28),(uint32_t)(arena+0x1c000));put32(va(0xae2364),get32(arena+0x1c020));memcpy(va(0xae2c90),arena+0x1c010,8);memcpy(va(0xae2428),arena+0x1c018,8);
severity_called=severity_match=severity_sp=severity_delta=0;memset(severity_args,0,sizeof(severity_args));memset(severity_values,0,sizeof(severity_values));exec_effect_after=0;exec_tail_player=exec_tail_score=exec_tail_command=exec_tail_out1=exec_tail_out2=exec_tail_hit=0;exec_score_called=exec_score_value=exec_score_command=exec_score_factor=0;exec_flag=exec_flags_called=exec_wide=exec_deep=0;common_value=common_count=common_cached=0;variant_value=variant_commands=0;admission_base=admission_threshold=admission_bound=admission_result=admission_accepted=0;exec_factor=exec_distance=exec_factor_hit=exec_flags_calls=0;exec_called=exec_continuation=exec_delta=exec_argument=exec_side_calls=exec_entry_sp=exec_entry_ebx=0;memset(exec_regs,0,16);memset(exec_frame,0,56);
 Patch *p=patches+exec_entry_patch;memcpy(p->site,p->after,p->length);FlushInstructionCache(GetCurrentProcess(),p->site,p->length);
}
static unsigned cell_pattern;
static void late_fixture(unsigned v,unsigned id,unsigned char *subject,unsigned char *meta){
 base_late_fixture(v,id,subject,meta);arena[0x8ea7]=arena[0x8ea8]=0;arena[0x215e +0x58]=arena[0x215e +0x59]=0;
 unsigned target_side=subject[0x27]==0;unsigned char*candidate=arena+0x4796+target_side*20*446;candidate[0x10a]=candidate[0x10d]=v%2?100:0;candidate[0x199]=v%3==1?1:0;candidate[0x2b]=0;candidate[0x27]=target_side;candidate[0x19]=0;candidate[0x24]=(unsigned char)(v*53);candidate[0x106]=(unsigned char)(v*17);put32(candidate+0x19e,(uint32_t)arena);putfloat(candidate+0x75,100.0f);for(unsigned z=0x15c;z<=0x17e;z+=2){int16_t value=30000;memcpy(candidate+z,&value,2);}putfloat(candidate+0x4d,5000.0f);put32(candidate+0x1a6,v%4&1?(uint32_t)subject:0);put32(candidate+0x1aa,v%4&2?(uint32_t)subject:0);put32(arena+0x215e +target_side*44,(uint32_t)candidate);arena[0x215e +0x58+target_side]=1;
 unsigned cell_count=(unsigned[]){0,1,2,5,11,11,11,11}[cell_pattern];
 for(unsigned j=1;j<cell_count;j++){unsigned char*other=arena+0x4796+(target_side*20+j)*446;memcpy(other,candidate,446);other[0x19]=(unsigned char)j;other[0x2b]=j%4==3?2:0;if(j%5==4)other[0x19]=255;other[0x10a]=other[0x10d]=100;other[0x24]=1+j;other[0x106]=j*7;putfloat(other+0x4d,5000.0f+j*137);put32(arena+0x215e +(target_side*11+j)*4,(uint32_t)other);}
 arena[0x215e +0x58+target_side]=(unsigned char)cell_count;
 if(cell_pattern==5){for(unsigned j=0;j<cell_count;j++)put32(arena+0x215e +(target_side*11+j)*4,(uint32_t)(arena+0x4796+(target_side*20+cell_count-1-j)*446));}
 if(cell_pattern==6){for(unsigned j=0;j<cell_count;j++)put32(arena+0x215e +(target_side*11+j)*4,(uint32_t)(arena+0x4796+(target_side*20+j%2)*446));}
 if(cell_pattern==7){for(unsigned j=0;j<cell_count;j++){unsigned char*p=arena+0x4796+(target_side*20+j)*446;p[0x19]=j%3==0?255:j;p[0x2b]=j%3==1?2:0;}}

 unsigned cell_x=cell_pattern*2%9,cell_y=cell_pattern*3%12;unsigned char*selected_cell=arena+0x215e +(cell_x*12+cell_y)*90;if(selected_cell!=arena+0x215e){memcpy(selected_cell,arena+0x215e,90);memset(arena+0x215e,0,90);}arena[0x8ea7]=(unsigned char)cell_x;arena[0x8ea8]=(unsigned char)cell_y;
 unsigned char*rm=arena+0x1c000,*rows=arena+0x1c100,*injuries=arena+0x1d000;memset(rm,0,0x2000);put32(rm,(uint32_t)rows);put32(rm+4,(uint32_t)injuries);put32(rm+8,8);put32(rm+0x20,2026);put16(rm+0x10,200);put16(rm+0x12,2001);put32(rm+0x14,0x12345678);put32(rm+0x18,0x24681357);put32(rm+0x1c,0x55aa7711);
 for(unsigned j=0;j<9;j++)injuries[j*48]=(unsigned char)(v*37+j*23);
 for(unsigned j=0;j<40;j++){unsigned char*p=arena+0x4796+j*446,*record=(void*)get32(p+0x69),*info=(void*)get32(p+0x6d);if(!record||!info)die("risk metadata");unsigned rid=(unsigned)(record-(arena+0x14000))/110;if(rid>=40)die("risk metadata index");put32(record,rid);put32(record+0x61,(uint32_t)info);info[0x2d]=(unsigned char)(v+j*17);info[0x34]=(unsigned char)(v*13+j);unsigned char*row=rows+rid*31;memcpy(row,rm+0x10,8);put16(row+8,9000);put16(row+10,(uint16_t)(j*73));put16(row+12,42);put32(row+14,(cell_pattern==1||cell_pattern==5)?(j%9):0xffffffff);row[18]=cell_pattern==2||cell_pattern==5?0:255;row[19]=(unsigned char)(j%20);row[30]=(unsigned char)(v*7+j);
 if(cell_pattern==3||cell_pattern==4){put16(row,199);put32(record+0x24,0);put32(record+0x39,0);if(cell_pattern==4)put32(row+14,0xfffffffe);}
 }
 int16_t f13a=(int16_t)(v*1973),f19c=(int16_t)(v*379);memcpy(subject+0x13a,&f13a,2);memcpy(subject+0x19c,&f19c,2);arena[0x8ea9]=(unsigned char)(v*17);arena[0x8d46]=arena[0x8d47]=255;
 for(unsigned i=0;i<40;i++){
  unsigned char *p=arena+0x4796+i*446;putfloat(p+0x1a2,(float)((v+i)%100)/2.0f);
  uint32_t record=get32(p+0x69);if(record){if(record<(uint32_t)arena||record+110>(uint32_t)arena+1048576)die("execution record");((unsigned char*)record)[0x5d]=(unsigned char)(v+i*17);}
 }
}
static void exec_write(FILE *out){uint32_t metadata[]={exec_called,exec_continuation,exec_delta,exec_argument,exec_regs[0],exec_regs[1],exec_regs[2],exec_regs[3],exec_side_calls,(uint32_t)arena[0x8d46]|((uint32_t)arena[0x8d47]<<8),exec_entry_ebx,1};fwrite(metadata,4,12,out);fwrite(exec_frame,56,1,out);uint32_t factor[]={exec_factor,exec_distance,exec_factor_hit,exec_flags_calls};fwrite(factor,4,4,out);uint32_t admission[]={admission_base&65535,admission_threshold,admission_bound,admission_result,admission_accepted};fwrite(admission,4,5,out);uint32_t variant[]={variant_value,variant_commands};fwrite(variant,4,2,out);uint32_t common[]={common_value,common_count,common_cached};fwrite(common,4,3,out);uint32_t flags[]={exec_flag,exec_flags_called,exec_wide,exec_deep};fwrite(flags,4,4,out);uint32_t scored[]={exec_score_called,exec_score_value,exec_score_command,exec_score_factor};fwrite(scored,4,4,out);uint32_t tail[]={exec_tail_player,exec_tail_score,exec_tail_command,exec_tail_out1,exec_tail_out2,exec_tail_hit};fwrite(tail,4,6,out);exec_effect_after=exec_tail_player?get32((unsigned char*)exec_tail_player+0x4d):0;fwrite(&exec_effect_after,4,1,out);fwrite(&severity_called,4,1,out);fwrite(severity_args,4,5,out);fwrite(&severity_match,4,1,out);fwrite(&severity_delta,4,1,out);fwrite(severity_values,4,6,out);fwrite(&risk_first_hit,4,1,out);fwrite(risk_first_values,4,6,out);fwrite(risk_first_rng,4,3,out);fwrite(risk_first_scratch,8,1,out);fwrite(risk_first_rows,1240,1,out);fwrite(&risk_final_hit,4,1,out);fwrite(risk_final_values,4,6,out);fwrite(va(0xae2428),8,1,out);fwrite(arena+0x1c100,1240,1,out);}
static void exec_verify(unsigned pass){
 static uint32_t factor_saved[3];uint32_t factor_now[]={exec_factor,exec_distance,exec_factor_hit};if(!pass)memcpy(factor_saved,factor_now,12);else if(memcmp(factor_saved,factor_now,12))die("factor observer changed result");
 static uint32_t saved[8];static unsigned char saved_frame[56];
 uint32_t current[]={exec_called,exec_continuation,exec_delta,exec_argument,exec_regs[0],exec_regs[1],exec_regs[2],exec_regs[3]};
 if(!pass){memcpy(saved,current,sizeof(saved));memcpy(saved_frame,exec_frame,56);return;}
 for(unsigned i=0;i<8;i++){uint32_t mask=(pass==2&&i==4)?255:UINT32_MAX;if((saved[i]^current[i])&mask)die("execution prefix boundary changed");}
 if(pass==1&&memcmp(saved_frame,exec_frame,56))die("execution prefix frame changed");
 if(exec_called){
  if(exec_continuation&&exec_delta!=(uint32_t)-56)die("prefix physical stack");
  if(!exec_continuation&&exec_delta!=8)die("prefix return stack");
  if(exec_side_calls!=(exec_continuation&&((exec_argument&255)!=0)))die("prefix helper calls");
 }
}
