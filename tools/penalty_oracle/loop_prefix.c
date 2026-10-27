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
static void stop_carrier_move(void){stopped_at=0x6f0ccf;escape_original();}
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
static void stop_selection(void){stopped_at=0x6fa490;escape_original();}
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
static uint32_t graph_match_base;
#ifdef RECEIVE_DIRECTION
static void stop_receive_direction_active(void){graph_dispatch_count=1;graph_dispatch[0][0]=0xe64;graph_dispatch[0][1]=4;uint32_t source=get32((unsigned char*)(uintptr_t)graph_match_base+0x477e);graph_dispatch[0][2]=source?0x20000000+source-graph_match_base:0;stopped_at=0x6e996e;escape_original();}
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
 for(unsigned j=0;j<10;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=ats[j];row[1]=4;row[2]=fields[j];}stopped_at=0x6f6dac;escape_original();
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
__attribute__((naked)) static void guard_receive_low(void){__asm__ volatile("cmpw $90,%di\n jle _stop_accept_return\n movl 0x19e(%esi),%eax\n jmp *_receive_low_resume");}
#endif
#ifdef ACTION_CALL
static uint32_t graph_action_args[7],graph_action_context_active;
#ifdef ACTION_MESSAGE
static uint32_t graph_message[8];
#ifdef ACTION_SCAN
__attribute__((used)) static uint32_t graph_ball_frame,graph_ball_source,graph_ball_x,graph_ball_y,graph_ball_target;
static uint32_t graph_intercept[5];
#ifdef INTERCEPT_PREFIX
__attribute__((used)) static uint32_t graph_intercept_values[4];
#ifdef INTERCEPT_REJECT
__attribute__((naked,used)) static void guard_intercept_reject(void){__asm__ volatile("movl %edi,_graph_intercept_values\n movl %ebx,_graph_intercept_values+4\n movl %ebp,_graph_intercept_values+8\n movl 16(%esp),%eax\n movl %eax,_graph_intercept_values+12\n addl $552,%esp\n movl %esi,%ecx\n jmp _stop_ball_scan");}
#endif
__attribute__((naked,used)) static void guard_intercept_prefix(void){__asm__ volatile("movl %edi,_graph_intercept_values\n movl %ebx,_graph_intercept_values+4\n addl $552,%esp\n movl %esi,%ecx\n jmp _stop_ball_scan");}
#endif
static void *graph_ball_entry;
#ifdef ACTION_SCAN_RETURN
__attribute__((naked,used)) static void guard_ball_scan(void){__asm__ volatile("addl $552,%esp\n movl %esi,%ecx\n jmp _stop_ball_scan");}
#endif
__attribute__((naked)) static void enter_ball_scan(void){__asm__ volatile("leal 32(%esp),%eax\n movl %eax,_graph_ball_frame\n movl %esi,_graph_ball_source\n movl %ebx,_graph_ball_x\n movl %ebp,_graph_ball_y\n movl %edi,_graph_ball_target\n jmp *_graph_ball_entry");}
__attribute__((used)) static void capture_intercept(uint32_t source,uint32_t *args){graph_intercept[0]=0x20000000+source-graph_match_base;graph_intercept[1]=args[1]&65535;graph_intercept[2]=args[2]&255;graph_intercept[3]=args[3];graph_intercept[4]=args[4]&255;
#ifdef INTERCEPT_PREFIX
 graph_intercept_values[0]&=65535;graph_intercept_values[1]&=255;
#ifdef INTERCEPT_REJECT
 graph_intercept_values[2]&=65535;graph_intercept_values[3]&=65535;
#ifdef INTERCEPT_COMPLETE
 graph_dispatch_override=0x6f6040;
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
 stopped_at=0x6d6f70;escape_original();
}
#endif
__attribute__((naked)) static void enter_commentary(void){__asm__ volatile("pushfl\n pushal\n leal 40(%esp),%eax\n pushl %ecx\n pushl %eax\n call _arm_commentary\n addl $8,%esp\n popal\n popfl\n jmp *_graph_commentary_entry");}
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
 for(unsigned j=0;j<8;j++){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=choice_fields[j][0];row[1]=choice_fields[j][1];row[2]=0;memcpy(row+2,frame+row[0],row[1]);if(row[0]==0x58&&row[2])row[2]=0x20000000+row[2]-graph_match_base;}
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
 if(state<2||(state<4&&distance>1.41)){uint32_t *row=graph_dispatch[graph_dispatch_count++];row[0]=0xaa;row[1]=2;row[2]=0;memcpy(row+2,frame+0xaa,2);}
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
__attribute__((naked,used)) static void stop_action(void){__asm__ volatile("movl %esp,%ecx\n pushl %ebp\n pushl %eax\n pushl %esi\n pushl %edi\n pushl %ebx\n"
#if defined(SELECTOR_INIT) && !defined(SELECTOR_RETURN)
 " pushl %ebp\n"
#else
 " pushl %esi\n"
#endif
 " pushl %ecx\n call _capture_action");}
#endif
#ifdef SPECIAL_GATE
__attribute__((naked)) static void stop_special_rare(void){__asm__ volatile("movl $0x6fcf2c,_graph_dispatch_override\n jmp _stop_action");}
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
#ifdef SCORE_GATE
__attribute__((naked)) static void stop_score_zero(void){__asm__ volatile("movl $0x71272c,_graph_dispatch_override\n jmp _stop_dispatch_prefix");}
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
static void stop_dispatch(void){stopped_at=0x7109f0;escape_original();}
static void stop_after_player(void){stopped_at=0x6ba3a9;escape_original();}
#endif
#ifdef REPLAY_GRAPH
static void rng(uint32_t *v);
static uint32_t graph_draws[65536][6],graph_draw_count,graph_completed_calls,graph_requested_calls;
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
 unsigned char *active=at(0x6e996e);if(memcmp(active,"\x8a\x4f\x27\x8b\x6c\x24\x2c",7))die("direction active fingerprint");active[0]=0xe9;put32(active+1,(uint32_t)(uintptr_t)stop_receive_direction_active-(uint32_t)(uintptr_t)(active+5));
#endif
#ifdef STRONG_SKILL
 graph_strong_resume=at(0x7130af);graph_strong_start_resume=at(0x712e29);unsigned char *strong=at(0x712e20);if(memcmp(strong,"\x8a\x4e\x27\x8a\x86\x02\x01\x00\x00",9))die("strong entry fingerprint");strong[0]=0xe9;put32(strong+1,(uint32_t)(uintptr_t)enter_strong_skill-(uint32_t)(uintptr_t)(strong+5));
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
 unsigned char *rare=at(0x6fcf2c);if(memcmp(rare,"\x8a\x46\x27\x84\xc0",5))die("special rare fingerprint");rare[0]=0xe9;put32(rare+1,(uint32_t)(uintptr_t)stop_special_rare-(uint32_t)(uintptr_t)(rare+5));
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
 p=at(0x71272c);if(memcmp(p,"\x8a\x46\x27\x3c\x01",5))die("score zero fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_score_zero-(uint32_t)(uintptr_t)(p+5));
#endif

#ifdef NEIGHBOR_STEP
 if(graph_neighbor_observe){
 p=at(0x7122c0);if(memcmp(p,"\xE8\xBB\xAB\xFA\xFF",5))die("neighbor call fingerprint");put32(p+1,(uint32_t)(uintptr_t)call_move_neighbor-(uint32_t)(uintptr_t)(p+5));
 p=at(0x6bd536);if(memcmp(p,"\xD8\x54\x24\x34\xDF\xE0",6))die("neighbor score fingerprint");p[0]=0xe8;put32(p+1,(uint32_t)(uintptr_t)observe_neighbor_score-(uint32_t)(uintptr_t)(p+5));p[5]=0x90;
 }
#endif

#ifdef POST_KEEPER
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
 unsigned char *unopposed_call=at(0x6f9c02);if(memcmp(unopposed_call,"\xE8\x69\xD3\xFD\xFF",5))die("unopposed commentary caller fingerprint");put32(unopposed_call+1,(uint32_t)(uintptr_t)enter_commentary-(uint32_t)(uintptr_t)(unopposed_call+5));
#endif
 p=at(0x6f6040);if(memcmp(p,"\x8b\x7c\x24\x10\x8d\x44\x24\x1c",8))die("intercept accepted fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_intercept_reject-(uint32_t)(uintptr_t)(p+5));
#elif defined(INTERCEPT_REJECT)
 p=at(0x6f6028);if(memcmp(p,"\x5f\x5e\x5d\x5b\x81\xc4\x18\x02\x00\x00",10))die("intercept reject fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_intercept_reject-(uint32_t)(uintptr_t)(p+5));
#elif defined(INTERCEPT_PREFIX)
 p=at(0x6f5e02);if(memcmp(p,"\x8b\x8e\x9e\x01\x00\x00",6))die("intercept prefix fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_intercept_prefix-(uint32_t)(uintptr_t)(p+5));
#else
 p=at(0x6f5c4e);if(memcmp(p,"\x8a\x80\xae\x8e\x00\x00",6))die("intercept post-rejection fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)guard_ball_scan-(uint32_t)(uintptr_t)(p+5));
#endif
#endif
#ifdef MOVEMENT_PREFIX
 p=at(0x6f0ccf);if(memcmp(p,"\xD9\x46\x4D\xE8",4))die("carrier movement fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)(uintptr_t)stop_carrier_move-(uint32_t)(uintptr_t)(p+5));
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
 for(unsigned j=0;j<sizeof(sites)/sizeof(*sites);j++){p=at(sites[j]);int32_t relative;memcpy(&relative,p+1,4);if(p[0]!=0xe8||p+5+relative!=at(0x90cfc0))die("RNG call fingerprint");put32(p+1,(uint32_t)(uintptr_t)graph_bounded-(uint32_t)(uintptr_t)(p+5));}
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
