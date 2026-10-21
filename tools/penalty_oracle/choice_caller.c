/* Full original candidate choice in a rebased private PE mapping.
 * Baseline calls run before observation hooks are installed. */
#define main unused_penalty_main
#include "main.c"
#undef main
static unsigned char *image;
static void *va(uint32_t address){return image+address-0x400000;}
#pragma pack(push,1)
typedef struct {uint32_t site,depth,candidate;int32_t bound,result;uint32_t before[3],after[3];} Draw;
typedef struct {uint32_t site,candidate;unsigned char raw[10];uint32_t low,high;} Numeric;
typedef struct {uint32_t candidate,outputs;int32_t old_score,new_score;} Proposal;
typedef struct {uint32_t site,candidate,club;int32_t selector,mode;uint32_t result,parent_calls,available05_calls,available06_calls;} External;
typedef struct {uint32_t candidate,distance,tactic;int32_t bound,quality;uint32_t goal_called,goal;int32_t goal_bound,goal_quality,manager_context,manager_four,manager_adjustment,manager_quality;uint32_t roster_called,roster_index;int32_t position_context,position_four,position_adjustment;uint32_t box,gate_called;int32_t gate_product,gate_bound,gate_result;uint64_t gate_threshold;uint32_t neighbor_called,neighbor_io,neighbor_result,neighbor_before[3],neighbor_after[3],target,distance_after;int32_t quality_after;uint32_t lane_before[3],lane_start,lane_after[3],lane_end,lane_flags;int32_t lane_quality;uint32_t target_distance,density_count;int32_t density_quality;uint32_t density_power_called;int32_t density_bonus;uint32_t action_coords,action_argument,action_return,action_before[3],action_start,action_after[3],action_end;int32_t action_quality;uint32_t selector_called;int32_t selector_bonus,selector_quality;uint32_t pressure_branch,pressure_coefficient;int32_t pressure_four,pressure_secondary;uint32_t tactic_before[3],tactic_start,tactic_after[3],tactic_end,tactic_reached;int32_t tactic_quality,tactic_four,tactic_secondary,tactic_adjustment;uint32_t box_reached,box_mask;int32_t box_square,box_linear,box_quality;uint32_t cross_reached,cross_called,cross_mask;int32_t cross_first,cross_second,cross_four,cross_adjustment,cross_context,cross_quality;uint32_t route_reached,route_mask,route_distance;int32_t route_quality,route_four,route_adjustment,route_secondary;uint32_t near_reached,near_mask,near_queries,near_results;int32_t near_quality;} Initial;
#pragma pack(pop)
static Initial initial_events[40];static unsigned initial_count;void *initial_trampoline,*goal_trampoline,*manager_trampoline,*position_trampoline,*neighbor_end_trampoline,*lane_trampoline,*density_trampoline,*action_trampoline,*selector_trampoline,*pressure_trampoline,*tactic_trampoline,*box_end_trampoline,*cross_trampoline,*route_trampoline,*near_trampoline;
static External external_events[256];static unsigned external_count;volatile uint32_t parent_calls,available05_calls,available06_calls;void *parent_trampoline,*available05_trampoline,*available06_trampoline;
static Proposal proposals[64];static unsigned proposal_count;void *proposal_trampoline;
static Draw draws[65536];static Numeric numerics[65536];static unsigned draw_count,numeric_count,depth;static unsigned char *arena;void *candidate_pointer,*candidate_trampoline;
static void put32(void *p,uint32_t v){memcpy(p,&v,4);}static uint32_t get32(const void *p){uint32_t v;memcpy(&v,p,4);return v;}
static void put16(void *p,uint16_t v){memcpy(p,&v,2);}static void putfloat(void *p,float v){memcpy(p,&v,4);}
static uint32_t candidate(void){if(!candidate_pointer)return UINT32_MAX;uintptr_t d=(uintptr_t)candidate_pointer-(uintptr_t)(arena+0x4796);if(d%446||d/446>=40)die("candidate identity");return d/446;}
static void state(uint32_t *v){uint32_t cursor=get32(va(0xde1f60));v[0]=get32(va(0xad6c30));v[1]=(cursor-(uint32_t)va(0xaa2454))/4;v[2]=get32(va(0xde1f5c));if(cursor<(uint32_t)va(0xaa2454)||v[1]>=51000||(cursor-(uint32_t)va(0xaa2454))%4)die("RNG cursor");}
static void reset_rng(const uint32_t *v){put32(va(0xad6c30),v[0]);put32(va(0xde1f60),(uint32_t)va(0xaa2454)+v[1]*4);put32(va(0xde1f5c),v[2]);put32(va(0xde2798),(uint32_t)va(0xad4130));}
static int __cdecl observe_rng(int bound){if(draw_count>=65536||depth>=64)die("RNG trace capacity");Draw *d=draws+draw_count++;d->site=(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5;d->depth=depth++;d->candidate=candidate();d->bound=bound;if(d->site==0x6c7293){if(!initial_count)die("gate checkpoint");Initial *e=initial_events+initial_count-1;unsigned char *frame=(unsigned char*)__builtin_frame_address(0)+12;e->gate_called=1;e->gate_product=(int32_t)get32(frame+0x64);e->gate_bound=bound;memcpy(&e->gate_threshold,frame+0x84,8);}state(d->before);typedef int (__cdecl *Fn)(int);d->result=((Fn)va(0x90cfc0))(bound);state(d->after);if(d->site==0x6c7293)initial_events[initial_count-1].gate_result=d->result;if(d->site==0x6c7909){Initial *e=initial_events+initial_count-1;state(e->tactic_after);e->tactic_end=draw_count;}depth--;return d->result;}
static uint64_t __cdecl observe_numeric(void){if(numeric_count>=65536)die("numeric trace capacity");Numeric *n=numerics+numeric_count++;n->site=(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5;n->candidate=candidate();__asm__ volatile("fstpt %0\n fldt %0":"=m"(n->raw));typedef uint64_t (__cdecl *Fn)(void);uint64_t result=((Fn)va(0x945640))();n->low=result;n->high=result>>32;if(n->site==0x6c802f)initial_events[initial_count-1].near_mask|=1;if(n->site==0x6c8069)initial_events[initial_count-1].near_mask|=2;if(n->site==0x6c810c)initial_events[initial_count-1].near_mask|=4;if(n->site==0x6c820a)initial_events[initial_count-1].near_mask|=8;if(n->site==0x6c7df5)initial_events[initial_count-1].route_mask|=1;if(n->site==0x6c7e64)initial_events[initial_count-1].route_mask|=2;if(n->site==0x6c7f61)initial_events[initial_count-1].route_mask|=4;if(n->site==0x6c7f86)initial_events[initial_count-1].route_mask|=8;if(n->site==0x6c7b15)initial_events[initial_count-1].cross_mask|=1;if(n->site==0x6c7b30)initial_events[initial_count-1].cross_mask|=2;if(n->site==0x6c7b67)initial_events[initial_count-1].cross_mask|=4;if(n->site==0x6c7a6f){Initial *e=initial_events+initial_count-1;e->box_mask|=1;e->box_square=(int32_t)result;}if(n->site==0x6c7aa1){Initial *e=initial_events+initial_count-1;e->box_mask|=2;e->box_linear=(int32_t)result;}if(n->site==0x6c784e)initial_events[initial_count-1].pressure_branch=1;if(n->site==0x6c78cb)initial_events[initial_count-1].pressure_branch=2;if(n->site==0x6c77f6){if(!initial_count)die("selector numeric");initial_events[initial_count-1].selector_called=1;initial_events[initial_count-1].selector_bonus=(int32_t)result;}if(n->site==0x6c76b9){if(!initial_count)die("density numeric");initial_events[initial_count-1].density_power_called=1;initial_events[initial_count-1].density_bonus=(int32_t)result;}return result;}
__attribute__((naked)) static void observe_candidate(void){__asm__ volatile("movl 40(%esp),%ecx\n movl %ecx,_candidate_pointer\n jmp *_candidate_trampoline");}
__attribute__((used,noinline)) static void capture_proposal(int old_score,int new_score,unsigned action,unsigned char *frame){if(proposal_count>=64)die("proposal capacity");Proposal *p=proposals+proposal_count++;p->candidate=candidate();p->outputs=(action&255)|((unsigned)frame[0x13]<<8)|((unsigned)frame[0x40]<<16)|((unsigned)frame[0x2c]<<24);p->old_score=old_score;p->new_score=new_score;}
__attribute__((naked)) static void observe_proposal(void){__asm__ volatile("pushfl\n pushal\n leal 36(%esp),%ebx\n pushl %ebx\n pushl %edx\n pushl %ecx\n pushl (%eax)\n call _capture_proposal\n addl $16,%esp\n popal\n popfl\n jmp *_proposal_trampoline");}
static void *__attribute__((thiscall)) observe_external(void *object,void *club,int selector,int mode){
 if(external_count>=256)die("external trace capacity");External *e=external_events+external_count++;e->site=(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5;e->candidate=candidate();uintptr_t delta=(uintptr_t)club-(uintptr_t)(arena+0x16000);if(delta%581||delta/581>=2)die("club identity");e->club=delta/581;e->selector=selector;e->mode=mode;uint32_t a=parent_calls,b=available05_calls,c=available06_calls;
 typedef void *(__attribute__((thiscall)) *Fn)(void *,void *,int,int);void *result=((Fn)va(0x897dc0))(object,club,selector,mode);e->result=0;if(result){uintptr_t d=(uintptr_t)result-(uintptr_t)(arena+0x14000);if(d%110||d/110>=40)die("external record identity");e->result=d/110+1;}e->parent_calls=parent_calls-a;e->available05_calls=available05_calls-b;e->available06_calls=available06_calls-c;return result;
}
__attribute__((naked)) static void observe_parent(void){__asm__ volatile("pushfl\n incl _parent_calls\n popfl\n jmp *_parent_trampoline");}
__attribute__((naked)) static void observe_available05(void){__asm__ volatile("pushfl\n incl _available05_calls\n popfl\n jmp *_available05_trampoline");}
__attribute__((naked)) static void observe_available06(void){__asm__ volatile("pushfl\n incl _available06_calls\n popfl\n jmp *_available06_trampoline");}
__attribute__((used,noinline)) static void capture_initial(unsigned char *frame){if(initial_count>=40)die("initial checkpoint capacity");Initial *e=initial_events+initial_count++;memset(e,0,sizeof(*e));e->roster_index=UINT32_MAX;e->candidate=candidate();e->distance=get32(frame+0x20);e->tactic=get32(frame+0x54)&65535;e->bound=(int32_t)get32(frame+0x34);e->quality=(int32_t)get32(frame+0x1c);}
__attribute__((naked)) static void observe_initial(void){__asm__ volatile("pushfl\n pushal\n leal 36(%esp),%eax\n pushl %eax\n call _capture_initial\n addl $4,%esp\n popal\n popfl\n jmp *_initial_trampoline");}
static unsigned char __attribute__((thiscall)) observe_goal(void *match,void *player){
 typedef unsigned char (__attribute__((thiscall)) *Fn)(void *,void *);unsigned char result=((Fn)va(0x6cb780))(match,player);
 if(!initial_count||initial_events[initial_count-1].candidate!=candidate())die("goal identity");Initial *e=initial_events+initial_count-1;e->goal_called=1;e->goal=result;return result;
}
__attribute__((used,noinline)) static void capture_goal(unsigned char *frame){if(!initial_count)die("goal checkpoint");Initial *e=initial_events+initial_count-1;if(e->candidate!=candidate())die("goal candidate");e->goal_bound=(int32_t)get32(frame+0x34);e->goal_quality=(int32_t)get32(frame+0x1c);}
__attribute__((naked)) static void observe_goal_end(void){__asm__ volatile("pushfl\n pushal\n leal 36(%esp),%eax\n pushl %eax\n call _capture_goal\n addl $4,%esp\n popal\n popfl\n jmp *_goal_trampoline");}
static void *__attribute__((thiscall)) observe_roster(void *object,void *target){typedef void *(__attribute__((thiscall)) *Fn)(void *,void *);void *result=((Fn)va(0x6e1cd0))(object,target);if(!initial_count)die("roster checkpoint");Initial *e=initial_events+initial_count-1;if(e->candidate!=candidate())die("roster candidate");e->roster_called=1;e->roster_index=UINT32_MAX;if(result){uintptr_t d=(uintptr_t)result-get32((unsigned char*)object+0x23);if(d%446||d/446>=20)die("roster result identity");e->roster_index=d/446;}return result;}
__attribute__((used,noinline)) static void capture_manager(unsigned char *frame){if(!initial_count)die("manager checkpoint");Initial *e=initial_events+initial_count-1;if(e->candidate!=candidate())die("manager candidate");e->manager_context=(int32_t)get32(frame+0x3c);e->manager_four=(int32_t)get32(frame+0x30);e->manager_adjustment=(int32_t)get32(frame+0x38);e->manager_quality=(int32_t)get32(frame+0x1c);}
__attribute__((naked)) static void observe_manager_end(void){__asm__ volatile("pushfl\n pushal\n leal 36(%esp),%eax\n pushl %eax\n call _capture_manager\n addl $4,%esp\n popal\n popfl\n jmp *_manager_trampoline");}
static unsigned char __attribute__((thiscall)) observe_box(void *player,int selector){typedef unsigned char (__attribute__((thiscall)) *Fn)(void *,int);unsigned char result=((Fn)va(0x6f5b20))(player,selector);if(!initial_count)die("box checkpoint");initial_events[initial_count-1].box=result;return result;}
__attribute__((used,noinline)) static void capture_position(unsigned char *frame){if(!initial_count)die("position checkpoint");Initial *e=initial_events+initial_count-1;if(e->candidate!=candidate())die("position candidate");e->position_context=(int32_t)get32(frame+0x3c);e->position_four=(int32_t)get32(frame+0x30);e->position_adjustment=(int32_t)get32(frame+0x38);}
__attribute__((naked)) static void observe_position_end(void){__asm__ volatile("pushfl\n pushal\n leal 36(%esp),%eax\n pushl %eax\n call _capture_position\n addl $4,%esp\n popal\n popfl\n jmp *_position_trampoline");}
static unsigned char __attribute__((thiscall)) observe_gate_neighbor(void *match,void *player,void *x,void *y,int flags){typedef unsigned char (__attribute__((thiscall)) *Fn)(void *,void *,void *,void *,int);if(!initial_count)die("neighbor checkpoint");Initial *e=initial_events+initial_count-1;e->neighbor_called=1;unsigned char incoming_x=*(unsigned char*)x,incoming_y=*(unsigned char*)y;state(e->neighbor_before);unsigned char result=((Fn)va(0x6bce80))(match,player,x,y,flags);e->neighbor_result=result;if(!((unsigned char*)player)[0x105]&&!((unsigned char*)player)[0x107]){if(result||*(unsigned char*)x!=incoming_x||*(unsigned char*)y!=incoming_y)die("neighbor preserved outputs");e->neighbor_io=0;}else e->neighbor_io=(uint32_t)*(unsigned char*)x<<16|(uint32_t)*(unsigned char*)y<<24;state(e->neighbor_after);return result;}
__attribute__((used,noinline)) static void capture_neighbor_end(unsigned char *frame){if(!initial_count)die("neighbor end");Initial *e=initial_events+initial_count-1;if(e->candidate!=candidate())die("neighbor end identity");e->target=frame[0x40]|((uint32_t)frame[0x2c]<<8)|((uint32_t)frame[0x13]<<16);e->distance_after=get32(frame+0x20);e->quality_after=(int32_t)get32(frame+0x1c);state(e->lane_before);e->lane_start=draw_count;}
__attribute__((naked)) static void observe_neighbor_end(void){__asm__ volatile("pushfl\n pushal\n leal 36(%esp),%eax\n pushl %eax\n call _capture_neighbor_end\n addl $4,%esp\n popal\n popfl\n jmp *_neighbor_end_trampoline");}

__attribute__((used,noinline)) static void capture_lane(unsigned char *frame){if(!initial_count)die("lane checkpoint");Initial *e=initial_events+initial_count-1;if(e->candidate!=candidate())die("lane identity");state(e->lane_after);e->lane_end=draw_count;e->lane_flags=frame[0x10]|((uint32_t)frame[0x11]<<8)|((uint32_t)frame[0x12]<<16);e->lane_quality=(int32_t)get32(frame+0x1c);e->target_distance=get32(frame+0x24);}
__attribute__((naked)) static void observe_lane_end(void){__asm__ volatile("pushfl\n pushal\n leal 36(%esp),%eax\n pushl %eax\n call _capture_lane\n addl $4,%esp\n popal\n popfl\n jmp *_lane_trampoline");}
__attribute__((used,noinline)) static void capture_density(unsigned char *frame){if(!initial_count)die("density checkpoint");Initial *e=initial_events+initial_count-1;e->density_count=get32(frame+0x84);e->density_quality=(int32_t)get32(frame+0x1c);state(e->action_before);e->action_start=draw_count;}
__attribute__((naked)) static void observe_density_end(void){__asm__ volatile("pushfl\n pushal\n leal 36(%esp),%eax\n pushl %eax\n call _capture_density\n addl $4,%esp\n popal\n popfl\n jmp *_density_trampoline");}
static unsigned char __attribute__((thiscall)) observe_action(void *subject,int action,int sx,int sy,int tx,int ty,float argument,void *output){typedef unsigned char (__attribute__((thiscall)) *Fn)(void *,int,int,int,int,int,float,void *);if(!initial_count||action!=0x5d||subject!=(void*)get32(arena+0xf582))die("action caller ABI");Initial *e=initial_events+initial_count-1;e->action_coords=(uint8_t)sx|((uint32_t)(uint8_t)sy<<8)|((uint32_t)(uint8_t)tx<<16)|((uint32_t)(uint8_t)ty<<24);memcpy(&e->action_argument,&argument,4);unsigned char result=((Fn)va(0x713e90))(subject,action,sx,sy,tx,ty,argument,output);uint16_t word;memcpy(&word,output,2);e->action_return=result|((uint32_t)word<<8);return result;}
__attribute__((used,noinline)) static void capture_action(unsigned char *frame){if(!initial_count)die("action checkpoint");Initial *e=initial_events+initial_count-1;state(e->action_after);e->action_end=draw_count;e->action_quality=(int32_t)get32(frame+0x1c);}
__attribute__((naked)) static void observe_action_end(void){__asm__ volatile("pushfl\n pushal\n leal 36(%esp),%eax\n pushl %eax\n call _capture_action\n addl $4,%esp\n popal\n popfl\n jmp *_action_trampoline");}
__attribute__((used,noinline)) static void capture_selector(unsigned char *frame){if(!initial_count)die("selector checkpoint");initial_events[initial_count-1].selector_quality=(int32_t)get32(frame+0x1c);}
__attribute__((naked)) static void observe_selector_end(void){__asm__ volatile("pushfl\n pushal\n leal 36(%esp),%eax\n pushl %eax\n call _capture_selector\n addl $4,%esp\n popal\n popfl\n jmp *_selector_trampoline");}
__attribute__((used,noinline)) static void capture_pressure(unsigned char *frame){if(!initial_count)die("pressure checkpoint");Initial *e=initial_events+initial_count-1;e->pressure_coefficient=get32(frame+0x48);e->pressure_four=(int32_t)get32(frame+0x30);e->pressure_secondary=(int32_t)get32(frame+0x44);state(e->tactic_before);e->tactic_start=draw_count;state(e->tactic_after);e->tactic_end=draw_count;e->tactic_quality=(int32_t)get32(frame+0x1c);e->tactic_four=e->pressure_four;e->tactic_secondary=e->pressure_secondary;e->tactic_adjustment=(int32_t)get32(frame+0x38);}
__attribute__((naked)) static void observe_pressure_end(void){__asm__ volatile("pushfl\n pushal\n leal 36(%esp),%eax\n pushl %eax\n call _capture_pressure\n addl $4,%esp\n popal\n popfl\n jmp *_pressure_trampoline");}
__attribute__((used,noinline)) static void capture_tactic(unsigned char *frame){if(!initial_count)die("tactic checkpoint");Initial *e=initial_events+initial_count-1;e->tactic_reached=1;state(e->tactic_after);e->tactic_end=draw_count;e->tactic_quality=(int32_t)get32(frame+0x1c);e->tactic_four=(int32_t)get32(frame+0x30);e->tactic_secondary=(int32_t)get32(frame+0x44);e->tactic_adjustment=(int32_t)get32(frame+0x38);}
__attribute__((naked)) static void observe_tactic_end(void){__asm__ volatile("pushfl\n pushal\n leal 36(%esp),%eax\n pushl %eax\n call _capture_tactic\n addl $4,%esp\n popal\n popfl\n jmp *_tactic_trampoline");}
__attribute__((used,noinline)) static void capture_box_end(unsigned char *frame){if(!initial_count)die("box-end checkpoint");Initial *e=initial_events+initial_count-1;e->box_reached=1;e->box_quality=(int32_t)get32(frame+0x1c);}
__attribute__((naked)) static void observe_box_end(void){__asm__ volatile("pushfl\n pushal\n leal 36(%esp),%eax\n pushl %eax\n call _capture_box_end\n addl $4,%esp\n popal\n popfl\n jmp *_box_end_trampoline");}
static unsigned char __attribute__((thiscall)) observe_cross(void *match,void *subject,int x,int y){typedef unsigned char (__attribute__((thiscall)) *Fn)(void *,void *,int,int);unsigned char result=((Fn)va(0x6cb9b0))(match,subject,x,y);if(!initial_count)die("cross checkpoint");initial_events[initial_count-1].cross_called=result;return result;}
__attribute__((used,noinline)) static void capture_cross(unsigned char *frame){if(!initial_count)die("cross end");Initial *e=initial_events+initial_count-1;e->cross_reached=1;e->cross_first=(int32_t)get32(frame+0x4c);e->cross_second=(int32_t)get32(frame+0x50);e->cross_four=(int32_t)get32(frame+0x30);e->cross_adjustment=(int32_t)get32(frame+0x38);e->cross_context=(int32_t)get32(frame+0x3c);e->cross_quality=(int32_t)get32(frame+0x1c);}
__attribute__((naked)) static void observe_cross_end(void){__asm__ volatile("pushfl\n pushal\n leal 36(%esp),%eax\n pushl %eax\n call _capture_cross\n addl $4,%esp\n popal\n popfl\n jmp *_cross_trampoline");}
__attribute__((used,noinline)) static void capture_route(unsigned char *frame,int quality){if(!initial_count)die("route checkpoint");Initial *e=initial_events+initial_count-1;e->route_reached=1;e->route_distance=get32(frame+0x20);e->route_quality=quality;e->route_four=(int32_t)get32(frame+0x30);e->route_adjustment=(int32_t)get32(frame+0x38);e->route_secondary=(int32_t)get32(frame+0x44);}
__attribute__((naked)) static void observe_route_end(void){__asm__ volatile("pushfl\n pushal\n leal 36(%esp),%eax\n pushl %ebp\n pushl %eax\n call _capture_route\n addl $8,%esp\n popal\n popfl\n jmp *_route_trampoline");}
static unsigned char __attribute__((thiscall)) observe_forward_neighbor(void *match,void *player){typedef unsigned char (__attribute__((thiscall)) *Fn)(void *,void *);unsigned char result=((Fn)va(0x6cbad0))(match,player);if(!initial_count)die("near neighbor");Initial *e=initial_events+initial_count-1;e->near_queries|=1;if(result)e->near_results|=1;return result;}
static unsigned char __attribute__((thiscall)) observe_forward_roster(void *match,void *player,int ignore){typedef unsigned char (__attribute__((thiscall)) *Fn)(void *,void *,int);unsigned char result=((Fn)va(0x6bd5b0))(match,player,ignore);if(!initial_count||ignore)die("near roster");Initial *e=initial_events+initial_count-1;e->near_queries|=2;if(result)e->near_results|=2;return result;}
__attribute__((used,noinline)) static void capture_near(unsigned char *frame){if(!initial_count)die("near end");Initial *e=initial_events+initial_count-1;e->near_reached=1;e->near_quality=(int32_t)get32(frame+0x1c);}
__attribute__((naked)) static void observe_near_end(void){__asm__ volatile("pushfl\n pushal\n leal 36(%esp),%eax\n pushl %eax\n call _capture_near\n addl $4,%esp\n popal\n popfl\n jmp *_near_trampoline");}
typedef struct {unsigned char *site;unsigned length;unsigned char before[16],after[16];} Patch;
static Patch patches[128];static unsigned patch_count;
static void call_hook(uint32_t site,uint32_t target,void *observer){Patch *p=patches+patch_count++;if(patch_count>128)die("patch capacity");p->site=va(site);p->length=5;memcpy(p->before,p->site,5);if(p->before[0]!=0xe8||get32(p->before+1)+site+5!=target)die("call fingerprint");memcpy(p->after,p->before,5);put32(p->after+1,(uint32_t)observer-(uint32_t)p->site-5);}
static void hooks(int enabled){for(unsigned i=0;i<patch_count;i++)memcpy(patches[i].site,enabled?patches[i].after:patches[i].before,patches[i].length);FlushInstructionCache(GetCurrentProcess(),va(0x400000),0x600000);}
static void *entry_hook(uint32_t address,const unsigned char *expected,unsigned length,void *observer){
 Patch *p=patches+patch_count++;p->site=va(address);p->length=length;if(length>16||memcmp(p->site,expected,length))die("external entry fingerprint");memcpy(p->before,p->site,length);unsigned char *t=VirtualAlloc(NULL,32,MEM_RESERVE|MEM_COMMIT,PAGE_EXECUTE_READWRITE);if(!t)die("entry trampoline");memcpy(t,p->before,length);t[length]=0xe9;put32(t+length+1,(uint32_t)va(address+length)-(uint32_t)(t+length+5));memset(p->after,0x90,length);p->after[0]=0xe9;put32(p->after+1,(uint32_t)observer-(uint32_t)(p->site+5));return t;
}
static void setup_hooks(void){
 const unsigned char near_bytes[]={0x0f,0xbe,0x44,0x24,0x18};near_trampoline=entry_hook(0x6c8257,near_bytes,5,observe_near_end);call_hook(0x6c813c,0x6cbad0,observe_forward_neighbor);call_hook(0x6c8168,0x6cbad0,observe_forward_neighbor);call_hook(0x6c8176,0x6bd5b0,observe_forward_roster);call_hook(0x6c81a0,0x6bd5b0,observe_forward_roster);
 const unsigned char route_bytes[]={0x89,0x6c,0x24,0x1c,0x75,0x09};route_trampoline=entry_hook(0x6c7f9d,route_bytes,6,observe_route_end);unsigned char *route_code=route_trampoline;route_code[4]=0x0f;route_code[5]=0x85;put32(route_code+6,(uint32_t)va(0x6c7fac)-(uint32_t)(route_code+10));route_code[10]=0xe9;put32(route_code+11,(uint32_t)va(0x6c7fa3)-(uint32_t)(route_code+15));
 const unsigned char cross_bytes[]={0x8a,0x4c,0x24,0x17,0x8a,0x44,0x24,0x11};cross_trampoline=entry_hook(0x6c7c54,cross_bytes,8,observe_cross_end);call_hook(0x6c7ab9,0x6cb9b0,observe_cross);
 const unsigned char box_end_bytes[]={0x8b,0x4c,0x24,0x2c,0x8b,0x96,0x82,0xf5,0,0};box_end_trampoline=entry_hook(0x6c7aaa,box_end_bytes,10,observe_box_end);
 const unsigned char tactic_bytes[]={0x8b,0xbe,0x82,0xf5,0,0};tactic_trampoline=entry_hook(0x6c79d5,tactic_bytes,6,observe_tactic_end);
 const unsigned char pressure_bytes[]={0x66,0x83,0x7c,0x24,0x54,1};pressure_trampoline=entry_hook(0x6c78e9,pressure_bytes,6,observe_pressure_end);
 unsigned char selector_bytes[]={0xd9,0x44,0x24,0x20,0xdc,0x1d,0,0,0,0};put32(selector_bytes+6,(uint32_t)va(0x968940));selector_trampoline=entry_hook(0x6c77ff,selector_bytes,10,observe_selector_end);
 const unsigned char action_bytes[]={0x8a,0x84,0x24,0xac,0,0,0};action_trampoline=entry_hook(0x6c771e,action_bytes,7,observe_action_end);call_hook(0x6c76f4,0x713e90,observe_action);
 const unsigned char density_bytes[]={0x8b,0x54,0x24,0x24,0x8b,0x44,0x24,0x2c};density_trampoline=entry_hook(0x6c76c6,density_bytes,8,observe_density_end);
 const unsigned char lane_bytes[]={0x8a,0x86,0xae,0x8e,0,0};lane_trampoline=entry_hook(0x6c75dd,lane_bytes,6,observe_lane_end);
 const unsigned char neighbor_end_bytes[]={0x8a,0x55,0x27,0x8a,0x8d,3,1,0,0};neighbor_end_trampoline=entry_hook(0x6c740d,neighbor_end_bytes,9,observe_neighbor_end);
 call_hook(0x6c72c4,0x6bce80,observe_gate_neighbor);
 const unsigned char position_bytes[]={0x66,0x83,0x7c,0x24,0x54,1};position_trampoline=entry_hook(0x6c723b,position_bytes,6,observe_position_end);call_hook(0x6c7125,0x6f5b20,observe_box);
 call_hook(0x6c70dd,0x6e1cd0,observe_roster);
 const unsigned char manager_bytes[]={0x8a,0x45,0x27,0x8b,0xcd};manager_trampoline=entry_hook(0x6c711a,manager_bytes,5,observe_manager_end);
 const unsigned char goal_bytes[]={0x8b,0x8e,0x92,0x47,0,0};goal_trampoline=entry_hook(0x6c6fc6,goal_bytes,6,observe_goal_end);call_hook(0x6c6f02,0x6cb780,observe_goal);
 Patch *z=patches+patch_count++;z->site=va(0x6c6ef0);z->length=7;memcpy(z->before,z->site,7);if(memcmp(z->before,"\x8b\xcd\xe8",3)||get32(z->before+3)+0x6c6ef7!=0x70dfa0)die("initial fingerprint");unsigned char *v=VirtualAlloc(NULL,32,MEM_RESERVE|MEM_COMMIT,PAGE_EXECUTE_READWRITE);if(!v)die("initial trampoline");memcpy(v,z->before,3);put32(v+3,(uint32_t)va(0x70dfa0)-(uint32_t)(v+7));v[7]=0xe9;put32(v+8,(uint32_t)va(0x6c6ef7)-(uint32_t)(v+12));initial_trampoline=v;memset(z->after,0x90,7);z->after[0]=0xe9;put32(z->after+1,(uint32_t)observe_initial-(uint32_t)va(0x6c6ef5));

 call_hook(0x6c7032,0x897dc0,observe_external);call_hook(0x6c707e,0x897dc0,observe_external);call_hook(0x6c70bd,0x897dc0,observe_external);
 const unsigned char p10[]={0x8b,0x44,0x24,4,0x81,0xec,0,2,0,0},p6[]={0x81,0xec,0,2,0,0};parent_trampoline=entry_hook(0x53b3d0,p10,10,observe_parent);available05_trampoline=entry_hook(0x5fd480,p10,10,observe_available05);available06_trampoline=entry_hook(0x5fd6b0,p6,6,observe_available06);
 const uint32_t rng[]={0x6c6ac1,0x6c6ae3,0x6c7293,0x6c7474,0x6c74b8,0x6c770c,0x6c7909,0x6c825d,0x6c82c2,0x6bceec,0x6bcef5,0x6fa116,0x90d06e};for(unsigned i=0;i<sizeof(rng)/4;i++)call_hook(rng[i],0x90cfc0,observe_rng);
 const uint32_t numeric[]={
#include "choice_numeric_sites.inc"
 };for(unsigned i=0;i<sizeof(numeric)/4;i++)call_hook(numeric[i],0x945640,observe_numeric);
 Patch *p=patches+patch_count++;p->site=va(0x6c6c7e);p->length=7;memcpy(p->before,p->site,7);if(memcmp(p->before,"\x8b\x4c\x24\x28\x8a\x41\x19",7))die("candidate fingerprint");unsigned char *t=VirtualAlloc(NULL,32,MEM_RESERVE|MEM_COMMIT,PAGE_EXECUTE_READWRITE);if(!t)die("trampoline");memcpy(t,p->before,7);t[7]=0xe9;put32(t+8,(uint32_t)va(0x6c6c85)-(uint32_t)(t+12));candidate_trampoline=t;memset(p->after,0x90,7);p->after[0]=0xe9;put32(p->after+1,(uint32_t)observe_candidate-(uint32_t)va(0x6c6c83));
 Patch *q=patches+patch_count++;q->site=va(0x6c86f0);q->length=6;memcpy(q->before,q->site,6);if(memcmp(q->before,"\x3b\x08\x7e\x3a\x89\x08",6))die("proposal fingerprint");unsigned char *u=VirtualAlloc(NULL,32,MEM_RESERVE|MEM_COMMIT,PAGE_EXECUTE_READWRITE);if(!u)die("proposal trampoline");memcpy(u,q->before,2);u[2]=0x0f;u[3]=0x8e;put32(u+4,(uint32_t)va(0x6c872e)-(uint32_t)(u+8));memcpy(u+8,q->before+4,2);u[10]=0xe9;put32(u+11,(uint32_t)va(0x6c86f6)-(uint32_t)(u+15));proposal_trampoline=u;memset(q->after,0x90,6);q->after[0]=0xe9;put32(q->after+1,(uint32_t)observe_proposal-(uint32_t)va(0x6c86f5));

}
static LONG WINAPI fault(EXCEPTION_POINTERS *p){fprintf(stderr,"oracle exception %08lx at %p\n",p->ExceptionRecord->ExceptionCode,p->ExceptionRecord->ExceptionAddress);ExitProcess(9);return EXCEPTION_EXECUTE_HANDLER;}
static void fixture(unsigned k){
 if(k>=1036){unsigned v=k-1036,side=v%2,variant=v/2,selector=variant/8,pattern=variant%8;fixture(892+side);unsigned char *subject=arena+0x4796+side*20*446,*c=subject+446;c[0x102]=4;c[0x103]=side?1:10;
  int index=(int)c[0x103]-(int)subject[0x103]+((int)c[0x102]-(int)subject[0x102])*24;put16(subject+0x19a,((index+406)*17)%360);
  const uint32_t d9[]={0,0x41a80000,0xbf800000,0x3f800000,0x416fffff,0x459c4000,0xc59c4000,0x41a80001};put32(subject+0xd9,d9[pattern]);put32(subject+0xe9,0x411fffff);arena[0x8ea9]=selector==6?(pattern%3==0?4:pattern%2?0:3):pattern%5;return;
 }
 if(k>=988){unsigned v=k-988,side=v%2,variant=v/2,mode=variant/4,trait=variant%4;fixture(764+side);unsigned char *subject=arena+0x4796+side*20*446,*c=subject+446,*record=(void*)get32(subject+0x69),*relations=arena+0x18700;record[0x5b]=(unsigned char)(int8_t[]){-1,0,127,-128}[trait];putfloat(subject+0xe9,20);
  if(mode){put32(record+0x65,(uint32_t)relations);if(mode==1||mode==5)put32(relations+0x28,get32(c+0x69));if(mode==2)put32(relations+0x30,get32(c+0x69));if(mode==3||mode==5)put32(relations+0x1c,get32(c+0x69));if(mode==4)put32(relations+0x24,get32(c+0x69));}return;
 }

 if(k>=892){unsigned v=k-892,side=v%2,variant=v/2,flag=variant/6,mode=variant%6,attribute=variant%4;fixture(348+side);unsigned char *subject=arena+0x4796+side*20*446,*c=subject+446,*op=arena+0x4796+(1-side)*20*446,*tactics=arena+0x16800;
  put16(tactics+side*22,0);put16(tactics+side*22+2,0);put16(tactics+(1-side)*22,0);subject[0x102]=(unsigned char[]){0,4,8,0,0,8}[mode];subject[0x103]=side?2:9;subject[0x106]=(unsigned char)(int8_t[]){-128,0,1,127}[attribute];subject[0x10b]=30;subject[0x2d]=0;c[0x102]=(unsigned char[]){3,3,5,2,0,8}[mode];c[0x103]=side?1:10;c[0x104]=c[0x105]=c[0x107]=0;
  const uint64_t flags[]={0,1ull<<34,0x40,0x100,0x80,0x1c0,0x1c0|(1ull<<34),4};memcpy(arena+0xaa6d+side*0x18e3,flags+flag,8);
  const uint32_t fields[]={0xc59c4000,0x3c23d709,0x459c4000,0x2f800000};put32(c+0xad,fields[attribute]);put32(subject+0x8d,fields[(attribute+1)%4]);put32(subject+0xe1,fields[(attribute+2)%4]);
  op[0x19]=0;op[0x102]=subject[0x102];op[0x103]=subject[0x103];unsigned char *cell=arena+0x215e + (subject[0x103]+subject[0x102]*12)*90;cell[0x58+(1-side)]=1;put32(cell+(1-side)*44,(uint32_t)op);return;
 }

 if(k>=764){unsigned v=k-764,side=v%2,variant=v/2,word=variant/16,target=(variant/4)%2,attribute=variant%4;fixture(348+side);unsigned char *subject=arena+0x4796+side*20*446,*c=subject+446,*op=arena+0x4796+(1-side)*20*446,*tactics=arena+0x16800;
  put16(tactics+side*22,(uint16_t[]){0,1,257,3}[word]);put16(tactics+side*22+2,1);subject[0x103]=side?7:4;subject[0x106]=(unsigned char)(int8_t[]){-128,0,1,127}[attribute];subject[0x10b]=30;c[0x107]=127;c[0x102]=4;c[0x103]=target?(side?10:1):(side?4:7);
  op[0x19]=0;op[0x102]=c[0x102]+(attribute==0?0:attribute==3?2:1);op[0x103]=c[0x103]+(attribute==2?(side?-1:1):0);put16(tactics+(1-side)*22,0);return;
 }

 if(k>=668){unsigned v=k-668,side=v%2,variant=v/2,word=variant/12,position=(variant/4)%3,attribute=variant%4;fixture(348+side);unsigned char *subject=arena+0x4796+side*20*446,*c=subject+446,*op=arena+0x4796+(1-side)*20*446,*tactics=arena+0x16800;
  put16(tactics+side*22,0);put16(tactics+side*22+2,(uint16_t[]){1,3,257,0}[word]);put32(arena+0x9766+(1-side)*0x18e3,0);subject[0x103]=position==0?(side?7:4):position==1?(side?10:1):(side?4:7);subject[0x106]=(unsigned char)(int8_t[]){-128,0,1,127}[attribute];subject[0x10b]=30;subject[0x2d]=0;c[0x102]=4;c[0x103]=side?4:7;c[0x107]=127;
  if(attribute<3){op[0x19]=0;op[0x102]=c[0x102]+(attribute!=0);op[0x103]=c[0x103]+(attribute==2);put16(tactics+(1-side)*22,0);}return;
 }

 if(k>=572){unsigned v=k-572,side=v%2,variant=v/2,coefficient=variant/16,mode=(variant/4)%4,attribute=variant%4;fixture(348+side);unsigned char *subject=arena+0x4796+side*20*446,*c=subject+446,*tactics=arena+0x16800,*record=(void*)get32(subject+0x69);
  put32(record+0x1a,(uint32_t)(arena+0x18600));put32(arena+0x18600,(uint32_t[]){999,201,101}[coefficient]);put16(tactics+side*22,0);put16(tactics+side*22+2,mode==2?0:1);c[0x102]=4;c[0x103]=mode==1?(side?1:10):(side?4:7);c[0x107]=127;
  subject[0x106]=(unsigned char)(int8_t[]){-128,-5,0,127}[attribute];subject[0x10b]=(unsigned char)(int8_t[]){-128,30,127,-1}[attribute];putfloat(c+0xad,(float[]){-5000,10,5000,0.01f}[attribute]);
  if(mode==3){unsigned char *op=arena+0x4796+(1-side)*20*446;op[0x19]=0;op[0x102]=c[0x102];op[0x103]=c[0x103];put16(tactics+(1-side)*22,0);}return;
 }
 const uint32_t type_addresses[]={0x9cf2e4,0x9cf45c,0x9cf510,0x9cf3e4,0x9cf2dc,0x9cf408,0x9cf4a8,0x9cf2c0,0x9cf314};for(unsigned i=0;i<9;i++)put32(va(type_addresses[i]),i<6?101+i:201+i-6);

 if(k>=524){unsigned v=k-524,side=v%2,variant=v/2,mode=variant%8,group=variant/8;fixture(444+side);unsigned char *subject=arena+0x4796+side*20*446,*c=subject+446,*tactics=arena+0x16800;put16(tactics+side*22,0);c[0x107]=127;c[0x102]=mode==6?6:mode==7?5:4;c[0x103]=mode==0?(side?1:10):(mode==5||mode==7)?(side?5:6):(side?4:7);
  int facing_index=c[0x103]-subject[0x103]+(c[0x102]-subject[0x102])*24;put16(subject+0x19a,((facing_index+406)*17)%360);
  unsigned count=mode==3?2:(mode==2||mode==4)?1:0;put16(tactics+(1-side)*22,0);
  for(unsigned i=0;i<count;i++){unsigned char *p=arena+0x4796+((1-side)*20+i)*446;p[0x19]=0;p[0x102]=c[0x102]+(mode==4?0:1);p[0x103]=c[0x103];}
  if(group==1){put32(c+0xad,0x3c23d70a);put32(c+0x9d,0x3c23d70a);put32(c+0x99,0);put32(c+0x8d,0);}else if(group==2){putfloat(c+0xad,-5000);putfloat(c+0x9d,5000);putfloat(c+0x99,-5000);put32(c+0x8d,0x2f800000);}return;
 }

 if(k>=492){unsigned v=k-492,side=v%2,variant=v/2;fixture(444+side);unsigned char *subject=arena+0x4796+side*20*446,*c=subject+446,*aux=(void*)get32(subject+0x6d);
  const int states[]={2,0,1,2,2,2,128,255,128,255,2,2,2,2,0,1},deltas[]={0,179,-179,179,-179,179,0,0,179,-179,75,-75,179,-179,-179,179};const int8_t bounds[]={127,127,127,0,-128,127,127,127,-1,1,2,2,2,2,-1,1};subject[0x2c]=states[variant];subject[0x2d]=bounds[variant];
  int index=c[0x103]-(side?2:9)+(c[0x102]-4)*24,target=((index+406)*17)%360;put16(subject+0x19a,(uint16_t)(target-deltas[variant]));putfloat(subject+0xe5,variant==10||variant==11?100:variant==12?5000:variant==13?-5000:0);
  aux[0x30]=(unsigned char)(int8_t[]){-128,-1,0,20,21,127}[variant%6];aux[0x3b]=(unsigned char)(int8_t[]){127,21,20,0,-1,-128}[variant%6];if(variant==15)aux[0x30]=20;return;
 }

 if(k>=444){unsigned v=k-444,side=v%2,variant=v/2,pattern=variant<16?variant:(variant-16)%4;fixture(300+side);unsigned char *subject=arena+0x4796+side*20*446,*c=subject+446,*tactics=arena+0x16800;put16(tactics+side*22+2,1);c[0x107]=127;
  if(variant>=20)c[0x102]=0;
  if(variant>=16&&variant<20){subject[0x106]=0;if(side)arena[0x8eb0]=c[0x103]-1;else arena[0x8eaf]=c[0x103]+1;}
  unsigned count=pattern==4?20:pattern==2||pattern==15?2:pattern==0?0:1;
  put16(tactics+(1-side)*22,pattern==5||pattern==8?1:pattern==6?3:pattern==7?257:pattern==14?65535:0);
  for(unsigned i=0;i<count;i++){unsigned char *p=arena+0x4796+((1-side)*20+i)*446;p[0x19]=pattern==9?255:pattern==10?11:pattern==11?127:0;p[0x102]=c[0x102];p[0x103]=c[0x103];p[0x2b]=255;
   if(pattern==1||pattern==2||pattern==15)p[0x102]++;if(pattern==12){p[0x102]++;p[0x103]+=(side?1:-1);}if(pattern==13)p[0x102]+=2;if(pattern==8)put32(p+0x19e,0);
  }return;
 }

 if(k>=380){unsigned v=k-380,side=v%2,variant=v/2;fixture(348+side);unsigned char *subject=arena+0x4796+side*20*446,*c=subject+446;
  const int8_t lanes[]={-128,-3,-2,-1,0,1,2,3,10,11,12,15,16,31,126,127};int lane=lanes[variant%16];if(side)arena[0x8eb0]=(unsigned char)(lane+c[0x103]-1);else arena[0x8eaf]=(unsigned char)(c[0x103]+1-lane);
  c[0x107]=(unsigned char)(int8_t[]){-128,-1,0,1,49,50,127,1}[variant%8];subject[0x106]=variant%5?255:0;subject[0x10b]=(unsigned char)(int8_t[]){-128,127,0,1}[variant%4];put32(arena+0x9766+(1-side)*0x18e3,variant%3?0x404:4);return;
 }

 if(k>=348){unsigned v=k-348,side=v%2,variant=v/2,mode=(variant/2)%4;fixture(300+side);unsigned char *subject=arena+0x4796+side*20*446,*c=subject+446,*op=arena+0x4796+(1-side)*20*446;
  c[0x104]=variant>=8?128:127;c[0x105]=mode==2?0:mode==1?1:127;c[0x107]=(mode==1||mode==2)?0:1;subject[0x10b]=variant>=8?128:127;put16(arena+0x16800+side*22+2,variant%2?0x40:0);
  if(mode==3 || (variant>=8 && mode!=2)){
   op[0x19]=0;op[0x2b]=0;op[0x102]=mode==3?(side?0:8):4;op[0x103]=mode==3?(side?8:3):(side?0:11);put16(arena+0x16800+(1-side)*22,0);
   for(unsigned i=0;i<108;i++){unsigned char *cell=arena+0x215e + i*90;cell[0x58+(1-side)]=11;for(unsigned j=0;j<11;j++)put32(cell+(1-side)*44+j*4,(uint32_t)op);}
   unsigned x=mode==3?c[0x102]:4,y=mode==3?c[0x103]:(side?0:11);arena[0x215e + (y+x*12)*90+0x58+(1-side)]=0;
  }
  return;
 }

 if(k>=300){unsigned v=k-300,side=v%2,one=(v/2)%2,variant=v/4;fixture(196+side);unsigned char *subject=arena+0x4796+side*20*446,*c=subject+446;
  const int8_t attrs[][3]={{-128,-128,-128},{127,127,127},{0,127,127},{-1,127,127},{-128,127,-128},{1,1,1},{-1,-1,1},{1,-1,1},{127,-128,0},{-128,1,127},{127,127,-128},{-128,-128,127}};
  subject[0x103]=side?7:4;c[0x104]=attrs[variant][0];c[0x105]=attrs[variant][1];subject[0x10b]=attrs[variant][2];put16(arena+0x16800+side*22+2,one?1:0);return;
 }

 if(k>=252){unsigned v=k-252,side=v%2,end=(v/2)%2,variant=v/4;fixture(196+side);unsigned char *subject=arena+0x4796+side*20*446,*c=subject+446;subject[0x103]=end?(side?2:9):(side?7:4);
  const uint64_t flags[]={0,0x10,8,4,0x1c,0xc,1,1,1,1,0x1d,1};const uint32_t tactics[]={14,14,14,14,14,14,8,4,2,0,0,14};memcpy(arena+0xaa6d+side*0x18e3,flags+variant,8);put32(arena+0x9766+side*0x18e3,tactics[variant]);
  const uint32_t fields[]={0,0x3f800001,0x45800001,0x459c4000,0xc59c4000,0x40000001,0x42c80001,0x3fffffff,0xc5800001,0x449a5001,0x80000000,0xbf800001};put32(c+0x99,fields[variant]);put32(c+0xe5,fields[(variant+3)%12]);put32(c+0xc1,fields[(variant+6)%12]);return;
 }

 if(k>=220){unsigned v=k-220,side=v%2,different=(v/2)%2,variant=v/4;fixture(196+side);
  unsigned char *subject=arena+0x4796+side*20*446,*c=subject+446,*meta=arena+0x10000,*entries=arena+0x10900;unsigned source_side=side^different;subject[0x27]=source_side;
  for(unsigned i=0;i<2;i++)meta[0x40+i]=1;
  unsigned char *roster=arena+0x40000,*decoy=arena+0x45000;memcpy(roster,arena+0x4796+side*20*446,20*446);memcpy(decoy,roster,20*446);
  uint32_t target=variant>=3&&variant<=5?0:(uint32_t)(arena+0x14000+39*110);
  for(unsigned i=0;i<20;i++){put32(roster+i*446+0x69,(uint32_t)(arena+0x14000+38*110));roster[i*446+0x19]=0;put32(decoy+i*446+0x69,(uint32_t)(arena+0x14000+38*110));decoy[i*446+0x19]=0;}
  if(variant==1||variant==2||variant==4||variant==5){put32(roster+3*446+0x69,target);put32(roster+9*446+0x69,target);roster[3*446+0x19]=(variant==2||variant==5)?255:0;roster[9*446+0x19]=(variant==2||variant==5)?0:255;}
  put32(decoy+3*446+0x69,target);decoy[3*446+0x19]=(variant==1||variant==4)?255:0;
  put32(arena+0x9032+source_side*208+0x23,(uint32_t)roster);put32(arena+0x9032+(1-source_side)*208+0x23,(uint32_t)decoy);
  put32(entries+side*145+0x56,variant==6?side*20+1:target?39:UINT32_MAX);put32(entries+side*145+0x5a,variant==7?38:side*20+1);
  put32(c+0x69,(uint32_t)(arena+0x14000+(side*20+1)*110));return;
 }

 if(k>=196){unsigned v=k-196,side=v%2,variant=v/2,goal=variant%3,boost=(variant/3)%2,half=variant/6;fixture(54+side*9);
  for(unsigned i=0;i<40;i++)arena[0x4796+i*446+0x19]=255;
  unsigned char *subject=arena+0x4796+side*20*446,*c=subject+446;subject[0x19]=0;c[0x19]=1;c[0x102]=3;c[0x103]=half?(side?7:4):(side?1:10);
  unsigned char *tactics=arena+0x16800;put16(tactics+side*22,1);put16(tactics+side*22+2,goal==1?1:0);
  uint64_t flags=boost?0x100000000ULL:0,decoy=boost?0:0x100000000ULL;memcpy(arena+0xaa6d+side*0x18e3,&flags,8);memcpy(arena+0xaa6d+side*0x18e3+8,&decoy,8);
  for(unsigned i=0;i<108;i++){arena[0x215e + i*90+0x58]=0;arena[0x215e + i*90+0x59]=0;}
  arena[0x215e + (c[0x103]+c[0x102]*12)*90+0x58+(side==0)]=goal==0?1:0;return;
 }

 memset(arena,0,1048576);unsigned char *meta=arena+0x10000,*manager=arena+0x10200,*entries=arena+0x10900,*records=arena+0x14000,*clubs=arena+0x16000,*tactics=arena+0x16800;unsigned side=k>=162?(k-162)%2:(k/9)%2;
 put32(arena+0x4792,(uint32_t)meta);put32(arena+0xf582,(uint32_t)(arena+0x4796+side*20*446));arena[0x8eae]=side;arena[0x8eaf]=3;arena[0x8eb0]=8;arena[0x8eb2]=0xa5;arena[0x8ea9]=(k/18)%5;
 put32(va(0xde1d08),(uint32_t)manager);put32(manager+0x601,(uint32_t)entries);put32(va(0xae23bc),(uint32_t)records);put32(va(0xae235c),64);put32(va(0xae2350),8);put32(va(0xae2364),2026);
 for(unsigned i=0;i<96;i++){put32(entries+i*145+0x56,i%40);put32(entries+i*145+0x5a,(i+1)%40);}
 for(unsigned i=0;i<2;i++){put32(clubs+i*581,i);put32(meta+0x1c+i*4,(uint32_t)(clubs+i*581));meta[0x40+i]=(k+i)%2;put32(arena+0x8ebc+i*4,(uint32_t)(tactics+i*22));put32(arena+0x9032+i*208+0x23,(uint32_t)(arena+0x4796+i*20*446));put32(arena+0x9766+i*0x18e3,((k%4)*2)|0x400);}
 for(unsigned i=0;i<40;i++){
  unsigned char *p=arena+0x4796+i*446,*r=records+i*110;unsigned active=(i/20==side)?(i%20<((k/9)%4==0?1:(k/9)%4==1?2:(k/9)%4==2?6:20)):1;
  p[0x19]=active?i%11:255;p[0x27]=i/20;p[0x102]=(i*3+k)%9;p[0x103]=(i*5+k/3)%12;p[0x2b]=(i+k)%4;p[0x2c]=(i+k)%3;p[0x2d]=2+i%3;
  put16(p+0x29,900+i*13);put16(p+0x35,500+i*11);put16(p+0x19a,(i*23+k*7)%360);put32(p+0x19e,(uint32_t)arena);put32(p+0x69,(uint32_t)r);put32(p+0x6d,(uint32_t)(arena+0x17000+i*64));arena[0x17000+i*64+0x30]=10+i%11;arena[0x17000+i*64+0x3b]=5+i%16;r[0x5b]=k%4;
  for(unsigned j=0x104;j<=0x10b;j++)p[j]=1+(i+j+k)%15;p[0x107]=k%3?1:0;
  const unsigned floats[]={0x4d,0x8d,0x99,0x9d,0xad,0xc1,0xd9,0xe1,0xe5,0xe9,0xf1};for(unsigned j=0;j<sizeof(floats)/sizeof(*floats);j++)putfloat(p+floats[j],(float)(1+(i+j+k)%20));
  put16(tactics+(i/20)*22+(i%11)*2,(k+i)%7==0?1:0);uint64_t flags=(uint64_t[]){0,1,4,8,0x10,0x80,0x100,0x100000000ULL,0x400000000ULL}[(i+k)%9];memcpy(arena+0xaa6d+(i/20)*0x18e3+(i%11)*8,&flags,8);
 }
 // Ensure the subject is active and its half predicate permits the main scan.
 unsigned char *subject=arena+0x4796+side*20*446;subject[0x19]=0;put16(subject+0x29,k%2?((uint16_t)-32768):1000);subject[0x102]=4;subject[0x103]=side?7:4;
 for(unsigned s=0;s<2;s++)for(unsigned c=0;c<108;c++){unsigned char *cell=arena+0x215e + c*90;unsigned count=k%3==0?0:k%3==1?1:3;cell[0x58+s]=count;for(unsigned n=0;n<11;n++)put32(cell+s*44+n*4,(uint32_t)(arena+0x4796+(s*20+(c+n)%20)*446));}
 for(int i=-203;i<=203;i++)put16(va(0xb67c30+i*2),((i+406)*17)%360);
 if(k==0){subject[0x103]=10;put16(subject+0x19a,((1+406)*17)%360);put16(tactics,1);for(unsigned i=20;i<40;i++)arena[0x4796+i*446+0x19]=255;}
 if(k>=54){
  unsigned group=(k-54)/36;subject[0x102]=side?8:0;subject[0x103]=group==0?(side?2:9):(side?7:4);put16(tactics+side*22,0);
  uint64_t subject_flags=0x400000000ULL;memcpy(arena+0xaa6d+side*0x18e3,&subject_flags,8);
  for(unsigned i=0;i<20;i++){
   unsigned char *p=arena+0x4796+(side*20+i)*446,*op=arena+0x4796+((1-side)*20+i)*446;
   if(i){p[0x19]=i%11;p[0x102]=i%2?3:5;p[0x103]=group==1?(side?10:1):(side?1:10);p[0x104]=group==2?127:0;p[0x105]=group==2?127:1;p[0x107]=group==2?0:1;put16(tactics+side*22+(i%11)*2,(group==0&&i%3==0)?1:0);}
   op[0x102]=side?0:8;op[0x103]=side?8:3;op[0x19]=i%11;
  }
  if(group==2)subject[0x10b]=127;
 }
 if(k>=162&&k<164){
  subject[0x102]=0;subject[0x103]=side?2:9;subject[0x106]=0;subject[0x10b]=1;subject[0x2c]=0;put16(subject+0x19a,(((side?-1:1)+406)*17)%360);put16(subject+0x29,(uint16_t)-32768);put16(tactics+side*22,0);records[side*20*110+0x5b]=255;put32(arena+0x9766+(1-side)*0x18e3,0);
  unsigned char prototype[446];memcpy(prototype,arena+0x4796+(side*20+1)*446,446);prototype[0x19]=1;prototype[0x27]=side;prototype[0x102]=4;prototype[0x103]=side?1:10;prototype[0x104]=255;prototype[0x105]=1;prototype[0x107]=127;prototype[0x2b]=0;put32(prototype+0x69,(uint32_t)(records+10*110));put16(tactics+side*22+2,0);uint64_t zero=0;memcpy(arena+0xaa6d+side*0x18e3+8,&zero,8);
  for(unsigned i=1;i<20;i++)memcpy(arena+0x4796+(side*20+i)*446,prototype,446);
  for(unsigned c=0;c<108;c++){arena[0x215e + c*90+0x58]=0;arena[0x215e + c*90+0x59]=0;}
 }
 if(k>=164){
  unsigned variant=(k-164)%8,chain=(k-164)/8;meta[0x40]=(k/2+chain)%2;meta[0x41]=1-meta[0x40];unsigned char *generated=arena+0x20000,*calendar=arena+0x30000,*competition=arena+0x18100,*owner=arena+0x18200,*score=arena+0x18300,*parents=arena+0x18400;
  put32(va(0xae23b4),(uint32_t)generated);put32(va(0xae23a8),1);put32(va(0xb63c98),(uint32_t)(arena+0x18000));put32(arena+0x18000,(uint32_t)calendar);put32(arena+0x18004,17);
  put32(competition,2010);put32(competition+0x30,2009);put32(competition+0x24,variant>=3?(uint32_t)owner:0);put32(owner+0x53,(uint32_t)score);put32(score+0x88,(variant&2)?400:399);
  for(unsigned i=0;i<4;i++)put32(parents+i*4,i+1);
  for(unsigned i=0;i<17;i++){calendar[i*0xa6ef+0x9a05]=(unsigned char[]){0,1,128,255}[variant%4];calendar[i*0xa6ef+0x9a06]=(unsigned char[]){0,1,128,255}[(variant+1)%4];}
  for(unsigned i=0;i<96;i++)put32(generated+i*581,0);
  for(unsigned i=0;i<chain;i++){
   unsigned char *node=generated+(49+i)*581;put32(node,i+1<chain?56+i:(variant&1?48:0));put32(node+0x53,(uint32_t)(parents+(i+1)*4));put32(node+0xcf,i+1<chain?0:(uint32_t)competition);
  }
  for(unsigned i=0;i<2;i++){unsigned char *root=clubs+i*581;put32(root,chain?56+i:(variant&1?48:0));put32(root+0x53,(uint32_t)parents);put32(root+0xcf,chain?(variant==0?(uint32_t)competition:variant==6?(uint32_t)(competition+0x30):0):(uint32_t)competition);}
 }
 if(k%8){put32(meta+0x14,(uint32_t)(arena+0x18500));put16(arena+0x18569,(uint16_t)(int16_t[]){0,-32768,-1,11,12,13,32767,100}[k%8]);}
 put16(arena+0x8ed8,(k*19)%360);put32(va(0xb67a34),0x12345678);
}
int main(int argc,char **argv){
 SetErrorMode(SEM_FAILCRITICALERRORS|SEM_NOGPFAULTERRORBOX);SetUnhandledExceptionFilter(fault);
 if(argc!=3||sizeof(Draw)!=44||sizeof(Numeric)!=26||sizeof(External)!=36)die("usage/layout");image=map_image(argv[1]);arena=VirtualAlloc((void*)0x20000000,1048576,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE);if(arena!=(void*)0x20000000)die("fixed fixture arena");const uint32_t relocs[][2]={
#include "choice_relocations.inc"
 };for(unsigned i=0;i<sizeof(relocs)/sizeof(*relocs);i++){void *p=va(relocs[i][0]);if(get32(p)!=relocs[i][1])die("absolute operand fingerprint");put32(p,(uint32_t)va(relocs[i][1]));}setup_hooks();
 typedef void *(__attribute__((thiscall)) *Fn)(void *,int,int,void *,void *,void *,void *,void *,int);Fn fn=(Fn)va(0x6c6a30);FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x4c484343,3492,1048576,44,26,16,36,440};fwrite(header,4,8,out);unsigned short old,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(old));
 unsigned char *input=malloc(1048576),*after=malloc(1048576);if(!input||!after)die("snapshots");
 for(unsigned k=0;k<3492;k++){
  unsigned pc=k%3,arena_size=k/3>=164?1048576:131072;fixture(k/3);memcpy(input,arena,arena_size);uint32_t before[]={0x713e90+k/3,((k/3)%2)?50999:((k/3)*53)%51000,17};unsigned fixture_id=k/3,side=fixture_id>=162?(fixture_id-162)%2:(fixture_id/9)%2;int source_x=4;int source_y=fixture_id>=90&&fixture_id<126?(side?10:1):(side?2:9);int selector=(int[]){-1,54,55,11,30,60,61,0,52}[(k/3)%9];if(fixture_id>=162)selector=54;if(fixture_id>=380)selector=(fixture_id-380)/2<16?55:54;if(fixture_id>=444)selector=(fixture_id-444)/2>=16&&(fixture_id-444)/2<20?55:54;if(fixture_id>=524)selector=(fixture_id-524)%2?55:52;if(fixture_id>=572)selector=54;if(fixture_id>=668 && fixture_id<764 && ((fixture_id-668)/2)%12>=8 && ((fixture_id-668)/2)%4<2){before[1]=17;before[2]=9720;}if(fixture_id>=764){source_x=(((fixture_id-764)/2)/8)%2?4:0;source_y=side?10:1;}if(fixture_id>=892){source_x=4;source_y=side?2:9;}if(fixture_id>=1036){unsigned pattern=((fixture_id-1036)/2)%8,which=((fixture_id-1036)/2)/8;source_x=4-(int[]){0,0,0,0,0,0,2,4}[pattern];source_y=(side?1:10)+(side?1:-1)*(int[]){0,1,2,3,4,5,5,4}[pattern];selector=(int[]){6,7,8,31,54,90,-1,52}[which];}uint32_t baseline_rng[3],result[2],score[2],output[2];
  for(unsigned pass=0;pass<2;pass++){
   memcpy(arena,input,arena_size);reset_rng(before);candidate_pointer=NULL;draw_count=numeric_count=depth=proposal_count=external_count=initial_count=0;parent_calls=available05_calls=available06_calls=0;memset(draws,0,sizeof(draws));memset(numerics,0,sizeof(numerics));hooks(pass);output[pass]=0x7f80a5ff;score[pass]=0x12345678;unsigned short sw_before,sw_after,cw;__asm__ volatile("fnclex\n fldcw %0"::"m"(modes[pc]));__asm__ volatile("fnstsw %0":"=m"(sw_before));
   unsigned char *o=(void*)(output+pass);void *selected=fn(arena,source_x,source_y,o,o+1,o+2,o+3,score+pass,selector);result[pass]=selected?(uint32_t)((unsigned char*)selected-(arena+0x4796))/446+1:0;
   __asm__ volatile("fnstsw %0\n fnstcw %1":"=m"(sw_after),"=m"(cw));if(cw!=modes[pc]||((sw_before^sw_after)&0x3800)||get32(va(0xb67a34))!=0x12345678)die("control/diagnostics");
   if(!pass){memcpy(after,arena,arena_size);state(baseline_rng);}else{uint32_t now[3];state(now);if(memcmp(after,arena,arena_size)||memcmp(now,baseline_rng,12)||score[0]!=score[1]||output[0]!=output[1]||result[0]!=result[1])die("observer changed result");}
  }
  hooks(0);uint32_t row[]={k,(uint32_t[]){24,53,64}[pc],source_x,source_y,(uint32_t)selector,0x7f80a5ff,0x12345678,before[0],before[1],before[2],baseline_rng[0],baseline_rng[1],baseline_rng[2],result[1],output[1],score[1],input[0x8eb2],arena[0x8eb2],draw_count,numeric_count,arena_size,proposal_count,external_count,initial_count};
  unsigned char flag=input[0x8eb2];input[0x8eb2]=0;if(memcmp(input,arena,arena_size))die("unexpected fixture write");input[0x8eb2]=flag;
  fwrite(row,4,24,out);fwrite(input,arena_size,1,out);fwrite(draws,sizeof(Draw),draw_count,out);fwrite(numerics,sizeof(Numeric),numeric_count,out);fwrite(proposals,sizeof(Proposal),proposal_count,out);fwrite(external_events,sizeof(External),external_count,out);fwrite(initial_events,sizeof(Initial),initial_count,out);
 }
 __asm__ volatile("fldcw %0"::"m"(old));if(ferror(out)||fclose(out))die("close");return 0;
}
