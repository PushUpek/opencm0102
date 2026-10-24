/* Actual action entry, first RNG, complete side adjustment and both exits. */
#define main unused_penalty_main
#include "main.c"
#undef main
static unsigned char *image;
static void *va(uint32_t a){return image+a-0x400000;}
static void put32(void *p,uint32_t v){memcpy(p,&v,4);}static uint32_t get32(const void *p){uint32_t v;memcpy(&v,p,4);return v;}
#pragma pack(push,1)
typedef struct {uint32_t site,depth;int32_t bound,result;uint32_t before[3],after[3];} Draw;
typedef struct {
 uint32_t id,precision,active,argument,side,field4d,mask[2],before_rng[3],after_rng[3];
 unsigned char counters_before[2],counters_after[2];
 uint32_t before[40];int8_t staff[40];uint32_t after[40],calls,continuation;
 int32_t delta;uint32_t ebx,ebp,edi;unsigned char frame[56];Draw draws[32];uint32_t draw_count;int16_t field13a,field19c;int8_t match8ea9;unsigned char pad[3];int8_t target_x,target_y,target_count;uint8_t target_gate;uint32_t target_visits;
} Row;
#pragma pack(pop)
__attribute__((used)) static void *entry,*epilogue,*side_entry,*source;
__attribute__((used)) static uint32_t argument,entry_sp,stop_sp,normal,calls,regs[4],net_delta;
__attribute__((used)) static unsigned char frame[56];
__attribute__((used)) static uint32_t target_visits;__attribute__((used)) static void*target_resume;
__attribute__((naked)) static void visit_target(void){__asm__ volatile("pushfl\n incl _target_visits\n popfl\n movl 0x48(%esp),%eax\n movl 0x44(%esp),%ecx\n jmp *_target_resume");}
static Draw draws[32];static unsigned draw_count,draw_depth;
static void state(uint32_t *v){uint32_t p=get32(va(0xde1f60));v[0]=get32(va(0xad6c30));v[1]=(p-(uint32_t)va(0xaa2454))/4;v[2]=get32(va(0xde1f5c));if(v[1]>=51000)die("RNG index");}
static void reset_rng(uint32_t *v){put32(va(0xad6c30),v[0]);put32(va(0xde1f60),(uint32_t)va(0xaa2454)+v[1]*4);put32(va(0xde1f5c),v[2]);put32(va(0xde2798),(uint32_t)va(0xad4130));}
static int __cdecl observe_rng(int bound){if(draw_count>=32)die("draw capacity");Draw*d=&draws[draw_count++];d->site=(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5;d->depth=draw_depth++;d->bound=bound;state(d->before);typedef int (__cdecl *Fn)(int);d->result=((Fn)va(0x90cfc0))(bound);state(d->after);draw_depth--;return d->result;}
__attribute__((naked)) static void observe_side(void){__asm__ volatile("pushfl\n incl _calls\n popfl\n jmp *_side_entry");}
__attribute__((naked)) static void stop_normal(void){__asm__ volatile(
 "movl $1,_normal\n movl %esp,_stop_sp\n movl %ebx,_regs\n movl %ebp,_regs+4\n movl %edi,_regs+8\n movl %esi,_regs+12\n"
 "pushal\n leal 32(%esp),%esi\n movl $_frame,%edi\n movl $56,%ecx\n rep movsb\n popal\n jmp *_epilogue");}
__attribute__((naked)) static void execute(void){__asm__ volatile(
 "pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n subl $128,%esp\n movl %esp,%edi\n movl $128,%ecx\n movb $0xa5,%al\n rep stosb\n addl $128,%esp\n"
 "movl $0xa1b2c3d4,%ebx\n movl $0x55443322,%ebp\n movl $0x77665544,%esi\n movl $0x8899aabb,%edi\n"
 "pushl _argument\n leal -4(%esp),%eax\n movl %eax,_entry_sp\n movl _source,%ecx\n call *_entry\n"
 "movl %esp,%eax\n subl _entry_sp,%eax\n movl %eax,_net_delta\n"
 "cmpl $0xa1b2c3d4,%ebx\n jne 1f\n cmpl $0x55443322,%ebp\n jne 1f\n cmpl $0x77665544,%esi\n jne 1f\n cmpl $0x8899aabb,%edi\n jne 1f\n jmp 2f\n"
 "1: movl $0xffffffff,_net_delta\n 2: popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
static void patch_call(uint32_t site,uint32_t expected,void *fn){if(*(unsigned char*)va(site)!=0xe8||site+5+get32(va(site+1))!=expected)die("call fingerprint");put32(va(site+1),(uint32_t)fn-(uint32_t)va(site+5));}
