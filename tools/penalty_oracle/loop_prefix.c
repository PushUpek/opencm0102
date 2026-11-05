/* Private original-image execution of 006B98C0 up to 006F4C62.
 * Never starts or attaches to the game. Fingerprinted relocations preserve
 * absolute operands; no helper result is replaced by a captured answer. */
#include <windows.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <setjmp.h>

#define N 1048576
static jmp_buf escape;
static uint32_t boundary_seh;
static void escape_original(void){
 /* A private stop abandons the original frames, it must not execute their
    MSVC exception-unwind destructors against this MinGW runtime. */
 __asm__ volatile("movl %0,%%fs:0"::"r"(boundary_seh):"memory");longjmp(escape,1);
}
static unsigned char *image;
static void die(const char *s){fprintf(stderr,"loop-prefix: %s (%lu)\n",s,GetLastError());exit(2);}
static void put32(unsigned char *p,uint32_t v){memcpy(p,&v,4);}
static void put16(unsigned char *p,uint16_t v){memcpy(p,&v,2);}
static uint32_t get32(unsigned char *p){uint32_t v;memcpy(&v,p,4);return v;}
static void *at(uint32_t address){return image+address-0x400000;}
static uint32_t stopped_at;
#ifdef SELECTED_PREFIX
static void stop_selected_prefix(void){stopped_at=0x7153cf;escape_original();}
#endif
static void stop_condition(void){stopped_at=0x714d40;escape_original();}
#ifdef REACTION_PREFIX
#ifdef POSITION_ENTRY
static void stop_position(void){stopped_at=0x6bce80;escape_original();}
#ifdef FIRST_RISK
static uint32_t graph_risk_locals[6];
__attribute__((used)) static void capture_first_risk(unsigned char *frame){
 graph_risk_locals[0]=(uint32_t)(int32_t)(int8_t)frame[0x14];
 graph_risk_locals[1]=(uint32_t)(int32_t)(int8_t)frame[0x15];
 graph_risk_locals[2]=(uint32_t)(int32_t)(int8_t)frame[0x12];
 graph_risk_locals[3]=(uint32_t)(int32_t)(int8_t)frame[0x13];
 memcpy(graph_risk_locals+4,frame+0x18,8);stopped_at=0x6cffbe;escape_original();
}
__attribute__((naked)) static void stop_direction(void){__asm__ volatile("movl %esp,%eax\n pushl %eax\n call _capture_first_risk");}
#else
static void stop_direction(void){
#ifdef MOVEMENT_PREFIX
 stopped_at=0x6f3a67;
#elif defined(ACTION_SELECTION)
 stopped_at=0x6f0b11;
#elif defined(FIRST_RISK)
#ifdef RISK_RETURN
#ifdef ACTION_EFFECTS
#ifdef ACTION_CORRECTION
#ifdef ACTION_COST
#ifdef SPECIAL_GATE
#ifdef ACTION_CLASSIFY
#ifdef ACTION_MESSAGE
#ifdef ACTION_QUEUE
#ifdef ACTION_BALL
#ifdef ACTION_SCAN
#ifdef ACTION_SCAN_RETURN
#ifdef ACTION_PENDING
#ifdef ACTION_RETURN
#ifdef ACTION_PARENT
#ifdef DISPATCH_RETURN
#ifdef ROOT_POST
#ifdef ROOT_ARRIVAL
#ifdef RECEIVE_PREFIX
#ifdef RECEIVE_CHOICE
#ifdef RECEIVE_SCORE
#ifdef RECEIVE_EVENT
#ifdef RECEIVE_ADMISSION
#ifdef RECEIVE_SELECTED
#ifdef RECEIVE_RISK
#ifdef RECEIVE_DIRECTION
#ifdef RECEIVE_OWNER
#ifdef RECEIVE_MESSAGE
#ifdef RECEIVE_RETURN
#ifdef RECEIVE_COMPLETE
#ifdef STRONG_SKILL
#ifdef STRONG_COMPLETE
#ifdef INTERCEPT_PREFIX
#ifdef INTERCEPT_REJECT
#ifdef INTERCEPT_COMPLETE
#ifdef UNCONTESTED_COMPLETE
#ifdef CARRIER_ROUTE
 stopped_at=0x71353c;
#else
 stopped_at=0x6f9cd0;
#endif
#else
 stopped_at=0x6f6040;
#endif
#else
 stopped_at=0x6f6028;
#endif
#else
 stopped_at=0x6f5e02;
#endif
#else
 stopped_at=0x6f6dac;
#endif
#else
 stopped_at=0x7130a9;
#endif
#else
#ifdef INTERCEPT_PREFIX
#ifdef INTERCEPT_REJECT
#ifdef INTERCEPT_COMPLETE
#ifdef UNCONTESTED_COMPLETE
#ifdef CARRIER_ROUTE
 stopped_at=0x71353c;
#else
 stopped_at=0x6f9cd0;
#endif
#else
 stopped_at=0x6f6040;
#endif
#else
 stopped_at=0x6f6028;
#endif
#else
 stopped_at=0x6f5e02;
#endif
#else
 stopped_at=0x6f6dac;
#endif
#endif
#else
 stopped_at=0x6f9dad;
#endif
#else
 stopped_at=0x6f9152;
#endif
#else
 stopped_at=0x6f8dd1;
#endif
#else
 stopped_at=0x6f7974;
#endif
#else
 stopped_at=0x6f7303;
#endif
#else
 stopped_at=0x6f72e6;
#endif
#else
 stopped_at=0x6c8ccc;
#endif
#else
 stopped_at=0x6f724e;
#endif
#else
 stopped_at=0x6f7237;
#endif
#else
 stopped_at=0x6f71e8;
#endif
#else
 stopped_at=0x6f6e96;
#endif
#else
 stopped_at=0x6f6c00;
#endif
#else
 stopped_at=0x6ba431;
#endif
#else
 stopped_at=0x713bde;
#endif
#else
 stopped_at=0x7137df;
#endif
#else
 stopped_at=0x6fa28c;
#endif
#else
 stopped_at=0x6fffd4;
#endif
#else
 stopped_at=0x6ffdbd;
#endif
#else
 stopped_at=0x6f5c30;
#endif
#else
 stopped_at=0x6ffd85;
#endif
#else
 stopped_at=0x6ffabc;
#endif
#else
 stopped_at=0x6ffab7;
#endif
#else
 stopped_at=0x6fd647;
#endif
#else
 stopped_at=0x6fd2a6;
#endif
#else
 stopped_at=0x6fce73;
#endif
#else
 stopped_at=0x6fcc27;
#endif
#else
 stopped_at=0x6fcb11;
#endif
#else
 stopped_at=0x6fb517;
#endif
#else
 stopped_at=0x6cffbe;
#endif
#elif defined(ACTION_SEVERITY)
 stopped_at=0x6cfebb;
#elif defined(DIRECTION_ENTRY)
 stopped_at=0x6cfe10;
#else
 stopped_at=0x6f09f0;
#endif
 escape_original();
}
#endif
#else
static void stop_position(void){stopped_at=0x713fc0;escape_original();}
#endif
#ifdef ACTION_SELECTION
#ifdef MOVEMENT_PREFIX
__attribute__((used)) static void stop_carrier_move(void){stopped_at=0x6f0ccf;escape_original();}
#endif
#ifdef MOVEMENT_COMPLETE
#ifdef INTERCEPT_COMPLETE
__attribute__((used)) static void capture_global_commentary(uint32_t*,uint32_t);
__attribute__((naked,used)) static void stop_commentary(void){__asm__ volatile("movl %esp,%eax\n pushl %ecx\n pushl %eax\n call _capture_global_commentary");}
#else
__attribute__((used)) static void stop_commentary(void){stopped_at=0x6d6f70;escape_original();}
#endif


#endif
static void stop_event(void){stopped_at=0x6d0980;escape_original();}
#endif
#ifdef POST_KEEPER
#ifdef SELECTION_RETURN
static void clear_selection_diagnostics(void);
#endif
#ifdef LOOSE_RECOVERY
__attribute__((used)) static void capture_selection_entry(uint32_t source,uint32_t *frame){
 uint32_t base=get32((unsigned char*)(uintptr_t)source+0x19e);
#ifdef SELECTION_RETURN
 clear_selection_diagnostics();
#endif
 fprintf(stderr,"selection caller=%08lx actor=%08lx arg0=%lu arg1=%lu\n",(unsigned long)(frame[0]-(uintptr_t)image+0x400000),(unsigned long)(0x20000000+source-base),(unsigned long)(frame[1]&255),(unsigned long)(frame[2]&255));
 stopped_at=0x6fa490;escape_original();
}
__attribute__((naked,used)) static void stop_selection(void){__asm__ volatile("movl %esp,%eax\n pushl %eax\n pushl %ecx\n call _capture_selection_entry");}
#else
static void stop_selection(void){stopped_at=0x6fa490;escape_original();}
#endif
#endif
#ifdef NEIGHBOR_STEP
#pragma pack(push,1)
typedef struct {unsigned char x,y,score[10];uint32_t best;} GraphNeighborEvent;
#pragma pack(pop)
static GraphNeighborEvent graph_neighbor_events[9];
static unsigned graph_neighbor_count,graph_neighbor_active;
static int graph_neighbor_observe=1;
__attribute__((used,noinline)) static void capture_neighbor_score(unsigned char *frame){
 if(!graph_neighbor_active)return;
 if(graph_neighbor_count>=9)die("neighbor event count");
 GraphNeighborEvent *e=graph_neighbor_events+graph_neighbor_count++;
 e->x=frame[0x1c];e->y=frame[0x20];memcpy(&e->best,frame+0x34,4);
 __asm__ volatile("fstpt %0\n fldt %0":"=m"(e->score));
}
__attribute__((naked)) static void observe_neighbor_score(void){
 __asm__ volatile("pushfl\n pushal\n leal 40(%esp),%eax\n pushl %eax\n call _capture_neighbor_score\n addl $4,%esp\n popal\n popfl\n fcoms 56(%esp)\n fnstsw %ax\n ret");
}
static unsigned char __attribute__((thiscall)) call_move_neighbor(void *match,void *player,unsigned char *x,char *y,int flags){
 typedef unsigned char (__attribute__((thiscall)) *Fn)(void*,void*,unsigned char*,char*,int);
 graph_neighbor_count=0;graph_neighbor_active=1;unsigned char result=((Fn)at(0x6bce80))(match,player,x,y,flags);graph_neighbor_active=0;return result;
}
#endif
#ifdef DISPATCH_PREFIX
static uint32_t graph_dispatch[128][3],graph_dispatch_count,graph_dispatch_override;
#ifdef SELECTION_RETURN
static void clear_selection_diagnostics(void){graph_dispatch_count=0;}
#endif
static uint32_t graph_match_base;
#ifdef CARRIER_SCORE
__attribute__((used)) static void capture_carrier_score(uint32_t source,uint32_t score,uint32_t command){
 graph_dispatch_count=0;uint32_t values[3]={0x20000000+source-graph_match_base,score&65535,command&65535};
 for(unsigned j=0;j<3;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xe20+j*4;row[1]=4;row[2]=values[j];}
 stopped_at=0x6f0e2d;escape_original();
}
#ifdef CARRIER_SELECTED
__attribute__((used)) static void capture_carrier_selected(uint32_t source,uint32_t score,uint32_t command,uint32_t selected,unsigned char *frame){
 graph_dispatch_count=0;uint32_t values[3]={0x20000000+source-graph_match_base,score&65535,command&65535};
 for(unsigned j=0;j<3;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xe20+j*4;row[1]=4;row[2]=values[j];}
 uint32_t fields[6]={selected?0x20000000+selected-graph_match_base:0,*(uint16_t*)(frame+0x38),frame[0x28],frame[0x48],frame[0x37],frame[0x2f]};
 for(unsigned j=0;j<6;j++){if(!selected&&j!=0&&j!=3)continue;uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xd00+j*4;row[1]=4;row[2]=fields[j];}
#ifdef CARRIER_PAIR_MESSAGE
 stopped_at=0x6f1296;
#elif defined(CARRIER_PAIR_RISK)
 stopped_at=0x6f0e7a;
#else
 stopped_at=0x6f0e5d;
#endif
 escape_original();
}
#ifdef CARRIER_MESSAGE
__attribute__((used)) static void *carrier_no_target_resume;
#ifdef CARRIER_PAIR_RISK
__attribute__((used)) static void *carrier_pair_resume,*carrier_pair_return_resume;
__attribute__((used)) static uint32_t carrier_pair_source_score;
__attribute__((naked,used)) static void guard_carrier_selected(void){__asm__ volatile("movl %edi,_carrier_pair_source_score\n movl %eax,%edi\n testl %edi,%edi\n je 1f\n jmp *_carrier_pair_resume\n 1: jmp *_carrier_no_target_resume");}
__attribute__((naked,used)) static void guard_carrier_pair_return(void){__asm__ volatile("testl %edi,%edi\n je 1f\n movl %esp,%edx\n pushl %edx\n pushl %edi\n pushl %ebp\n pushl _carrier_pair_source_score\n pushl %esi\n call _capture_carrier_selected\n 1: movw 0x198(%esi),%ax\n jmp *_carrier_pair_return_resume");}
#else
__attribute__((naked,used)) static void guard_carrier_selected(void){__asm__ volatile("testl %eax,%eax\n jne _stop_carrier_selected\n movl %eax,%edi\n jmp *_carrier_no_target_resume");}
#endif
__attribute__((used)) static void capture_carrier_failure(uint32_t source){graph_dispatch_count=1;graph_dispatch[0][0]=0xe20;graph_dispatch[0][1]=4;graph_dispatch[0][2]=0x20000000+source-graph_match_base;stopped_at=0x6f39af;escape_original();}
__attribute__((naked)) static void stop_carrier_failure(void){__asm__ volatile("pushl %esi\n call _capture_carrier_failure");}
#endif
__attribute__((naked,used)) static void stop_carrier_selected(void){__asm__ volatile("movl %esp,%edx\n pushl %edx\n pushl %eax\n pushl %ebp\n pushl %edi\n pushl %esi\n call _capture_carrier_selected");}
#endif
__attribute__((naked,used)) static void stop_carrier_score(void){__asm__ volatile("pushl %ebp\n pushl %edi\n pushl %esi\n call _capture_carrier_score");}
#endif

#ifdef RECEIVE_DIRECTION
#ifdef RECEIVE_DIRECTION_POWER
#ifdef RECEIVE_DIRECTION_COMPLETE
__attribute__((used)) static void *receive_direction_active_resume;
__attribute__((used)) static uint32_t receive_direction_active;
__attribute__((naked,used)) static void enter_receive_direction_active(void){__asm__ volatile("movl $1,_receive_direction_active\n movb 0x27(%edi),%cl\n movl 0x2c(%esp),%ebp\n jmp *_receive_direction_active_resume");}
__attribute__((used)) static void capture_receive_direction_complete(uint32_t *frame,uint32_t value){
 graph_dispatch_count=0;
 for(unsigned j=0;j<3;j++){if(j==0&&!(value&255))continue;uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xd70+j;row[1]=1;row[2]=*(unsigned char*)(uintptr_t)frame[5+j];}
 uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xd7d;row[1]=1;row[2]=value&255;
 stopped_at=0x6f7974;escape_original();
}
__attribute__((naked,used)) static void guard_receive_direction_complete(void){__asm__ volatile("cmpl $0,_receive_direction_active\n jne 1f\n ret $0x1c\n 1: movl %esp,%edx\n pushl %eax\n pushl %edx\n call _capture_receive_direction_complete");}
#else
__attribute__((used)) static void capture_receive_direction_power(unsigned char *frame,unsigned char *second,unsigned char *third){
 graph_dispatch_count=0;
 /* Output0 aliases an untouched caller local on this no-event path. Compare
    only the two outputs initialized by this helper, plus factor/adjustment. */
 uint32_t values[5]={*second,*third,get32(frame+0x1c),get32(frame+0x20),frame[0x28]};
 for(unsigned j=0;j<5;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=j<2?0xd71+j:0xd74+(j-2)*4;row[1]=j<2||j==4?1:4;row[2]=values[j];}
 stopped_at=0x6e9b8a;escape_original();
}
__attribute__((naked,used)) static void stop_receive_direction_power(void){__asm__ volatile("movl %esp,%eax\n pushl %ebp\n pushl %esi\n pushl %eax\n call _capture_receive_direction_power");}
#endif
#else
static void stop_receive_direction_active(void){graph_dispatch_count=1;graph_dispatch[0][0]=0xe64;graph_dispatch[0][1]=4;uint32_t source=get32((unsigned char*)(uintptr_t)graph_match_base+0x477e);graph_dispatch[0][2]=source?0x20000000+source-graph_match_base:0;stopped_at=0x6e996e;escape_original();}
#endif
#endif
#ifdef RECEIVE_ADMISSION
__attribute__((used)) static void *receive_common_resume,*receive_common_skip,*receive_selector_return;
__attribute__((used)) static void capture_receive_admission(uint32_t *frame,uint32_t source,uint32_t candidate){
 graph_dispatch_count=0;uint32_t values[8]={0x20000000+source-graph_match_base,0x20000000+candidate-graph_match_base,frame[0x28/4],frame[0x1c/4],frame[0x20/4],((unsigned char*)frame)[0x11],((unsigned char*)frame)[0x12],((unsigned char*)frame)[0x13]};
 for(unsigned j=0;j<8;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xeb0+j*4;row[1]=4;row[2]=values[j];}stopped_at=0x6c8ccc;escape_original();}
__attribute__((naked,used)) static void guard_receive_admission(void){__asm__ volatile("pushfl\n pushl %eax\n movl 0x254(%esp),%eax\n cmpl _receive_selector_return,%eax\n popl %eax\n je 1f\n popfl\n testl %ebp,%ebp\n je 2f\n jmp *_receive_common_resume\n 2: jmp *_receive_common_skip\n 1: popfl\n movl %esp,%eax\n pushl %esi\n pushl %ebp\n pushl %eax\n call _capture_receive_admission");}
#endif
#ifdef ACTION_RETURN
__attribute__((used)) static void capture_accept_return(uint32_t result,uint32_t source,uint32_t *stack,uint32_t delta,uint32_t command){
 (void)result;(void)command;
#ifdef RECEIVE_COMPLETE
 graph_dispatch_count=0;uint32_t *frame=stack;uint32_t *entry=stack+0x4c/4;
 uint32_t fields[10]={0x20000000+source-graph_match_base,entry[1]&65535,entry[2]&255,entry[3]&255,frame[0x34/4],frame[0x30/4],delta&65535,frame[0x38/4],entry[1]&65535,((unsigned char*)frame)[0x10]};
 const uint32_t ats[10]={0xe64,0xe70,0xe74,0xe78,0xe80,0xe84,0xe88,0xe8c,0xe90,0xe94};
 for(unsigned j=0;j<10;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=ats[j];row[1]=4;row[2]=fields[j];}
#ifdef RECEIVE_LOW
 stopped_at=0x6f6e96;
#else
 stopped_at=0x6f6dac;
#endif
 escape_original();
#else
 (void)stack;(void)delta;(void)command;
 graph_dispatch_count=1;
#ifdef ROOT_ARRIVAL
 (void)result;graph_dispatch[0][0]=0xe64;graph_dispatch[0][1]=4;graph_dispatch[0][2]=0x20000000+source-graph_match_base;
#ifdef RECEIVE_PREFIX
 uint32_t *frame=stack;stack+=0x4c/4;
#endif
 graph_dispatch_count=4;for(unsigned j=0;j<3;j++){graph_dispatch[j+1][0]=0xe70+j*4;graph_dispatch[j+1][1]=4;graph_dispatch[j+1][2]=stack[j+1]&(j==0?65535:255);}stopped_at=0x6f6c00;
#ifdef RECEIVE_PREFIX
 uint32_t values[6]={frame[0x34/4],frame[0x30/4],delta&65535,frame[0x38/4],stack[1]&65535,((unsigned char*)frame)[0x10]};
 for(unsigned j=0;j<6;j++){
#ifdef RECEIVE_CHOICE
 if(j==2)continue; // EDI now carries a later random value, not the angle delta.
#endif
 uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xe80+j*4;row[1]=4;row[2]=values[j];}stopped_at=0x6f6e96;
#ifdef RECEIVE_CHOICE
 uint32_t extra[2]={command&255,result&65535};for(unsigned j=0;j<2;j++){
#ifdef RECEIVE_OWNER
 if(j==0)continue; // EBX now holds the receiver ranking score.
#endif
#ifdef RECEIVE_SCORE
 if(j==1)continue; // EAX no longer holds the selected attribute after scoring.
#endif
 uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xe98+j*4;row[1]=4;row[2]=extra[j];}stopped_at=0x6f71e8;
#ifdef RECEIVE_SCORE
#ifdef RECEIVE_EVENT
#ifndef RECEIVE_SELECTED
 graph_dispatch[graph_dispatch_count][0]=0xea0;graph_dispatch[graph_dispatch_count][1]=1;graph_dispatch[graph_dispatch_count++][2]=result&255;
#endif
#ifdef RECEIVE_ADMISSION
#ifdef RECEIVE_SELECTED
 uint32_t returned=result;
#ifdef RECEIVE_RISK
 returned=delta;
#endif
 uint32_t selected[6]={returned?0x20000000+returned-graph_match_base:0,frame[0x24/4]&65535,((unsigned char*)frame)[0x1c],((unsigned char*)frame)[0x3c],((unsigned char*)frame)[0x12],((unsigned char*)frame)[0x13]};
 for(unsigned j=0;j<6;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xed0+j*4;row[1]=4;row[2]=selected[j];}
#ifdef RECEIVE_RISK
#ifdef RECEIVE_DIRECTION
#ifdef RECEIVE_OWNER
#ifdef RECEIVE_MESSAGE
#ifdef RECEIVE_RETURN
#ifdef RECEIVE_COMPLETE
#ifdef STRONG_SKILL
#ifdef STRONG_COMPLETE
#ifdef INTERCEPT_PREFIX
#ifdef INTERCEPT_REJECT
#ifdef INTERCEPT_COMPLETE
#ifdef UNCONTESTED_COMPLETE
#ifdef CARRIER_ROUTE
 stopped_at=0x71353c;
#else
 stopped_at=0x6f9cd0;
#endif
#else
 stopped_at=0x6f6040;
#endif
#else
 stopped_at=0x6f6028;
#endif
#else
 stopped_at=0x6f5e02;
#endif
#else
 stopped_at=0x6f6dac;
#endif
#else
 stopped_at=0x7130a9;
#endif
#else
#ifdef INTERCEPT_PREFIX
#ifdef INTERCEPT_REJECT
#ifdef INTERCEPT_COMPLETE
#ifdef UNCONTESTED_COMPLETE
#ifdef CARRIER_ROUTE
 stopped_at=0x71353c;
#else
 stopped_at=0x6f9cd0;
#endif
#else
 stopped_at=0x6f6040;
#endif
#else
 stopped_at=0x6f6028;
#endif
#else
 stopped_at=0x6f5e02;
#endif
#else
 stopped_at=0x6f6dac;
#endif
#endif
#else
 stopped_at=0x6f9dad;
#endif
#else
 stopped_at=0x6f9152;
#endif
#else
 stopped_at=0x6f8dd1;
#endif
#else
 stopped_at=0x6f7974;
#endif
#else
 stopped_at=0x6f7303;
#endif
#else
 stopped_at=0x6f72e6;
#endif
#else
 stopped_at=0x6c8ccc;
#endif
#else
 stopped_at=0x6f724e;
#endif
#else
 stopped_at=0x6f7237;
#endif
#endif
#endif
#endif
#else
#ifdef ROOT_POST
 (void)result;graph_dispatch[0][0]=0xe64;graph_dispatch[0][1]=4;graph_dispatch[0][2]=0x20000000+source-graph_match_base;stopped_at=0x6ba431;
#else
#ifdef ACTION_PARENT
 (void)result;graph_dispatch[0][0]=0xe64;graph_dispatch[0][1]=4;graph_dispatch[0][2]=0x20000000+source-graph_match_base;
#ifdef DISPATCH_RETURN
 graph_dispatch_count=2;graph_dispatch[1][0]=0xe68;graph_dispatch[1][1]=1;graph_dispatch[1][2]=result&255;stopped_at=0x713bde;
#else
 stopped_at=0x7137df;
#endif
#else
 (void)source;graph_dispatch[0][0]=0xe60;graph_dispatch[0][1]=1;graph_dispatch[0][2]=result&255;stopped_at=0x6fa28c;
#endif
#endif
#endif
 escape_original();
#endif
}
__attribute__((naked,used)) static void stop_accept_return(void){__asm__ volatile("movl %esp,%edx\n pushl %ebx\n pushl %edi\n pushl %edx\n"
#ifdef RECEIVE_PREFIX
 "pushl %esi\n"
#elif defined(ROOT_ARRIVAL)
 "pushl %ecx\n"
#elif defined(ROOT_POST)
 "pushl 0(%ebp)\n"
#else
 "pushl %esi\n"
#endif
 "pushl %eax\n call _capture_accept_return");}
#endif

#ifdef RECEIVE_COMPLETE
__attribute__((used)) static void *receive_low_resume;
__attribute__((naked)) static void guard_receive_low(void){__asm__ volatile(
#ifndef RECEIVE_LOW
 "cmpw $90,%di\n jle _stop_accept_return\n"
#endif
 "movl 0x19e(%esi),%eax\n jmp *_receive_low_resume");}
#ifdef RECEIVE_LOW
__attribute__((used)) static void *receive_low_choice_resume;
__attribute__((naked,used)) static void guard_receive_low_choice(void){__asm__ volatile("cmpw $90,%di\n jle _stop_accept_return\n movb 39(%esi),%al\n cmpb $1,%al\n jmp *_receive_low_choice_resume");}
#endif
#endif
#ifdef ACTION_CALL
static uint32_t graph_action_args[7],graph_action_context_active;
#ifdef ACTION_MESSAGE
static uint32_t graph_message[8];
#ifdef ACTION_SCAN
__attribute__((used)) static uint32_t graph_ball_frame,graph_ball_source,graph_ball_x,graph_ball_y,graph_ball_target;
static uint32_t graph_intercept[5],graph_intercept_context_active;
#ifdef INTERCEPT_PREFIX
__attribute__((used)) static uint32_t graph_intercept_values[4];
#ifdef INTERCEPT_REJECT
#ifdef INTERCEPT_EVENT
__attribute__((used)) static uint32_t graph_intercept_event;
#ifdef INTERCEPT_PLACEMENT
__attribute__((used)) static uint32_t graph_intercept_placement_stop;
__attribute__((naked,used)) static void stop_intercept_placement(void){__asm__ volatile("movl $0x6cda13,_graph_intercept_placement_stop\n movl 12(%esp),%ecx\n addl $600,%esp\n jmp _stop_ball_scan");}
#endif
__attribute__((used)) static void *intercept_accept_resume;
__attribute__((naked)) static void observe_intercept_accept(void){__asm__ volatile("movl %edi,_graph_intercept_values\n movl %ebx,_graph_intercept_values+4\n movl %ebp,_graph_intercept_values+8\n movl 16(%esp),%eax\n movl %eax,_graph_intercept_values+12\n movl 16(%esp),%edi\n leal 28(%esp),%eax\n jmp *_intercept_accept_resume");}
#ifdef INTERCEPT_MESSAGE
__attribute__((used)) static void *intercept_no_event_resume;
__attribute__((naked)) static void guard_intercept_event(void){__asm__ volatile("testb %al,%al\n jnz _stop_intercept_event\n movb %al,24(%esp)\n jmp *_intercept_no_event_resume");}
#endif
__attribute__((naked,used)) static void stop_intercept_event(void){__asm__ volatile("movzbl %al,%eax\n movl %eax,_graph_intercept_event\n addl $552,%esp\n movl %esi,%ecx\n jmp _stop_ball_scan");}
#endif
__attribute__((naked,used)) static void guard_intercept_reject(void){__asm__ volatile("movl %edi,_graph_intercept_values\n movl %ebx,_graph_intercept_values+4\n movl %ebp,_graph_intercept_values+8\n movl 16(%esp),%eax\n movl %eax,_graph_intercept_values+12\n addl $552,%esp\n movl %esi,%ecx\n jmp _stop_ball_scan");}
#endif
__attribute__((naked,used)) static void guard_intercept_prefix(void){__asm__ volatile("movl %edi,_graph_intercept_values\n movl %ebx,_graph_intercept_values+4\n addl $552,%esp\n movl %esi,%ecx\n jmp _stop_ball_scan");}
#endif
static void *graph_ball_entry;
#ifdef ACTION_SCAN_RETURN
__attribute__((naked,used)) static void guard_ball_scan(void){__asm__ volatile("addl $552,%esp\n movl %esi,%ecx\n jmp _stop_ball_scan");}
#endif
__attribute__((naked)) static void enter_ball_scan(void){__asm__ volatile("leal 32(%esp),%eax\n movl %eax,_graph_ball_frame\n movl %esi,_graph_ball_source\n movl %ebx,_graph_ball_x\n movl %ebp,_graph_ball_y\n movl %edi,_graph_ball_target\n jmp *_graph_ball_entry");}
__attribute__((used)) static void capture_intercept(uint32_t source,uint32_t *args){graph_intercept_context_active=1;graph_intercept[0]=0x20000000+source-graph_match_base;graph_intercept[1]=args[1]&65535;graph_intercept[2]=args[2]&255;graph_intercept[3]=args[3];graph_intercept[4]=args[4]&255;
#ifdef INTERCEPT_PREFIX
 graph_intercept_values[0]&=65535;graph_intercept_values[1]&=255;
#ifdef INTERCEPT_REJECT
 graph_intercept_values[2]&=65535;graph_intercept_values[3]&=65535;
#ifdef INTERCEPT_COMPLETE
#ifdef INTERCEPT_EVENT
 graph_dispatch_override=0x6f605b;
#ifdef INTERCEPT_PLACEMENT
 if(graph_intercept_placement_stop)graph_dispatch_override=graph_intercept_placement_stop;
#endif
#else
 graph_dispatch_override=0x6f6040;
#endif
#else
 graph_dispatch_override=0x6f6028;
#endif
#else
 graph_dispatch_override=0x6f5e02;
#endif
#elif defined(ACTION_SCAN_RETURN)
 graph_dispatch_override=0x6f5c4e;
#else
 graph_dispatch_override=0x6f5c30;
#endif
}
__attribute__((naked,used)) static void stop_ball_scan(void){__asm__ volatile("movl %esp,%eax\n pushl %eax\n pushl %ecx\n call _capture_intercept\n addl $8,%esp\n movl _graph_ball_frame,%esp\n movl _graph_ball_source,%esi\n movl _graph_ball_x,%ebx\n movl _graph_ball_y,%ebp\n movl _graph_ball_target,%edi\n jmp _stop_action");}
#endif
#ifdef ACTION_QUEUE
static uint32_t graph_commentary_active;
static void *graph_commentary_entry,*graph_commentary_resume;
__attribute__((used)) static void arm_commentary(uint32_t *args,uint32_t queue){
 for(unsigned j=0;j<7;j++)graph_message[j]=args[j];
 graph_message[0]&=65535;graph_message[1]=0x20000000+graph_message[1]-graph_match_base;
 for(unsigned j=2;j<6;j++)graph_message[j]&=255;
 graph_message[7]=queue==get32((unsigned char*)(uintptr_t)graph_match_base+0x8f7a);graph_commentary_active=1;
}
#ifdef INTERCEPT_COMPLETE
__attribute__((used)) static void capture_global_commentary(uint32_t *frame,uint32_t queue){
 arm_commentary(frame+1,queue);graph_dispatch_count=0;
 for(unsigned j=0;j<8;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xe00+j*4;row[1]=4;row[2]=graph_message[j];}
 fprintf(stderr,"commentary caller=%08lx message=%04lx\n",(unsigned long)(frame[0]-(uintptr_t)image+0x400000),(unsigned long)graph_message[0]);
#ifdef CARRIER_COMPLETE
 stopped_at=frame[0]-(uintptr_t)image+0x400000-5;
#elif defined(CARRIER_MESSAGE)
 stopped_at=(frame[0]-(uintptr_t)image+0x400000)==0x6f39aa?0x6f39a5:0x6d6f70;
#else
 stopped_at=0x6d6f70;
#endif
 escape_original();
}
#endif
__attribute__((used)) static void *graph_commentary_return;
__attribute__((naked,used)) static void leave_commentary(void){__asm__ volatile("movl $0,_graph_commentary_active\n jmp *_graph_commentary_return");}
__attribute__((naked)) static void enter_commentary(void){__asm__ volatile("pushfl\n pushal\n leal 40(%esp),%eax\n pushl %ecx\n pushl %eax\n call _arm_commentary\n addl $8,%esp\n movl 36(%esp),%eax\n movl %eax,_graph_commentary_return\n movl $_leave_commentary,36(%esp)\n popal\n popfl\n jmp *_graph_commentary_entry");}
__attribute__((naked)) static void guard_commentary(void){__asm__ volatile("cmpl $0,_graph_commentary_active\n je _stop_commentary\n movb 16(%esp),%al\n subl $32,%esp\n jmp *_graph_commentary_resume");}
#endif
#endif
#ifdef SELECTOR_INIT
static uint32_t graph_selector_values[24];
#ifdef ACTION_RISK
static uint32_t graph_loop_risk[6],graph_severity_args[5];
__attribute__((used)) static unsigned char graph_action_selector_skipped;
__attribute__((used)) static uint32_t graph_action_risk_active;
#ifdef RISK_RETURN
static int graph_risk_observe=1;
#endif
__attribute__((used)) static void *graph_risk_entry,*graph_risk_resume;
#endif
#endif
#ifdef ACCEPT_PREFIX
static uint32_t graph_accept_values[8];
#endif
#endif
__attribute__((used)) static void capture_dispatch(unsigned char *frame,unsigned char *subject,uint32_t ranking,uint32_t selected_score){
 (void)selected_score;
 (void)ranking;
 (void)subject;
 const uint32_t fields[20][2]={{0x14,4},{0x18,4},{0x44,4},{0x70,4},{0x54,1},{0x88,1},{0x5f,1},{0x37,1},{0x78,2},{0x7a,4},{0x7e,4},{0x82,4},{0x2b4,4},{0x74,1},{0x36,1},{0x90,4},{0x53,1},{0x68,1},{0x60,4},{0x2f,1}};
 for(unsigned j=0;j<20;j++){graph_dispatch[j][0]=fields[j][0];graph_dispatch[j][1]=fields[j][1];graph_dispatch[j][2]=0;memcpy(&graph_dispatch[j][2],frame+fields[j][0],fields[j][1]);}
 graph_dispatch_count=20;
#ifdef DIRECT_TARGET
 if(graph_dispatch_override==0x713a8e){for(unsigned j=0;j<2;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=j?0x3c:0x38;row[1]=1;row[2]=frame[row[0]];}}
#endif
#ifdef SCORE_ZERO_PREFIX
 if(graph_dispatch_override==0x71284b||graph_dispatch_override==0x712c91){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0x20;row[1]=4;row[2]=get32(frame+0x20);}
#endif
#ifdef CARRIER_ROUTE
 if(graph_dispatch_override==0x71353c){
  uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xfe0;row[1]=4;row[2]=ranking;
  row=graph_dispatch[graph_dispatch_count++];row[0]=0xfe4;row[1]=4;row[2]=selected_score;
 }
#endif
#ifdef PRESSURE_STEP
 const uint32_t extra[][2]={{0x4a,1},{0x4b,1},{0x6f,1},{0x6d,1},{0x6e,1},{0x49,1},{0x70,4}};
 for(unsigned j=0;j<7;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=extra[j][0];row[1]=extra[j][1];row[2]=0;memcpy(row+2,frame+row[0],row[1]);}
 for(unsigned j=0;j<graph_dispatch_count;j++){if(graph_dispatch[j][0]==0x7a)graph_dispatch[j][2]=*(uint16_t*)(frame+0x78)!=0;if(graph_dispatch[j][0]==0x7e)graph_dispatch[j][2]=*(uint16_t*)(frame+0x78);}
 if(*(signed char*)(frame+0x49)!=0){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0x28;row[1]=4;row[2]=get32(frame+0x28);row=graph_dispatch[graph_dispatch_count++];row[0]=0x58;row[1]=4;row[2]=get32(frame+0x58);}
#ifdef CHOICE_STEP
 const uint32_t choice_fields[][2]={{0x27,1},{0x8c,1},{0x94,1},{0x98,1},{0x54,1},{0x28,4},{0x30,4},{0x58,4}};
 for(unsigned j=0;j<8;j++){if(graph_dispatch_override==0x71373a&&get32(frame+0x58)==0&&(choice_fields[j][0]==0x8c||choice_fields[j][0]==0x94||choice_fields[j][0]==0x98))continue;uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=choice_fields[j][0];row[1]=choice_fields[j][1];row[2]=0;memcpy(row+2,frame+row[0],row[1]);if(row[0]==0x58&&row[2])row[2]=0x20000000+row[2]-graph_match_base;}
 for(unsigned j=0;j<graph_dispatch_count;j++)if(graph_dispatch[j][0]==0x58){uint32_t pointer=get32(frame+0x58);graph_dispatch[j][2]=pointer?0x20000000+pointer-graph_match_base:0;}
 #ifdef ACTION_SCORE
 const uint32_t action_fields[][2]={{0x10,4},{0x28,4},{0x37,1},{0x88,1}};
 for(unsigned j=0;j<4;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=action_fields[j][0];row[1]=action_fields[j][1];row[2]=0;memcpy(row+2,frame+row[0],row[1]);}
#endif
#ifdef NEIGHBOR_STEP
 const uint32_t neighbor_fields[]={0x1f,0x35,0x43};
 for(unsigned j=0;j<3;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=neighbor_fields[j];row[1]=1;row[2]=frame[row[0]];}
 if(graph_neighbor_observe){
 uint32_t *count_row=graph_dispatch[graph_dispatch_count++];count_row[0]=0xff0;count_row[1]=4;count_row[2]=graph_neighbor_count;
 for(unsigned j=0;j<graph_neighbor_count;j++)for(unsigned k=0;k<4;k++){
  uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0x1000+j*16+k*4;row[1]=4;memcpy(row+2,((unsigned char*)(graph_neighbor_events+j))+k*4,4);
 }
 }
#ifdef DIRECTION_SCORE
 int state=(signed char)*(unsigned char*)(uintptr_t)(get32(subject+0x19e)+0x8ea9);
 float distance;memcpy(&distance,frame+0x18,4);
 /* Frame+AA is only an output after 00712CBB calls 00713E90. Earlier
    stops (notably 0071272C) contain bytes left by a prior dispatcher. */
 if((!graph_dispatch_override||graph_dispatch_override>=0x712d28)&&(state<2||(state<4&&distance>1.41))){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xaa;row[1]=2;row[2]=0;memcpy(row+2,frame+0xaa,2);}
#endif
#if defined(RANK_STEP) && !defined(ACTION_BUSY)
 uint32_t *ranking_row=graph_dispatch[graph_dispatch_count++];ranking_row[0]=0xfe0;ranking_row[1]=4;ranking_row[2]=ranking;
#endif
#if defined(PICK_STEP) && !defined(ACTION_BUSY)
 uint32_t *selected_row=graph_dispatch[graph_dispatch_count++];selected_row[0]=0xfe4;selected_row[1]=4;selected_row[2]=selected_score;
#endif
#ifdef NEIGHBOR_RESOLVE
#ifdef RANDOM_SCORE
#ifdef SCORE_GATE
#ifdef SCORE_FLAGS
#ifdef DIRECTION_SCORE
#ifdef FINAL_MARGIN
#ifdef LATE_RANDOM
#ifdef RANK_STEP
#ifdef PICK_STEP
#ifdef ACTION_ROUTE
#ifdef ACTION_CALL
#ifdef ACTION_BUSY
#ifdef ACCEPT_PREFIX
#ifdef ACCEPT_SCORE
#ifdef ACCEPT_RANK
#ifdef SELECTOR_INIT
#ifdef SELECTOR_FACTOR
#ifdef SELECTOR_GATE
#ifdef SELECTOR_RETURN
#ifdef ACTION_RISK
#ifdef RISK_RETURN
#ifdef ACTION_EFFECTS
#ifdef ACTION_CORRECTION
#ifdef ACTION_COST
#ifdef SPECIAL_GATE
#ifdef ACTION_CLASSIFY
#ifdef ACTION_MESSAGE
#ifdef ACTION_QUEUE
#ifdef ACTION_BALL
#ifdef ACTION_SCAN
#ifdef ACTION_SCAN_RETURN
#ifdef ACTION_PENDING
#ifdef ACTION_RETURN
#ifdef ACTION_PARENT
#ifdef DISPATCH_RETURN
#ifdef ROOT_POST
#ifdef ROOT_ARRIVAL
#ifdef RECEIVE_PREFIX
#ifdef RECEIVE_CHOICE
#ifdef RECEIVE_SCORE
#ifdef RECEIVE_EVENT
#ifdef RECEIVE_ADMISSION
#ifdef RECEIVE_SELECTED
#ifdef RECEIVE_RISK
#ifdef RECEIVE_DIRECTION
#ifdef RECEIVE_OWNER
#ifdef RECEIVE_MESSAGE
#ifdef RECEIVE_RETURN
#ifdef RECEIVE_COMPLETE
#ifdef STRONG_SKILL
#ifdef STRONG_COMPLETE
#ifdef INTERCEPT_PREFIX
#ifdef INTERCEPT_REJECT
#ifdef INTERCEPT_COMPLETE
#ifdef UNCONTESTED_COMPLETE
#ifdef CARRIER_ROUTE
 stopped_at=0x71353c;
#else
 stopped_at=0x6f9cd0;
#endif
#else
 stopped_at=0x6f6040;
#endif
#else
 stopped_at=0x6f6028;
#endif
#else
 stopped_at=0x6f5e02;
#endif
#else
 stopped_at=0x6f6dac;
#endif
#else
 stopped_at=0x7130a9;
#endif
#else
#ifdef INTERCEPT_PREFIX
#ifdef INTERCEPT_REJECT
#ifdef INTERCEPT_COMPLETE
#ifdef UNCONTESTED_COMPLETE
#ifdef CARRIER_ROUTE
 stopped_at=0x71353c;
#else
 stopped_at=0x6f9cd0;
#endif
#else
 stopped_at=0x6f6040;
#endif
#else
 stopped_at=0x6f6028;
#endif
#else
 stopped_at=0x6f5e02;
#endif
#else
 stopped_at=0x6f6dac;
#endif
#endif
#else
 stopped_at=0x6f9dad;
#endif
#else
 stopped_at=0x6f9152;
#endif
#else
 stopped_at=0x6f8dd1;
#endif
#else
 stopped_at=0x6f7974;
#endif
#else
 stopped_at=0x6f7303;
#endif
#else
 stopped_at=0x6f72e6;
#endif
#else
 stopped_at=0x6c8ccc;
#endif
#else
 stopped_at=0x6f724e;
#endif
#else
 stopped_at=0x6f7237;
#endif
#else
 stopped_at=0x6f71e8;
#endif
#else
 stopped_at=0x6f6e96;
#endif
#else
 stopped_at=0x6f6c00;
#endif
#else
 stopped_at=0x6ba431;
#endif
#else
 stopped_at=0x713bde;
#endif
#else
 stopped_at=0x7137df;
#endif
#else
 stopped_at=0x6fa28c;
#endif
#else
 stopped_at=0x6fffd4;
#endif
#else
 stopped_at=0x6ffdbd;
#endif
#else
 stopped_at=0x6f5c30;
#endif
#else
 stopped_at=0x6ffd85;
#endif
#else
 stopped_at=0x6ffabc;
#endif
#else
 stopped_at=0x6ffab7;
#endif
#else
 stopped_at=0x6fd647;
#endif
#else
 stopped_at=0x6fd2a6;
#endif
#else
 stopped_at=0x6fce73;
#endif
#else
 stopped_at=0x6fcc27;
#endif
#else
 stopped_at=0x6fcb11;
#endif
#else
 stopped_at=0x6fb517;
#endif
#else
 stopped_at=0x6cffbe;
#endif
#else
 stopped_at=0x6fb4f9;
#endif
#else
 stopped_at=0x6c913a;
#endif
#else
 stopped_at=0x6c8b3c;
#endif
#else
 stopped_at=0x6c8924;
#endif
#else
 stopped_at=0x6fb4d2;
#endif
#else
 stopped_at=0x6faf21;
#endif
#else
 stopped_at=0x6fadd2;
#endif
#else
 stopped_at=0x6fad40;
#endif
#else
 stopped_at=0x7137da;
#endif
#else
 stopped_at=0x7137b1;
#endif
#else
 stopped_at=0x71345c;
#endif
#else
 stopped_at=0x713333;
#endif
#else
#ifdef STRONG_COMPLETE
#ifdef INTERCEPT_PREFIX
#ifdef INTERCEPT_REJECT
#ifdef INTERCEPT_COMPLETE
#ifdef UNCONTESTED_COMPLETE
#ifdef CARRIER_ROUTE
 stopped_at=0x71353c;
#else
 stopped_at=0x6f9cd0;
#endif
#else
 stopped_at=0x6f6040;
#endif
#else
 stopped_at=0x6f6028;
#endif
#else
 stopped_at=0x6f5e02;
#endif
#else
 stopped_at=0x6f6dac;
#endif
#else
 stopped_at=0x7130a9;
#endif
#endif
#else
 stopped_at=0x712dda;
#endif
#else
 stopped_at=0x712d28;
#endif
#else
 stopped_at=0x712c91;
#endif
#else
 stopped_at=0x71294b;
#endif
#else
 stopped_at=0x7126ee;
#endif
#else
 stopped_at=0x712559;
#endif
#else
 stopped_at=0x7122cb;
#endif
#elif defined(NEIGHBOR_ENTRY)
 stopped_at=0x712292;
#elif defined(LANE_STEP)
 stopped_at=0x71217d;
#elif defined(POST_KEEPER)
 stopped_at=0x711f38;
#elif defined(KEEPER_STEP)
 stopped_at=0x711d32;
#elif defined(NORMAL_STEP)
 stopped_at=0x711b1a;
#elif defined(LATE_STEP)
 stopped_at=0x711a87;
#elif defined(DISTANCE_STEP)
 stopped_at=0x7118ea;
#elif defined(SCORE_MARGIN)
 stopped_at=0x711761;
#elif defined(ACTION_SCORE)
 stopped_at=0x7116a7;
#elif defined(TACTIC_STEP)
 stopped_at=0x711442;
#else
 stopped_at=0x711370;
#endif
#else
 stopped_at=0x7111f9;
#endif
#else
 stopped_at=0x7110bb;
#endif
#ifdef RECEIVE_COMPLETE
 if(graph_action_context_active){
#endif
#ifdef ACTION_CALL
 for(unsigned j=0;j<
#ifdef ACTION_BUSY
 7
#else
 5
#endif
 ;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xfc0+j*4;row[1]=4;row[2]=graph_action_args[j];}
#endif
#ifdef ACCEPT_PREFIX
 for(unsigned j=0;j<
#ifdef ACCEPT_RANK
 8
#elif defined(ACCEPT_SCORE)
 7
#else
 3
#endif
 ;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xfa0+j*4;row[1]=4;row[2]=graph_accept_values[j];}
#endif
#ifdef SELECTOR_INIT
 for(unsigned j=0;j<
#ifdef SELECTOR_RETURN
 4
#elif defined(SELECTOR_GATE)
 19
#elif defined(SELECTOR_FACTOR)
 16
#else
 14
#endif
 ;j++){
#ifdef RECEIVE_COMPLETE
 if(j==1&&graph_action_selector_skipped)continue; // Caller output at +58 is uninitialized when phase 4 skips the selector.
#endif
 uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xf00+j*4;row[1]=4;row[2]=graph_selector_values[j];}
#endif
#ifdef ACTION_RISK
 if(
#ifdef RISK_RETURN
 graph_risk_observe
#else
 1
#endif
 ){
 for(unsigned j=0;j<5;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xf60+j*4;row[1]=4;row[2]=graph_severity_args[j];}
 for(unsigned j=0;j<6;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xf80+j*4;row[1]=4;row[2]=graph_loop_risk[j];}
 }
#endif
#ifdef ACTION_SCAN
 if(graph_intercept_context_active){
 for(unsigned j=0;j<5;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xe40+j*4;row[1]=4;row[2]=graph_intercept[j];}
#ifdef INTERCEPT_PREFIX
 for(unsigned j=0;j<
#ifdef INTERCEPT_REJECT
 4
#else
 2
#endif
 ;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xe54+j*4;row[1]=4;row[2]=graph_intercept_values[j];}
#endif
#ifdef INTERCEPT_EVENT
 uint32_t *event_row=graph_dispatch[graph_dispatch_count++];event_row[0]=0xd20;event_row[1]=4;event_row[2]=graph_intercept_event;
#endif
 } // Interceptor arguments exist only at an actually captured interceptor call.
#endif
#ifdef ACTION_CLASSIFY
 uint32_t *flags_row=graph_dispatch[graph_dispatch_count++];flags_row[0]=0xee0;flags_row[1]=1;flags_row[2]=ranking&255;
#endif
#ifdef ACTION_MESSAGE
 for(unsigned j=0;j<8;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xe00+j*4;row[1]=4;row[2]=graph_message[j];}
#endif
#ifdef RECEIVE_COMPLETE
 } // Only live action ABI, never stale values from an earlier invocation.
#endif
 if(graph_dispatch_override)stopped_at=graph_dispatch_override;
 escape_original();
}
#ifdef ACTION_CALL
__attribute__((used)) static void capture_action(uint32_t *stack,unsigned char *subject,uint32_t ranking,uint32_t selected,uint32_t candidate,uint32_t returned,uint32_t target){
 graph_action_context_active=1;
 (void)target;
 (void)returned;
 (void)candidate;
 uint32_t args[7]={0};unsigned char *parent;
#if defined(ACTION_MESSAGE) && !defined(ACTION_QUEUE)
 if(!graph_dispatch_override){
 for(unsigned j=0;j<7;j++)graph_message[j]=stack[j];
 graph_message[0]&=65535;graph_message[1]=0x20000000+graph_message[1]-graph_match_base;
 for(unsigned j=2;j<6;j++)graph_message[j]&=255;
 graph_message[7]=returned==get32((unsigned char*)(uintptr_t)graph_match_base+0x8f7a);
 stack+=7;
 }
#endif
#if defined(ACTION_RISK) && !defined(RISK_RETURN)
 unsigned char *sev=(unsigned char*)stack;
 for(unsigned j=0;j<4;j++)graph_loop_risk[j]=(uint32_t)(int32_t)(int8_t)sev[(unsigned[]){0x14,0x15,0x12,0x13}[j]];
 graph_loop_risk[4]=get32(sev+0x18);graph_loop_risk[5]=get32(sev+0x1c);
 for(unsigned j=0;j<5;j++)graph_severity_args[j]=get32(sev+0x2c+j*4);
 graph_severity_args[0]=0x20000000+(uint32_t)(uintptr_t)subject-graph_match_base;graph_severity_args[1]&=65535;if(graph_severity_args[2])graph_severity_args[2]=0x20000000+graph_severity_args[2]-graph_match_base;graph_severity_args[3]&=65535;graph_severity_args[4]&=255;
 stack=(uint32_t*)(sev+64);returned=get32((unsigned char*)stack+0x40);
#endif
#ifdef SELECTOR_RETURN
#ifdef RISK_RETURN
 returned=target;
#endif
 #ifdef ACTION_BALL
 graph_selector_values[0]=target&255; // original source-y argument is a byte
#elif defined(ACTION_CLASSIFY)
 graph_selector_values[0]=target;
#else
 graph_selector_values[0]=returned?0x20000000+returned-graph_match_base:0;
#endif
 graph_selector_values[1]=((unsigned char*)stack)[0x58];graph_selector_values[2]=get32((unsigned char*)stack+0x40);graph_selector_values[3]=((unsigned char*)stack)[0x28];
#elif defined(SELECTOR_INIT)
 unsigned char *sel=(unsigned char*)stack,*caller=sel+0x274;uint32_t *abi=(uint32_t*)(sel+0x250);
 for(unsigned j=0;j<9;j++)graph_selector_values[j]=abi[j]&255;
 graph_selector_values[0]=abi[0]?0x20000000+abi[0]-graph_match_base:0;
 for(unsigned j=3;j<8;j++)graph_selector_values[j]=abi[j]-(uint32_t)(uintptr_t)caller;
 graph_selector_values[9]=sel[0x34];graph_selector_values[10]=get32(sel+0x28);graph_selector_values[11]=get32(sel+0x44);graph_selector_values[12]=0x20000000+get32(sel+0x40)-graph_match_base;graph_selector_values[13]=caller[0x58];
#ifdef SELECTOR_FACTOR
 graph_selector_values[14]=get32(sel+0x1c);graph_selector_values[15]=0x20000000+candidate-graph_match_base;
#endif
#ifdef SELECTOR_GATE
 graph_selector_values[16]=get32(sel+0x20);graph_selector_values[17]=get32(sel+0x24);graph_selector_values[18]=get32(sel+0x14);
#endif
 stack=(uint32_t*)caller;
#endif
#ifdef ACTION_BUSY
#ifdef ACCEPT_PREFIX
 graph_accept_values[0]=stack[0x1c/4];graph_accept_values[1]=stack[0x18/4];graph_accept_values[2]=stack[0x54/4];
#ifdef ACCEPT_SCORE
 graph_accept_values[3]=stack[0x14/4];graph_accept_values[4]=((unsigned char*)stack)[0x12];graph_accept_values[5]=stack[0x20/4];graph_accept_values[6]=*(uint16_t*)((unsigned char*)stack+0x3c);
#endif
#ifdef ACCEPT_RANK
 graph_accept_values[7]=stack[0x44/4];
#endif
 stack+=0x27c/4;
#endif
 parent=(unsigned char*)stack+72;
 for(unsigned j=0;j<7;j++)args[j]=stack[1+j]&255;
 args[3]=*(unsigned char*)(uintptr_t)stack[4];
 args[4]=stack[5]?0x20000000+stack[5]-graph_match_base:0;
#else
 parent=(unsigned char*)stack+20;
 for(unsigned j=0;j<5;j++)args[j]=stack[j]&255;
 args[1]=stack[1]?0x20000000+stack[1]-graph_match_base:0;
#endif
 // capture_dispatch exits via the existing SEH-safe escape. Store ABI rows
 // after its normal rows by passing them through the shared globals.
 for(unsigned j=0;j<7;j++)graph_action_args[j]=args[j];
 capture_dispatch(parent,subject,ranking,selected);
}
#ifdef SELECTION_TARGET
#ifdef SELECTION_SCORE
__attribute__((used)) static uint32_t graph_selection_active;
__attribute__((used)) static void *selection_accept_entry,*selection_score_resume;
#endif
__attribute__((used)) static uint32_t graph_later_phase4_active;
__attribute__((used)) static void capture_selection_action(uint32_t *args){
 graph_dispatch_count=0;
 for(unsigned j=0;j<7;j++){
  uint32_t value=args[j+1]&255;
  if(j==3)value=*(unsigned char*)(uintptr_t)args[j+1];
  if(j==4)value=args[j+1]?0x20000000+args[j+1]-graph_match_base:0;
  graph_action_args[j]=value;
  uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xfc0+j*4;row[1]=4;row[2]=value;
 }
#if defined(PHASE4_LEFT_TARGET) && !defined(PHASE4_LEFT_COMPLETE)
 if(graph_later_phase4_active==6){stopped_at=0x6fab59;escape_original();}
#endif
#if defined(OPPONENT_END_TARGET) && !defined(OPPONENT_END_COMPLETE)
 if(graph_later_phase4_active==5){stopped_at=0x6fab59;escape_original();}
#endif
#if defined(OWN_END_TARGET) && !defined(OWN_END_COMPLETE)
 if(graph_later_phase4_active==4){stopped_at=0x6fab59;escape_original();}
#endif
#if defined(PHASE255_TARGET) && !defined(PHASE255_COMPLETE)
 if(graph_later_phase4_active==3){stopped_at=0x6fab59;escape_original();}
#endif
#if defined(LATER_BACKWARD_TARGET) && !defined(LATER_BACKWARD_COMPLETE)
 if(graph_later_phase4_active==2){stopped_at=0x6fab59;escape_original();}
#endif
#if defined(LATER_SELECTION_PHASE4_TARGET) && !defined(LATER_SELECTION_PHASE4_COMPLETE)
 if(graph_later_phase4_active){stopped_at=0x6fab59;escape_original();}
#endif
#ifdef SELECTION_SCORE
#ifdef SELECTION_PHASE4
#ifndef SELECTION_PHASE4_SCORE
 if(graph_action_args[2]==92){stopped_at=0x6fab59;escape_original();}
#endif
#endif
 graph_selection_active=1;
#else
 stopped_at=0x6fab59;escape_original();
#endif
}
#ifdef SELECTION_SCORE
#ifdef SELECTION_MESSAGE
__attribute__((naked)) static void enter_selection_rare_message(void){__asm__ volatile(
#ifdef RECOVERY_COMMENTARY_COMPLETE
 "cmpw $0x215b,4(%esp)\n je _enter_commentary\n"
#endif
#ifdef RARE_WIDE_COMPLETE
 "cmpw $0x215f,4(%esp)\n je _enter_commentary\n"
#endif
 "cmpl $0,_graph_selection_active\n jne _enter_commentary\n jmp _stop_commentary");}
#endif
#ifdef SELECTION_COMPLETE
#ifdef SELECTION_LOOKUP
__attribute__((used)) static void *selection_lookup_resume;
__attribute__((used)) static void capture_selection_lookup_result(uint32_t result){
 uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xd50;row[1]=4;row[2]=result?0x20000000+result-graph_match_base:0;
#ifdef SELECTION_RETURN
 stopped_at=0x6fab93;
#else
 stopped_at=0x6fab89;
#endif
 escape_original();
}
__attribute__((naked)) static void stop_selection_lookup_result(void){__asm__ volatile(
#ifdef SELECTION_RETURN
 "testl %eax,%eax\n jne 1f\n movl %eax,%edi\n testl %edi,%edi\n jmp *_selection_no_lookup_resume\n 1: "
#endif
 "pushl %eax\n call _capture_selection_lookup_result");}
#endif
__attribute__((used)) static void capture_selection_lookup(uint32_t *frame){
 graph_dispatch_count=0;
 for(unsigned j=0;j<4;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xd40+j*4;row[1]=4;row[2]=frame[j+1]&255;if(j==3)row[2]=frame[j+1]?0x20000000+frame[j+1]-graph_match_base:0;}
#ifndef SELECTION_LOOKUP
 stopped_at=0x6cfd70;escape_original();
#endif
}
__attribute__((naked,used)) static void stop_selection_lookup(void){__asm__ volatile(
#ifdef SELECTION_LOOKUP
 "pushfl\n pushal\n leal 36(%esp),%eax\n pushl %eax\n call _capture_selection_lookup\n addl $4,%esp\n popal\n popfl\n movl 16(%esp),%eax\n movl 12(%esp),%edx\n jmp *_selection_score_resume"
#else
 "movl %esp,%eax\n pushl %eax\n call _capture_selection_lookup"
#endif
 );}
#ifdef PHASE255_COMPLETE
__attribute__((used)) static void probe_parent_lookup(uint32_t *frame){
 if(frame[0]-(uintptr_t)image+0x400000!=0x6fa2b6)return;
 unsigned char *a=(unsigned char*)(uintptr_t)graph_match_base;int side=(int8_t)frame[1],cell=(int8_t)frame[2],lane=(int8_t)frame[3];
 int early=(side==0&&(lane<=cell||lane<(int8_t)a[0x8eaf]))||(side==1&&(lane>=cell||lane>(int8_t)a[0x8eb0]));
 if(a[0x475a]==0&&early)return;
 graph_dispatch_count=4;for(unsigned j=0;j<4;j++){graph_dispatch[j][0]=0xd40+j*4;graph_dispatch[j][1]=4;graph_dispatch[j][2]=frame[j+1]&255;}stopped_at=0x6cfd70;escape_original();
}
#endif
__attribute__((naked)) static void guard_selection_lookup(void){__asm__ volatile("cmpl $0,_graph_selection_active\n jne _stop_selection_lookup\n"
#if defined(PHASE255_COMPLETE) && !defined(PARENT_LOOKUP)
 "pushfl\n pushal\n leal 36(%esp),%eax\n pushl %eax\n call _probe_parent_lookup\n addl $4,%esp\n popal\n popfl\n"
#endif
 "movl 16(%esp),%eax\n movl 12(%esp),%edx\n jmp *_selection_score_resume");}
#endif
#ifdef SELECTION_RETURN
__attribute__((used)) static void *selection_entry_resume,*selection_no_lookup_resume;
__attribute__((used)) static void *unclaimed_resume;
__attribute__((used)) static int admit_unclaimed(uint32_t match,uint32_t *frame){
 unsigned char *a=(unsigned char*)(uintptr_t)match;int x=(int8_t)frame[1],y=(int8_t)frame[2],bx=(int8_t)a[0x8ea7],by=(int8_t)a[0x8ea8];
 if(x<0||x>8||y<0||y>11||bx<0||bx>8||by<0||by>11)return 0;
 unsigned char *cell=a + 0x215e + (bx*12+by)*90;
 for(unsigned side=0;side<2;side++){int count=(int8_t)cell[88+side];if(count>11)return 0;for(int j=0;j<count;j++){unsigned char *p=(unsigned char*)(uintptr_t)get32(cell+side*44+j*4);if((int8_t)p[0x19]>=0&&(int8_t)p[0x2b]<2)return 0;}}
 return 1;
}
__attribute__((used)) static void capture_unclaimed(uint32_t *frame){graph_dispatch_count=0;for(unsigned j=0;j<2;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xd60+j*4;row[1]=4;row[2]=frame[j+1]&255;}stopped_at=0x6c9cd0;escape_original();}
__attribute__((naked,used)) static void stop_unclaimed(void){__asm__ volatile("movl %esp,%eax\n pushl %eax\n call _capture_unclaimed");}
__attribute__((naked)) static void guard_unclaimed(void){__asm__ volatile("pushfl\n pushal\n leal 36(%esp),%eax\n pushl %eax\n pushl %ecx\n call _admit_unclaimed\n addl $8,%esp\n testl %eax,%eax\n jz 1f\n popal\n popfl\n subl $76,%esp\n movb 80(%esp),%al\n jmp *_unclaimed_resume\n 1: popal\n popfl\n jmp _stop_unclaimed");}

__attribute__((used)) static int admit_selection_entry(uint32_t actor,uint32_t *frame){
 unsigned char *p=(unsigned char*)(uintptr_t)actor;int16_t angle;memcpy(&angle,p+0x19a,2);
#if defined(OWN_END_TARGET) || defined(OPPONENT_END_TARGET) || defined(PHASE4_LEFT_TARGET)
 int x=(int8_t)p[0x102],y=(int8_t)p[0x103];
 if(frame[0]-(uintptr_t)image+0x400000==0x711f33&&(frame[1]&255)==4&&(frame[2]&255)==0&&p[0x27]==0&&y>=0&&y<2&&x>=2&&x<=6&&angle>310&&angle<=359&&p[0x10b]!=0){graph_later_phase4_active=4;return 1;}
#endif
#ifdef OPPONENT_END_TARGET
 if(frame[0]-(uintptr_t)image+0x400000==0x711f33&&(frame[1]&255)==4&&(frame[2]&255)==0&&p[0x27]==1&&y>=10&&y<=11&&x>=2&&x<=6&&angle>40&&angle<131&&p[0x10b]!=0){graph_later_phase4_active=5;return 1;}
#endif
#ifdef PHASE4_LEFT_TARGET
 if(frame[0]-(uintptr_t)image+0x400000==0x7137ac&&(frame[1]&255)==4&&(frame[2]&255)==0&&p[0x27]==1&&y>=2&&y<=5&&x>=2&&x<=6&&angle>220&&angle<=310&&p[0x10b]==0){graph_later_phase4_active=6;return 1;}
#endif

#ifdef PHASE255_TARGET
 if(frame[0]-(uintptr_t)image+0x400000==0x7137ac&&(frame[1]&255)==255&&(frame[2]&255)==0&&p[0x27]==1&&(int8_t)p[0x103]>9&&(int8_t)p[0x102]>=2&&(int8_t)p[0x102]<=6&&angle>=140&&angle<=220){graph_later_phase4_active=3;return 1;}
#endif
#ifdef LATER_BACKWARD_TARGET
 if(frame[0]-(uintptr_t)image+0x400000==0x711f33&&(frame[1]&255)==4&&(frame[2]&255)==0&&p[0x27]==1&&(int8_t)p[0x103]>=6&&(int8_t)p[0x103]<=9&&(int8_t)p[0x102]>=2&&(int8_t)p[0x102]<=6&&angle>=181&&angle<=220&&p[0x10b]!=0){graph_later_phase4_active=2;return 1;}
#endif
#ifdef LATER_SELECTION_PHASE4_TARGET
 if(frame[0]-(uintptr_t)image+0x400000==0x7137ac&&(frame[1]&255)==4&&(frame[2]&255)==0&&p[0x27]==0&&(int8_t)p[0x103]>=6&&(int8_t)p[0x102]>=2&&(int8_t)p[0x102]<=6&&angle>=181&&angle<=220&&p[0x10b]!=0){graph_later_phase4_active=1;return 1;}
#endif
#ifdef SELECTION_PHASE4
 if(frame[0]-(uintptr_t)image+0x400000==0x7137ac&&(frame[1]&255)==4&&(frame[2]&255)==0&&p[0x27]==1&&(int8_t)p[0x103]<6&&(int8_t)p[0x102]>=2&&(int8_t)p[0x102]<=6&&angle>=181&&angle<=220&&p[0x10b]!=0)return 1;
#endif
 return frame[0]-(uintptr_t)image+0x400000==0x711f33&&(frame[1]&255)!=4&&(frame[1]&255)!=255&&(frame[2]&255)==0&&p[0x27]==1&&(int8_t)p[0x103]>9&&(int8_t)p[0x102]>=2&&(int8_t)p[0x102]<=6&&angle>=181&&angle<=220;
}
__attribute__((naked)) static void guard_selection_entry(void){__asm__ volatile("pushfl\n pushal\n leal 36(%esp),%eax\n pushl %eax\n pushl %ecx\n call _admit_selection_entry\n addl $8,%esp\n testl %eax,%eax\n jz 1f\n popal\n popfl\n subl $20,%esp\n pushl %ebx\n pushl %ebp\n jmp *_selection_entry_resume\n 1: popal\n popfl\n jmp _stop_selection");}
__attribute__((naked)) static void leave_selection_entry(void){__asm__ volatile("movl $0,_graph_selection_active\n movl $0,_graph_later_phase4_active\n movl $0,_graph_dispatch_count\n popl %edi\n popl %esi\n popl %ebp\n popl %ebx\n addl $20,%esp\n ret $8");}
#endif
__attribute__((used)) static void capture_selection_score(uint32_t *stack,uint32_t flags,uint32_t target){
 (void)flags;(void)target;
 graph_accept_values[0]=stack[0x1c/4];graph_accept_values[1]=stack[0x18/4];graph_accept_values[2]=stack[0x54/4];
 graph_accept_values[3]=stack[0x14/4];graph_accept_values[4]=((unsigned char*)stack)[0x12];graph_accept_values[5]=stack[0x20/4];graph_accept_values[6]=*(uint16_t*)((unsigned char*)stack+0x3c);
 graph_dispatch_count=0;
 for(unsigned j=0;j<7;j++){
  uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xfc0+j*4;row[1]=4;row[2]=graph_action_args[j];
  row=graph_dispatch[graph_dispatch_count++];row[0]=0xfa0+j*4;row[1]=4;row[2]=graph_accept_values[j];
 }
#if defined(SELECTION_PHASE4_SCORE) && !defined(SELECTION_PHASE4_RANK)
 if(graph_action_args[2]==92){stopped_at=0x6faf21;escape_original();}
#endif
#ifdef SELECTION_PHASE4_RANK
 if(graph_action_args[2]==92){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xfbc;row[1]=4;row[2]=flags;stopped_at=0x6fb4bc;escape_original();}
#endif
#ifdef SELECTION_RANK
 uint32_t *score_row=graph_dispatch[graph_dispatch_count++];score_row[0]=0xfbc;score_row[1]=4;score_row[2]=stack[0x44/4];
#ifdef SELECTION_CLASSIFY
 uint32_t *abi=stack+0x27c/4;
 for(unsigned j=0;j<7;j++){
  uint32_t value=abi[j+1]&255;if(j==3)value=*(unsigned char*)(uintptr_t)abi[j+1];if(j==4)value=abi[j+1]?0x20000000+abi[j+1]-graph_match_base:0;
  graph_dispatch[j*2][2]=value;
 }
 uint32_t *flag_row=graph_dispatch[graph_dispatch_count++];flag_row[0]=0xee0;flag_row[1]=1;flag_row[2]=flags&255;
 flag_row=graph_dispatch[graph_dispatch_count++];flag_row[0]=0xd30;flag_row[1]=1;flag_row[2]=target&255; // X is a byte argument; caller left the upper three bytes uninitialized.
#ifdef SELECTION_BALL
 for(unsigned j=0;j<8;j++){uint32_t *mrow=graph_dispatch[graph_dispatch_count++];mrow[0]=0xe00+j*4;mrow[1]=4;mrow[2]=graph_message[j];}
 stopped_at=0x6ffd85;
#else
 stopped_at=0x6fd647;
#endif
#else
 stopped_at=0x6fb4d2;
#endif
#else
 stopped_at=0x6faf21;
#endif
 escape_original();
}
__attribute__((naked,used)) static void stop_selection_score(void){__asm__ volatile("movl %esp,%eax\n pushl %ebp\n pushl %ebx\n pushl %eax\n call _capture_selection_score");}
#ifdef SELECTION_PHASE4_SCORE
__attribute__((used)) static void *selection_phase4_score_resume;
#ifdef SELECTION_PHASE4_EFFECTS
__attribute__((used)) static void *phase4_classify_resume;
#ifdef SIDELINE_RETURN
#ifdef RESTART_ENTRY
__attribute__((used)) static void *pre_event_resume;
#ifdef EVENT_TRIALS
__attribute__((used)) static void capture_event_trial(uint32_t actor,uint32_t opponent,uint32_t code){graph_dispatch_count=3;uint32_t values[3]={0x20000000+actor-graph_match_base,0x20000000+opponent-graph_match_base,code};for(unsigned j=0;j<3;j++){graph_dispatch[j][0]=0xd94+j*4;graph_dispatch[j][1]=j==2?1:4;graph_dispatch[j][2]=values[j];}stopped_at=code==4?0x7166d5:code==3?0x71677c:0x71691f;escape_original();}
__attribute__((naked)) static void stop_event_trial4(void){__asm__ volatile("pushl $4\n pushl %esi\n pushl %edi\n call _capture_event_trial");}
__attribute__((naked)) static void stop_event_trial3(void){__asm__ volatile("pushl $3\n pushl %esi\n pushl %edi\n call _capture_event_trial");}
__attribute__((naked)) static void stop_event_trial2(void){__asm__ volatile("pushl $2\n pushl %esi\n pushl %edi\n call _capture_event_trial");}
#endif
#ifdef RESTART_PREFIX
__attribute__((used)) static void capture_restart_prefix(uint32_t *frame,uint32_t team,uint32_t boundary){
 graph_dispatch_count=4;uint32_t values[4]={team?0x20000000+team-graph_match_base:0,((unsigned char*)frame)[0x14],((unsigned char*)frame)[0x15],((unsigned char*)frame)[0x20]};
 for(unsigned j=0;j<4;j++){graph_dispatch[j][0]=j?0xda3+j:0xda0;graph_dispatch[j][1]=j?1:4;graph_dispatch[j][2]=values[j];}stopped_at=boundary;escape_original();
}
__attribute__((naked,used)) static void stop_restart_tactic(void){__asm__ volatile("movl %esp,%eax\n pushl $0x6df460\n pushl %ecx\n pushl %eax\n call _capture_restart_prefix");}
#ifdef RESTART_RATING_ENTRY
#ifdef RESTART_RATING_AGGREGATE
static uint16_t rating_values[40];static unsigned rating_count;
__attribute__((used)) static void observe_rating_value(uint32_t result,uint32_t player){
 unsigned slot=(player-graph_match_base-0x4796-0x69)/446;
 if(slot>=40)die("rating observer slot");
 unsigned first=0;while(first<40&&(int8_t)*(unsigned char*)(uintptr_t)(graph_match_base+0x4796+first*446+0x19)<0)first++;
 if(slot==first){memset(rating_values,0,sizeof(rating_values));rating_count=0;}
 rating_values[slot]=(uint16_t)result;rating_count++;
}
static void *rating_resume0,*rating_resume1;
__attribute__((naked)) static void observe_rating0(void){__asm__ volatile("pushfl\n pushal\n pushl %edi\n pushl %eax\n call _observe_rating_value\n addl $8,%esp\n popal\n popfl\n movswl %ax,%edx\n addl $20,%esp\n jmp *_rating_resume0");}
__attribute__((naked)) static void observe_rating1(void){__asm__ volatile("pushfl\n pushal\n pushl %edi\n pushl %eax\n call _observe_rating_value\n addl $8,%esp\n popal\n popfl\n movswl %ax,%eax\n addl $20,%esp\n jmp *_rating_resume1");}
__attribute__((used)) static void capture_rating_aggregate(uint32_t team,uint32_t first,uint32_t second,uint32_t *frame,uint32_t returned){
 (void)frame;(void)returned;
 graph_dispatch_count=0;
 for(unsigned j=0;j<2;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xdc8+j*4;row[1]=4;row[2]=j?second:first;}
 for(unsigned j=0;j<2;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xdc4+j*2;row[1]=2;row[2]=*(uint16_t*)(uintptr_t)(get32((unsigned char*)(uintptr_t)team+0x2f+j*4)+0x80);}
 if(graph_neighbor_observe){
  for(unsigned j=0;j<40;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0x1100+j*2;row[1]=2;row[2]=rating_values[j];}
  uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0x1150;row[1]=4;row[2]=rating_count;
 }
#if defined(RESTART_SCORE_CONTEXT) && !defined(RESTART_SECOND_RATING_AGGREGATE)
 const unsigned offsets[5]={0x11,0x12,0x16,0x17,0x14};
 for(unsigned j=0;j<6;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xdd0+j;row[1]=1;row[2]=j==5?(returned&255):((unsigned char*)frame)[offsets[j]];}
 stopped_at=0x6df5c4;
#else
 stopped_at=0x6df59d;
#endif
 escape_original();
}
__attribute__((naked,used)) static void stop_rating_aggregate(void){__asm__ volatile("pushl $0\n pushl $0\n pushl %ebx\n pushl %edi\n pushl %esi\n call _capture_rating_aggregate");}
#ifdef RESTART_SECOND_TEAM
static void *restart_tactical_original __attribute__((used)),*restart_rating_original __attribute__((used));
__attribute__((used)) static int restart_first_team(uint32_t team){return team==graph_match_base+0x9032;}
__attribute__((used)) static void capture_restart_second(uint32_t team,unsigned char *frame){
 graph_dispatch_count=3;graph_dispatch[0][0]=0xda0;graph_dispatch[0][1]=4;graph_dispatch[0][2]=0x20000000+team-graph_match_base;
 for(unsigned j=0;j<2;j++){graph_dispatch[1+j][0]=0xda8+j;graph_dispatch[1+j][1]=1;graph_dispatch[1+j][2]=frame[0x22+j];
  if(frame[0x22+j]){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xdaa+j;row[1]=1;row[2]=frame[0x16+j];}}
 stopped_at=0x6df460;escape_original();
}
__attribute__((naked,used)) static void guard_restart_second(void){__asm__ volatile("pushfl\n pushal\n pushl %ecx\n call _restart_first_team\n addl $4,%esp\n testl %eax,%eax\n jz 1f\n popal\n popfl\n jmp *_restart_tactical_original\n 1: popal\n popfl\n leal 4(%esp),%eax\n pushl %eax\n pushl %ecx\n call _capture_restart_second");}
__attribute__((naked,used)) static void guard_restart_second_rating(void){__asm__ volatile("pushfl\n pushal\n pushl %esi\n call _restart_first_team\n addl $4,%esp\n testl %eax,%eax\n jz 1f\n popal\n popfl\n jmp *_restart_rating_original\n 1: popal\n popfl\n leal 4(%esp),%eax\n pushl $0x6e86d0\n pushl %esi\n pushl %eax\n call _capture_rating_entry");}
#endif
#ifdef RESTART_SECOND_RATING_AGGREGATE
static void *second_score_resume __attribute__((used));
__attribute__((naked,used)) static void guard_second_score(void){__asm__ volatile("pushfl\n pushal\n pushl %esi\n call _restart_first_team\n addl $4,%esp\n testl %eax,%eax\n jz 1f\n popal\n popfl\n leal 0x14(%esp),%ecx\n pushl $0\n jmp *_second_score_resume\n 1: popal\n popfl\n pushl $0\n pushl $0\n pushl %ebx\n pushl %edi\n pushl %esi\n call _capture_rating_aggregate");}
#endif
#ifdef RESTART_CASE2_EFFECTS
__attribute__((used)) static void *restart_effects_resume;
__attribute__((used)) static void capture_restart_effects(uint32_t flags){graph_dispatch_count=1;graph_dispatch[0][0]=0xee0;graph_dispatch[0][1]=1;graph_dispatch[0][2]=flags&255;stopped_at=0x6fd647;escape_original();}
__attribute__((naked,used)) static void guard_restart_effects(void){__asm__ volatile("cmpl $0,_restart_case2_active\n je 1f\n pushl %ebx\n call _capture_restart_effects\n 1: movsbl 0x288(%esp),%edx\n jmp *_restart_effects_resume");}
#endif
#ifdef RESTART_CASE2_ACCEPT
__attribute__((used)) static void *restart_accept_resume;
__attribute__((used)) static uint32_t restart_case2_active;
__attribute__((used)) static void *restart_rank_resume;
__attribute__((used)) static void capture_restart_accept(uint32_t *stack,uint32_t score,uint32_t ranked){
 uint32_t *abi=stack+0x27c/4;graph_dispatch_count=0;
 for(unsigned j=0;j<7;j++){uint32_t v=abi[j+1]&255;if(j==3)v=*(unsigned char*)(uintptr_t)abi[j+1];if(j==4)v=abi[j+1]?0x20000000+abi[j+1]-graph_match_base:0;graph_action_args[j]=v;uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xfc0+j*4;row[1]=4;row[2]=v;}
 uint32_t values[7]={stack[0x1c/4],stack[0x18/4],stack[0x54/4],stack[0x14/4],((unsigned char*)stack)[0x12],stack[0x20/4],*(uint16_t*)((unsigned char*)stack+0x3c)};
 for(unsigned j=0;j<7;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xfa0+j*4;row[1]=4;row[2]=values[j];}if(ranked){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xfbc;row[1]=4;row[2]=score;}stopped_at=ranked?0x6fb4bc:0x6faf21;escape_original();
}
__attribute__((naked,used)) static void guard_restart_accept(void){__asm__ volatile(
#ifdef STATE7_EXECUTE
 "cmpw $55,%bp\n jne 2f\n"
#ifdef STATE7_RANK
 "movl $2,_restart_case2_active\n jmp 1f\n"
#else
 "movl %esp,%eax\n pushl $0\n pushl $0\n pushl %eax\n call _capture_restart_accept\n"
#endif
 "2: "
#endif
 "cmpw $54,%bp\n jne 1f\n"
#ifdef RESTART_CASE2_RANK
 "movl $1,_restart_case2_active\n"
#else
 "movl %esp,%eax\n pushl $0\n pushl $0\n pushl %eax\n call _capture_restart_accept\n"
#endif
 "1: leal -6(%ebp),%eax\n cmpl $88,%eax\n jmp *_restart_accept_resume");}
__attribute__((naked,used)) static void guard_restart_rank(void){__asm__ volatile(
#ifdef STATE7_RANK
 "cmpl $2,_restart_case2_active\n jne 2f\n movl %esp,%edx\n pushl $1\n pushl %ebx\n pushl %edx\n call _capture_restart_accept\n 2: "
#endif
#ifndef STATE7_RANK
 "cmpl $0,_restart_case2_active\n je 1f\n movl %esp,%edx\n pushl $1\n pushl %ebx\n pushl %edx\n call _capture_restart_accept\n 1: "
#endif
 "movb 0x8ea9(%ecx),%al\n jmp *_restart_rank_resume");}

#endif
#ifdef STATE7_CHOICE
__attribute__((used)) static void capture_command55_choice(uint32_t pointer,unsigned char *frame,uint32_t endpoint){
 graph_dispatch_count=pointer?6:2;
 graph_dispatch[0][0]=0xe2c;graph_dispatch[0][1]=4;graph_dispatch[0][2]=pointer?0x20000000+pointer-graph_match_base:0;
 graph_dispatch[1][0]=0x1278;graph_dispatch[1][1]=4;graph_dispatch[1][2]=get32(frame+0x30);
 if(pointer)for(unsigned j=0;j<4;j++){graph_dispatch[2+j][0]=0xe30+j*4;graph_dispatch[2+j][1]=4;graph_dispatch[2+j][2]=frame[j==0?0x2f:j==1?0x54:j==2?0x3c:0x38];}
 stopped_at=endpoint;escape_original();
}
__attribute__((naked,used)) static void stop_state7_choice(void){__asm__ volatile("movl %esp,%edx\n pushl $0x710daf\n pushl %edx\n pushl %eax\n call _capture_command55_choice");}
#endif
#if defined(STATE6_CHOICE) && !defined(STATE6_ACTION)
__attribute__((naked,used)) static void stop_state6_choice(void){__asm__ volatile("movl %esp,%edx\n pushl $0x710f26\n pushl %edx\n pushl %eax\n call _capture_command55_choice");}
#endif
#if defined(STATE7_ACTION) || defined(STATE6_ACTION)
__attribute__((used)) static void capture_restart_action(uint32_t player,uint32_t *abi,uint32_t endpoint){
 uint32_t values[7]={*(unsigned char*)(uintptr_t)(player+0x102),*(unsigned char*)(uintptr_t)(player+0x103),abi[0]&255,abi[2]&255,abi[1]?0x20000000+abi[1]-graph_match_base:0,abi[3]&255,abi[4]&255};
 graph_dispatch_count=7;for(unsigned j=0;j<7;j++){graph_dispatch[j][0]=0x1280+j*4;graph_dispatch[j][1]=4;graph_dispatch[j][2]=values[j];}stopped_at=endpoint;escape_original();
}
__attribute__((naked,used)) static void stop_state7_action(void){__asm__ volatile("movl %esp,%edx\n pushl $0x710e0a\n pushl %edx\n pushl %esi\n call _capture_restart_action");}
#endif
#if defined(STATE6_ACTION) && !defined(STATE6_COMPLETE)
__attribute__((naked,used)) static void stop_state6_action(void){__asm__ volatile("movl %esp,%edx\n pushl $0x710f81\n pushl %edx\n pushl %esi\n call _capture_restart_action");}
#endif
#ifdef STATE7_COMPLETE
__attribute__((used)) static void *state7_rare_resume;
__attribute__((used)) static int state7_rare_outside(unsigned char *p){
 int side=p[0x27],x=(int8_t)p[0x102],y=(int8_t)p[0x103];
#ifdef RARE_MID_COMPLETE
 if(side==0&&x==2&&y==5)return 0;
#endif
#ifdef RARE_WIDE_COMPLETE
 if(side==0&&x>=7&&x<=8&&y>=4&&y<=7)return 0;
#endif
 int goal=x>=2&&x<=6&&((side==0&&y>=10&&y<=11)||(side==1&&y>=0&&y<=1));
 int recovery=x>=2&&x<=6&&((side==1&&y>7)||(side==0&&y<4));return !goal&&!recovery;
}
__attribute__((used)) static void capture_state7_rare(uint32_t *stack){
 uint32_t *abi=stack+0x27c/4;graph_dispatch_count=8;
 graph_dispatch[0][0]=0xd90;graph_dispatch[0][1]=2;graph_dispatch[0][2]=*(uint16_t*)(uintptr_t)(graph_match_base+0x8ed0);
 for(unsigned j=0;j<7;j++){uint32_t value=abi[j+1]&255;if(j==3)value=*(unsigned char*)(uintptr_t)abi[j+1];if(j==4)value=abi[j+1]?0x20000000+abi[j+1]-graph_match_base:0;graph_dispatch[1+j][0]=0x1280+j*4;graph_dispatch[1+j][1]=4;graph_dispatch[1+j][2]=value;}stopped_at=0x6fcf2c;escape_original();
}
__attribute__((naked,used)) static void stop_state7_rare(void){__asm__ volatile("movl %esp,%eax\n pushl %eax\n call _capture_state7_rare");}
__attribute__((naked,used)) static void guard_state7_rare(void){__asm__ volatile("pushfl\n pushal\n pushl %esi\n call _state7_rare_outside\n addl $4,%esp\n testl %eax,%eax\n jz 1f\n popal\n popfl\n jmp _stop_state7_rare\n 1: popal\n popfl\n movb 0x27(%esi),%al\n testb %al,%al\n jmp *_state7_rare_resume");}
#endif
#ifdef RARE_MID_COMPLETE
__attribute__((used)) static void capture_rare_direction(uint32_t *abi){
 graph_dispatch_count=6;graph_dispatch[0][0]=0xd90;graph_dispatch[0][1]=2;graph_dispatch[0][2]=*(uint16_t*)(uintptr_t)(graph_match_base+0x8ed0);
 uint32_t values[5]={abi[0]?0x20000000+abi[0]-graph_match_base:0,abi[1]?0x20000000+abi[1]-graph_match_base:0,abi[2]&255,abi[3],*(unsigned char*)(uintptr_t)abi[6]};
 for(unsigned j=0;j<5;j++){graph_dispatch[1+j][0]=0x129c+j*4;graph_dispatch[1+j][1]=4;graph_dispatch[1+j][2]=values[j];}stopped_at=0x70ee2e;escape_original();
}
__attribute__((naked,used)) static void stop_rare_direction(void){__asm__ volatile("movl %esp,%eax\n pushl %eax\n call _capture_rare_direction");}
#endif
#ifdef RARE_DIRECTION_RETURN
__attribute__((used)) static void capture_rare_direction_return(uint32_t value,unsigned char *frame){
 value&=255;graph_dispatch_count=value?4:3;uint32_t values[4]={value,frame[0x24],frame[0x1c],frame[0x28]};
 for(unsigned j=0;j<graph_dispatch_count;j++){graph_dispatch[j][0]=0x12b0+j*4;graph_dispatch[j][1]=4;graph_dispatch[j][2]=values[j];}stopped_at=0x70ee33;escape_original();
}
__attribute__((naked,used)) static void stop_rare_direction_return(void){__asm__ volatile("movl %esp,%edx\n pushl %edx\n pushl %eax\n call _capture_rare_direction_return");}
#endif
#ifdef RARE_CONTEST_MESSAGE
__attribute__((used)) static void capture_rare_contest_message(uint32_t *abi,uint32_t queue){
 graph_dispatch_count=9;graph_dispatch[0][0]=0xd90;graph_dispatch[0][1]=2;graph_dispatch[0][2]=*(uint16_t*)(uintptr_t)(graph_match_base+0x8ed0);
 for(unsigned j=0;j<8;j++){uint32_t value=j<7?abi[j]:queue==get32((unsigned char*)(uintptr_t)graph_match_base+0x8f7a);if(j==1)value=0x20000000+value-graph_match_base;if(j>=2&&j<=5)value&=255;graph_dispatch[1+j][0]=0xe00+j*4;graph_dispatch[1+j][1]=4;graph_dispatch[1+j][2]=value;}stopped_at=0x70fbcc;escape_original();
}
__attribute__((naked,used)) static void stop_rare_contest_message(void){__asm__ volatile("movl %esp,%eax\n pushl %ecx\n pushl %eax\n call _capture_rare_contest_message");}
#endif
#ifdef RARE_CONTEST_CARRIER
__attribute__((used)) static void capture_rare_contest_carrier(uint32_t player){
 graph_dispatch_count=3;graph_dispatch[0][0]=0xd90;graph_dispatch[0][1]=2;graph_dispatch[0][2]=*(uint16_t*)(uintptr_t)(graph_match_base+0x8ed0);
 graph_dispatch[1][0]=0x12c0;graph_dispatch[1][1]=4;graph_dispatch[1][2]=0x20000000+player-graph_match_base;
 graph_dispatch[2][0]=0x12c4;graph_dispatch[2][1]=4;graph_dispatch[2][2]=*(uint16_t*)(uintptr_t)(player+0x19c);stopped_at=0x70fc0a;escape_original();
}
__attribute__((naked,used)) static void stop_rare_contest_carrier(void){__asm__ volatile("pushl %edi\n call _capture_rare_contest_carrier");}
#endif
#ifdef CONTEST_BALL_ENTRY
__attribute__((used)) static void capture_contest_ball(uint32_t *abi,uint32_t site){
 graph_dispatch_count=site==0x70fc7b?8:1;graph_dispatch[0][0]=0xd90;graph_dispatch[0][1]=2;graph_dispatch[0][2]=*(uint16_t*)(uintptr_t)(graph_match_base+0x8ed0);
 if(site==0x70fc7b)for(unsigned j=0;j<7;j++){graph_dispatch[1+j][0]=0x12c8+j*4;graph_dispatch[1+j][1]=4;graph_dispatch[1+j][2]=abi[j]&255;}stopped_at=site;escape_original();
}
__attribute__((naked,used)) static void stop_contest_ball_entry(void){__asm__ volatile("movl %esp,%eax\n pushl $0x70fc7b\n pushl %eax\n call _capture_contest_ball");}
__attribute__((naked,used)) static void stop_contest_ball_return(void){__asm__ volatile("pushl $0x70fc80\n pushl $0\n call _capture_contest_ball");}
#endif
#ifdef CONTEST_BUSY
__attribute__((used)) static uint32_t contest_ball_active;
__attribute__((used)) static void *contest_ball_original,*contest_busy_resume;
__attribute__((naked,used)) static void enter_contest_ball(void){__asm__ volatile("movl $1,_contest_ball_active\n jmp *_contest_ball_original");}
__attribute__((used)) static void capture_contest_busy(uint32_t player,unsigned char *frame){
 graph_dispatch_count=4;uint32_t positions[4]={0xd90,0x12c0,0x12e4,0x12e8};uint32_t values[4]={*(uint16_t*)(uintptr_t)(graph_match_base+0x8ed0),0x20000000+player-graph_match_base,*(unsigned char*)(uintptr_t)(player+0x2b),frame[0x3c]};
 for(unsigned j=0;j<4;j++){graph_dispatch[j][0]=positions[j];graph_dispatch[j][1]=j==0?2:4;graph_dispatch[j][2]=values[j];}stopped_at=0x70ff38;escape_original();
}
__attribute__((naked,used)) static void guard_contest_busy(void){__asm__ volatile("cmpl $0,_contest_ball_active\n je 1f\n movl %esp,%eax\n pushl %eax\n pushl %edi\n call _capture_contest_busy\n 1: movb 5(%edi),%cl\n incb %cl\n jmp *_contest_busy_resume");}
#endif
#ifdef CONTEST_COMPLETE
__attribute__((used)) static void *contest_restart_zero,*contest_restart_one;
__attribute__((used)) static uint32_t restart7_mid_active;
__attribute__((used)) static int contest_restart_outside(uint32_t side){int y=(int8_t)*(unsigned char*)(uintptr_t)(graph_match_base+0x8ea8);
#ifdef RESTART6_LAYOUT
 if(side==1&&y<5&&*(unsigned char*)(uintptr_t)(graph_match_base+0x8eb2)==6)return 0;
#endif
#ifdef RESTART7_MID_LAYOUT
 if(side==0&&y==3&&*(unsigned char*)(uintptr_t)(graph_match_base+0x8ea7)==2){restart7_mid_active=1;return 0;}
#endif
 return !((side==0&&y<3)||(side==1&&y>8));}
__attribute__((used)) static void capture_contest_restart(uint32_t side){graph_dispatch_count=4;uint32_t positions[4]={0xd90,0x12ec,0x12f0,0x12f4};uint32_t values[4]={*(uint16_t*)(uintptr_t)(graph_match_base+0x8ed0),side,*(unsigned char*)(uintptr_t)(graph_match_base+0x8ea7),*(unsigned char*)(uintptr_t)(graph_match_base+0x8ea8)};for(unsigned j=0;j<4;j++){graph_dispatch[j][0]=positions[j];graph_dispatch[j][1]=j==0?2:4;graph_dispatch[j][2]=values[j];}stopped_at=0x6c486b;escape_original();}
__attribute__((naked,used)) static void guard_contest_restart(void){__asm__ volatile("pushfl\n pushal\n movzbl %bl,%eax\n pushl %eax\n call _contest_restart_outside\n addl $4,%esp\n testl %eax,%eax\n jz 1f\n popal\n popfl\n movzbl %bl,%eax\n pushl %eax\n call _capture_contest_restart\n 1: popal\n popfl\n testb %bl,%bl\n movb $8,%cl\n jnz 2f\n jmp *_contest_restart_zero\n 2: jmp *_contest_restart_one");}
#endif
#ifdef RESTART7_MID_COMPLETE
__attribute__((used)) static void capture_restart7_nested(uint32_t player){graph_dispatch_count=2;graph_dispatch[0][0]=0xd90;graph_dispatch[0][1]=2;graph_dispatch[0][2]=*(uint16_t*)(uintptr_t)(graph_match_base+0x8ed0);graph_dispatch[1][0]=0x12f8;graph_dispatch[1][1]=4;graph_dispatch[1][2]=0x20000000+player-graph_match_base;stopped_at=0x6fa3cf;escape_original();}
__attribute__((naked,used)) static void stop_restart7_nested(void){__asm__ volatile("pushl %ecx\n call _capture_restart7_nested");}
#endif
#ifdef RESTART7_NESTED_COMPLETE
__attribute__((used)) static void capture_nested_reception(uint32_t player,unsigned char *frame){graph_dispatch_count=3;uint32_t positions[3]={0xd90,0xed0,0xe74};uint32_t values[3]={*(uint16_t*)(uintptr_t)(graph_match_base+0x8ed0),0x20000000+player-graph_match_base,frame[0x54]};for(unsigned j=0;j<3;j++){graph_dispatch[j][0]=positions[j];graph_dispatch[j][1]=j==0?2:4;graph_dispatch[j][2]=values[j];}stopped_at=0x6f7a8f;escape_original();}
__attribute__((naked,used)) static void stop_nested_reception(void){__asm__ volatile("movl %esp,%eax\n pushl %eax\n pushl %edi\n call _capture_nested_reception");}
#endif
#ifdef RECEIVE_SKIP_ENTRY
__attribute__((used)) static uint32_t receive_skip_active;
__attribute__((used)) static void *receive_skip_resume,*receive_skip_old_entry,*receive_skip_direction;
__attribute__((naked,used)) static void enter_receive_skip(void){__asm__ volatile("movl $1,_receive_skip_active\n jmp *_receive_skip_resume");}
__attribute__((used)) static void capture_receive_skip_entry(uint32_t *abi){graph_dispatch_count=6;graph_dispatch[0][0]=0xd90;graph_dispatch[0][1]=2;graph_dispatch[0][2]=*(uint16_t*)(uintptr_t)(graph_match_base+0x8ed0);uint32_t v[5]={0x20000000+abi[1]-graph_match_base,0x20000000+abi[2]-graph_match_base,abi[3]&65535,abi[4]&255,*(unsigned char*)(uintptr_t)abi[7]};for(unsigned j=0;j<5;j++){graph_dispatch[j+1][0]=0x1300+j*4;graph_dispatch[j+1][1]=4;graph_dispatch[j+1][2]=v[j];}stopped_at=0x6f7ac7;escape_original();}
__attribute__((used)) static void capture_receive_skip_return(uint32_t value,unsigned char *frame){value&=255;graph_dispatch_count=value?4:3;uint32_t v[4]={value,frame[0x14],frame[0x18],frame[0x28]};for(unsigned j=0;j<graph_dispatch_count;j++){graph_dispatch[j][0]=0x1314+j*4;graph_dispatch[j][1]=4;graph_dispatch[j][2]=v[j];}stopped_at=0x6f7acc;escape_original();}
__attribute__((naked,used)) static void leave_receive_skip(void){__asm__ volatile("movl %esp,%edx\n pushl %edx\n pushl %eax\n call _capture_receive_skip_return");}
__attribute__((naked,used)) static void guard_receive_skip_entry(void){__asm__ volatile("cmpl $0,_receive_skip_active\n je 1f\n"
#ifndef RECEIVE_SKIP_RETURN
 "movl %esp,%eax\n pushl %eax\n call _capture_receive_skip_entry\n"
#else
#ifndef RECEIVE_SKIP_COMPLETE
 "movl $_leave_receive_skip,(%esp)\n"
#endif
 "jmp *_receive_skip_direction\n"
#endif
 "1: jmp *_receive_skip_old_entry");}
#endif
#ifdef RECEIVER_NOTICE_COMPLETE
__attribute__((used)) static uint32_t receiver_notice_active,receiver_notice_player;
__attribute__((used)) static void *receiver_notice_resume;
__attribute__((naked,used)) static void enter_receiver_notice(void){__asm__ volatile("movl $1,_receiver_notice_active\n movl %esi,_receiver_notice_player\n jmp _enter_commentary");}
__attribute__((used)) static void capture_receiver_notice(uint32_t player){graph_dispatch_count=3;uint32_t positions[3]={0xd90,0x1324,0x1328};uint32_t values[3]={*(uint16_t*)(uintptr_t)(graph_match_base+0x8ed0),0x20000000+player-graph_match_base,*(uint16_t*)(uintptr_t)(player+0x35)};for(unsigned j=0;j<3;j++){graph_dispatch[j][0]=positions[j];graph_dispatch[j][1]=j==0?2:4;graph_dispatch[j][2]=values[j];}stopped_at=0x713ad2;escape_original();}
__attribute__((naked,used)) static void stop_receiver_notice(void){__asm__ volatile("cmpl $0,_receiver_notice_active\n je 1f\n pushl %esi\n call _capture_receiver_notice\n 1: movw 0x198(%esi),%ax\n jmp *_receiver_notice_resume");}
#endif
#ifdef CARRIER_PAIR_MESSAGE
__attribute__((naked,used)) static void stop_carrier_pair_message(void){__asm__ volatile("movl %esp,%edx\n pushl %edx\n pushl %edi\n pushl %ebp\n pushl _carrier_pair_source_score\n pushl %esi\n call _capture_carrier_selected");}
#endif
#ifdef CARRIER_PAIR_DIRECTION
__attribute__((used)) static void *carrier_pair_direction_entry,*carrier_pair_direction_resume;
__attribute__((used)) static uint32_t carrier_pair_direction_args[5],carrier_pair_direction_active;
__attribute__((used)) static void arm_carrier_pair_direction(uint32_t *abi){carrier_pair_direction_active=1;for(unsigned j=0;j<5;j++)carrier_pair_direction_args[j]=j<2?0x20000000+abi[j]-graph_match_base:j==2?abi[j]&255:j==3?abi[j]:*(uint8_t*)(uintptr_t)abi[6];}
__attribute__((naked,used)) static void enter_carrier_pair_direction(void){__asm__ volatile("pushfl\n pushal\n leal 40(%esp),%eax\n pushl %eax\n call _arm_carrier_pair_direction\n addl $4,%esp\n popal\n popfl\n jmp *_carrier_pair_direction_entry");}
__attribute__((used)) static void capture_carrier_pair_direction(uint32_t value,unsigned char *frame){graph_dispatch_count=0;uint32_t values[9];memcpy(values,carrier_pair_direction_args,20);values[5]=value&255;values[6]=frame[0x40];values[7]=frame[0x30];values[8]=frame[0x44];for(unsigned j=0;j<9;j++){if(j==8&&!(value&255))continue;graph_dispatch[graph_dispatch_count][0]=0x1340+j*4;graph_dispatch[graph_dispatch_count][1]=4;graph_dispatch[graph_dispatch_count++][2]=values[j];}stopped_at=0x6f131f;escape_original();}
__attribute__((naked,used)) static void guard_carrier_pair_direction_return(void){__asm__ volatile("cmpl $0,_carrier_pair_direction_active\n je 1f\n movl %esp,%edx\n pushl %edx\n pushl %eax\n call _capture_carrier_pair_direction\n 1: movl 0x19e(%esi),%ecx\n jmp *_carrier_pair_direction_resume");}
#endif
#ifdef CARRIER_PAIR_EFFECTS
__attribute__((used)) static void *carrier_effects_resume;
__attribute__((used)) static void capture_carrier_effects(uint32_t source,uint32_t target){unsigned char *p=(unsigned char*)(uintptr_t)target,*a=(unsigned char*)(uintptr_t)graph_match_base;uint32_t carrier=get32(a+0xf582);uint32_t values[10]={0x20000000+source-graph_match_base,0x20000000+target-graph_match_base,*(uint16_t*)(p+0x198),p[4],*(uint16_t*)(p+0x35),*(uint16_t*)(p+0x19c),carrier?0x20000000+carrier-graph_match_base:0,a[0x8ea7],a[0x8ea8],p[0x2b]};graph_dispatch_count=10;for(unsigned j=0;j<10;j++){graph_dispatch[j][0]=0x1380+j*4;graph_dispatch[j][1]=4;graph_dispatch[j][2]=values[j];}
#ifdef CARRIER_EVENT_RETURN
stopped_at=0x713b87;
#elif defined(CARRIER_PRIOR_GATE)
stopped_at=0x6f124f;
#elif defined(CARRIER_PAIR_RESUME)
stopped_at=0x6f0ea9;
#elif defined(CARRIER_PAIR_COMPLETE)
stopped_at=0x713bb5;
#elif defined(CARRIER_PAIR_BUSY)
stopped_at=0x6f2685;
#elif defined(CARRIER_PAIR_BALL)
stopped_at=0x6f23cd;
#elif defined(CARRIER_PAIR_TURNOVER)
stopped_at=0x6f235a;
#else
stopped_at=0x6f1ea6;
#endif
escape_original();}
__attribute__((naked,used)) static void stop_carrier_effects(void){__asm__ volatile("pushl %edi\n pushl %esi\n call _capture_carrier_effects");}
__attribute__((naked,used)) static void guard_carrier_effects(void){__asm__ volatile("cmpl $0,_carrier_pair_direction_active\n jne _stop_carrier_effects\n movb 0x1d(%esi),%al\n testb %al,%al\n jmp *_carrier_effects_resume");}
#ifdef CARRIER_PAIR_COMPLETE
__attribute__((used)) static void *carrier_caller_resume;
#ifdef CARRIER_PAIR_RESUME
__attribute__((used)) static void *carrier_resume_prior;
__attribute__((used)) static uint32_t carrier_prior_active;
__attribute__((used)) static void *carrier_prior_contest,*carrier_prior_no_target;
__attribute__((naked,used)) static void guard_carrier_resume_prior(void){__asm__ volatile("testl %edi,%edi\n je 1f\n cmpl $30,_graph_completed_calls\n jb 1f\n"
#ifdef CARRIER_PRIOR_GATE
 "movl $1,_carrier_prior_active\n"
#else
 "pushl %edi\n pushl %esi\n call _capture_carrier_effects\n"
#endif
 "1: movl 0x19e(%esi),%ecx\n jmp *_carrier_resume_prior");}
#endif
#ifdef CARRIER_PRIOR_GATE
__attribute__((naked,used)) static void guard_carrier_prior_contest(void){__asm__ volatile("cmpl $0,_carrier_prior_active\n je 1f\n pushl %edi\n pushl %esi\n call _capture_carrier_effects\n 1: testl %edi,%edi\n je 2f\n jmp *_carrier_prior_contest\n 2: jmp *_carrier_prior_no_target");}
__attribute__((naked,used)) static void guard_carrier_prior_direction(void){__asm__ volatile("cmpl $0,_carrier_prior_active\n je 1f\n movl %esp,%edx\n pushl %edx\n pushl %eax\n call _capture_carrier_pair_direction\n 1: movl 0x19e(%esi),%ecx\n jmp *_carrier_pair_direction_resume");}
#endif
__attribute__((naked,used)) static void guard_carrier_caller(void){__asm__ volatile("cmpl $0,_carrier_pair_direction_active\n je 1f\n movl _carrier_pair_direction_args,%eax\n subl $0x20000000,%eax\n addl _graph_match_base,%eax\n pushl %eax\n pushl %esi\n call _capture_carrier_effects\n 1: movw $18,0x198(%esi)\n jmp *_carrier_caller_resume");}
#endif

#endif
#ifdef CARRIER_PRIOR_APPLY
__attribute__((used)) static void *carrier_apply_resume;
__attribute__((used)) static void capture_carrier_apply(unsigned char *frame){graph_dispatch_count=2;graph_dispatch[0][0]=0x13c0;graph_dispatch[0][1]=4;graph_dispatch[0][2]=frame[0x24];graph_dispatch[1][0]=0x13c4;graph_dispatch[1][1]=4;graph_dispatch[1][2]=get32(frame+0x4c);
#ifdef CARRIER_PRIOR_MESSAGE
stopped_at=0x6f161e;
#else
stopped_at=0x6f1462;
#endif
escape_original();}
__attribute__((naked,used)) static void guard_carrier_apply(void){__asm__ volatile("cmpl $0,_carrier_prior_active\n je 1f\n movl %esp,%eax\n pushl %eax\n call _capture_carrier_apply\n 1: movsbl 0x28(%esp),%eax\n decl %eax\n jmp *_carrier_apply_resume");}
__attribute__((naked,used)) static void stop_carrier_apply_message(void){__asm__ volatile("movl %esp,%eax\n pushl %eax\n call _capture_carrier_apply");}
#endif
#ifdef CARRIER_PRIOR_EVENT
__attribute__((used)) static void capture_carrier_prior_event(unsigned char *frame,uint32_t primary){uint32_t values[5]={frame[0x24],get32(frame+0x4c),primary,get32(frame+0x18),*((unsigned char*)(uintptr_t)graph_match_base+0x8eb2)};graph_dispatch_count=5;for(unsigned j=0;j<5;j++){graph_dispatch[j][0]=0x13c0+j*4;graph_dispatch[j][1]=4;graph_dispatch[j][2]=values[j];}stopped_at=0x6f17c2;escape_original();}
__attribute__((naked,used)) static void stop_carrier_prior_event(void){__asm__ volatile("movl %esp,%eax\n pushl %ebp\n pushl %eax\n call _capture_carrier_prior_event");}
#endif
#ifdef CARRIER_EVENT_TAKER
__attribute__((used)) static void capture_carrier_event_taker(uint32_t token){graph_dispatch_count=1;graph_dispatch[0][0]=0x13e0;graph_dispatch[0][1]=4;graph_dispatch[0][2]=token?0x20000000+token-graph_match_base:0;
#ifdef CARRIER_EVENT_MESSAGE
stopped_at=0x6f1b43;
#else
stopped_at=0x6f1af2;
#endif
escape_original();}
__attribute__((naked,used)) static void stop_carrier_event_taker(void){__asm__ volatile("pushl %eax\n call _capture_carrier_event_taker");}
__attribute__((naked,used)) static void stop_carrier_event_message(void){__asm__ volatile("pushl %ebx\n call _capture_carrier_event_taker");}
__attribute__((used)) static void *carrier_event_caller_resume;
__attribute__((naked,used)) static void guard_carrier_event_caller(void){__asm__ volatile("cmpl $0,_carrier_prior_active\n je 1f\n movl _carrier_pair_direction_args,%eax\n subl $0x20000000,%eax\n addl _graph_match_base,%eax\n pushl %eax\n pushl %esi\n call _capture_carrier_effects\n 1: movw $17,0x198(%esi)\n jmp *_carrier_event_caller_resume");}
#endif
#ifdef CARRIER_EVENT_RESUME
__attribute__((used)) static void *carrier_event_restart_resume;
__attribute__((naked,used)) static void guard_carrier_event_restart(void){__asm__ volatile("cmpl $32,_graph_completed_calls\n jb 1f\n cmpb $6,0x8eb2(%edi)\n jne 1f\n pushl $0x6c6297\n call _capture_restart_story\n 1: movb 0x8eae(%edi),%bl\n testb %bl,%bl\n jmp *_carrier_event_restart_resume");}
#endif
#ifdef NOTICE_CARRIER_ENTRY
__attribute__((used)) static void *notice_carrier_old17,*notice_carrier_old18,*notice_carrier_score_resume;
__attribute__((used)) static void capture_notice_carrier(uint32_t player,uint32_t *abi,uint32_t site){graph_dispatch_count=6;for(unsigned j=0;j<6;j++){graph_dispatch[j][0]=0xd24+j*4;graph_dispatch[j][1]=4;graph_dispatch[j][2]=j==0?0x20000000+player-graph_match_base:abi[j]&(j==3?65535:255);}stopped_at=site;escape_original();}
__attribute__((naked,used)) static void guard_notice_carrier17(void){__asm__ volatile("cmpl $0,_receiver_notice_active\n je 1f\n cmpl _receiver_notice_player,%ecx\n jne 1f\n movl %esp,%eax\n pushl $0x713b82\n pushl %eax\n pushl %ecx\n call _capture_notice_carrier\n 1: jmp *_notice_carrier_old17");}
__attribute__((naked,used)) static void guard_notice_carrier18(void){__asm__ volatile("cmpl $0,_receiver_notice_active\n je 1f\n cmpl _receiver_notice_player,%ecx\n jne 1f\n movl %esp,%eax\n pushl $0x713bb0\n pushl %eax\n pushl %ecx\n call _capture_notice_carrier\n 1: jmp *_notice_carrier_old18");}
__attribute__((naked,used)) static void guard_notice_carrier_score(void){__asm__ volatile("cmpl $0,_receiver_notice_active\n je 1f\n cmpl _receiver_notice_player,%esi\n jne 1f\n pushl %ebp\n pushl %edi\n pushl %esi\n call _capture_carrier_score\n 1: leal 0x48(%esp),%edx\n leal 0x28(%esp),%eax\n jmp *_notice_carrier_score_resume");}
#endif
#ifdef RESTART_CASE2_CHOICE
__attribute__((used)) static void capture_restart_choice(uint32_t pointer,unsigned char *frame){uint32_t values[5]={pointer?0x20000000+pointer-graph_match_base:0,frame[0x2f],frame[0x54],frame[0x3c],frame[0x38]};graph_dispatch_count=pointer?5:1;for(unsigned j=0;j<graph_dispatch_count;j++){graph_dispatch[j][0]=0xe2c+j*4;graph_dispatch[j][1]=4;graph_dispatch[j][2]=values[j];}stopped_at=0x710bd1;escape_original();}
__attribute__((naked,used)) static void stop_restart_choice(void){__asm__ volatile("movl %esp,%edx\n pushl %edx\n pushl %eax\n call _capture_restart_choice");}
#endif
#ifdef RESTART_RESUME
__attribute__((used)) static void capture_restart_dispatch(void){graph_dispatch_count=2;graph_dispatch[0][0]=0xd90;graph_dispatch[0][1]=2;graph_dispatch[0][2]=*(uint16_t*)(uintptr_t)(graph_match_base+0x8ed0);graph_dispatch[1][0]=0xd92;graph_dispatch[1][1]=1;graph_dispatch[1][2]=*(unsigned char*)(uintptr_t)(graph_match_base+0x8eb2);stopped_at=0x710aaf;escape_original();}
__attribute__((naked,used)) static void stop_restart_dispatch(void){__asm__ volatile("call _capture_restart_dispatch");}
#endif
#ifdef RESTART_THROWIN_SELECT
__attribute__((used)) static void capture_restart_thrower(uint32_t value){graph_dispatch_count=1;graph_dispatch[0][0]=0xd6c;graph_dispatch[0][1]=4;graph_dispatch[0][2]=value?0x20000000+value-graph_match_base:0;stopped_at=0x6c4316;escape_original();}
__attribute__((naked,used)) static void stop_restart_thrower(void){__asm__ volatile("pushl %eax\n call _capture_restart_thrower");}
#endif
#ifdef RESTART_CLUB_RETURN
__attribute__((used)) static void capture_restart_club(uint32_t value){graph_dispatch_count=1;graph_dispatch[0][0]=0xd8c;graph_dispatch[0][1]=4;graph_dispatch[0][2]=value&255;stopped_at=0x6c66a3;escape_original();}
__attribute__((naked,used)) static void stop_restart_club(void){__asm__ volatile("pushl %eax\n call _capture_restart_club");}
__attribute__((used)) static void stop_restart_alias(void){stopped_at=0x540af6;escape_original();}
#endif
#ifdef RESTART_COMMENTARY_GATE
__attribute__((used)) static void capture_restart_story(uint32_t boundary){graph_dispatch_count=1;graph_dispatch[0][0]=0xd90;graph_dispatch[0][1]=2;graph_dispatch[0][2]=*(uint16_t*)(uintptr_t)(graph_match_base+0x8ed0);stopped_at=boundary;escape_original();}
#ifdef RESTART_CASE2_RETURN
__attribute__((naked,used)) static void stop_restart_case2_return(void){__asm__ volatile("pushl $0x710c54\n call _capture_restart_story");}
#endif
__attribute__((naked,used)) static void stop_restart_story(void){__asm__ volatile("pushl $0x6c6420\n call _capture_restart_story");}
__attribute__((naked,used)) static void stop_restart_story_away(void){__asm__ volatile("pushl $0x6c668e\n call _capture_restart_story");}
__attribute__((naked,used)) static void stop_restart_story_name(void){__asm__ volatile("pushl $0x84b8b0\n call _capture_restart_story");}
__attribute__((used)) static void capture_restart_throwin(void){capture_restart_story(0x6c4290);}
__attribute__((naked,used)) static void stop_restart_throwin(void){__asm__ volatile("call _capture_restart_throwin");}
#ifdef RESTART_THROWIN_RETURN
__attribute__((naked,used)) static void stop_restart_throwin_return(void){__asm__ volatile("pushl $0x6c68f3\n call _capture_restart_story");}
#endif
#endif
#ifdef RESTART_COACH_RETURN
__attribute__((used)) static void capture_restart_notify(uint32_t value){graph_dispatch_count=1;graph_dispatch[0][0]=0xd8c;graph_dispatch[0][1]=4;graph_dispatch[0][2]=value;stopped_at=0x6c598a;escape_original();}
__attribute__((naked,used)) static void stop_restart_notify(void){__asm__ volatile("pushl %eax\n call _capture_restart_notify");}
#endif
#ifdef RESTART_TEAMS_RETURN
__attribute__((used)) static void capture_restart_teams(unsigned char *frame){
 graph_dispatch_count=0;const unsigned offsets[5]={0x14,0x15,0x20,0x22,0x23};const unsigned fields[5]={0xda4,0xda5,0xda6,0xda8,0xda9};
 for(unsigned j=0;j<5;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=fields[j];row[1]=1;row[2]=frame[offsets[j]];}
 for(unsigned j=0;j<2;j++)if(frame[0x22+j]){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xdaa+j;row[1]=1;row[2]=frame[0x16+j];}
#ifdef RESTART_COACH_GATES
 stopped_at=0x6c626a;
#else
 stopped_at=0x6c56f1;
#endif
 escape_original();
}
__attribute__((naked,used)) static void stop_restart_teams(void){__asm__ volatile("movl %esp,%eax\n pushl %eax\n call _capture_restart_teams");}
__attribute__((used)) static void capture_restart_coach(uint32_t calendar,uint32_t *frame){
 uint32_t id=get32((void*)(uintptr_t)frame[0]);uint32_t values[3]={id,get32((unsigned char*)(uintptr_t)calendar+4),id-get32(at(0xae2364))+16};
 graph_dispatch_count=3;for(unsigned j=0;j<3;j++){graph_dispatch[j][0]=0xd80+j*4;graph_dispatch[j][1]=4;graph_dispatch[j][2]=values[j];}
 stopped_at=0x6c5985;escape_original();
}
__attribute__((naked,used)) static void stop_restart_coach(void){__asm__ volatile("movl %esp,%eax\n pushl %eax\n pushl %ecx\n call _capture_restart_coach");}
#endif
#ifdef RESTART_SECOND_FACTOR
static void *second_factor_resume __attribute__((used)),*second_manager_resume __attribute__((used)),*second_manager_value_resume __attribute__((used)),*second_tactical_return_resume __attribute__((used));
__attribute__((used)) static void capture_second_manager(uint32_t *bits){
 graph_dispatch_count=2;for(unsigned j=0;j<2;j++){graph_dispatch[j][0]=0xdf8+j*4;graph_dispatch[j][1]=4;graph_dispatch[j][2]=bits[j];}
#ifdef RESTART_SECOND_MANAGER_VALUE
 stopped_at=0x6dfea4;
#else
 stopped_at=0x6dfe06;
#endif
 escape_original();
}
__attribute__((naked,used)) static void guard_second_factor(void){__asm__ volatile("pushfl\n pushal\n pushl %esi\n call _restart_first_team\n addl $4,%esp\n testl %eax,%eax\n jz 1f\n popal\n popfl\n movl 0x12(%esi),%ecx\n movl $0x2e8ba2e9,%eax\n jmp *_second_factor_resume\n 1: popal\n popfl\n movl %esp,%eax\n pushl %eax\n call _capture_restart_factor");}
__attribute__((naked,used)) static void guard_second_manager(void){__asm__ volatile("pushfl\n pushal\n pushl %esi\n call _restart_first_team\n addl $4,%esp\n testl %eax,%eax\n jz 1f\n popal\n popfl\n movl 0x1f(%esi),%eax\n testl %eax,%eax\n jmp *_second_manager_resume\n 1: popal\n popfl\n subl $8,%esp\n fstl (%esp)\n movl %esp,%eax\n pushl %eax\n call _capture_second_manager");}
__attribute__((naked,used)) static void guard_second_manager_value(void){__asm__ volatile("pushfl\n pushal\n pushl %esi\n call _restart_first_team\n addl $4,%esp\n testl %eax,%eax\n jz 1f\n popal\n popfl\n cmpw $0x1d4c,%bx\n jmp *_second_manager_value_resume\n 1: popal\n popfl\n subl $8,%esp\n fstl (%esp)\n movl %esp,%eax\n pushl %eax\n call _capture_second_manager");}
__attribute__((naked,used)) static void guard_second_tactical_return(void){__asm__ volatile("pushfl\n testl %esi,%esi\n jnz 1f\n popfl\n movb 0x1ab(%esi,%edi),%cl\n jmp *_second_tactical_return_resume\n 1: popfl\n pushl %eax\n pushl $0\n call _capture_restart_tactical");}
#endif
#ifdef RESTART_TACTICAL_VALUE
__attribute__((used)) static void capture_restart_tactical(uint32_t *bits,uint32_t result){
 graph_dispatch_count=0;
#ifdef RESTART_TACTICAL_RETURN
 (void)bits;uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xdf4;row[1]=1;row[2]=result&255;stopped_at=0x6c56c6;
#else
 (void)result;
 for(unsigned j=0;j<2;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xdec+j*4;row[1]=4;row[2]=bits[j];}
 stopped_at=0x6e019d;
#endif
 escape_original();
}
__attribute__((naked,used)) static void stop_restart_tactical_value(void){__asm__ volatile("subl $8,%esp\n fstl (%esp)\n movl %esp,%eax\n pushl $0\n pushl %eax\n call _capture_restart_tactical");}
__attribute__((naked,used)) static void stop_restart_tactical_return(void){__asm__ volatile("pushl %eax\n pushl $0\n call _capture_restart_tactical");}
#endif
#ifdef RESTART_FACTOR
__attribute__((used)) static void capture_restart_factor(unsigned char *frame){
 graph_dispatch_count=0;
 for(unsigned j=0;j<2;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xde0+j*4;row[1]=4;row[2]=get32(frame+0x40+j*4);}
 uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xde8;row[1]=1;row[2]=frame[0x13];
 const unsigned offsets[5]={0x11,0x12,0x16,0x17,0x14};
 for(unsigned j=0;j<5;j++){row=graph_dispatch[graph_dispatch_count++];row[0]=0xdd0+j;row[1]=1;row[2]=frame[offsets[j]];}
 stopped_at=0x6df7e4;escape_original();
}
__attribute__((naked,used)) static void stop_restart_factor(void){__asm__ volatile("movl %esp,%eax\n pushl %eax\n call _capture_restart_factor");}
#endif
#ifdef RESTART_SCORE_CONTEXT
__attribute__((naked,used)) static void stop_rating_context(void){__asm__ volatile("movl %esp,%ecx\n pushl %eax\n pushl %ecx\n pushl %ebx\n pushl %edi\n pushl %esi\n call _capture_rating_aggregate");}
#endif
#endif
__attribute__((used)) static void capture_rating_entry(uint32_t *frame,uint32_t team,uint32_t boundary){
 graph_dispatch_count=0;
 if(boundary==0x6e86d0){for(unsigned j=0;j<5;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xdb0+j*4;row[1]=4;row[2]=frame[j];}}
 for(unsigned j=0;j<2;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xdc4+j*2;row[1]=2;row[2]=*(uint16_t*)(uintptr_t)(get32((unsigned char*)(uintptr_t)team+0x2f+j*4)+0x80);}
 stopped_at=boundary;escape_original();
}
__attribute__((naked,used)) static void stop_rating_player(void){__asm__ volatile("movl %esp,%eax\n pushl $0x6e86d0\n pushl %esi\n pushl %eax\n call _capture_rating_entry");}
__attribute__((naked,used)) static void stop_rating_score(void){__asm__ volatile("movl %esp,%eax\n pushl $0x6df59d\n pushl %esi\n pushl %eax\n call _capture_rating_entry");}
#endif
__attribute__((naked)) static void stop_restart_late(void){__asm__ volatile("movl %esp,%eax\n subl $4,%eax\n pushl $0x6c55db\n pushl $0\n pushl %eax\n call _capture_restart_prefix");}
__attribute__((naked,used)) static void stop_restart_state5(void){__asm__ volatile("movl %esp,%eax\n pushl $0x6c56f1\n pushl $0\n pushl %eax\n call _capture_restart_prefix");}
#endif
__attribute__((used)) static void stop_restart_entry(void){unsigned char *a=(unsigned char*)(uintptr_t)graph_match_base;graph_dispatch_count=2;graph_dispatch[0][0]=0xd90;graph_dispatch[0][1]=2;graph_dispatch[0][2]=*(uint16_t*)(a+0x8ed0);graph_dispatch[1][0]=0xd92;graph_dispatch[1][1]=1;graph_dispatch[1][2]=a[0x8eb2];stopped_at=0x6c54a0;escape_original();}
__attribute__((used)) static int admit_pre_event(uint32_t match,uint32_t *frame){unsigned char *a=(unsigned char*)(uintptr_t)match,*p=(unsigned char*)(uintptr_t)frame[1];if(!p||a[0x8eb4]!=0||a[0x1a3]!=0||get32(p+0x19e)!=match)return 0;int x=(int8_t)p[0x102],y=(int8_t)p[0x103];if(p[0x27]>1||x<0||x>=9||y<0||y>=12)return 0;int count=(int8_t)a[0x215e + (x*12+y)*90+88+(p[0x27]==0)];
#ifdef EVENT_TRIALS
 if(count>=1){uint32_t energy=get32(p+0x1a2);return count<=11&&energy>=0x3f800000&&energy<=0x42c80000;}
#endif
 return count<1;}
__attribute__((used)) static void capture_pre_event(uint32_t match,uint32_t *frame){graph_dispatch_count=1;graph_dispatch[0][0]=0xd94;graph_dispatch[0][1]=4;graph_dispatch[0][2]=frame[1]?0x20000000+frame[1]-match:0;stopped_at=0x6d1210;escape_original();}
__attribute__((naked,used)) static void stop_pre_event_effects(void){__asm__ volatile("movl %esp,%eax\n pushl %eax\n pushl %ecx\n call _capture_pre_event");}
__attribute__((naked)) static void guard_pre_event(void){__asm__ volatile("pushfl\n pushal\n leal 36(%esp),%eax\n pushl %eax\n pushl %ecx\n call _admit_pre_event\n addl $8,%esp\n testl %eax,%eax\n jz 1f\n popal\n popfl\n subl $16,%esp\n pushl %esi\n movl %ecx,%esi\n jmp *_pre_event_resume\n 1: popal\n popfl\n jmp _stop_pre_event_effects");}
#endif
__attribute__((used)) static void stop_pre_event(void){unsigned char *a=(unsigned char*)(uintptr_t)graph_match_base;graph_dispatch_count=2;graph_dispatch[0][0]=0xd90;graph_dispatch[0][1]=2;graph_dispatch[0][2]=*(uint16_t*)(a+0x8ed0);graph_dispatch[1][0]=0xd92;graph_dispatch[1][1]=1;graph_dispatch[1][2]=a[0x8eb2];stopped_at=0x6b9bec;escape_original();}
#endif
#ifdef RECEIVE_MID_ENTRY
__attribute__((used)) static void *receive_mid_resume,*receive_mid_equal;
__attribute__((used)) static void capture_receive_mid(uint32_t *frame,uint32_t phase){graph_dispatch_count=2;graph_dispatch[0][0]=0xe94;graph_dispatch[0][1]=4;graph_dispatch[0][2]=phase&255;graph_dispatch[1][0]=0xe84;graph_dispatch[1][1]=4;graph_dispatch[1][2]=frame[0x30/4];stopped_at=0x6f7109;escape_original();}
__attribute__((naked,used)) static void stop_receive_mid(void){__asm__ volatile("movl %esp,%edx\n pushl %eax\n pushl %edx\n call _capture_receive_mid");}
__attribute__((naked)) static void guard_receive_mid(void){__asm__ volatile("cmpb $2,%al\n je 2f\n cmpb $3,%al\n jne 3f\n 2:\n"
#ifdef RECEIVE_MID_CHOICE
 "movl $1,_receive_mid_active\n"
#else
 "jmp _stop_receive_mid\n"
#endif
 "3: cmpb $3,%al\n je 1f\n cmpb $2,%al\n jmp *_receive_mid_resume\n 1: jmp *_receive_mid_equal");}
#ifdef RECEIVE_MID_CHOICE
__attribute__((used)) static uint32_t receive_mid_active;
__attribute__((used)) static void *receive_mid_rng;
#ifdef RECEIVE_MID_SELECTED
__attribute__((used)) static void *receive_mid_selected_resume;
__attribute__((used)) static void capture_receive_mid_selected(uint32_t *frame,uint32_t selected){
 graph_dispatch_count=0;uint32_t values[6]={selected?0x20000000+selected-graph_match_base:0,frame[0x24/4]&65535,((unsigned char*)frame)[0x1c],((unsigned char*)frame)[0x3c],((unsigned char*)frame)[0x12],((unsigned char*)frame)[0x13]};
 for(unsigned j=0;j<(selected?6U:1U);j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xed0+j*4;row[1]=4;row[2]=values[j];}stopped_at=0x6f72e6;escape_original();
}
__attribute__((naked,used)) static void stop_receive_mid_selected(void){__asm__ volatile("movl %esp,%edx\n pushl %eax\n pushl %edx\n call _capture_receive_mid_selected");}
__attribute__((naked,used)) static void guard_receive_mid_selected(void){__asm__ volatile("cmpl $0,_receive_mid_active\n jne _stop_receive_mid_selected\n movsbw 0x1c(%esp),%cx\n jmp *_receive_mid_selected_resume");}
#endif
__attribute__((used)) static void capture_receive_mid_choice(uint32_t *frame,uint32_t command,uint32_t skill){graph_dispatch_count=3;uint32_t values[3]={((unsigned char*)frame)[0x10],command&255,skill&65535};for(unsigned j=0;j<3;j++){graph_dispatch[j][0]=0xe94+j*4;graph_dispatch[j][1]=4;graph_dispatch[j][2]=values[j];}stopped_at=0x6f71e8;escape_original();}
__attribute__((naked,used)) static void stop_receive_mid_choice(void){__asm__ volatile("leal 8(%esp),%edx\n pushl %eax\n pushl %ebx\n pushl %edx\n call _capture_receive_mid_choice");}
__attribute__((naked,used)) static void guard_receive_mid_rng(void){__asm__ volatile("cmpl $0,_receive_mid_active\n jne _stop_receive_mid_choice\n jmp *_receive_mid_rng");}
#endif
#endif
#ifdef SELECTION_PHASE4_BALL
__attribute__((used)) static void *phase4_ball_resume;
__attribute__((used)) static void capture_phase4_ball(uint32_t *frame,uint32_t x,uint32_t y){
 graph_dispatch_count=0;
 for(unsigned j=0;j<8;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xe00+j*4;row[1]=4;row[2]=graph_message[j];}
 uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xee0;row[1]=1;row[2]=x&255;
 row=graph_dispatch[graph_dispatch_count++];row[0]=0xd30;row[1]=1;row[2]=y&255;
 uint32_t *abi=frame+0x27c/4;
 for(unsigned j=0;j<7;j++){uint32_t value=abi[j+1]&255;if(j==3)value=*(unsigned char*)(uintptr_t)abi[j+1];if(j==4)value=abi[j+1]?0x20000000+abi[j+1]-graph_match_base:0;row=graph_dispatch[graph_dispatch_count++];row[0]=0xfc0+j*4;row[1]=4;row[2]=value;}
 stopped_at=0x6ffd85;escape_original();
}
__attribute__((naked,used)) static void stop_phase4_ball(void){__asm__ volatile("movl %esp,%eax\n pushl %ebp\n pushl %ebx\n pushl %eax\n call _capture_phase4_ball");}
__attribute__((naked,used)) static void guard_phase4_ball(void){__asm__ volatile("cmpl $92,_graph_action_args+8\n je _stop_phase4_ball\n movl $-100,%eax\n jmp *_phase4_ball_resume");}
#endif
__attribute__((used)) static void capture_phase4_classify(uint32_t flags,uint32_t target){graph_dispatch_count=2;graph_dispatch[0][0]=0xee0;graph_dispatch[0][1]=1;graph_dispatch[0][2]=flags&255;graph_dispatch[1][0]=0xd30;graph_dispatch[1][1]=1;graph_dispatch[1][2]=target&255;stopped_at=0x6fd647;escape_original();}
__attribute__((naked,used)) static void stop_phase4_classify(void){__asm__ volatile("pushl %ebp\n pushl %ebx\n call _capture_phase4_classify");}
__attribute__((naked,used)) static void guard_phase4_classify(void){__asm__ volatile("cmpl $92,_graph_action_args+8\n je _stop_phase4_classify\n movsbl 648(%esp),%edx\n jmp *_phase4_classify_resume");}
#endif
#ifdef SELECTION_PHASE4_RANK
__attribute__((naked,used)) static void guard_selection_phase4_rank(void){__asm__ volatile("cmpl $92,_graph_action_args+8\n je _stop_selection_score\n movb 0x8ea9(%ecx),%al\n jmp *_selection_phase4_score_resume");}
#endif
__attribute__((naked,used)) static void guard_selection_phase4_score(void){__asm__ volatile("cmpl $92,_graph_action_args+8\n je _stop_selection_score\n leal -6(%ebp),%eax\n cmpl $88,%eax\n jmp *_selection_phase4_score_resume");}
#endif
__attribute__((naked,used)) static void guard_selection_score(void){__asm__ volatile("cmpl $0,_graph_selection_active\n jne _stop_selection_score\n"
#ifdef SELECTION_BALL
 "movl $-100,%eax\n"
#elif defined(SELECTION_CLASSIFY)
 "movsbl 648(%esp),%edx\n"
#elif defined(SELECTION_RANK)
 "leal 88(%esp),%edx\n pushl $0\n"
#else
 "leal -6(%ebp),%eax\n cmpl $88,%eax\n"
#endif
 "jmp *_selection_score_resume");}
__attribute__((naked)) static void stop_selection_action(void){__asm__ volatile("pushfl\n pushal\n leal 36(%esp),%eax\n pushl %eax\n call _capture_selection_action\n addl $4,%esp\n popal\n popfl\n jmp *_selection_accept_entry");}
#else
__attribute__((naked)) static void stop_selection_action(void){__asm__ volatile("movl %esp,%eax\n pushl %eax\n call _capture_selection_action");}
#endif
#endif
__attribute__((naked,used)) static void stop_action(void){__asm__ volatile("movl %esp,%ecx\n pushl %ebp\n pushl %eax\n pushl %esi\n pushl %edi\n pushl %ebx\n"
#if defined(SELECTOR_INIT) && !defined(SELECTOR_RETURN)
 " pushl %ebp\n"
#else
 " pushl %esi\n"
#endif
 " pushl %ecx\n call _capture_action");}
#endif
#ifdef SPECIAL_GATE
__attribute__((naked,used)) static void stop_special_rare(void){__asm__ volatile("movl $0x6fcf2c,_graph_dispatch_override\n jmp _stop_action");}
#endif
#ifdef ACTION_RISK
// Arm only the actual 006FB512 caller; earlier root risk calls keep running.
__attribute__((naked)) static void enter_action_risk(void){__asm__ volatile("pushfl\n pushl %eax\n cmpb $4,0x8ea9(%ecx)\n sete %al\n movb %al,_graph_action_selector_skipped\n popl %eax\n popfl\n movl $1,_graph_action_risk_active\n jmp *_graph_risk_entry");}
#ifdef RISK_RETURN
__attribute__((used)) static void capture_risk_observation(unsigned char *sev,unsigned char *source){
 if(!graph_risk_observe)return;
 for(unsigned j=0;j<4;j++)graph_loop_risk[j]=(uint32_t)(int32_t)(int8_t)sev[(unsigned[]){0x14,0x15,0x12,0x13}[j]];
 graph_loop_risk[4]=get32(sev+0x18);graph_loop_risk[5]=get32(sev+0x1c);
 for(unsigned j=0;j<5;j++)graph_severity_args[j]=get32(sev+0x2c+j*4);
 graph_severity_args[0]=0x20000000+(uint32_t)(uintptr_t)source-graph_match_base;graph_severity_args[1]&=65535;if(graph_severity_args[2])graph_severity_args[2]=0x20000000+graph_severity_args[2]-graph_match_base;graph_severity_args[3]&=65535;graph_severity_args[4]&=255;
}
__attribute__((naked)) static void observe_action_risk(void){__asm__ volatile("cmpl $0,_graph_action_risk_active\n je 1f\n pushfl\n pushal\n leal 36(%esp),%eax\n pushl %esi\n pushl %eax\n call _capture_risk_observation\n addl $8,%esp\n popal\n popfl\n 1: movl 52(%esp),%ebx\n testl %ebx,%ebx\n jmp *_graph_risk_resume");}
#endif
__attribute__((naked,used)) static void stop_action_risk(void){__asm__ volatile("cmpl $0,_graph_action_risk_active\n jne _stop_action\n movl 52(%esp),%ebx\n testl %ebx,%ebx\n jmp *_graph_risk_resume");}
#endif
__attribute__((naked,used)) static void stop_dispatch_prefix(void){__asm__ volatile("movl %esp,%eax\n pushl %edi\n pushl %ebx\n pushl %esi\n pushl %eax\n call _capture_dispatch");}
#endif
#ifdef DIRECT_CARRIER_PREFIX
__attribute__((used)) static uint32_t direct_carrier_active,direct_carrier_scoped,direct_carrier_args[6],direct_carrier_selected;
__attribute__((used)) static void *direct_carrier_entry,*direct_carrier_prefix_resume,*direct_carrier_ftol,*direct_carrier_score_resume,*direct_carrier_select_resume,*direct_carrier_empty_resume;
__attribute__((used)) static void arm_direct_carrier(uint32_t *args,uint32_t actor){direct_carrier_active=1;direct_carrier_scoped=1;direct_carrier_args[0]=0x20000000+actor-graph_match_base;for(unsigned j=0;j<5;j++)direct_carrier_args[j+1]=args[j]&(j==2?65535:255);}
__attribute__((used)) static void *direct_carrier_return;
__attribute__((naked,used)) static void leave_direct_carrier(void){__asm__ volatile("movl $0,_direct_carrier_scoped\n jmp *_direct_carrier_return");}
__attribute__((naked,used)) static void enter_direct_carrier(void){__asm__ volatile("pushfl\n pushal\n leal 40(%esp),%eax\n pushl %ecx\n pushl %eax\n call _arm_direct_carrier\n addl $8,%esp\n movl 36(%esp),%eax\n movl %eax,_direct_carrier_return\n movl $_leave_direct_carrier,36(%esp)\n popal\n popfl\n jmp *_direct_carrier_entry");}
__attribute__((used)) static void capture_direct_carrier(uint32_t boundary,uint32_t actor,uint32_t score,uint32_t command){graph_dispatch_count=0;for(unsigned j=0;j<6;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xd24+j*4;row[1]=4;row[2]=direct_carrier_args[j];}if(boundary==0x6f0e2d||boundary==0x6f0e5d){uint32_t values[3]={0x20000000+actor-graph_match_base,score&65535,command&65535};for(unsigned j=0;j<3;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xe20+j*4;row[1]=4;row[2]=values[j];}}if(boundary==0x6f0e5d){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xd00;row[1]=4;row[2]=direct_carrier_selected?0x20000000+direct_carrier_selected-graph_match_base:0;}stopped_at=boundary;escape_original();}
__attribute__((naked,used)) static void guard_direct_carrier_prefix(void){__asm__ volatile("cmpl $0,_direct_carrier_active\n je 1f\n pushl $0\n pushl $0\n pushl %esi\n pushl $0x6f0ccf\n call _capture_direct_carrier\n 1: flds 0x4d(%esi)\n call *_direct_carrier_ftol\n jmp *_direct_carrier_prefix_resume");}
__attribute__((used)) static void *direct_carrier_root17_resume,*direct_carrier_root18_resume,*direct_carrier_root_scale;
__attribute__((naked,used)) static void guard_direct_carrier_root17(void){__asm__ volatile("cmpl $0,_direct_carrier_active\n je 1f\n pushl $0\n pushl $0\n pushl %ecx\n pushl $0x6ba3b9\n call _capture_direct_carrier\n 1: flds 0x71(%ecx)\n pushl %edx\n movl _direct_carrier_root_scale,%edx\n fmuls (%edx)\n popl %edx\n jmp *_direct_carrier_root17_resume");}
__attribute__((naked,used)) static void guard_direct_carrier_root18(void){__asm__ volatile("cmpl $0,_direct_carrier_active\n je 1f\n pushl $0\n pushl $0\n pushl %ecx\n pushl $0x6ba3e2\n call _capture_direct_carrier\n 1: flds 0xc1(%ecx)\n pushl %edx\n movl _direct_carrier_root_scale,%edx\n fmuls (%edx)\n popl %edx\n jmp *_direct_carrier_root18_resume");}
__attribute__((used)) static void *direct_carrier_gate_resume;
__attribute__((used)) static void capture_direct_carrier_gate(unsigned char *frame,uint32_t candidate){graph_dispatch_count=0;for(unsigned j=0;j<6;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xd24+j*4;row[1]=4;row[2]=direct_carrier_args[j];}uint32_t values[9]={direct_carrier_args[0],0x20000000+candidate-graph_match_base,*(uint32_t*)(frame+0x1c),*(uint32_t*)(frame+0x28),(uint32_t)(int32_t)*(int8_t*)(frame+0x258),*(uint32_t*)(frame+0x3c),*(uint32_t*)(frame+0x20),*(uint32_t*)(frame+0x24),*(uint32_t*)(frame+0x14)};for(unsigned j=0;j<9;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0x1160+j*4;row[1]=4;row[2]=values[j];}stopped_at=0x6c8f0a;escape_original();}
__attribute__((naked,used)) static void guard_direct_carrier_gate(void){__asm__ volatile("cmpl $0,_direct_carrier_active\n je 1f\n movl %esp,%eax\n pushl %esi\n pushl %eax\n call _capture_direct_carrier_gate\n 1: fildl 0x14(%esp)\n fcompl 0x20(%esp)\n jmp *_direct_carrier_gate_resume");}
__attribute__((used)) static void *direct_carrier_factor_resume;
__attribute__((used)) static void capture_direct_carrier_factor(unsigned char *frame,uint32_t source,uint32_t candidate){graph_dispatch_count=0;if(direct_carrier_scoped)for(unsigned j=0;j<6;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xd24+j*4;row[1]=4;row[2]=direct_carrier_args[j];}uint32_t values[6]={0x20000000+source-graph_match_base,0x20000000+candidate-graph_match_base,*(uint32_t*)(frame+0x1c),*(uint32_t*)(frame+0x28),(uint32_t)(int32_t)*(int8_t*)(frame+0x258),*(uint32_t*)(frame+0x3c)};for(unsigned j=0;j<6;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0x1160+j*4;row[1]=4;row[2]=values[j];}stopped_at=0x6c8b3c;escape_original();}
__attribute__((naked,used)) static void guard_direct_carrier_factor(void){__asm__ volatile("cmpl $0,_direct_carrier_active\n je 1f\n movl %esp,%eax\n pushl %esi\n pushl %ebp\n pushl %eax\n call _capture_direct_carrier_factor\n 1: movsbl 0x258(%esp),%eax\n jmp *_direct_carrier_factor_resume");}
__attribute__((used)) static void *later_clear_resume,*later_clear_entry;
__attribute__((used)) static void capture_later_clear(unsigned char *frame,uint32_t source){uint32_t values[4]={0x20000000+source-graph_match_base,0,frame[0x10],*(uint32_t*)(frame+0x40)},offsets[4]={0xe64,0xed0,0xe94,0x1224};graph_dispatch_count=0;for(unsigned j=0;j<4;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=offsets[j];row[1]=4;row[2]=values[j];}stopped_at=0x6f979b;escape_original();}
__attribute__((naked,used)) static void guard_later_clear(void){__asm__ volatile("cmpl $0,_direct_carrier_active\n je 1f\n testl %edi,%edi\n jne 1f\n cmpb $2,0x10(%esp)\n jl 1f\n cmpl $0,0x40(%esp)\n je 1f\n movl %esp,%eax\n pushl %esi\n pushl %eax\n call _capture_later_clear\n 1: movl %esi,%ecx\n call *_later_clear_entry\n jmp *_later_clear_resume");}
__attribute__((used)) static uint32_t later_second_args[9];
__attribute__((used)) static void *later_second_entry,*later_second_return_resume;
__attribute__((used)) static void arm_later_second(uint32_t *frame){uint32_t *args=frame+1;uint32_t parent=(uint32_t)(uintptr_t)(frame+8);uint32_t values[9]={0x20000000+args[0]-graph_match_base,0x20000000+args[1]-graph_match_base,args[2]&65535,args[3]&255,args[4]-parent,args[5]-parent,args[6]-parent,*(unsigned char*)(uintptr_t)args[5],*(unsigned char*)(uintptr_t)args[6]};memcpy(later_second_args,values,sizeof values);}
__attribute__((used)) static void capture_later_second(uint32_t boundary,unsigned char *parent,uint32_t value){graph_dispatch_count=0;for(unsigned j=0;j<9;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0x1200+j*4;row[1]=4;row[2]=later_second_args[j];}if(boundary==0x6f7acc){for(unsigned j=0;j<3;j++){if(j==0&&!(value&255))continue;uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xd70+j;row[1]=1;row[2]=parent[j==0?0x28:j==1?0x14:0x18];}uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xd7d;row[1]=1;row[2]=value&255;}stopped_at=boundary;escape_original();}
__attribute__((naked,used)) static void enter_later_second(void){__asm__ volatile("cmpl $0,_direct_carrier_active\n je 1f\n pushfl\n pushal\n leal 36(%esp),%eax\n pushl %eax\n call _arm_later_second\n addl $4,%esp\n popal\n popfl\n"
#ifndef LATER_RECEIVE_SECOND_RETURN
"pushl $0\n pushl $0\n pushl $0x6f7ac7\n call _capture_later_second\n"
#endif
"1: jmp *_later_second_entry");}
__attribute__((naked,used)) static void stop_later_second_return(void){__asm__ volatile("cmpl $0,_direct_carrier_active\n je 1f\n movl %esp,%edx\n pushl %eax\n pushl %edx\n pushl $0x6f7acc\n call _capture_later_second\n 1: movl 0x19e(%esi),%ecx\n jmp *_later_second_return_resume");}
__attribute__((used)) static void *later_receive_box_resume,*later_receive_second_resume;
__attribute__((used)) static uint32_t later_receive_stop;
__attribute__((used)) static void capture_later_receive_box(unsigned char *frame,uint32_t source,uint32_t candidate){graph_dispatch_count=0;uint32_t values[6]={0x20000000+candidate-graph_match_base,*(uint16_t*)(frame+0x24),frame[0x1c],frame[0x3c],frame[0x12],frame[0x13]};for(unsigned j=0;j<6;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xed0+j*4;row[1]=4;row[2]=values[j];}uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xe64;row[1]=4;row[2]=0x20000000+source-graph_match_base;row=graph_dispatch[graph_dispatch_count++];row[0]=0xe74;row[1]=4;row[2]=frame[0x54];stopped_at=later_receive_stop;escape_original();}
__attribute__((naked,used)) static void guard_later_receive_box(void){__asm__ volatile("cmpl $0,_direct_carrier_active\n je 1f\n movl %esp,%eax\n pushl %edi\n pushl %esi\n pushl %eax\n call _capture_later_receive_box\n 1: movl 0x1c(%esp),%eax\n pushl %eax\n jmp *_later_receive_box_resume");}
__attribute__((naked,used)) static void guard_later_receive_second(void){__asm__ volatile("cmpl $0,_direct_carrier_active\n je 1f\n movl %esp,%eax\n pushl %edi\n pushl %esi\n pushl %eax\n call _capture_later_receive_box\n 1: leal 0x18(%esp),%edx\n leal 0x14(%esp),%eax\n jmp *_later_receive_second_resume");}
__attribute__((used)) static void *later_carrier_gate_resume;
__attribute__((naked,used)) static void guard_later_carrier_factor(void){__asm__ volatile("cmpl $0,_direct_carrier_active\n je 1f\n cmpl $0,_direct_carrier_scoped\n jne 1f\n cmpb $15,0x258(%esp)\n jne 1f\n movl %esp,%eax\n pushl %esi\n pushl %ebp\n pushl %eax\n call _capture_direct_carrier_factor\n 1: movsbl 0x258(%esp),%eax\n jmp *_direct_carrier_factor_resume");}
__attribute__((used)) static void capture_later_carrier_gate(unsigned char *frame,uint32_t source,uint32_t candidate){uint32_t values[9]={0x20000000+source-graph_match_base,0x20000000+candidate-graph_match_base,*(uint32_t*)(frame+0x1c),*(uint32_t*)(frame+0x28),(uint32_t)(int32_t)*(int8_t*)(frame+0x258),*(uint32_t*)(frame+0x3c),*(uint32_t*)(frame+0x14),0,*(uint32_t*)(frame+0x20)};graph_dispatch_count=0;for(unsigned j=0;j<9;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0x1160+j*4;row[1]=4;row[2]=values[j];}stopped_at=0x6c8dd2;escape_original();}
__attribute__((naked,used)) static void guard_later_carrier_gate(void){__asm__ volatile("cmpl $0,_direct_carrier_active\n je 1f\n cmpl $0,_direct_carrier_scoped\n jne 1f\n cmpb $15,0x258(%esp)\n jne 1f\n movl %esp,%eax\n pushl %esi\n pushl %ebp\n pushl %eax\n call _capture_later_carrier_gate\n 1: fildl 0x20(%esp)\n fcomps 0x14(%esp)\n jmp *_later_carrier_gate_resume");}
__attribute__((used)) static void *direct_carrier_candidate_resume;
__attribute__((used)) static void capture_carrier_later_candidate(unsigned char *frame,uint32_t source,uint32_t candidate){uint32_t offsets[4]={0x1160,0x1164,0x1170,0x1174},values[4]={0x20000000+source-graph_match_base,0x20000000+candidate-graph_match_base,(uint32_t)(int32_t)*(int8_t*)(frame+0x258),*(uint32_t*)(frame+0x3c)};graph_dispatch_count=0;for(unsigned j=0;j<4;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=offsets[j];row[1]=4;row[2]=values[j];}stopped_at=0x6c8964;escape_original();}
__attribute__((naked,used)) static void guard_carrier_later_candidate(void){__asm__ volatile("cmpl $0,_direct_carrier_active\n je 1f\n cmpl $0,_direct_carrier_scoped\n je 2f\n cmpb $17,0x258(%esp)\n je 1f\n 2: movl %esp,%eax\n pushl %esi\n pushl %ebp\n pushl %eax\n call _capture_carrier_later_candidate\n 1: movl 0x2c(%esp),%edx\n cmpb $4,0x8ea9(%edx)\n jmp *_direct_carrier_candidate_resume");}
__attribute__((naked,used)) static void guard_direct_carrier_candidate(void){__asm__ volatile("cmpl $0,_direct_carrier_active\n je 1f\n pushl $0\n pushl $0\n pushl $0\n pushl $0x6c8964\n call _capture_direct_carrier\n 1: movl 0x2c(%esp),%edx\n cmpb $4,0x8ea9(%edx)\n jmp *_direct_carrier_candidate_resume");}
#if defined(LATER_CARRIER_RETURN) && !defined(LATER_CARRIER_COMPLETE)
__attribute__((naked,used)) static void guard_direct_carrier_selected(void){__asm__ volatile("cmpl $0,_direct_carrier_active\n je 1f\n cmpl $0,_direct_carrier_scoped\n je _stop_carrier_selected\n 1: jmp _guard_carrier_selected");}
#elif defined(DIRECT_CARRIER_OUTCOME)
__attribute__((naked,used)) static void guard_direct_carrier_selected(void){__asm__ volatile("jmp _guard_carrier_selected");}
#else
__attribute__((naked,used)) static void guard_direct_carrier_selected(void){__asm__ volatile("cmpl $0,_direct_carrier_active\n je 1f\n movl %eax,_direct_carrier_selected\n pushl %ebp\n pushl %edi\n pushl %esi\n pushl $0x6f0e5d\n call _capture_direct_carrier\n 1: jmp _guard_carrier_selected");}
#endif
__attribute__((naked,used)) static void guard_direct_carrier_score(void){__asm__ volatile("cmpl $0,_direct_carrier_active\n je 1f\n pushl %ebp\n pushl %edi\n pushl %esi\n pushl $0x6f0e2d\n call _capture_direct_carrier\n 1: leal 0x48(%esp),%edx\n leal 0x28(%esp),%eax\n jmp *_direct_carrier_score_resume");}
#endif
#ifdef SCORE_ZERO_PREFIX
__attribute__((used)) static uint32_t graph_score_zero_active;
__attribute__((used)) static void *score_zero_entry_resume,*score_zero_return_resume;
__attribute__((naked,used)) static void enter_score_zero(void){__asm__ volatile("movl $1,_graph_score_zero_active\n movb 39(%esi),%al\n cmpb $1,%al\n jmp *_score_zero_entry_resume");}
__attribute__((naked,used)) static void stop_direct_target(void){__asm__ volatile("movl $0x713a8e,_graph_dispatch_override\n jmp _stop_dispatch_prefix");}
__attribute__((naked,used)) static void stop_score_zero_direct(void){__asm__ volatile("movl $0x71396f,_graph_dispatch_override\n jmp _stop_dispatch_prefix");}
__attribute__((naked,used)) static void stop_score_zero_prefix(void){__asm__ volatile("movl $0x71284b,_graph_dispatch_override\n jmp _stop_dispatch_prefix");}
__attribute__((naked,used)) static void guard_score_zero_return(void){__asm__ volatile("cmpl $0,_graph_score_zero_active\n je 1f\n movl $0x712c91,_graph_dispatch_override\n jmp _stop_dispatch_prefix\n 1: movl 0x19e(%esi),%ecx\n jmp *_score_zero_return_resume");}
#endif
#ifdef SCORE_GATE
__attribute__((naked,used)) static void stop_score_zero(void){__asm__ volatile("movl $0x71272c,_graph_dispatch_override\n jmp _stop_dispatch_prefix");}
#endif
#ifdef LATE_RANDOM
#ifdef STRONG_SKILL
__attribute__((used)) static uint32_t graph_strong_seen;
__attribute__((used)) static void *graph_strong_resume,*graph_strong_start_resume;
__attribute__((naked)) static void enter_strong_skill(void){__asm__ volatile("movl $1,_graph_strong_seen\n movb 0x27(%esi),%cl\n movb 0x102(%esi),%al\n jmp *_graph_strong_start_resume");}
__attribute__((naked,used)) static void guard_strong_end(void){__asm__ volatile("pushfl\n cmpl $0,_graph_strong_seen\n jne 1f\n popfl\n movl 0x19e(%esi),%edi\n jmp *_graph_strong_resume\n 1: popfl\n jmp _stop_dispatch_prefix");}
#endif
#ifdef CARRIER_ROUTE
__attribute__((naked,used)) static void stop_carrier_route(void){__asm__ volatile("movl $0x71353c,_graph_dispatch_override\n jmp _stop_dispatch_prefix");}
#endif
__attribute__((naked,used)) static void stop_late_strong(void){__asm__ volatile("movl $0x712e20,_graph_dispatch_override\n jmp _stop_dispatch_prefix");}
#endif
#ifdef DRIBBLE_ENTRY
__attribute__((used)) static void *dribble_entry_resume,*dribble_random_resume,*dribble_target_resume;
__attribute__((used)) static uint32_t graph_dribble_active;
__attribute__((used)) static uint32_t graph_dribble_values[5];
__attribute__((used)) static void capture_dribble_entry(uint32_t actor,uint32_t *frame){
 graph_dribble_active=frame[0]-(uintptr_t)image+0x400000==0x7139d2;
 if(!graph_dribble_active)return;
 graph_dribble_values[0]=0x20000000+actor-graph_match_base;graph_dribble_values[1]=frame[1]&255;graph_dribble_values[2]=0x7139d2;
#ifndef DRIBBLE_RANDOM
 graph_dispatch_count=3;for(unsigned j=0;j<3;j++){graph_dispatch[j][0]=0x1240+j*4;graph_dispatch[j][1]=4;graph_dispatch[j][2]=graph_dribble_values[j];}stopped_at=0x70ec80;escape_original();
#endif
}
__attribute__((naked,used)) static void guard_dribble_entry(void){__asm__ volatile("pushfl\n pushal\n leal 36(%esp),%eax\n pushl %eax\n pushl %ecx\n call _capture_dribble_entry\n addl $8,%esp\n popal\n popfl\n subl $40,%esp\n pushl %ebx\n pushl %ebp\n jmp *_dribble_entry_resume");}
__attribute__((used)) static void capture_dribble_random(uint32_t bp,uint32_t di){
 graph_dribble_values[3]=bp;graph_dribble_values[4]=di;
#ifdef DRIBBLE_TARGET
 return;
#endif
 graph_dispatch_count=5;for(unsigned j=0;j<5;j++){graph_dispatch[j][0]=0x1240+j*4;graph_dispatch[j][1]=4;graph_dispatch[j][2]=graph_dribble_values[j];}stopped_at=0x70ed5f;escape_original();
}
__attribute__((naked,used)) static void guard_dribble_random(void){__asm__ volatile("cmpl $0,_graph_dribble_active\n je 1f\n pushl %edi\n pushl %ebp\n call _capture_dribble_random\n addl $8,%esp\n 1: leal 44(%esp),%eax\n leal 24(%esp),%ecx\n jmp *_dribble_random_resume");}
#ifdef DRIBBLE_TARGET
__attribute__((used)) static void capture_dribble_target(uint32_t target,unsigned char *frame){
 uint32_t values[6]={target?0x20000000+target-graph_match_base:0,*(uint16_t*)(frame+0x20),frame[0x18],frame[0x2c],frame[0x12],frame[0x13]};
 graph_dispatch_count=11;for(unsigned j=0;j<11;j++){graph_dispatch[j][0]=0x1240+j*4;graph_dispatch[j][1]=4;graph_dispatch[j][2]=j<5?graph_dribble_values[j]:values[j-5];}stopped_at=
#ifdef DRIBBLE_RISK
 0x70eda6;
#else
 0x70ed8c;
#endif
 escape_original();
}
__attribute__((naked,used)) static void guard_dribble_target(void){__asm__ volatile("cmpl $0,_graph_dribble_active\n je 1f\n"
#ifdef DRIBBLE_COMPLETE
 "testl %eax,%eax\n je 1f\n"
#endif
 "movl %esp,%edx\n pushl %edx\n pushl %eax\n call _capture_dribble_target\n 1: movl %eax,%edi\n movl 0x19e(%esi),%ecx\n jmp *_dribble_target_resume");}
#endif
#ifdef DRIBBLE_RISK
__attribute__((used)) static void *dribble_risk_zero,*dribble_risk_resume;
__attribute__((naked,used)) static void guard_dribble_risk(void){__asm__ volatile("cmpl $0,_graph_dribble_active\n je 1f\n testl %edi,%edi\n je 1f\n movl %esp,%edx\n pushl %edx\n pushl %edi\n call _capture_dribble_target\n 1: testl %edi,%edi\n je 2f\n jmp *_dribble_risk_resume\n 2: jmp *_dribble_risk_zero");}
#endif
#endif
#ifdef LATER_BACKWARD_COMPLETE
__attribute__((used)) static void *backward_dispatch_resume;
__attribute__((naked,used)) static void guard_backward_dispatch(void){__asm__ volatile("cmpb $2,%bl\n jne 1f\n movl $0x713769,_graph_dispatch_override\n jmp _stop_dispatch_prefix\n 1: movsbl %bl,%eax\n decl %eax\n cmpl $3,%eax\n jmp *_backward_dispatch_resume");}
#endif
#if defined(DRIBBLE_RESUME) && !defined(DRIBBLE_STRONG)
__attribute__((naked,used)) static void stop_dribble_strong(void){__asm__ volatile("movl $0x712eaf,_graph_dispatch_override\n jmp _stop_dispatch_prefix");}
#endif
#ifdef DRIBBLE_STRONG
__attribute__((used)) static void *dribble_strong_start_resume,*dribble_strong_end_resume;
__attribute__((used)) static uint32_t graph_dribble_strong_active;
__attribute__((naked,used)) static void enter_dribble_strong(void){__asm__ volatile("movl $1,_graph_dribble_strong_active\n flds 0x95(%esi)\n jmp *_dribble_strong_start_resume");}
__attribute__((naked,used)) static void stop_dribble_strong_end(void){__asm__ volatile("cmpl $0,_graph_dribble_strong_active\n je 1f\n movl $0x712efe,_graph_dispatch_override\n jmp _stop_dispatch_prefix\n 1: movl 0x19e(%esi),%ecx\n jmp *_dribble_strong_end_resume");}
#endif
#ifdef DRIBBLE_STRONG_COMPLETE
__attribute__((naked,used)) static void guard_dribble_free_phase4(void){__asm__ volatile("testl %edi,%edi\n jne 1f\n cmpb $4,0x10(%esp)\n jne 1f\n cmpl $0,0x40(%esp)\n jne 1f\n movl %esp,%eax\n pushl %esi\n pushl %eax\n call _capture_later_clear\n 1: movl %esi,%ecx\n call *_later_clear_entry\n jmp *_later_clear_resume");}
#endif
#ifdef FREE_PHASE4_PREFIX
__attribute__((used)) static void capture_free_phase4(unsigned char *frame,uint32_t source){uint32_t values[4]={0x20000000+source-graph_match_base,0,frame[0x10],*(uint32_t*)(frame+0x40)},offsets[4]={0xe64,0xed0,0xe94,0x1224};graph_dispatch_count=4;for(unsigned j=0;j<4;j++){graph_dispatch[j][0]=offsets[j];graph_dispatch[j][1]=4;graph_dispatch[j][2]=values[j];}stopped_at=0x6f9cc9;escape_original();}
__attribute__((used)) static void *free_phase4_entry,*free_phase4_resume;
__attribute__((naked,used)) static void guard_free_phase4(void){__asm__ volatile("testl %edi,%edi\n jne 1f\n cmpb $4,0x10(%esp)\n jne 1f\n cmpl $0,0x40(%esp)\n jne 1f\n movl %esp,%eax\n pushl %esi\n pushl %eax\n call _capture_free_phase4\n 1: movl %esi,%ecx\n call *_free_phase4_entry\n jmp *_free_phase4_resume");}
#endif
#ifdef FREE_PHASE4_COMPLETE
__attribute__((used)) static void *phase255_route_resume;
__attribute__((naked,used)) static void guard_phase255_route(void){__asm__ volatile("pushl %eax\n movl 0x19e(%esi),%eax\n cmpb $255,0x8ea9(%eax)\n popl %eax\n jne 1f\n cmpw $16,0x198(%esi)\n je 1f\n movl $0x71373a,_graph_dispatch_override\n jmp _stop_dispatch_prefix\n 1: movw 0x198(%esi),%dx\n jmp *_phase255_route_resume");}
#endif
#ifdef PARENT_STATE7
__attribute__((used)) static void capture_parent_state7(void){graph_dispatch_count=2;graph_dispatch[0][0]=0xd90;graph_dispatch[0][1]=2;graph_dispatch[0][2]=*(uint16_t*)(uintptr_t)(graph_match_base+0x8ed0);graph_dispatch[1][0]=0xd92;graph_dispatch[1][1]=1;graph_dispatch[1][2]=*(unsigned char*)(uintptr_t)(graph_match_base+0x8eb2);stopped_at=0x6fa482;escape_original();}
#endif
#ifdef PARENT_RETURN
__attribute__((used)) static uint32_t parent_return_targets[7];
__attribute__((naked,used)) static void guard_parent_return(void){__asm__ volatile("pushfl\n cmpl $5,%ecx\n je 1f\n popfl\n jmp *_parent_return_targets(,%ecx,4)\n 1: popfl\n jmp _stop_restart_dispatch");}
#endif
#ifdef PARENT_RETURN
__attribute__((used)) static void *restart7_score_resume;
__attribute__((naked,used)) static void guard_restart7_score(void){__asm__ volatile("pushl %eax\n movl _graph_match_base,%eax\n cmpb $7,0x8eb2(%eax)\n popl %eax\n jne 1f\n pushl $0x6c68d6\n call _capture_restart_story\n 1: movsbl 0x8eb2(%edi),%eax\n jmp *_restart7_score_resume");}
__attribute__((naked,used)) static void stop_restart7_entry(void){__asm__ volatile("pushl $0x6c4820\n call _capture_restart_story");}
#endif
#ifdef RESTART7_PREPARE
__attribute__((used)) static void capture_restart7_selector(uint32_t *frame){graph_dispatch_count=4;graph_dispatch[0][0]=0xd90;graph_dispatch[0][1]=2;graph_dispatch[0][2]=*(uint16_t*)(uintptr_t)(graph_match_base+0x8ed0);for(unsigned j=0;j<3;j++){graph_dispatch[j+1][0]=0x126c+j*4;graph_dispatch[j+1][1]=4;graph_dispatch[j+1][2]=frame[j+1]&255;}stopped_at=0x6c49df;escape_original();}
__attribute__((naked,used)) static void stop_restart7_selector(void){__asm__ volatile("movl %esp,%eax\n pushl %eax\n call _capture_restart7_selector");}
#ifdef RESTART7_MID_LAYOUT
__attribute__((used)) static void *restart7_mid_selector;
__attribute__((naked,used)) static void guard_restart7_mid_selector(void){__asm__ volatile("cmpl $0,_restart7_mid_active\n jne _stop_restart7_selector\n jmp *_restart7_mid_selector");}
#endif

#endif
#ifdef RESTART7_TAKER
__attribute__((used)) static void capture_restart7_taker(uint32_t player){graph_dispatch_count=2;graph_dispatch[0][0]=0xd90;graph_dispatch[0][1]=2;graph_dispatch[0][2]=*(uint16_t*)(uintptr_t)(graph_match_base+0x8ed0);graph_dispatch[1][0]=0xd6c;graph_dispatch[1][1]=4;graph_dispatch[1][2]=player?0x20000000+player-graph_match_base:0;stopped_at=0x6c49e4;escape_original();}
__attribute__((naked,used)) static void stop_restart7_taker(void){__asm__ volatile("pushl %eax\n call _capture_restart7_taker");}
#endif
#ifdef RESTART6_DISPATCH
__attribute__((used)) static void *restart6_dispatch_resume;
__attribute__((used,naked)) static void guard_restart6_dispatch(void){__asm__ volatile("cmpb $6,0x8eb2(%edi)\n jne 1f\n pushl $0x6c68d6\n call _capture_restart_story\n 1: movsbl 0x8eb2(%edi),%eax\n jmp *_restart6_dispatch_resume");}
__attribute__((used)) static void *restart6_selector,*restart6_taker_resume;
__attribute__((used,naked)) static void guard_restart6_selector(void){__asm__ volatile("cmpb $6,0x8eb2(%esi)\n je _stop_restart7_selector\n jmp *_restart6_selector");}
__attribute__((used,naked)) static void guard_restart6_taker(void){__asm__ volatile("cmpb $6,0x8eb2(%esi)\n je _stop_restart7_taker\n movb 0x8ea8(%esi),%dl\n jmp *_restart6_taker_resume");}
#endif
static void stop_dispatch(void){stopped_at=0x7109f0;escape_original();}
static void stop_after_player(void){stopped_at=0x6ba3a9;escape_original();}
#endif
#ifdef REPLAY_GRAPH
static void rng(uint32_t *v);
static uint32_t graph_draws[65536][6],graph_draw_count,graph_completed_calls,graph_requested_calls;
#if defined(RESTART6_RESUME) && !defined(STATE6_CHOICE)
__attribute__((used)) static uint32_t restart6_player_targets[7];
__attribute__((naked,used)) static void guard_restart6_player_dispatch(void){__asm__ volatile(
 "pushfl\n cmpl $32,_graph_completed_calls\n jb 1f\n cmpl $4,%ecx\n jne 1f\n"
 "popfl\n jmp _stop_restart_dispatch\n 1: popfl\n jmp *_restart6_player_targets(,%ecx,4)");}
#endif
#if defined(LATE_STRONG_ENTRY) && !defined(LATE_STRONG_CUBE)
__attribute__((used)) static void *late_strong_entry_resume;
__attribute__((used)) static void capture_late_strong_entry(void){
 graph_dispatch_count=1;
 graph_dispatch[0][0]=0xd90;graph_dispatch[0][1]=2;
 graph_dispatch[0][2]=*(uint16_t*)(uintptr_t)(graph_match_base+0x8ed0);
 stopped_at=0x712eaf;escape_original();
}
__attribute__((naked,used)) static void guard_late_strong_entry(void){__asm__ volatile(
 "pushfl\n cmpl $41,_graph_completed_calls\n jb 1f\n popfl\n call _capture_late_strong_entry\n"
 "1: popfl\n flds 0x95(%esi)\n jmp *_late_strong_entry_resume");}
#endif
#if defined(LATE_STRONG_CUBE) && !defined(RECEIVE_RECOVERY_DRAW)
__attribute__((used)) static void *late_strong_cube_resume;
__attribute__((used)) static void capture_late_strong_cube(unsigned char *frame){
 const uint32_t fields[]={0x14,0x20,0x30};
 graph_dispatch_count=3;
 for(unsigned j=0;j<3;j++){graph_dispatch[j][0]=fields[j];graph_dispatch[j][1]=4;graph_dispatch[j][2]=get32(frame+fields[j]);}
 stopped_at=0x712efe;escape_original();
}
__attribute__((naked,used)) static void guard_late_strong_cube(void){__asm__ volatile(
 "pushfl\n cmpl $41,_graph_completed_calls\n jb 1f\n popfl\n pushl %esp\n call _capture_late_strong_cube\n"
 "1: popfl\n movl 0x19e(%esi),%ecx\n jmp *_late_strong_cube_resume");}
#endif
#if defined(RECEIVE_RECOVERY_DRAW) && !defined(LOOSE_OPPONENT_MESSAGE)
__attribute__((used)) static void *receive_recovery_draw_resume;
__attribute__((used)) static void capture_receive_recovery_draw(void){
 graph_dispatch_count=1;
 graph_dispatch[0][0]=0xd90;graph_dispatch[0][1]=2;
 graph_dispatch[0][2]=*(uint16_t*)(uintptr_t)(graph_match_base+0x8ed0);
 stopped_at=0x6f9d13;escape_original();
}
__attribute__((naked,used)) static void guard_receive_recovery_draw(void){__asm__ volatile(
 "pushfl\n cmpl $41,_graph_completed_calls\n jb 1f\n popfl\n call _capture_receive_recovery_draw\n"
 "1: popfl\n movswl 0x31(%esi),%edx\n pushl %edx\n jmp *_receive_recovery_draw_resume");}
#endif
static int graph_bounded(int bound){
 if(graph_draw_count>=65536)die("draw capacity");uint32_t *row=graph_draws[graph_draw_count++];
 row[0]=(uint32_t)((uintptr_t)__builtin_return_address(0)-(uintptr_t)image+0x400000-5);rng(row+1);row[4]=(uint32_t)bound;
 unsigned short cw;__asm__ volatile("fnstcw %0":"=m"(cw));row[5]=cw;
 typedef int(__attribute__((cdecl))*Fn)(int);return ((Fn)at(0x90cfc0))(bound);
}
#endif

static void load(const char *path){
 FILE*f=fopen(path,"rb");if(!f)die("EXE open");fseek(f,0,SEEK_END);long n=ftell(f);rewind(f);
 unsigned char *b=malloc(n);if(!b||fread(b,1,n,f)!=(size_t)n)die("EXE read");fclose(f);
 IMAGE_DOS_HEADER*d=(void*)b;IMAGE_NT_HEADERS32*t=(void*)(b+d->e_lfanew);
 if(d->e_magic!=IMAGE_DOS_SIGNATURE||t->Signature!=IMAGE_NT_SIGNATURE||t->OptionalHeader.ImageBase!=0x400000)die("PE identity");
 image=VirtualAlloc(NULL,t->OptionalHeader.SizeOfImage,MEM_RESERVE|MEM_COMMIT,PAGE_EXECUTE_READWRITE);
 if(!image)die("private image allocation");
 memcpy(image,b,t->OptionalHeader.SizeOfHeaders);IMAGE_SECTION_HEADER*s=IMAGE_FIRST_SECTION(t);
 for(unsigned j=0;j<t->FileHeader.NumberOfSections;j++){
  if((uint64_t)s[j].PointerToRawData+s[j].SizeOfRawData>(uint64_t)n||(uint64_t)s[j].VirtualAddress+s[j].SizeOfRawData>t->OptionalHeader.SizeOfImage)die("section bounds");
  memcpy(image+s[j].VirtualAddress,b+s[j].PointerToRawData,s[j].SizeOfRawData);
 }
 DWORD image_size=t->OptionalHeader.SizeOfImage;free(b);
 const uint32_t refs[][2]={
#include "loop_prefix_relocations.inc"
};
 for(unsigned j=0;j<sizeof(refs)/sizeof(*refs);j++){unsigned char *p=at(refs[j][0]);if(get32(p)!=refs[j][1])die("relocation fingerprint");put32(p,(uint32_t)(uintptr_t)at(refs[j][1]));}
 const uint32_t protected[][2]={
#include "loop_protected_immediates.inc"
 {0,0}};
 for(unsigned j=0;protected[j][0];j++)if(get32(at(protected[j][0]))!=protected[j][1])die("logical immediate was relocated");
#ifdef REACTION_PREFIX
 unsigned char *p=at(0x714d40);const unsigned char expected[]={0x55,0x8b,0xec,0x83,0xe4,0xf8};
#elif defined(CANDIDATE_ENTRY)
 unsigned char *p=at(0x6bc030);const unsigned char expected[]={0x83,0xec,0x54,0x53,0x55};
#elif defined(LINKS_PREP)
 unsigned char *p=at(0x7103e0);const unsigned char expected[]={0x83,0xec,0x14,0x53,0x56};
#elif defined(NEAREST_PREP)
 unsigned char *p=at(0x5b57c0);const unsigned char expected[]={0x0f,0xbe,0x44,0x24,0x04};
#elif defined(QUEUE_PREP)
 unsigned char *p=at(0x6c30e0);const unsigned char expected[]={0x51,0x0f,0xbe,0x54,0x24,0x08};
#elif defined(FULL_CONDITION)
 unsigned char *p=at(0x6c3aa0);const unsigned char expected[]={0x53,0x56,0x57,0x8b,0xf9};
#else
 unsigned char *p=at(0x6f4c62);const unsigned char expected[]={0x8b,0x8e,0x9e,0x01,0x00,0x00};
#endif
 if(memcmp(p,expected,sizeof(expected)))die("stop instruction fingerprint");
#ifdef SELECTED_PREFIX
 (void)stop_condition;
#ifdef SELECTED_COMPLETE
 (void)stop_selected_prefix;
#else
 p=at(0x7153cf);if(memcmp(p,"\x8b\xbe\xaa\x01\x00\x00",6))die("selected prefix fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_selected_prefix-(uint32_t)(uintptr_t)(p+5));
#endif
#else
 p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_condition-(uint32_t)(uintptr_t)(p+5));
#endif
#ifdef REACTION_PREFIX
#ifdef POSITION_ENTRY
 const uint32_t stops[]={0x6bce80,0x7109f0,0x6ba3a9};
 const unsigned char fingerprints[][7]={{0x83,0xec,0x2c,0x55,0x8b,0x6c},{0x6a,0xff,0x68,0x6b,0xd4,0x95,0x00},{0x8b,0x4d,0x00,0x66,0x8b,0x81}};
#else
 const uint32_t stops[]={0x713fc0,0x7109f0,0x6ba3a9};
 const unsigned char fingerprints[][7]={{0x81,0xec,0x24,0x02,0x00,0x00},{0x6a,0xff,0x68,0x6b,0xd4,0x95,0x00},{0x8b,0x4d,0x00,0x66,0x8b,0x81}};
#endif
 void(*functions[])(void)={stop_position,stop_dispatch,stop_after_player};
 for(unsigned j=0;j<3;j++){
#ifdef POSITION_NEIGHBOR
 if(j==0)continue;
#endif
#ifdef QUEUE_RUN
 if(j==2)continue;
#endif
#ifdef DISPATCH_PREFIX
 if(j==1)continue;
#endif
 p=at(stops[j]);if(memcmp(p,fingerprints[j],j==1?7:6))die("reaction stop fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)functions[j]-(uint32_t)(uintptr_t)(p+5));}
#ifdef DISPATCH_PREFIX
 (void)stop_dispatch;
#ifdef RECEIVE_MESSAGE
 unsigned char *message_call=at(0x6f914d);if(memcmp(message_call,"\xE8\x1E\xDE\xFD\xFF",5))die("receiver commentary caller fingerprint");put32(message_call+1,(uint32_t)(uintptr_t)enter_commentary-(uint32_t)(uintptr_t)(message_call+5));
#endif
#ifdef ACTION_SCAN
 graph_ball_entry=at(0x6ccb60);unsigned char *bc=at(0x6ffdb8);if(memcmp(bc,"\xe8\xa3\xcd\xfc\xff",5))die("ball caller fingerprint");put32(bc+1,(uint32_t)(uintptr_t)enter_ball_scan-(uint32_t)(uintptr_t)(bc+5));
#endif
#ifdef RECEIVE_DIRECTION
#ifdef RECEIVE_DIRECTION_POWER
#ifdef RECEIVE_DIRECTION_COMPLETE
 receive_direction_active_resume=at(0x6e9975);unsigned char *active=at(0x6e996e);if(memcmp(active,"\x8a\x4f\x27\x8b\x6c\x24\x2c",7))die("direction active fingerprint");active[0]=0xe9;put32(active+1,(uint32_t)(uintptr_t)enter_receive_direction_active-(uint32_t)(uintptr_t)(active+5));
#ifndef RECEIVE_DIRECTION_RETURN
 active=at(0x6cfc8e);if(memcmp(active,"\xc2\x1c\x00\x90\x90",5))die("direction return fingerprint");active[0]=0xe9;put32(active+1,(uint32_t)(uintptr_t)guard_receive_direction_complete-(uint32_t)(uintptr_t)(active+5));
#endif
#else
 unsigned char *active=at(0x6e9b8a);if(memcmp(active,"\x8b\x44\x24\x14\x8b\x00",6))die("direction context fingerprint");active[0]=0xe9;put32(active+1,(uint32_t)(uintptr_t)stop_receive_direction_power-(uint32_t)(uintptr_t)(active+5));
#endif
#else
 unsigned char *active=at(0x6e996e);if(memcmp(active,"\x8a\x4f\x27\x8b\x6c\x24\x2c",7))die("direction active fingerprint");active[0]=0xe9;put32(active+1,(uint32_t)(uintptr_t)stop_receive_direction_active-(uint32_t)(uintptr_t)(active+5));
#endif
#endif
#ifdef STRONG_SKILL
 graph_strong_resume=at(0x7130af);graph_strong_start_resume=at(0x712e29);unsigned char *strong=at(0x712e20);if(memcmp(strong,"\x8a\x4e\x27\x8a\x86\x02\x01\x00\x00",9))die("strong entry fingerprint");strong[0]=0xe9;put32(strong+1,(uint32_t)(uintptr_t)enter_strong_skill-(uint32_t)(uintptr_t)(strong+5));
#if defined(RECEIVE_LOW) && !defined(RECEIVE_LOW_COMPLETE)
 receive_low_choice_resume=at(0x6f6e9b);p=at(0x6f6e96);if(memcmp(p,"\x8a\x46\x27\x3c\x01",5))die("low-angle choice fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_receive_low_choice-(uint32_t)(uintptr_t)(p+5));
#endif
 receive_low_resume=at(0x6f6db2);unsigned char *low=at(0x6f6dac);if(memcmp(low,"\x8b\x86\x9e\x01\x00\x00",6))die("low reception fingerprint");low[0]=0xe9;put32(low+1,(uint32_t)(uintptr_t)guard_receive_low-(uint32_t)(uintptr_t)(low+5));
 p=at(0x7130a9);if(memcmp(p,"\x8b\xbe\x9e\x01\x00\x00",6))die("strong-skill fingerprint");
#elif defined(RECEIVE_COMPLETE)
 receive_low_resume=at(0x6f6db2);
 p=at(0x6f6dac);if(memcmp(p,"\x8b\x86\x9e\x01\x00\x00",6))die("receive-complete fingerprint");
#elif defined(RECEIVE_RETURN)
 p=at(0x6f9dad);if(memcmp(p,"\x5f\x5e\x5d\x5b\x83\xc4\x3c",7))die("receive-return fingerprint");
#elif defined(RECEIVE_MESSAGE)
 p=at(0x6f9152);if(memcmp(p,"\x8b\xcf\xe8\xd7\x74\xff\xff",7))die("receive-message fingerprint");
#elif defined(RECEIVE_OWNER)
 p=at(0x6f8dd1);if(memcmp(p,"\x0f\xbe\x44\x24\x1c",5))die("receive-owner fingerprint");
#elif defined(RECEIVE_DIRECTION)
 p=at(0x6f7974);if(memcmp(p,"\x8b\x8e\x9e\x01\x00\x00",6))die("receive-direction fingerprint");
#elif defined(RECEIVE_RISK)
 p=at(0x6f7303);if(memcmp(p,"\x8b\x86\x9e\x01\x00\x00",6))die("receive-risk fingerprint");
#elif defined(RECEIVE_SELECTED)
 p=at(0x6f72e6);if(memcmp(p,"\x66\x0f\xbe\x4c\x24\x1c",6))die("receive-selected fingerprint");
#elif defined(RECEIVE_ADMISSION)
 receive_selector_return=at(0x6f72e6);receive_common_resume=at(0x6c8cd4);receive_common_skip=at(0x6c949b);
 p=at(0x6c8ccc);if(memcmp(p,"\x85\xed\x0f\x84\xc7\x07\x00\x00",8))die("receive-admission fingerprint");
#elif defined(RECEIVE_EVENT)
 p=at(0x6f724e);if(memcmp(p,"\x84\xc0\x88\x44\x24\x20",6))die("receive-event fingerprint");
#elif defined(RECEIVE_SCORE)
 p=at(0x6f7237);if(memcmp(p,"\x8d\x44\x24\x14\x8d\x4c\x24",7))die("receive-score fingerprint");
#elif defined(RECEIVE_CHOICE)
 p=at(0x6f71e8);if(memcmp(p,"\x0f\xbf\xd0\x52",4))die("receive-choice fingerprint");
#elif defined(RECEIVE_PREFIX)
 p=at(0x6f6e96);if(memcmp(p,"\x8a\x46\x27\x3c\x01",5))die("receive-prefix fingerprint");
#elif defined(ROOT_ARRIVAL)
 p=at(0x6f6c00);if(memcmp(p,"\x83\xec\x3c\x53\x55\x56",6))die("root-arrival fingerprint");
#elif defined(ROOT_POST)
 p=at(0x6ba431);if(memcmp(p,"\xfe\xc8\x88\x86\xc5\x01\x00\x00",8))die("root-post fingerprint");
#elif defined(DISPATCH_RETURN)
 p=at(0x713bde);if(memcmp(p,"\x8b\x8c\x24\xac\x02\x00\x00",7))die("dispatch-return fingerprint");
#elif defined(ACTION_PARENT)
 p=at(0x7137df);if(memcmp(p,"\xe9\xe1\x04\x00\x00",5))die("action-parent fingerprint");
#elif defined(ACTION_RETURN)
 p=at(0x6fa28c);if(memcmp(p,"\x84\xc0\x0f\x84\x40\x01\x00\x00",8))die("action-return fingerprint");
#elif defined(ACTION_PENDING)
 p=at(0x6fffd4);if(memcmp(p,"\x8b\x8e\x9e\x01\x00\x00",6))die("action-pending fingerprint");
#elif defined(ACTION_SCAN_RETURN)
 p=at(0x6ffdbd);if(memcmp(p,"\x84\xc0\x74\x76",4))die("action-scan-return fingerprint");
#elif defined(ACTION_SCAN)
 p=at(0x6f5c30);if(memcmp(p,"\x81\xec\x18\x02\x00\x00",6))die("action-scan fingerprint");
#elif defined(ACTION_BALL)
 p=at(0x6ffd85);if(memcmp(p,"\xb8\x9c\xff\xff\xff",5))die("action-ball fingerprint");
#elif defined(ACTION_QUEUE)
 p=at(0x6ffabc);if(memcmp(p,"\x8b\x44\x24\x54\x66\x3d\xff\xff",8))die("action-queue fingerprint");
#elif defined(ACTION_MESSAGE)
 p=at(0x6ffab7);if(memcmp(p,"\xe8\xb4\x74\xfd\xff",5))die("action-message fingerprint");
#elif defined(ACTION_CLASSIFY)
 p=at(0x6fd647);if(memcmp(p,"\x0f\xbe\x94\x24\x88\x02\x00\x00",8))die("action-classify fingerprint");
#elif defined(SPECIAL_GATE)
 p=at(0x6fd2a6);if(memcmp(p,"\x8a\x84\x24\x88\x02\x00\x00",7))die("special-gate fingerprint");
#elif defined(ACTION_COST)
 p=at(0x6fce73);if(memcmp(p,"\x66\x8b\x86\x98\x01\x00\x00",7))die("action-cost fingerprint");
#elif defined(ACTION_CORRECTION)
 p=at(0x6fcc27);if(memcmp(p,"\x0f\x8d\x74\x01\x00\x00",6))die("action-correction fingerprint");
#elif defined(ACTION_EFFECTS)
 p=at(0x6fcb11);if(memcmp(p,"\x8b\x86\x9e\x01\x00\x00",6))die("action-effects fingerprint");
#elif defined(RISK_RETURN)
 p=at(0x6fb517);if(memcmp(p,"\x85\xed\x0f\x84\x6c\x14\x00\x00",8))die("risk-return fingerprint");
#elif defined(ACTION_RISK)
 p=at(0x6cffbe);if(memcmp(p,"\x8b\x5c\x24\x34\x85\xdb",6))die("action-risk fingerprint");
#elif defined(SELECTOR_RETURN)
 p=at(0x6fb4f9);if(memcmp(p,"\x8b\xe8\xeb\x02\x33\xed",6))die("selector-return fingerprint");
#elif defined(SELECTOR_GATE)
 p=at(0x6c913a);if(memcmp(p,"\xdb\x44\x24\x14\xdc\x5c\x24\x20",8))die("selector-gate fingerprint");
#elif defined(SELECTOR_FACTOR)
 p=at(0x6c8b3c);if(memcmp(p,"\x0f\xbe\x84\x24\x58\x02\x00\x00",8))die("selector-factor fingerprint");
#elif defined(SELECTOR_INIT)
 p=at(0x6c8924);if(memcmp(p,"\x8a\x44\x1f\x58\x84\xc0",6))die("selector-init fingerprint");
#elif defined(ACCEPT_RANK)
 p=at(0x6fb4d2);if(memcmp(p,"\x8d\x54\x24\x58\x6a\x00",6))die("accept-rank fingerprint");
#elif defined(ACCEPT_SCORE)
 p=at(0x6faf21);if(memcmp(p,"\x8d\x45\xfa\x83\xf8\x58",6))die("accept-score fingerprint");
#elif defined(ACCEPT_PREFIX)
 p=at(0x6fadd2);if(memcmp(p,"\xd9\x86\xc5\x00\x00\x00",6))die("accept-prefix fingerprint");
#elif defined(ACTION_BUSY)
 p=at(0x6fad40);if(memcmp(p,"\x81\xec\x6c\x02\x00\x00",6))die("action-busy fingerprint");
#elif defined(ACTION_CALL)
 p=at(0x7137da);if(memcmp(p,"\xe8\x71\x6a\xfe\xff",5))die("action-call fingerprint");
#elif defined(ACTION_ROUTE)
 p=at(0x7137b1);if(memcmp(p,"\x8b\x94\x24\x98\x00\x00\x00",7))die("action-route fingerprint");
#elif defined(PICK_STEP)
 p=at(0x71345c);if(memcmp(p,"\x66\x8b\x86\x98\x01\x00\x00",7))die("pick-step fingerprint");
#elif defined(RANK_STEP)
 p=at(0x713333);if(memcmp(p,"\x0f\xbe\x96\x06\x01\x00\x00",7))die("rank-step fingerprint");
#elif defined(LATE_RANDOM)
 p=at(0x7130a9);if(memcmp(p,"\x8b\xbe\x9e\x01\x00\x00",6))die("late-random fingerprint");
#elif defined(FINAL_MARGIN)
 p=at(0x712dda);if(memcmp(p,"\xdf\xe0\xf6\xc4\x01",5))die("final-margin fingerprint");
#elif defined(DIRECTION_SCORE)
 p=at(0x712d28);if(memcmp(p,"\xd9\x44\x24\x18\xdc\x1d",6))die("direction-score fingerprint");
#elif defined(SCORE_FLAGS)
 p=at(0x712c91);if(memcmp(p,"\x8b\x8e\x9e\x01\x00\x00",6))die("score-flags fingerprint");
#elif defined(SCORE_GATE)
 p=at(0x71294b);if(memcmp(p,"\x80\xbc\x24\xbc\x02\x00\x00\x04",8))die("score-gate fingerprint");
#elif defined(RANDOM_SCORE)
 p=at(0x7126ee);if(memcmp(p,"\xd9\x86\xe1\x00\x00\x00",6))die("random-score fingerprint");
#elif defined(NEIGHBOR_RESOLVE)
 p=at(0x712559);if(memcmp(p,"\x8a\x56\x27\x8a\x86\x02",6))die("neighbor-resolve fingerprint");
#elif defined(NEIGHBOR_STEP)
 p=at(0x7122cb);if(memcmp(p,"\x0f\x84\x1f\x01\x00\x00",6))die("neighbor step fingerprint");
#elif defined(NEIGHBOR_ENTRY)
 p=at(0x712292);if(memcmp(p,"\x8a\x54\x24\x68\x8a\x44",6))die("neighbor entry fingerprint");
#elif defined(LANE_STEP)
 p=at(0x71217d);if(memcmp(p,"\x8b\x8e\x9e\x01\x00\x00",6))die("lane step fingerprint");
#elif defined(POST_KEEPER)
 p=at(0x711f38);if(memcmp(p,"\x8a\x86\x03\x01\x00\x00",6))die("post keeper fingerprint");
#elif defined(KEEPER_STEP)
 p=at(0x711d32);if(memcmp(p,"\x8b\xbe\x9e\x01\x00\x00",6))die("keeper step fingerprint");
#elif defined(NORMAL_STEP)
 p=at(0x711b1a);if(memcmp(p,"\x85\xed\x0f\x84\x10\x02",6))die("normal step fingerprint");
#elif defined(LATE_STEP)
 p=at(0x711a87);if(memcmp(p,"\xd9\x44\x24\x18\xdc\x1d",6))die("late step fingerprint");
#elif defined(DISTANCE_STEP)
 p=at(0x7118ea);if(memcmp(p,"\x8a\x44\x24\x68\x84\xc0",6))die("distance step fingerprint");
#elif defined(SCORE_MARGIN)
 p=at(0x711761);if(memcmp(p,"\x8b\x8e\x9e\x01\x00\x00",6))die("score margin fingerprint");
#elif defined(ACTION_SCORE)
 p=at(0x7116a7);if(memcmp(p,"\x0f\xbe\x56\x27\x8b\x8e",6))die("action score fingerprint");
#elif defined(TACTIC_STEP)
 p=at(0x711442);if(memcmp(p,"\x8b\x86\x9e\x01\x00\x00",6))die("tactic step fingerprint");
#elif defined(CHOICE_STEP)
 p=at(0x711370);if(memcmp(p,"\x0f\x84\xcc\x00\x00\x00",6))die("choice step fingerprint");
#elif defined(PRESSURE_STEP)
 p=at(0x7111f9);if(memcmp(p,"\x8a\x46\x27\x3c\x01",5))die("pressure step fingerprint");
#else
 p=at(0x7110bb);if(memcmp(p,"\x8d\x4c\x24\x6e\x8b",5))die("dispatcher prefix fingerprint");
#endif
#ifndef STRONG_COMPLETE
 p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)
#if defined(STRONG_SKILL)
 guard_strong_end
#elif defined(RECEIVE_COMPLETE)
 guard_receive_low
#elif defined(RECEIVE_ADMISSION) && !defined(RECEIVE_SELECTED)
 guard_receive_admission
#elif defined(ACTION_RETURN)
 stop_accept_return
#elif defined(ACTION_SCAN_RETURN)
 stop_action
#elif defined(ACTION_SCAN)
 stop_ball_scan
#elif defined(ACTION_RISK) && !defined(RISK_RETURN)
 stop_action_risk
#elif defined(ACTION_CALL)
 stop_action
#else
 stop_dispatch_prefix
#endif
 -(uint32_t)(uintptr_t)(p+5));
#endif
#ifdef SPECIAL_GATE
#ifdef RARE_COMPLETE
 unsigned char *rare_call=at(0x6fd2a1);if(memcmp(rare_call,"\xe8\xca\x9c\xfd\xff",5))die("rare commentary fingerprint");put32(rare_call+1,(uint32_t)(uintptr_t)
#ifdef SELECTION_MESSAGE
 enter_selection_rare_message
#else
 stop_commentary
#endif
 -(uint32_t)(uintptr_t)(rare_call+5));
#else
 unsigned char *rare=at(0x6fcf2c);if(memcmp(rare,"\x8a\x46\x27\x84\xc0",5))die("special rare fingerprint");rare[0]=0xe9;put32(rare+1,(uint32_t)(uintptr_t)stop_special_rare-(uint32_t)(uintptr_t)(rare+5));
#endif
#endif
#ifdef ACTION_RISK
 graph_risk_entry=at(0x6cfe10);graph_risk_resume=at(0x6cffc4);
#ifdef RISK_RETURN
 graph_risk_observe=!getenv("CM_LOOP_RISK_OBSERVER")||strcmp(getenv("CM_LOOP_RISK_OBSERVER"),"0");
 unsigned char *risk_observe=at(0x6cffbe);if(memcmp(risk_observe,"\x8b\x5c\x24\x34\x85\xdb",6))die("risk observation fingerprint");risk_observe[0]=0xe9;put32(risk_observe+1,(uint32_t)(uintptr_t)observe_action_risk-(uint32_t)(uintptr_t)(risk_observe+5));
#endif
 unsigned char *risk_call=at(0x6fb512);if(risk_call[0]!=0xe8||(uint32_t)(0x6fb517+get32(risk_call+1))!=0x6cfe10)die("action risk caller fingerprint");
 put32(risk_call+1,(uint32_t)(uintptr_t)enter_action_risk-(uint32_t)(uintptr_t)(risk_call+5));
#endif
#if defined(LATE_RANDOM) && !defined(STRONG_SKILL)
 p=at(0x712e20);if(memcmp(p,"\x8a\x4e\x27\x8a\x86",5))die("late strong fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_late_strong-(uint32_t)(uintptr_t)(p+5));
#endif

#ifdef SCORE_GATE
#ifdef SCORE_ZERO_PREFIX
 score_zero_entry_resume=at(0x712731);p=at(0x71272c);if(memcmp(p,"\x8a\x46\x27\x3c\x01",5))die("score zero entry fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)enter_score_zero-(uint32_t)(uintptr_t)(p+5));
#ifndef SCORE_ZERO_RETURN
 p=at(0x71284b);if(memcmp(p,"\xd9\x44\x24\x18\xdc",5))die("score zero prefix fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_score_zero_prefix-(uint32_t)(uintptr_t)(p+5));
#elif defined(DIRECT_CARRIER_PREFIX)
 direct_carrier_entry=at(0x6f09f0);p=at(0x713b82);if(memcmp(p,"\xe8\x69\xce\xfd\xff",5))die("direct carrier call fingerprint");put32(p+1,(uint32_t)(uintptr_t)enter_direct_carrier-(uint32_t)(uintptr_t)(p+5));
#ifdef DIRECT_CARRIER_SELECT
#if defined(LATER_CARRIER_RETURN)
 /* Let the complete selector execute; stop at its qualified return. */
#elif defined(LATER_CARRIER_GATE)
 later_carrier_gate_resume=at(0x6c8dda);p=at(0x6c8dd2);if(memcmp(p,"\xdb\x44\x24\x20\xd8\x5c\x24\x14",8))die("later carrier gate fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_later_carrier_gate-(uint32_t)(uintptr_t)(p+5));memset(p+5,0x90,3);
#elif defined(LATER_CARRIER_FACTOR)
 direct_carrier_factor_resume=at(0x6c8b44);p=at(0x6c8b3c);if(memcmp(p,"\x0f\xbe\x84\x24\x58\x02\x00\x00",8))die("later carrier factor fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_later_carrier_factor-(uint32_t)(uintptr_t)(p+5));memset(p+5,0x90,3);
#elif defined(DIRECT_CARRIER_SUPPRESS)
 direct_carrier_candidate_resume=at(0x6c896f);p=at(0x6c8964);if(memcmp(p,"\x8b\x54\x24\x2c\x80\xba\xa9\x8e\x00\x00\x04",11))die("later carrier candidate fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_carrier_later_candidate-(uint32_t)(uintptr_t)(p+5));memset(p+5,0x90,6);
#elif defined(DIRECT_CARRIER_GATE)
#ifndef DIRECT_CARRIER_RETURN
 direct_carrier_gate_resume=at(0x6c8f12);p=at(0x6c8f0a);if(memcmp(p,"\xdb\x44\x24\x14\xdc\x5c\x24\x20",8))die("direct carrier gate fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_direct_carrier_gate-(uint32_t)(uintptr_t)(p+5));memset(p+5,0x90,3);
#endif
#elif defined(DIRECT_CARRIER_FACTOR)
 direct_carrier_factor_resume=at(0x6c8b44);p=at(0x6c8b3c);if(memcmp(p,"\x0f\xbe\x84\x24\x58\x02\x00\x00",8))die("direct carrier factor fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_direct_carrier_factor-(uint32_t)(uintptr_t)(p+5));memset(p+5,0x90,3);
#else
 direct_carrier_candidate_resume=at(0x6c896f);p=at(0x6c8964);if(memcmp(p,"\x8b\x54\x24\x2c\x80\xba\xa9\x8e\x00\x00\x04",11))die("direct carrier candidate fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_direct_carrier_candidate-(uint32_t)(uintptr_t)(p+5));memset(p+5,0x90,6);
#endif
#ifdef DIRECT_CARRIER_COMPLETE
#ifndef DIRECT_CARRIER_SUPPRESS
 direct_carrier_root_scale=at(0x968960);direct_carrier_root17_resume=at(0x6ba3c2);p=at(0x6ba3b9);if(memcmp(p,"\xd9\x41\x71\xd8\x0d",5)||get32(p+5)!=(uint32_t)(uintptr_t)at(0x968960))die("direct root17 fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_direct_carrier_root17-(uint32_t)(uintptr_t)(p+5));memset(p+5,0x90,4);
 direct_carrier_root18_resume=at(0x6ba3ee);p=at(0x6ba3e2);if(memcmp(p,"\xd9\x81\xc1\x00\x00\x00\xd8\x0d",8)||get32(p+8)!=(uint32_t)(uintptr_t)at(0x968960))die("direct root18 fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_direct_carrier_root18-(uint32_t)(uintptr_t)(p+5));memset(p+5,0x90,7);
#endif
 p=at(0x6f329c);if(memcmp(p,"\xe8\xcf\x3c\xfe\xff",5))die("direct carrier commentary fingerprint");put32(p+1,(uint32_t)(uintptr_t)enter_commentary-(uint32_t)(uintptr_t)(p+5));
#endif
#if defined(LATER_CARRIER_COMPLETE)
#if defined(LATER_SELECTION_PHASE4_COMPLETE) && !defined(LATER_CLEAR_RECOVERY)
 later_clear_entry=at(0x6f0630);later_clear_resume=at(0x6f97a2);p=at(0x6f979b);if(memcmp(p,"\x8b\xce\xe8\x8e\x6e\xff\xff",7))die("later clear recovery fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_later_clear-(uint32_t)(uintptr_t)(p+5));p[5]=0x90;p[6]=0x90;
#endif
#ifdef LATER_CLEAR_COMPLETE
 p=at(0x6f9aed);if(memcmp(p,"\xe8\x7e\xd4\xfd\xff",5))die("later clear message fingerprint");put32(p+1,(uint32_t)(uintptr_t)enter_commentary-(uint32_t)(uintptr_t)(p+5));
#endif
#ifdef LATER_RECEIVE_SOURCE_COMPLETE
 p=at(0x6f9934);if(memcmp(p,"\xe8\x37\xd6\xfd\xff",5))die("source win commentary fingerprint");put32(p+1,(uint32_t)(uintptr_t)enter_commentary-(uint32_t)(uintptr_t)(p+5));
#endif
#ifdef LATER_RECEIVE_SECOND_ENTRY
 later_second_entry=at(0x6cfc60);p=at(0x6f7ac7);if(memcmp(p,"\xe8\x94\x81\xfd\xff",5))die("later second call fingerprint");put32(p+1,(uint32_t)(uintptr_t)enter_later_second-(uint32_t)(uintptr_t)(p+5));
#if defined(LATER_RECEIVE_SECOND_RETURN) && !defined(LATER_RECEIVE_SOURCE_WIN)
 later_second_return_resume=at(0x6f7ad2);p=at(0x6f7acc);if(memcmp(p,"\x8b\x8e\x9e\x01\x00\x00",6))die("later second return fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_later_second_return-(uint32_t)(uintptr_t)(p+5));p[5]=0x90;
#endif
#elif defined(LATER_RECEIVE_BOX)
 later_receive_stop=0x6f7aad;later_receive_second_resume=at(0x6f7ab5);p=at(0x6f7aad);if(memcmp(p,"\x8d\x54\x24\x18\x8d\x44\x24\x14",8))die("later receive second fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_later_receive_second-(uint32_t)(uintptr_t)(p+5));memset(p+5,0x90,3);
#else
 later_receive_stop=0x6f79cf;later_receive_box_resume=at(0x6f79d4);p=at(0x6f79cf);if(memcmp(p,"\x8b\x44\x24\x1c\x50",5))die("later receive box fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_later_receive_box-(uint32_t)(uintptr_t)(p+5));
#endif
#endif
 direct_carrier_select_resume=at(0x6f0e63);direct_carrier_empty_resume=at(0x6f0e7a);p=at(0x6f0e5d);if(memcmp(p,"\x8b\xf8\x85\xff\x74\x17",6))die("direct carrier selection fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_direct_carrier_selected-(uint32_t)(uintptr_t)(p+5));p[5]=0x90;
#elif defined(DIRECT_CARRIER_SCORE)
 direct_carrier_score_resume=at(0x6f0e35);p=at(0x6f0e2d);if(memcmp(p,"\x8d\x54\x24\x48\x8d\x44\x24\x28",8))die("direct carrier score fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_direct_carrier_score-(uint32_t)(uintptr_t)(p+5));memset(p+5,0x90,3);
#else
 direct_carrier_ftol=at(0x945640);direct_carrier_prefix_resume=at(0x6f0cd7);p=at(0x6f0ccf);if(memcmp(p,"\xd9\x46\x4d\xe8\x69\x49\x25\x00",8))die("direct carrier prefix fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_direct_carrier_prefix-(uint32_t)(uintptr_t)(p+5));memset(p+5,0x90,3);
#endif
#elif defined(DIRECT_TARGET)
 p=at(0x713a8e);if(memcmp(p,"\x8b\x86\x9e\x01\x00\x00",6))die("direct target return fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_direct_target-(uint32_t)(uintptr_t)(p+5));
#elif defined(SCORE_ZERO_COMPLETE)
 p=at(0x71396f);if(memcmp(p,"\x8a\x4c\x24\x1f\x8a",5))die("score zero direct route fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_score_zero_direct-(uint32_t)(uintptr_t)(p+5));
#else
 score_zero_return_resume=at(0x712c97);p=at(0x712c91);if(memcmp(p,"\x8b\x8e\x9e\x01\x00\x00",6))die("score zero return fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_score_zero_return-(uint32_t)(uintptr_t)(p+5));
#endif
#else
 p=at(0x71272c);if(memcmp(p,"\x8a\x46\x27\x3c\x01",5))die("score zero fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_score_zero-(uint32_t)(uintptr_t)(p+5));
#endif
#endif

#ifdef NEIGHBOR_STEP
 if(graph_neighbor_observe){
 p=at(0x7122c0);if(memcmp(p,"\xE8\xBB\xAB\xFA\xFF",5))die("neighbor call fingerprint");put32(p+1,(uint32_t)(uintptr_t)call_move_neighbor-(uint32_t)(uintptr_t)(p+5));
 p=at(0x6bd536);if(memcmp(p,"\xD8\x54\x24\x34\xDF\xE0",6))die("neighbor score fingerprint");p[0]=0xe8;put32(p+1,(uint32_t)(uintptr_t)observe_neighbor_score-(uint32_t)(uintptr_t)(p+5));p[5]=0x90;
 }
#endif

#if defined(POST_KEEPER) && !defined(SELECTION_TARGET)
 p=at(0x6fa490);if(memcmp(p,"\x83\xec\x14\x53\x55",5))die("selection entry fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_selection-(uint32_t)(uintptr_t)(p+5));
#endif
#endif
#ifdef POSITION_ENTRY
#ifdef ACTION_SELECTION
 p=at(0x6d0980);if(memcmp(p,"\x51\x57\x8b\xf9\xc7",5))die("event entry fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_event-(uint32_t)(uintptr_t)(p+5));
#ifdef ACTION_SCAN_RETURN
#ifdef CARRIER_ROUTE
 p=at(0x71353c);if(memcmp(p,"\x80\xfb\x03\x0f\x85\xd3\x00\x00\x00",9))die("carrier route fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_carrier_route-(uint32_t)(uintptr_t)(p+5));
#endif
#ifdef INTERCEPT_COMPLETE
#ifdef UNCONTESTED_COMPLETE
#ifdef ACTION7_COMPLETE
 unsigned char *wrapper_call=at(0x70030d);if(memcmp(wrapper_call,"\xe8\x5e\x6c\xfd\xff",5))die("wrapped commentary fingerprint");put32(wrapper_call+1,(uint32_t)(uintptr_t)enter_commentary-(uint32_t)(uintptr_t)(wrapper_call+5));
#endif
 unsigned char *unopposed_call=at(0x6f9c02);if(memcmp(unopposed_call,"\xE8\x69\xD3\xFD\xFF",5))die("unopposed commentary caller fingerprint");put32(unopposed_call+1,(uint32_t)(uintptr_t)enter_commentary-(uint32_t)(uintptr_t)(unopposed_call+5));
#endif
#ifdef INTERCEPT_EVENT
 intercept_accept_resume=at(0x6f6048);p=at(0x6f6040);if(memcmp(p,"\x8b\x7c\x24\x10\x8d\x44\x24\x1c",8))die("intercept accepted fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)observe_intercept_accept-(uint32_t)(uintptr_t)(p+5));
#ifdef INTERCEPT_MESSAGE
 intercept_no_event_resume=at(0x6f60a3);p=at(0x6f605b);if(memcmp(p,"\x84\xc0\x88\x44\x24\x18\x74\x40",8))die("intercept event branch fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_intercept_event-(uint32_t)(uintptr_t)(p+5));
 p=at(0x6f6acc);if(memcmp(p,"\xe8\x9f\x04\xfe\xff",5))die("intercept commentary fingerprint");put32(p+1,(uint32_t)(uintptr_t)
#ifdef INTERCEPT_PLACEMENT
 enter_commentary
#else
 stop_commentary
#endif
 -(uint32_t)(uintptr_t)(p+5));
#ifdef SELECTION_RETURN
 unclaimed_resume=at(0x6c9cd7);p=at(0x6c9cd0);if(memcmp(p,"\x83\xec\x4c\x8a\x44\x24\x50",7))die("unclaimed entry fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_unclaimed-(uint32_t)(uintptr_t)(p+5));
#ifdef SELECTION_PHASE4_SCORE
#ifdef SELECTION_PHASE4_COMPLETE
 /* Entire command92 action and its real parent return remain executable. */
#ifdef RECEIVE_MID_ENTRY
 #ifdef RECEIVE_MID_COMPLETE
 /* Retain the actual no-opponent receiver return and later movement. */
#ifdef SIDELINE_RETURN
 p=at(0x6cd5df);if(memcmp(p,"\xe8\x8c\x99\x00\x00",5))die("sideline commentary fingerprint");put32(p+1,(uint32_t)(uintptr_t)enter_commentary-(uint32_t)(uintptr_t)(p+5));
#ifdef RESTART_ENTRY
#ifdef EVENT_TRIALS
 const uint32_t success_sites[3]={0x7166d5,0x71677c,0x71691f};const unsigned char success_bytes[3][7]={{0x8a,0x56,0x27,0x8b,0x8f,0x9e,0x01},{0x8b,0x4f,0x69,0x8b,0x51,0x1a},{0x6a,0x02,0xe8,0x9a,0x66,0x1f,0x00}};void(*success_stops[3])(void)={stop_event_trial4,stop_event_trial3,stop_event_trial2};for(unsigned j=0;j<3;j++){p=at(success_sites[j]);if(memcmp(p,success_bytes[j],j==1?6:7))die("event success fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)success_stops[j]-(uint32_t)(uintptr_t)(p+5));}
#endif
 pre_event_resume=at(0x6d1216);p=at(0x6d1210);if(memcmp(p,"\x83\xec\x10\x56\x8b\xf1",6))die("pre-event helper fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_pre_event-(uint32_t)(uintptr_t)(p+5));
#ifdef RESTART_PREFIX
#ifdef RESTART_RATING_ENTRY
#ifdef RESTART_RATING_AGGREGATE
 if(graph_neighbor_observe){
  rating_resume0=at(0x6df4fc);p=at(0x6df4f6);if(memcmp(p,"\x0f\xbf\xd0\x83\xc4\x14",6))die("rating observer0 fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)observe_rating0-(uint32_t)(uintptr_t)(p+5));p[5]=0x90;
  rating_resume1=at(0x6df516);p=at(0x6df510);if(memcmp(p,"\x0f\xbf\xc0\x83\xc4\x14",6))die("rating observer1 fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)observe_rating1-(uint32_t)(uintptr_t)(p+5));p[5]=0x90;
 }
#ifdef RESTART_COMMENTARY_GATE
 const uint32_t story_sites[3]={0x6c6420,0x6c668e,0x6c63af};const unsigned char story_bytes[3][6]={{0x8b,0x87,0x92,0x47,0,0},{0x8b,0x8f,0x92,0x47,0,0},{0xe8,0xfc,0x54,0x18,0,0x83}};void(*story_stops[3])(void)={stop_restart_story,stop_restart_story_away,stop_restart_story_name};
 for(unsigned j=0;j<3;j++){
#ifdef RESTART_CLUB_RETURN
  if(j==1)continue;
#endif
  p=at(story_sites[j]);if(memcmp(p,story_bytes[j],6))die("restart story dependency fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)story_stops[j]-(uint32_t)(uintptr_t)(p+5));}
#ifdef RESTART_CLUB_RETURN
#ifndef RESTART_STORY_RETURN
 p=at(0x6c66a3);if(memcmp(p,"\x84\xc0\x74\x1e\x8b",5))die("restart club return fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_restart_club-(uint32_t)(uintptr_t)(p+5));
#else
 p=at(0x6c68d1);if(memcmp(p,"\xe8\x9a\x06\x01\x00",5))die("restart story call fingerprint");put32(p+1,(uint32_t)(uintptr_t)stop_commentary-(uint32_t)(uintptr_t)(p+5));
#endif
 p=at(0x540af6);if(memcmp(p,"\x8b\x00\x8b\x15",4))die("alias enabled boundary fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_restart_alias-(uint32_t)(uintptr_t)(p+5));
#endif
#ifdef RESTART_THROWIN_SELECT
#ifdef RESTART_RESUME
 /* Retain both returns, then stop at the first unsupported state dispatch. */
#ifdef RESTART_CASE2_ACCEPT
#ifdef RESTART_CASE2_RETURN
 p=at(0x710c54);if(memcmp(p,"\xe9\x6c\x30\x00\x00",5))die("restart case2 return fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_restart_case2_return-(uint32_t)(uintptr_t)(p+5));
#elif defined(RESTART_CASE2_COMPLETE)
 /* Preserve the actual command54 and dispatcher returns. */
#elif defined(RESTART_CASE2_EFFECTS)
 restart_effects_resume=at(0x6fd64f);p=at(0x6fd647);if(memcmp(p,"\x0f\xbe\x94\x24\x88\x02\x00\x00",8))die("restart effects fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_restart_effects-(uint32_t)(uintptr_t)(p+5));
#elif defined(RESTART_CASE2_RANK)
 restart_rank_resume=at(0x6fb4c2);p=at(0x6fb4bc);if(memcmp(p,"\x8a\x81\xa9\x8e\x00\x00",6))die("restart rank fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_restart_rank-(uint32_t)(uintptr_t)(p+5));
#endif
 restart_accept_resume=at(0x6faf27);p=at(0x6faf21);if(memcmp(p,"\x8d\x45\xfa\x83\xf8\x58",6))die("restart acceptance score fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_restart_accept-(uint32_t)(uintptr_t)(p+5));
#elif defined(RESTART_CASE2_CHOICE)
 p=at(0x710bd1);if(memcmp(p,"\x8b\xf8\x3b\xfd\x75",5))die("restart choice return fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_restart_choice-(uint32_t)(uintptr_t)(p+5));
#else
 p=at(0x710aaf);if(memcmp(p,"\xff\x24\x8d",3))die("restart dispatch state fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_restart_dispatch-(uint32_t)(uintptr_t)(p+5));
#endif
#elif defined(RESTART_THROWIN_RETURN)
 p=at(0x6c68f3);if(memcmp(p,"\x5f\x81\xc4\x18\x02",5))die("throwin return fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_restart_throwin_return-(uint32_t)(uintptr_t)(p+5));
#else
 p=at(0x6c4316);if(memcmp(p,"\x89\x44\x24\x10\x33\xed",6))die("thrower return fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_restart_thrower-(uint32_t)(uintptr_t)(p+5));
#endif
#else
 p=at(0x6c68ee);if(memcmp(p,"\xe8\x9d\xd9\xff\xff",5))die("throwin caller fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_restart_throwin-(uint32_t)(uintptr_t)(p+5));
 #endif
#elif defined(RESTART_COACH_GATES)
 p=at(0x6c626a);if(memcmp(p,"\x8a\x87\xbb\x8e\x00\x00",6))die("restart strategy boundary fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_restart_teams-(uint32_t)(uintptr_t)(p+5));
#elif defined(RESTART_COACH_RETURN)
 p=at(0x6c598a);if(memcmp(p,"\x85\xc0\x75\x3a\x8a\x87",6))die("restart notify return fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_restart_notify-(uint32_t)(uintptr_t)(p+5));
#elif defined(RESTART_COACH_GATE)
 p=at(0x6c5985);if(memcmp(p,"\xe8\x86\x78\xf3\xff",5))die("restart coach caller fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_restart_coach-(uint32_t)(uintptr_t)(p+5));
#elif defined(RESTART_TEAMS_RETURN)
 /* Both tactical calls return through their unmodified caller. */
#elif defined(RESTART_SECOND_TACTICAL_RETURN)
 second_tactical_return_resume=at(0x6c56cd);p=at(0x6c56c6);if(memcmp(p,"\x8a\x8c\x3e\xab\x01\x00\x00",7))die("second tactical return fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_second_tactical_return-(uint32_t)(uintptr_t)(p+5));
#elif defined(RESTART_SECOND_MANAGER_VALUE)
 second_manager_value_resume=at(0x6dfea9);p=at(0x6dfea4);if(memcmp(p,"\x66\x81\xfb\x4c\x1d",5))die("second manager value fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_second_manager_value-(uint32_t)(uintptr_t)(p+5));
#elif defined(RESTART_SECOND_MANAGER_ENTRY)
 second_manager_resume=at(0x6dfe0b);p=at(0x6dfe06);if(memcmp(p,"\x8b\x46\x1f\x85\xc0",5))die("second manager entry fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_second_manager-(uint32_t)(uintptr_t)(p+5));
#elif defined(RESTART_SECOND_FACTOR)
 second_factor_resume=at(0x6df7ec);p=at(0x6df7e4);if(memcmp(p,"\x8b\x4e\x12\xb8\xe9\xa2\x8b\x2e",8))die("second factor fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_second_factor-(uint32_t)(uintptr_t)(p+5));
#elif defined(RESTART_SECOND_RATING_AGGREGATE)
 second_score_resume=at(0x6df5a3);p=at(0x6df59d);if(memcmp(p,"\x8d\x4c\x24\x14\x6a\x00",6))die("second rating aggregate fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_second_score-(uint32_t)(uintptr_t)(p+5));
#elif defined(RESTART_SECOND_RATING_ENTRY)
 restart_rating_original=at(0x6e86d0);
 const uint32_t second_rating_sites[2]={0x6df4f1,0x6df50b};const unsigned char second_rating_bytes[2][5]={{0xe8,0xda,0x91,0x00,0x00},{0xe8,0xc0,0x91,0x00,0x00}};
 for(unsigned j=0;j<2;j++){p=at(second_rating_sites[j]);if(memcmp(p,second_rating_bytes[j],5))die("second-team rating caller fingerprint");put32(p+1,(uint32_t)(uintptr_t)guard_restart_second_rating-(uint32_t)(uintptr_t)(p+5));}
#elif defined(RESTART_SECOND_TEAM)
 restart_tactical_original=at(0x6df460);p=at(0x6c56c1);if(memcmp(p,"\xe8\x9a\x9d\x01\x00",5))die("second-team caller fingerprint");put32(p+1,(uint32_t)(uintptr_t)guard_restart_second-(uint32_t)(uintptr_t)(p+5));
#elif defined(RESTART_TACTICAL_RETURN)
 p=at(0x6c56c6);if(memcmp(p,"\x8a\x8c\x3e\xab\x01\x00\x00",7))die("tactical caller return fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_restart_tactical_return-(uint32_t)(uintptr_t)(p+5));
#elif defined(RESTART_TACTICAL_VALUE)
 p=at(0x6e019d);if(memcmp(p,"\x8a\x82\xa5\x8e\x00\x00",6))die("tactical value boundary fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_restart_tactical_value-(uint32_t)(uintptr_t)(p+5));
#elif defined(RESTART_FACTOR)
 p=at(0x6df7e4);if(memcmp(p,"\x8b\x4e\x12\xb8\xe9\xa2\x8b\x2e",8))die("restart factor boundary fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_restart_factor-(uint32_t)(uintptr_t)(p+5));
#elif defined(RESTART_SCORE_CONTEXT)
 p=at(0x6df5c4);if(memcmp(p,"\x0f\xbf\xc7\x0f\xbf\xcb",6))die("rating context boundary fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_rating_context-(uint32_t)(uintptr_t)(p+5));
#else
 p=at(0x6df59d);if(memcmp(p,"\x8d\x4c\x24\x14\x6a\x00",6))die("rating aggregate boundary fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_rating_aggregate-(uint32_t)(uintptr_t)(p+5));
#endif
#else
 const uint32_t rating_sites[2]={0x6df4f1,0x6df50b};const unsigned char rating_bytes[2][5]={{0xe8,0xda,0x91,0x00,0x00},{0xe8,0xc0,0x91,0x00,0x00}};
 for(unsigned j=0;j<2;j++){p=at(rating_sites[j]);if(memcmp(p,rating_bytes[j],5))die("rating player call fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_rating_player-(uint32_t)(uintptr_t)(p+5));}
 p=at(0x6df59d);if(memcmp(p,"\x8d\x4c\x24\x14\x6a\x00",6))die("rating score boundary fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_rating_score-(uint32_t)(uintptr_t)(p+5));
#endif
#else
 p=at(0x6c56c1);if(memcmp(p,"\xe8\x9a\x9d\x01\x00",5))die("restart tactic call fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_restart_tactic-(uint32_t)(uintptr_t)(p+5));
#endif
 p=at(0x6c55db);if(memcmp(p,"\x6a\x06\xe8\xde\x79\x24\x00",7))die("restart late RNG fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_restart_late-(uint32_t)(uintptr_t)(p+5));
#ifndef RESTART_COACH_GATE
 p=at(0x6c56f1);if(memcmp(p,"\x8a\x87\xae\x8e\x00\x00",6))die("restart state5 fingerprint");p[0]=0xe9;
#ifdef RESTART_TEAMS_RETURN
 put32(p+1,(uint32_t)(uintptr_t)stop_restart_teams-(uint32_t)(uintptr_t)(p+5));
#else
 put32(p+1,(uint32_t)(uintptr_t)stop_restart_state5-(uint32_t)(uintptr_t)(p+5));
#endif
#endif
#else
 p=at(0x6c54a0);if(memcmp(p,"\x81\xec\x18\x02\x00\x00",6))die("restart entry fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_restart_entry-(uint32_t)(uintptr_t)(p+5));
#endif
#else
 p=at(0x6b9bec);if(memcmp(p,"\x88\x4c\x24\x11\x6a\x02",6))die("pre-event fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_pre_event-(uint32_t)(uintptr_t)(p+5));
#endif
#endif
#elif defined(RECEIVE_MID_SELECTED)
 receive_mid_selected_resume=at(0x6f72ec);p=at(0x6f72e6);if(memcmp(p,"\x66\x0f\xbe\x4c\x24\x1c",6))die("mid selector return fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_receive_mid_selected-(uint32_t)(uintptr_t)(p+5));
#elif defined(RECEIVE_MID_CHOICE)
 receive_mid_rng=(void*)graph_bounded;p=at(0x6f71ec);if(memcmp(p,"\xe8\xcf\x5d\x21\x00",5))die("mid scoring RNG fingerprint");/* Registered below with all other fingerprinted RNG sites. */
#endif
 receive_mid_resume=at(0x6f710f);receive_mid_equal=at(0x6f7123);p=at(0x6f7109);if(memcmp(p,"\x3c\x03\x74\x16\x3c\x02",6))die("mid reception fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_receive_mid-(uint32_t)(uintptr_t)(p+5));
#endif
#elif defined(SELECTION_PHASE4_BALL)
 phase4_ball_resume=at(0x6ffd8a);p=at(0x6ffd85);if(memcmp(p,"\xb8\x9c\xff\xff\xff",5))die("phase4 ball fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_phase4_ball-(uint32_t)(uintptr_t)(p+5));
#elif defined(SELECTION_PHASE4_EFFECTS)
 phase4_classify_resume=at(0x6fd64f);p=at(0x6fd647);if(memcmp(p,"\x0f\xbe\x94\x24\x88\x02\x00\x00",8))die("phase4 classify fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_phase4_classify-(uint32_t)(uintptr_t)(p+5));
#elif defined(SELECTION_PHASE4_RANK)
 selection_phase4_score_resume=at(0x6fb4c2);p=at(0x6fb4bc);if(memcmp(p,"\x8a\x81\xa9\x8e\x00\x00",6))die("phase4 rank fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_selection_phase4_rank-(uint32_t)(uintptr_t)(p+5));
#else
 selection_phase4_score_resume=at(0x6faf27);p=at(0x6faf21);if(memcmp(p,"\x8d\x45\xfa\x83\xf8\x58",6))die("phase4 score fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_selection_phase4_score-(uint32_t)(uintptr_t)(p+5));
#endif
#endif
 selection_entry_resume=at(0x6fa495);selection_no_lookup_resume=at(0x6fac46);
 p=at(0x6fa490);if(memcmp(p,"\x83\xec\x14\x53\x55",5))die("selection supported-entry fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_selection_entry-(uint32_t)(uintptr_t)(p+5));
 p=at(0x6fac7c);if(memcmp(p,"\x5f\x5e\x5d\x5b\x83\xc4\x14",7))die("selection return fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)leave_selection_entry-(uint32_t)(uintptr_t)(p+5));
#endif
#ifdef SELECTION_LOOKUP
 selection_lookup_resume=at(0x6fab8d);p=at(0x6fab89);if(memcmp(p,"\x8b\xf8\x85\xff\x0f\x84",6))die("selection lookup result fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_selection_lookup_result-(uint32_t)(uintptr_t)(p+5));
#endif
#ifdef SELECTION_SCORE
 selection_accept_entry=at(0x6fad40);
#ifdef SELECTION_COMPLETE
 selection_score_resume=at(0x6cfd78);p=at(0x6cfd70);if(memcmp(p,"\x8b\x44\x24\x10\x8b\x54\x24\x0c",8))die("scoped selection lookup fingerprint");
#elif defined(SELECTION_BALL)
 selection_score_resume=at(0x6ffd8a);p=at(0x6ffd85);if(memcmp(p,"\xb8\x9c\xff\xff\xff",5))die("scoped selection ball fingerprint");
#elif defined(SELECTION_CLASSIFY)
 selection_score_resume=at(0x6fd64f);p=at(0x6fd647);if(memcmp(p,"\x0f\xbe\x94\x24\x88\x02\x00\x00",8))die("scoped selection classify fingerprint");
#elif defined(SELECTION_RANK)
 selection_score_resume=at(0x6fb4d8);p=at(0x6fb4d2);if(memcmp(p,"\x8d\x54\x24\x58\x6a\x00",6))die("scoped selection rank fingerprint");
#else
 selection_score_resume=at(0x6faf27);p=at(0x6faf21);if(memcmp(p,"\x8d\x45\xfa\x83\xf8\x58",6))die("scoped selection score fingerprint");
#endif
 p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)
#ifdef SELECTION_COMPLETE
 guard_selection_lookup
#else
 guard_selection_score
#endif
 -(uint32_t)(uintptr_t)(p+5));
#endif
#ifdef SELECTION_TARGET
 p=at(0x6fab59);if(memcmp(p,"\xe8\xe2\x01\x00\x00",5))die("selection acceptance caller fingerprint");put32(p+1,(uint32_t)(uintptr_t)stop_selection_action-(uint32_t)(uintptr_t)(p+5));
#endif
#ifdef LOOSE_RECOVERY
 p=at(0x6f40d9);if(memcmp(p,"\xe8\x92\x2e\xfe\xff",5))die("loose recovery commentary fingerprint");put32(p+1,(uint32_t)(uintptr_t)enter_commentary-(uint32_t)(uintptr_t)(p+5));
#endif
#if defined(INTERCEPT_PLACEMENT) && !defined(DEFLECTION_COMPLETE)
 p=at(0x6cda13);if(memcmp(p,"\xe8\x78\xfa\xff\xff",5))die("placement follow caller fingerprint");put32(p+1,(uint32_t)(uintptr_t)stop_intercept_placement-(uint32_t)(uintptr_t)(p+5));
#endif
#else
 p=at(0x6f605b);if(memcmp(p,"\x84\xc0\x88\x44\x24\x18",6))die("intercept event fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_intercept_event-(uint32_t)(uintptr_t)(p+5));
#endif
#else
 p=at(0x6f6040);if(memcmp(p,"\x8b\x7c\x24\x10\x8d\x44\x24\x1c",8))die("intercept accepted fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_intercept_reject-(uint32_t)(uintptr_t)(p+5));
#endif
#elif defined(INTERCEPT_REJECT)
 p=at(0x6f6028);if(memcmp(p,"\x5f\x5e\x5d\x5b\x81\xc4\x18\x02\x00\x00",10))die("intercept reject fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_intercept_reject-(uint32_t)(uintptr_t)(p+5));
#elif defined(INTERCEPT_PREFIX)
 p=at(0x6f5e02);if(memcmp(p,"\x8b\x8e\x9e\x01\x00\x00",6))die("intercept prefix fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_intercept_prefix-(uint32_t)(uintptr_t)(p+5));
#else
 p=at(0x6f5c4e);if(memcmp(p,"\x8a\x80\xae\x8e\x00\x00",6))die("intercept post-rejection fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_ball_scan-(uint32_t)(uintptr_t)(p+5));
#endif
#endif
#ifdef MOVEMENT_PREFIX
#ifdef CARRIER_SELECTED
#ifdef CARRIER_MESSAGE
 carrier_no_target_resume=at(0x6f0e7a);
#ifndef DIRECT_CARRIER_SELECT
 p=at(0x6f0e5d);if(memcmp(p,"\x8b\xf8\x85\xff\x74\x17",6))die("carrier selected fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_carrier_selected-(uint32_t)(uintptr_t)(p+5));
#endif
 p=at(0x6f39a5);if(memcmp(p,"\xe8\xc6\x35\xfe\xff",5))die("carrier commentary caller fingerprint");put32(p+1,(uint32_t)(uintptr_t)
#ifdef CARRIER_COMPLETE
 enter_commentary
#else
 stop_commentary
#endif
 -(uint32_t)(uintptr_t)(p+5));
 p=at(0x6f39af);if(memcmp(p,"\x8b\x86\x9e\x01\x00\x00",6))die("carrier failure fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_carrier_failure-(uint32_t)(uintptr_t)(p+5));
#else
 p=at(0x6f0e5d);if(memcmp(p,"\x8b\xf8\x85\xff\x74\x17",6))die("carrier selected fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_carrier_selected-(uint32_t)(uintptr_t)(p+5));
#endif
#elif defined(CARRIER_SCORE)
 p=at(0x6f0e2d);if(memcmp(p,"\x8d\x54\x24\x48\x8d\x44\x24\x28",8))die("carrier score fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_carrier_score-(uint32_t)(uintptr_t)(p+5));
#else
 p=at(0x6f0ccf);if(memcmp(p,"\xD9\x46\x4D\xE8",4))die("carrier movement fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_carrier_move-(uint32_t)(uintptr_t)(p+5));
#endif
#ifdef MOVEMENT_COMPLETE
 p=at(0x6d6f70);if(memcmp(p,"\x8a\x44\x24\x10\x83",5))die("commentary entry fingerprint");p[0]=0xe9;
#ifdef ACTION_QUEUE
 graph_commentary_entry=at(0x6d6f70);graph_commentary_resume=at(0x6d6f77);put32(p+1,(uint32_t)(uintptr_t)guard_commentary-(uint32_t)(uintptr_t)(p+5));
 unsigned char *call=at(0x6ffab7);if(memcmp(call,"\xe8\xb4\x74\xfd\xff",5))die("commentary caller fingerprint");put32(call+1,(uint32_t)(uintptr_t)enter_commentary-(uint32_t)(uintptr_t)(call+5));
#else
 put32(p+1,(uint32_t)(uintptr_t)stop_commentary-(uint32_t)(uintptr_t)(p+5));
#endif
 p=NULL;
#else
 p=at(0x6f3a67);if(memcmp(p,"\x8a\x86\x02\x01\x00\x00",6))die("movement boundary fingerprint");
#endif
#else
 p=at(0x6f0b11);if(memcmp(p,"\x8b\x96\x9e\x01\x00\x00",6))die("direction resume fingerprint");
#endif
#elif defined(FIRST_RISK)
 p=at(0x6cffbe);if(memcmp(p,"\x8b\x5c\x24\x34\x85\xdb",6))die("first risk boundary fingerprint");
#elif defined(ACTION_SEVERITY)
 p=at(0x6cfebb);if(memcmp(p,"\x8b\x0d",2)||get32(p+2)!=(uint32_t)(uintptr_t)at(0xb63d28))die("recovery read stop fingerprint");
#elif defined(DIRECTION_ENTRY)
 p=at(0x6cfe10);if(memcmp(p,"\x83\xec\x18\x53\x55",5))die("action entry stop fingerprint");
#else
 p=at(0x6f09f0);if(memcmp(p,"\x81\xec",2))die("direction stop fingerprint");
#endif
 if(p){p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_direction-(uint32_t)(uintptr_t)(p+5));}
#endif
#endif
#ifdef REPLAY_GRAPH
 const uint32_t sites[]={
#include "loop_rng_sites.inc"
 };
 for(unsigned j=0;j<sizeof(sites)/sizeof(*sites);j++){
#ifdef RESTART_PREFIX
 if(sites[j]==0x6c55dd)continue; /* Entire call verified before late-prefix stop. */
#endif
#ifdef EVENT_TRIALS
 if(sites[j]==0x716921)continue; /* Entire call fingerprint verified before the success2 stop replaces its prefix. */
#endif
 p=at(sites[j]);int32_t relative;memcpy(&relative,p+1,4);if(p[0]!=0xe8||p+5+relative!=at(0x90cfc0))die("RNG call fingerprint");
#if defined(RECEIVE_MID_CHOICE) && !defined(RECEIVE_MID_SELECTED)
 if(sites[j]==0x6f71ec){put32(p+1,(uint32_t)(uintptr_t)guard_receive_mid_rng-(uint32_t)(uintptr_t)(p+5));continue;}
#endif
 put32(p+1,(uint32_t)(uintptr_t)graph_bounded-(uint32_t)(uintptr_t)(p+5));}
#endif
#if defined(LATER_BACKWARD_COMPLETE) && !defined(DRIBBLE_ENTRY)
 backward_dispatch_resume=at(0x713770);p=at(0x713769);if(memcmp(p,"\x0f\xbe\xc3\x48\x83\xf8\x03",7))die("later backward dispatch fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_backward_dispatch-(uint32_t)(uintptr_t)(p+5));memset(p+5,0x90,2);
#endif
#ifdef DRIBBLE_ENTRY
 dribble_entry_resume=at(0x70ec85);p=at(0x70ec80);if(memcmp(p,"\x83\xec\x28\x53\x55",5))die("dribble entry fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_dribble_entry-(uint32_t)(uintptr_t)(p+5));
#ifdef DRIBBLE_RANDOM
 dribble_random_resume=at(0x70ed67);p=at(0x70ed5f);if(memcmp(p,"\x8d\x44\x24\x2c\x8d\x4c\x24\x18",8))die("dribble random fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_dribble_random-(uint32_t)(uintptr_t)(p+5));memset(p+5,0x90,3);
#if defined(DRIBBLE_TARGET) && (!defined(DRIBBLE_POST) || defined(DRIBBLE_COMPLETE)) && !defined(DRIBBLE_RISK)
 dribble_target_resume=at(0x70ed94);p=at(0x70ed8c);if(memcmp(p,"\x8b\xf8\x8b\x8e\x9e\x01\x00\x00",8))die("dribble target fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_dribble_target-(uint32_t)(uintptr_t)(p+5));memset(p+5,0x90,3);
#endif

#endif
#endif
#ifdef DRIBBLE_COMPLETE
 p=at(0x71024e);if(memcmp(p,"\xe8\x1d\x6d\xfc\xff",5))die("dribble commentary fingerprint");put32(p+1,(uint32_t)(uintptr_t)enter_commentary-(uint32_t)(uintptr_t)(p+5));
#endif
#if defined(DRIBBLE_RISK) && !defined(DRIBBLE_RESUME)
 dribble_risk_resume=at(0x70edae);dribble_risk_zero=at(0x70fff6);p=at(0x70eda6);if(memcmp(p,"\x85\xff\x0f\x84\x48\x12\x00\x00",8))die("dribble risk fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_dribble_risk-(uint32_t)(uintptr_t)(p+5));memset(p+5,0x90,3);
#endif
#if defined(DRIBBLE_RESUME) && !defined(DRIBBLE_STRONG)
 p=at(0x712eaf);if(memcmp(p,"\xd9\x86\x95\x00\x00\x00",6))die("dribble strong fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_dribble_strong-(uint32_t)(uintptr_t)(p+5));p[5]=0x90;
#endif
#if defined(DRIBBLE_STRONG) && !defined(DRIBBLE_STRONG_COMPLETE)
 dribble_strong_start_resume=at(0x712eb5);p=at(0x712eaf);if(memcmp(p,"\xd9\x86\x95\x00\x00\x00",6))die("strong entry fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)enter_dribble_strong-(uint32_t)(uintptr_t)(p+5));p[5]=0x90;
 dribble_strong_end_resume=at(0x712f04);p=at(0x712efe);if(memcmp(p,"\x8b\x8e\x9e\x01\x00\x00",6))die("strong end fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_dribble_strong_end-(uint32_t)(uintptr_t)(p+5));p[5]=0x90;
#endif
#if defined(DRIBBLE_STRONG_COMPLETE) && !defined(FREE_PHASE4_PREFIX)
 later_clear_entry=at(0x6f0630);later_clear_resume=at(0x6f97a2);p=at(0x6f979b);if(memcmp(p,"\x8b\xce\xe8\x8e\x6e\xff\xff",7))die("dribble free phase4 fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_dribble_free_phase4-(uint32_t)(uintptr_t)(p+5));memset(p+5,0x90,2);
#endif
#if defined(FREE_PHASE4_PREFIX) && !defined(FREE_PHASE4_COMPLETE)
 free_phase4_entry=at(0x7103e0);free_phase4_resume=at(0x6f9cd0);p=at(0x6f9cc9);if(memcmp(p,"\x8b\xce\xe8\x10\x67\x01\x00",7))die("free phase4 off-ball fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_free_phase4-(uint32_t)(uintptr_t)(p+5));memset(p+5,0x90,2);
#endif
#if defined(FREE_PHASE4_COMPLETE) && !defined(PHASE255_ROUTE)
 phase255_route_resume=at(0x713741);p=at(0x71373a);if(memcmp(p,"\x66\x8b\x96\x98\x01\x00\x00",7))die("phase255 route fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_phase255_route-(uint32_t)(uintptr_t)(p+5));memset(p+5,0x90,2);
#endif
#ifdef PARENT_STATE7
 p=at(0x6fa3fb);if(memcmp(p,"\xe8\x70\xcb\xfd\xff",5))die("parent state7 commentary fingerprint");put32(p+1,(uint32_t)(uintptr_t)enter_commentary-(uint32_t)(uintptr_t)(p+5));
#ifndef PARENT_RETURN
 p=at(0x6fa482);if(memcmp(p,"\xc7\x81\x82\xf5\x00\x00\x00\x00\x00\x00",10))die("parent state7 suffix fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)capture_parent_state7-(uint32_t)(uintptr_t)(p+5));memset(p+5,0x90,5);
#endif
#endif
#if defined(PARENT_RETURN) && !defined(STATE7_CHOICE)
 p=at(0x710aaf);if(memcmp(p,"\xff\x24\x8d",3))die("parent return switch fingerprint");for(unsigned j=0;j<7;j++)parent_return_targets[j]=get32(at(0x713d5c)+j*4);p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_parent_return-(uint32_t)(uintptr_t)(p+5));memset(p+5,0x90,2);
#endif
#if defined(PARENT_RETURN) && !defined(RESTART7_SELECT)
 restart7_score_resume=at(0x6c68dd);p=at(0x6c68d6);if(memcmp(p,"\x0f\xbe\x87\xb2\x8e\x00\x00",7))die("restart7 story gate fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_restart7_score-(uint32_t)(uintptr_t)(p+5));memset(p+5,0x90,2);
#endif
#if defined(RESTART7_SELECT) && !defined(RESTART7_PREPARE)
 p=at(0x6c4820);if(memcmp(p,"\x81\xec\x1c\x02\x00\x00",6))die("restart7 entry fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_restart7_entry-(uint32_t)(uintptr_t)(p+5));p[5]=0x90;
#endif
#if defined(RESTART7_PREPARE) && !defined(RESTART7_TAKER)
 p=at(0x6c49df);if(memcmp(p,"\xe8\xac\xa1\x00\x00",5))die("restart7 selector call fingerprint");put32(p+1,(uint32_t)(uintptr_t)stop_restart7_selector-(uint32_t)(uintptr_t)(p+5));
#endif
#if defined(RESTART7_TAKER) && !defined(RESTART7_COMPLETE)
 p=at(0x6c49e4);if(memcmp(p,"\x8a\x96\xa8\x8e\x00\x00",6))die("restart7 taker return fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_restart7_taker-(uint32_t)(uintptr_t)(p+5));p[5]=0x90;
#endif
#if defined(STATE7_CHOICE) && !defined(STATE7_ACTION)
 p=at(0x710daf);if(memcmp(p,"\x3b\xc5\x74\x0a\x81",5))die("state7 choice return fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_state7_choice-(uint32_t)(uintptr_t)(p+5));
#endif
#if defined(STATE7_ACTION) && !defined(STATE7_EXECUTE)
 p=at(0x710e0a);if(memcmp(p,"\xe8\x41\x94\xfe\xff",5))die("state7 action call fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_state7_action-(uint32_t)(uintptr_t)(p+5));
#endif
#if defined(STATE7_RANK) && !defined(STATE7_COMPLETE)
 restart_rank_resume=at(0x6fb4c2);p=at(0x6fb4bc);if(memcmp(p,"\x8a\x81\xa9\x8e\x00\x00",6))die("state7 rank fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_restart_rank-(uint32_t)(uintptr_t)(p+5));p[5]=0x90;
#endif
#ifdef STATE7_COMPLETE
 state7_rare_resume=at(0x6fcf31);p=at(0x6fcf2c);if(memcmp(p,"\x8a\x46\x27\x84\xc0",5))die("state7 later rare fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_state7_rare-(uint32_t)(uintptr_t)(p+5));
#endif
#if defined(RARE_MID_COMPLETE) && !defined(RARE_DIRECTION_RETURN)
 p=at(0x70ee2e);if(memcmp(p,"\xe8\x2d\x0e\xfc\xff",5))die("rare direction call fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_rare_direction-(uint32_t)(uintptr_t)(p+5));
#endif
#if defined(RARE_DIRECTION_RETURN) && !defined(RARE_CONTEST_MESSAGE)
 p=at(0x70ee33);if(memcmp(p,"\x8b\x8e\x9e\x01\x00\x00",6))die("rare direction return fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_rare_direction_return-(uint32_t)(uintptr_t)(p+5));p[5]=0x90;
#endif
#if defined(RARE_CONTEST_MESSAGE) && !defined(RARE_CONTEST_CARRIER)
 p=at(0x70fbcc);if(memcmp(p,"\xe8\x9f\x73\xfc\xff",5))die("rare contest message fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_rare_contest_message-(uint32_t)(uintptr_t)(p+5));
#endif
#ifdef RARE_CONTEST_CARRIER
 p=at(0x70fbcc);if(memcmp(p,"\xe8\x9f\x73\xfc\xff",5))die("rare contest apply fingerprint");put32(p+1,(uint32_t)(uintptr_t)enter_commentary-(uint32_t)(uintptr_t)(p+5));
#ifndef CONTEST_BALL_ENTRY
 p=at(0x70fc0a);if(memcmp(p,"\x8a\x4c\x24\x18\xc6",5))die("rare contest carrier fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_rare_contest_carrier-(uint32_t)(uintptr_t)(p+5));
#endif
#endif
#if defined(CONTEST_BALL_ENTRY) && !defined(CONTEST_BALL_RETURN)
 p=at(0x70fc7b);if(memcmp(p,"\xe8\xf0\xda\xfb\xff",5))die("contest ball entry fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_contest_ball_entry-(uint32_t)(uintptr_t)(p+5));
#endif
#if defined(CONTEST_BALL_RETURN) && !defined(CONTEST_BUSY)
 p=at(0x70fc80);if(memcmp(p,"\x8b\x86\x9e\x01\x00\x00",6))die("contest ball return fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_contest_ball_return-(uint32_t)(uintptr_t)(p+5));p[5]=0x90;
#endif
#if defined(CONTEST_BUSY) && !defined(CONTEST_COMPLETE)
 contest_ball_original=at(0x6cd770);p=at(0x70fc7b);if(memcmp(p,"\xe8\xf0\xda\xfb\xff",5))die("contest ball active fingerprint");put32(p+1,(uint32_t)(uintptr_t)enter_contest_ball-(uint32_t)(uintptr_t)(p+5));
 contest_busy_resume=at(0x70ff3d);p=at(0x70ff38);if(memcmp(p,"\x8a\x4f\x05\xfe\xc1",5))die("contest busy fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_contest_busy-(uint32_t)(uintptr_t)(p+5));
#endif
#ifdef CONTEST_COMPLETE
 contest_restart_zero=at(0x6c4871);contest_restart_one=at(0x6c4894);p=at(0x6c486b);if(memcmp(p,"\x84\xdb\xb1\x08\x75\x23",6))die("contest restart footprint fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_contest_restart-(uint32_t)(uintptr_t)(p+5));p[5]=0x90;
#endif
#if defined(RESTART7_MID_LAYOUT) && !defined(RESTART7_MID_COMPLETE)
 restart7_mid_selector=at(0x6ceb90);p=at(0x6c49df);if(memcmp(p,"\xe8\xac\xa1\x00\x00",5))die("mid layout selector fingerprint");put32(p+1,(uint32_t)(uintptr_t)guard_restart7_mid_selector-(uint32_t)(uintptr_t)(p+5));
#endif
#if defined(RESTART7_MID_COMPLETE) && !defined(RESTART7_NESTED_COMPLETE)
 p=at(0x6fa3cf);if(memcmp(p,"\xe8\x0c\x60\x01\x00",5))die("restart7 nested player call fingerprint");put32(p+1,(uint32_t)(uintptr_t)stop_restart7_nested-(uint32_t)(uintptr_t)(p+5));
#endif
#if defined(RESTART7_NESTED_COMPLETE) && !defined(RECEIVE_SKIP_ENTRY)
 p=at(0x6f7342);if(memcmp(p,"\xe9\x48\x07\x00\x00",5))die("nested reception lost first contest fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_nested_reception-(uint32_t)(uintptr_t)(p+5));
#endif
#ifdef RECEIVE_SKIP_ENTRY
 receive_skip_resume=at(0x6f7a8f);p=at(0x6f7342);if(memcmp(p,"\xe9\x48\x07\x00\x00",5))die("receive skip jump fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)enter_receive_skip-(uint32_t)(uintptr_t)(p+5));
 p=at(0x6f7ac7);if(p[0]!=0xe8)die("receive skip direction call fingerprint");receive_skip_old_entry=p+5+(int32_t)get32(p+1);receive_skip_direction=at(0x6cfc60);put32(p+1,(uint32_t)(uintptr_t)guard_receive_skip_entry-(uint32_t)(uintptr_t)(p+5));
#endif
#ifdef RECEIVER_NOTICE_COMPLETE
 p=at(0x713ac8);if(memcmp(p,"\xe8\xa3\x34\xfc\xff",5))die("receiver notice call fingerprint");put32(p+1,(uint32_t)(uintptr_t)enter_receiver_notice-(uint32_t)(uintptr_t)(p+5));
 #ifndef NOTICE_CARRIER_ENTRY
 receiver_notice_resume=at(0x713ad9);p=at(0x713ad2);if(memcmp(p,"\x66\x8b\x86\x98\x01\x00\x00",7))die("receiver notice return fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_receiver_notice-(uint32_t)(uintptr_t)(p+5));p[5]=p[6]=0x90;
#endif
#endif
#if defined(NOTICE_CARRIER_ENTRY) && !defined(NOTICE_CARRIER_SCORE)
 p=at(0x713b82);if(p[0]!=0xe8)die("notice carrier17 call fingerprint");notice_carrier_old17=p+5+(int32_t)get32(p+1);put32(p+1,(uint32_t)(uintptr_t)guard_notice_carrier17-(uint32_t)(uintptr_t)(p+5));
 p=at(0x713bb0);if(p[0]!=0xe8)die("notice carrier18 call fingerprint");notice_carrier_old18=p+5+(int32_t)get32(p+1);put32(p+1,(uint32_t)(uintptr_t)guard_notice_carrier18-(uint32_t)(uintptr_t)(p+5));
#endif
#if defined(NOTICE_CARRIER_SCORE) && !defined(NOTICE_CARRIER_FULL)
 notice_carrier_score_resume=at(0x6f0e35);p=at(0x6f0e2d);if(memcmp(p,"\x8d\x54\x24\x48\x8d\x44\x24\x28",8))die("notice carrier score fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_notice_carrier_score-(uint32_t)(uintptr_t)(p+5));memset(p+5,0x90,3);
#endif
#ifdef CARRIER_PAIR_RISK
 carrier_pair_resume=at(0x6f0e63);
#ifndef CARRIER_PAIR_MESSAGE
 carrier_pair_return_resume=at(0x6f0e81);
 p=at(0x6f0e7a);if(memcmp(p,"\x66\x8b\x86\x98\x01\x00\x00",7))die("carrier pair return fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_carrier_pair_return-(uint32_t)(uintptr_t)(p+5));p[5]=p[6]=0x90;
#else
 p=at(0x6f1291);if(memcmp(p,"\xe8\xda\x5c\xfe\xff",5))die("carrier duel commentary fingerprint");put32(p+1,(uint32_t)(uintptr_t)enter_commentary-(uint32_t)(uintptr_t)(p+5));
#ifndef CARRIER_PAIR_DIRECTION
 p=at(0x6f1296);if(memcmp(p,"\x8b\x6c\x24\x18\x66\x39\x6c\x24\x38",9))die("carrier duel return fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_carrier_pair_message-(uint32_t)(uintptr_t)(p+5));memset(p+5,0x90,4);
#else
 carrier_pair_direction_entry=at(0x6cfc60);p=at(0x6f131a);if(memcmp(p,"\xe8\x41\xe9\xfd\xff",5))die("carrier direction call fingerprint");put32(p+1,(uint32_t)(uintptr_t)enter_carrier_pair_direction-(uint32_t)(uintptr_t)(p+5));
#ifndef CARRIER_PAIR_EFFECTS
 carrier_pair_direction_resume=at(0x6f1325);p=at(0x6f131f);if(memcmp(p,"\x8b\x8e\x9e\x01\x00\x00",6))die("carrier direction return fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_carrier_pair_direction_return-(uint32_t)(uintptr_t)(p+5));p[5]=0x90;
#else
#ifndef CARRIER_PAIR_TURNOVER
 carrier_effects_resume=at(0x6f1eab);p=at(0x6f1ea6);if(memcmp(p,"\x8a\x46\x1d\x84\xc0",5))die("carrier effects fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_carrier_effects-(uint32_t)(uintptr_t)(p+5));
#else
 p=at(0x6f2274);if(memcmp(p,"\xe8\xf7\x4c\xfe\xff",5))die("carrier turnover commentary fingerprint");put32(p+1,(uint32_t)(uintptr_t)enter_commentary-(uint32_t)(uintptr_t)(p+5));
#ifndef CARRIER_PAIR_COMPLETE
#ifdef CARRIER_PAIR_BUSY
 p=at(0x6f2685);if(memcmp(p,"\x8a\x4f\x05",3))die("carrier busy fingerprint");
#elif defined(CARRIER_PAIR_BALL)
 p=at(0x6f23cd);if(memcmp(p,"\x8b\x86\x9e\x01\x00\x00",6))die("carrier ball return fingerprint");
#else
 p=at(0x6f235a);if(memcmp(p,"\x8a\x44\x24\x28\xc6\x44\x24\x12\x00",9))die("carrier turnover fingerprint");
#endif
 p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_carrier_effects-(uint32_t)(uintptr_t)(p+5));
#else
 p=at(0x6f2828);if(memcmp(p,"\xe8\x43\x47\xfe\xff",5))die("carrier suffix commentary fingerprint");put32(p+1,(uint32_t)(uintptr_t)enter_commentary-(uint32_t)(uintptr_t)(p+5));
#ifndef CARRIER_PAIR_RESUME
 carrier_caller_resume=at(0x713bbe);p=at(0x713bb5);if(memcmp(p,"\x66\xc7\x86\x98\x01\x00\x00\x12\x00",9))die("carrier caller return fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_carrier_caller-(uint32_t)(uintptr_t)(p+5));memset(p+5,0x90,4);
#endif
#endif
#endif
#endif
#endif
#endif
#endif
#ifdef CARRIER_PAIR_RESUME
 carrier_resume_prior=at(0x6f0eaf);p=at(0x6f0ea9);if(memcmp(p,"\x8b\x8e\x9e\x01\x00\x00",6))die("carrier prior-state fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_carrier_resume_prior-(uint32_t)(uintptr_t)(p+5));p[5]=0x90;
#endif
#if defined(CARRIER_PRIOR_GATE) && !defined(CARRIER_PRIOR_DIRECTION)
 carrier_prior_contest=at(0x6f1257);carrier_prior_no_target=at(0x6f1ea2);p=at(0x6f124f);if(memcmp(p,"\x85\xff\x0f\x84\x4b\x0c\x00\x00",8))die("carrier prior contest fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_carrier_prior_contest-(uint32_t)(uintptr_t)(p+5));memset(p+5,0x90,3);
#endif
#if defined(CARRIER_PRIOR_DIRECTION) && !defined(CARRIER_PRIOR_APPLY)
 carrier_pair_direction_resume=at(0x6f1325);p=at(0x6f131f);if(memcmp(p,"\x8b\x8e\x9e\x01\x00\x00",6))die("prior direction return fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_carrier_prior_direction-(uint32_t)(uintptr_t)(p+5));p[5]=0x90;
#endif
#if defined(CARRIER_PRIOR_APPLY) && !defined(CARRIER_PRIOR_MESSAGE)
 carrier_apply_resume=at(0x6f1468);p=at(0x6f1462);if(memcmp(p,"\x0f\xbe\x44\x24\x28\x48",6))die("carrier apply return fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_carrier_apply-(uint32_t)(uintptr_t)(p+5));p[5]=0x90;
#endif
#ifdef CARRIER_PRIOR_MESSAGE
 p=at(0x6f1619);if(memcmp(p,"\xe8\x52\x59\xfe\xff",5))die("carrier intervention commentary fingerprint");put32(p+1,(uint32_t)(uintptr_t)enter_commentary-(uint32_t)(uintptr_t)(p+5));
 #ifndef CARRIER_PRIOR_EVENT
 p=at(0x6f161e);if(memcmp(p,"\x0f\xbe\x44\x24\x24",5))die("carrier intervention return fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_carrier_apply_message-(uint32_t)(uintptr_t)(p+5));
#else
 #ifndef CARRIER_EVENT_TAKER
 p=at(0x6f17c2);if(memcmp(p,"\x66\x83\xfb\xff\x0f\x8e",6))die("carrier event choice fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_carrier_prior_event-(uint32_t)(uintptr_t)(p+5));
#endif
#endif
#endif
#ifdef CARRIER_EVENT_TAKER
#ifndef CARRIER_EVENT_MESSAGE
 p=at(0x6f1af2);if(memcmp(p,"\x8b\xd8\x85\xdb\x75",5))die("carrier event taker return fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_carrier_event_taker-(uint32_t)(uintptr_t)(p+5));
#else
 p=at(0x6f1b3e);if(memcmp(p,"\xe8\x2d\x54\xfe\xff",5))die("carrier event commentary fingerprint");put32(p+1,(uint32_t)(uintptr_t)enter_commentary-(uint32_t)(uintptr_t)(p+5));
#ifndef CARRIER_EVENT_RETURN
 p=at(0x6f1b43);if(memcmp(p,"\x66\x81\xfd\x79\x1f",5))die("carrier event commentary return fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_carrier_event_message-(uint32_t)(uintptr_t)(p+5));
#else
#ifndef CARRIER_EVENT_RESUME
 carrier_event_caller_resume=at(0x713b90);p=at(0x713b87);if(memcmp(p,"\x66\xc7\x86\x98\x01\x00\x00\x11\x00",9))die("carrier event caller return fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_carrier_event_caller-(uint32_t)(uintptr_t)(p+5));memset(p+5,0x90,4);
#endif
#endif
#endif
#endif
#if defined(CARRIER_EVENT_RESUME) && !defined(RESTART6_DISPATCH)
 carrier_event_restart_resume=at(0x6c629f);p=at(0x6c6297);if(memcmp(p,"\x8a\x9f\xae\x8e\x00\x00\x84\xdb",8))die("carrier event restart fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_carrier_event_restart-(uint32_t)(uintptr_t)(p+5));memset(p+5,0x90,3);
#endif
#if defined(RESTART6_DISPATCH) && !defined(RESTART6_LAYOUT)
 restart6_dispatch_resume=at(0x6c68dd);p=at(0x6c68d6);if(memcmp(p,"\x0f\xbe\x87\xb2\x8e\x00\x00",7))die("restart6 dispatch fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_restart6_dispatch-(uint32_t)(uintptr_t)(p+5));p[5]=p[6]=0x90;
#endif
#if defined(RESTART6_LAYOUT) && !defined(RESTART6_TAKER)
 restart6_selector=at(0x6ceb90);p=at(0x6c49df);if(memcmp(p,"\xe8\xac\xa1\x00\x00",5))die("restart6 selector fingerprint");put32(p+1,(uint32_t)(uintptr_t)guard_restart6_selector-(uint32_t)(uintptr_t)(p+5));
#endif
#if defined(RESTART6_TAKER) && !defined(RESTART6_RESUME)
 restart6_taker_resume=at(0x6c49ea);p=at(0x6c49e4);if(memcmp(p,"\x8a\x96\xa8\x8e\x00\x00",6))die("restart6 taker fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_restart6_taker-(uint32_t)(uintptr_t)(p+5));p[5]=0x90;
#endif
#if defined(RESTART6_RESUME) && !defined(STATE6_CHOICE)
 p=at(0x710aaf);if(memcmp(p,"\xff\x24\x8d",3))die("restart6 player dispatch fingerprint");
 for(unsigned j=0;j<7;j++)restart6_player_targets[j]=get32(at(0x713d5c)+j*4);
 p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_restart6_player_dispatch-(uint32_t)(uintptr_t)(p+5));p[5]=p[6]=0x90;
#endif
#if defined(STATE6_CHOICE) && !defined(STATE6_ACTION)
 p=at(0x710f26);if(memcmp(p,"\x3b\xc5\x74\x0a\x81",5))die("state6 choice return fingerprint");
 p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_state6_choice-(uint32_t)(uintptr_t)(p+5));
#endif
#if defined(STATE6_ACTION) && !defined(STATE6_COMPLETE)
 p=at(0x710f81);if(memcmp(p,"\xe8\xca\x92\xfe\xff",5))die("state6 action call fingerprint");
 p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_state6_action-(uint32_t)(uintptr_t)(p+5));
#endif
#if defined(LATE_STRONG_ENTRY) && !defined(LATE_STRONG_CUBE)
 late_strong_entry_resume=at(0x712eb5);p=at(0x712eaf);
 if(memcmp(p,"\xd9\x86\x95\x00\x00\x00",6))die("late strong entry fingerprint");
 p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_late_strong_entry-(uint32_t)(uintptr_t)(p+5));p[5]=0x90;
#endif
#if defined(LATE_STRONG_CUBE) && !defined(RECEIVE_RECOVERY_DRAW)
 late_strong_cube_resume=at(0x712f04);p=at(0x712efe);
 if(memcmp(p,"\x8b\x8e\x9e\x01\x00\x00",6))die("late strong cube fingerprint");
 p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_late_strong_cube-(uint32_t)(uintptr_t)(p+5));p[5]=0x90;
#endif
#if defined(RECEIVE_RECOVERY_DRAW) && !defined(LOOSE_OPPONENT_MESSAGE)
 receive_recovery_draw_resume=at(0x6f9d18);p=at(0x6f9d13);
 if(memcmp(p,"\x0f\xbf\x56\x31\x52",5))die("receive recovery draw fingerprint");
 p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_receive_recovery_draw-(uint32_t)(uintptr_t)(p+5));
#endif
#ifdef LOOSE_OPPONENT_COMPLETE
 p=at(0x6f402e);if(memcmp(p,"\xe8\x3d\x2f\xfe\xff",5))die("opponent loose ball commentary fingerprint");
 put32(p+1,(uint32_t)(uintptr_t)enter_commentary-(uint32_t)(uintptr_t)(p+5));
#endif
 FlushInstructionCache(GetCurrentProcess(),image,image_size);
}

static LONG CALLBACK fault(EXCEPTION_POINTERS *p){
#ifdef REPLAY_GRAPH
 fprintf(stderr,"progress completed=%lu requested=%lu draws=%lu\n",(unsigned long)graph_completed_calls,(unsigned long)graph_requested_calls,(unsigned long)graph_draw_count);
#endif
 fprintf(stderr,"oracle fault code=%lx original=%08lx access=%08lx ecx=%08lx esi=%08lx\n",p->ExceptionRecord->ExceptionCode,(unsigned long)((uintptr_t)p->ExceptionRecord->ExceptionAddress-(uintptr_t)image+0x400000),(unsigned long)p->ExceptionRecord->ExceptionInformation[1],(unsigned long)p->ContextRecord->Ecx,(unsigned long)p->ContextRecord->Esi);ExitProcess(3);return EXCEPTION_CONTINUE_SEARCH;}
static void rng(uint32_t *v){v[0]=get32(at(0xad6c30));v[1]=(get32(at(0xde1f60))-(uint32_t)(uintptr_t)at(0xaa2454))/4;v[2]=get32(at(0xde1f5c));}
#ifdef REPLAY_GRAPH
static int run_graph(const char *input,const char *output){
 FILE*f=fopen(input,"rb");uint32_t h[7];if(!f||fread(h,4,7,f)!=7||h[0]!=0x31474c43||h[1]>32768)die("graph header");
 #ifdef DISPATCH_PREFIX
 graph_match_base=h[2];
 #endif
 uint32_t records[32768][3],allocated[1024],blocks=0;
 for(unsigned j=0;j<h[1];j++){
  if(fread(records[j],4,3,f)!=3)die("graph record header");uint32_t address=records[j][0],size=records[j][1],kind=records[j][2];
  if(!size||size>65536||kind>1||(uint64_t)address+size>0xffffffff)die("graph region");
  void*destination;
  if(kind)destination=at(address);else{
   for(uint32_t base=address&~65535u;base<address+size;base+=65536){
    unsigned k;for(k=0;k<blocks;k++)if(allocated[k]==base)break;
    if(k==blocks){if(blocks>=1024||VirtualAlloc((void*)(uintptr_t)base,65536,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE)!=(void*)(uintptr_t)base)die("graph region allocation");allocated[blocks++]=base;memset((void*)(uintptr_t)base,0xa5,65536);}
   }
   destination=(void*)(uintptr_t)address;
  }
  if(fread(destination,1,size,f)!=size)die("graph region bytes");
 }
 if(fgetc(f)!=EOF)die("graph trailing data");fclose(f);
 put32(at(0xad6c30),h[4]);put32(at(0xde1f60),(uint32_t)(uintptr_t)at(0xaa2454)+h[5]*4);put32(at(0xde1f5c),h[6]);put32(at(0xde2798),(uint32_t)(uintptr_t)at(0xad4130));
 unsigned short cw=h[3];__asm__ volatile("fninit\n fldcw %0"::"m"(cw));
 __asm__ volatile("movl %%fs:0,%0":"=r"(boundary_seh));
#ifdef PRESSURE_STEP
 HANDLE heap=HeapCreate(0,0,0);if(!heap)die("original private list heap");put32(at(0xde4400),(uint32_t)(uintptr_t)heap);put32(at(0xde4404),0);put32(at(0x967154),(uint32_t)(uintptr_t)HeapAlloc);put32(at(0x96715c),(uint32_t)(uintptr_t)HeapFree);
#endif
 const char *calls_env=getenv("CM_LOOP_CALLS");graph_requested_calls=calls_env?(uint32_t)strtoul(calls_env,NULL,10):1;
 if(graph_requested_calls<1||graph_requested_calls>55)die("loop call budget");
 if(setjmp(escape)==0){typedef uint32_t(__attribute__((thiscall))*Fn)(void*,int);
  for(;graph_completed_calls<graph_requested_calls;graph_completed_calls++){
#ifdef DISPATCH_PREFIX
   graph_dispatch_count=0;graph_dispatch_override=0;
#endif
#ifdef ACTION_QUEUE
   graph_commentary_active=0;
#endif
#ifdef ACTION_RISK
   graph_action_risk_active=0;
#endif
   uint32_t result=((Fn)at(0x6b98c0))((void*)(uintptr_t)h[2],1);if((result&255)!=1)die("unexpected graph loop return");
  }stopped_at=0;
 }
 uint32_t end[7]={stopped_at,0,0,0,graph_draw_count,graph_completed_calls,graph_requested_calls};size_t end_count=graph_requested_calls>1?7:5;rng(end+1);__asm__ volatile("fninit");
 f=fopen(output,"wb");if(!f||fwrite(h,4,7,f)!=7||fwrite(end,4,end_count,f)!=end_count)die("graph output header");
 for(unsigned j=0;j<h[1];j++){if(fwrite(records[j],4,3,f)!=3)die("graph output region");void*source=records[j][2]?at(records[j][0]):(void*)(uintptr_t)records[j][0];if(fwrite(source,1,records[j][1],f)!=records[j][1])die("graph output bytes");}
 if(fwrite(graph_draws,24,graph_draw_count,f)!=graph_draw_count)die("graph RNG output");
#ifdef FIRST_RISK
 if(fwrite(graph_risk_locals,4,6,f)!=6)die("graph first risk locals");
#endif
#ifdef DISPATCH_PREFIX
 uint32_t diagnostic[2]={0x31474c44,graph_dispatch_count};if(fwrite(diagnostic,4,2,f)!=2)die("dispatch diagnostic header");if(fwrite(graph_dispatch,12,diagnostic[1],f)!=diagnostic[1])die("dispatch diagnostic rows");
#endif
 if(fclose(f))die("graph output close");
 fprintf(stderr,"graph regions=%lu draws=%lu boundary=%08lx\n",(unsigned long)h[1],(unsigned long)graph_draw_count,(unsigned long)stopped_at);return 0;
}
#endif
int main(int argc,char **argv){
 if(argc!=4&&argc!=5)return 1;
#ifdef NEIGHBOR_STEP
 char observe[8];if(GetEnvironmentVariableA("CM_LOOP_NEIGHBOR_OBSERVER",observe,sizeof(observe))&&!strcmp(observe,"0"))graph_neighbor_observe=0;
#endif
 AddVectoredExceptionHandler(1,fault);load(argv[1]);
 FILE*t=fopen(argv[2],"rb");if(!t||fread(at(0xaa2454),1,204000,t)!=204000)die("RNG table");fclose(t);
#ifdef REPLAY_GRAPH
 if(argc==5)return run_graph(argv[3],argv[4]);
#endif
 unsigned char *a=VirtualAlloc((void*)(uintptr_t)0x20000000,N,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE);if(a!=(void*)(uintptr_t)0x20000000)die("fixed arena allocation");
 FILE*out=fopen(argv[3],"wb");if(!out)die("output");uint32_t header[]={0x504c4d43,36,N};fwrite(header,4,3,out);
 for(unsigned k=0;k<36;k++){
#ifdef REPLAY_GRAPH
  graph_draw_count=0;
#endif
  memset(a,0,N);unsigned index=(k%2)*20,p=0x4796+index*446,club=0x12000;
  for(unsigned j=0;j<40;j++){a[0x4796+j*446+0x19]=255;put32(a+0x4796+j*446+0x19e,0x20000000);}
  unsigned invalid=0x4796+3*446;a[invalid+0x19]=3;put32(a+invalid+0x19e,0);put32(a+0xf576,0x20000000+invalid);put32(a+0xf58e,0x20000000+invalid);
  a[p+0x19]=0;a[p+0x27]=k%2;a[p+0x2b]=(unsigned char)((int)(k%3)-1);
  put32(a+p+0x6d,0x20000000+club);put32(a+p+0x69,0x20013000);a[0x13000+0x5d]=10;a[club+0x5d]=251;a[club+0x25]=3;
  float weight=1000.0f,energy=(k%4==0?10.0f:79.0f),delta=1.0f;memcpy(a+p+0x4d,&weight,4);memcpy(a+p+0x59,&delta,4);memcpy(a+p+0x1a2,&energy,4);
  for(unsigned j=0;j<10;j++)a[p+0x10e + j]=(k+j)%9+1;
  a[p+1]=40;a[p+2]=20;a[p+0xff]=20;a[p+0x100]=30;put16(a+p+0x35,(uint16_t)(k%2?10000:7500));
  put32(a+0x4792,0x20011000);put32(a+0xf582,0x20000000+p);a[0xf638]=255;
  a[0x8eae]=k%2;a[0x8ea7]=4;a[0x8ea8]=k%12;put16(a+0x8ed4,495);
  put16(a+0x8ed0,k%20);put16(a+0x8ed2,k%3==0?65535:0);
  put32(a+0xf5aa,0x20000000+0x4796+((index+1)%40)*446);put32(a+0xf5a6,0x20000000+p);
  uint32_t row[9]={k,0,0x12345678+k*7919,k*17,31+k,0,0,0,0x6f4c62};
#ifdef FULL_CONDITION
  row[8]=0x6c3aa0;
  put32(a+0x8ebc,0x20014000);put32(a+0x8ec0,0x20014040);
  for(unsigned side=0;side<2;side++)for(unsigned slot=0;slot<11;slot++){
   unsigned dst=0x4796+(side*20+slot)*446;
   if(dst!=p)memcpy(a+dst,a+p,446);
   a[dst+0x19]=slot;a[dst+0x27]=side;
   unsigned sample=k*22+side*11+slot;
   const unsigned roles[]={1,2,4,8,16,32,64,0x884,0x84,0x804,0,3,6,12,24,48,96};
   put16(a+0x14000+side*0x40+slot*2,roles[sample%(sizeof(roles)/sizeof(*roles))]);
   const unsigned cond[]={4200,4251,5749,5750,6249,6250,6749,6750,7250,7251,7349,7350,7499,7500,7750,7751,8750,8751,9500,32760};
   put16(a+dst+0x35,cond[(sample/3)%20]);
   a[dst+0xf]=sample%6;a[dst+0x1f]=(sample%3==0?40:255);
   if(sample%3!=0){a[dst+4]=sample%31;a[dst+5]=sample%17;a[dst+7]=(sample/5)%29;a[dst+8]=(sample/7)%19;}
   if(sample%5==0)a[dst+6]=1;
   if(sample%7==0)a[dst+9]=2;
   if(sample%11==0)a[dst+3]=1;
   if(sample%13==0)a[dst+0xc]=sample%4+1;
   if(sample%17==0)a[dst+0x10]=1;
   if(sample%19==0)a[dst+0xb]=2;
  }
  a[0xf5bd]=k%5;a[0xf5f3]=(k/5)%5;a[0xf5bf]=k%4;a[0xf5f5]=(k/4)%4;
#ifdef QUEUE_PREP
  row[8]=0x6c30e0;
  put32(a+0x91de,0x20000000+0x4796+((k%11)*446));
  for(unsigned side=0;side<2;side++)for(unsigned slot=0;slot<11;slot++){
   unsigned dst=0x4796+(side*20+slot)*446;
   a[dst+0x103]=(slot+k)%12;
   a[dst+0x102]=(slot+side+k)%9;
   a[dst+0x104]=(slot%4)*7;a[dst+0x105]=(side*3+slot)%5;
   put16(a+dst+0x3b,(k%3==0?50:(slot*13+k)%100));
  }
#ifdef NEAREST_PREP
  row[8]=0x5b57c0;
  a[0x8ebb]=k%2;a[0x8e9b]=k%2?54:35;
  put32(a+0xf582,0);a[0x8eaa]=1;put16(a+0x8ed8,90);
  a[0x8ea7]=3;a[0x8ea8]=k%12;
  for(unsigned j=0;j<40;j++)a[0x4796+j*446+0x27]=j/20;
#ifdef LINKS_PREP
  row[8]=0x7103e0;
  put32(at(0xae23bc),0x20020000);
  put32(a+0x8ec4,0x20014000);put32(a+0x8ec8,0x20014040);
  for(unsigned j=0;j<40;j++){
   unsigned dst=0x4796+j*446,record=0x20000+j*110;
   put32(a+dst+0x69,0x20000000+record);put32(a+record,j);a[record+0x5d]=10;
  }
  for(unsigned side=0;side<2;side++)for(unsigned slot=0;slot<11;slot++){
   a[0x91e2+side*0x18e3+0x5b4+slot]=(slot<7?4:1);
   if(k%2 && slot<7)a[0x91e2+side*0x18e3+0x5b4+slot]|=16;
   put32(a+0x91e2+side*0x18e3+0x5bf+slot*4,(1-side)*20+(slot%2));
  }
#ifdef CANDIDATE_ENTRY
  row[8]=0x6bc030;put32(a+0x9766,0x4000);put32(a+0xb049,0x4000);
  for(unsigned side=0;side<2;side++)for(unsigned slot=7;slot<11;slot++)a[0x91e2+side*0x18e3+0x5b4+slot]=0;
#endif
#ifdef CANDIDATE_FULL
  put32(a+0x9766,0x4000);put32(a+0xb049,0x4000);
  put32(a+0xf56e,0x20040000);put32(a+0xf572,0x20041000);
  memset(a+0x40000,0x64,2376);memset(a+0x41000,0x64,2376);
  for(unsigned j=0;j<407;j++)put16(at(0xb67c30-406+j*2),0);
  put32(a+0xff000,0x314b4e4c);put32(a+0xff004,0x20070000);
  for(unsigned side=0;side<2;side++)for(unsigned slot=0;slot<11;slot++){
   unsigned dst=0x4796+(side*20+slot)*446,aux=0x30000+(side*20+slot)*70;
   a[0x91e2+side*0x18e3+0x5b4+slot]=slot<3?4:0;
   put32(a+dst+0x6d,0x20000000+aux);
   put16(a+aux+9,500+slot*31);put16(a+aux+11,600+slot*13);put16(a+aux+13,700+slot*17);
   a[aux+0x1a]=slot%7;a[aux+0x25]=3;
   a[dst+0x102]=3+slot%3;a[dst+0x103]=5+(slot/3)%3;
   a[dst+0x10a]=0;
#ifdef POSITION_NEIGHBOR
   put32(a+0x91e2+side*0x18e3+0x188b+slot*8,k%2?0:0x200000);
   a[dst+0x105]=2;a[dst+0x107]=k%3==0?1:slot%5;
#endif
   float skill=(float)(k%31);memcpy(a+dst+0xad,&skill,4);memcpy(a+dst+0xb1,&skill,4);
   unsigned cell=0x215e + (a[dst+0x103]+a[dst+0x102]*12)*90;
   unsigned count=a[cell+0x58+side]++;put32(a+cell+(side*11+count)*4,0x20000000+dst);
  }
  if(k%3==0)put32(a+0xf582,0x20000000+0x4796+20*446);
#endif
#endif
#endif
#endif
#endif
#ifdef QUEUE_RUN
  put16(a+0x8ed2,0);
#endif
  unsigned short cw=(unsigned short[]){0x007f,0x027f,0x037f}[k/12];row[1]=cw;
  put32(at(0xad6c30),row[2]);put32(at(0xde1f60),(uint32_t)(uintptr_t)at(0xaa2454)+row[3]*4);put32(at(0xde1f5c),row[4]);put32(at(0xde2798),(uint32_t)(uintptr_t)at(0xad4130));
  unsigned char *before=malloc(N);if(!before)die("input copy");memcpy(before,a,N);
  __asm__ volatile("fninit\n fldcw %0"::"m"(cw));
  __asm__ volatile("movl %%fs:0,%0":"=r"(boundary_seh));
#ifdef PRESSURE_STEP
 HANDLE heap=HeapCreate(0,0,0);if(!heap)die("original private list heap");put32(at(0xde4400),(uint32_t)(uintptr_t)heap);put32(at(0xde4404),0);put32(at(0x967154),(uint32_t)(uintptr_t)HeapAlloc);put32(at(0x96715c),(uint32_t)(uintptr_t)HeapFree);
#endif
 if(setjmp(escape)==0){typedef uint32_t(__attribute__((thiscall))*Fn)(void*,int);uint32_t result=((Fn)at(0x6b98c0))(a,1);if((result&255)!=1)die("unexpected loop return");stopped_at=0;}
  rng(row+5);__asm__ volatile("fninit");
#ifdef REPLAY_GRAPH
  if(k==0){fprintf(stderr,"case0 RNG entries=%lu\n",(unsigned long)graph_draw_count);for(unsigned j=graph_draw_count>12?graph_draw_count-12:0;j<graph_draw_count;j++)fprintf(stderr,"%08lx bound=%ld index=%lu\n",(unsigned long)graph_draws[j][0],(long)(int32_t)graph_draws[j][4],(unsigned long)graph_draws[j][2]);}
#endif
#ifdef REACTION_PREFIX
  row[8]=stopped_at;
#endif
  if(fwrite(row,4,9,out)!=9||fwrite(before,1,N,out)!=N||fwrite(a,1,N,out)!=N)die("write case");free(before);
 }
 if(fclose(out))die("close");puts("cases=36 original loop prefixes captured");return 0;
}
