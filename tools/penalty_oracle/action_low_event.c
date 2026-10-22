/* Generated fixture/main reuse the pair oracle; these hooks extend its boundary. */
#include "action_low_event_shared.inc"
#pragma pack(push,1)
typedef struct {
 uint32_t exit,event_calls,entered,args[4],counter_before,counter_after,flag_before,flag_after;
 uint32_t pair_rng[3],final_rng[3],count;SeverityDraw draws[4];
 unsigned char before[2][446],after[2][446];
} LowExtra;
#pragma pack(pop)
__attribute__((used)) static void *low_match,*low_pair_back,*low_admit_back,*low_event_entry;
__attribute__((used)) static uint32_t low_exit,low_entered,low_calls,low_args[4];
static uint32_t low_pair_rng[3],low_count;static SeverityDraw low_draws[4];
__attribute__((used,noinline)) static void low_capture_pair(const unsigned char *frame){capture(frame);state(low_pair_rng);}
__attribute__((naked)) static void low_pair_boundary(void){__asm__ volatile(
 "pushfl\n pushal\n leal 36(%esp),%eax\n pushl %eax\n call _low_capture_pair\n addl $4,%esp\n popal\n popfl\n"
 "testl %esi,%esi\n flds 0x4d(%esi)\n jmp *_low_pair_back");}
__attribute__((naked)) static void low_normal_stop(void){__asm__ volatile("movl $0,_low_exit\n popl %edi\n popl %esi\n popl %ebp\n popl %ebx\n addl $24,%esp\n ret $20");}
__attribute__((naked)) static void low_admit(void){__asm__ volatile("incl _low_entered\n movl 0x1c(%esp),%eax\n testl %eax,%eax\n jmp *_low_admit_back");}
__attribute__((naked)) static void low_event_observer(void){__asm__ volatile(
 "pushfl\n pushl %eax\n incl _low_calls\n movl 12(%esp),%eax\n movl %eax,_low_args\n movl 16(%esp),%eax\n movl %eax,_low_args+4\n movl 20(%esp),%eax\n movl %eax,_low_args+8\n movl 24(%esp),%eax\n movl %eax,_low_args+12\n popl %eax\n popfl\n jmp *_low_event_entry");}
static int __cdecl low_observe(int bound){
 if(low_count>=4)die("low RNG capacity");SeverityDraw *d=low_draws+low_count++;d->site=(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5;d->bound=bound;state(d->before);d->result=((int (__cdecl*)(int))va(0x90cfc0))(bound);state(d->after);return d->result;
}
__attribute__((naked)) static void low_execute(void){__asm__ volatile(
 "pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n"
 "pushl _args+16\n pushl _args+12\n pushl _args+8\n pushl _args+4\n pushl _args\n movl _low_match,%ecx\n call *_entry\n"
 "movl $0,_abi_ok\n cmpl _saved_sp,%esp\n jne 1f\n cmpl $0x12345678,%ebp\n jne 1f\n cmpl $0x23456789,%ebx\n jne 1f\n cmpl $0x3456789a,%esi\n jne 1f\n cmpl $0x456789ab,%edi\n jne 1f\n movl $1,_abi_ok\n"
 "1: popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
#include "action_low_event_main.inc"
