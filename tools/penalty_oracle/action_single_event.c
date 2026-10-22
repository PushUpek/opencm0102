/* Continuous original flagged normal path; no helper answer substitution. */
#include "action_single_event_support.inc"
#include "event_registration.inc"
#pragma pack(push,1)
typedef struct {
 uint32_t flag;int32_t threshold;uint32_t selection_count;SeverityDraw selection_draws[2];
 uint32_t registration_calls,steps,new_count,heap_count,free_count,setter_calls;
 RegSnap before,after;RegAlloc allocs[3];uint32_t heap_sizes[3],frees[19];
} SingleExtra;
#pragma pack(pop)
static uint32_t selection_count;static SeverityDraw selection_draws[2];
__attribute__((used)) static uint32_t single_setters,single_registrations;
__attribute__((used)) static int32_t single_threshold;
__attribute__((used)) static void *single_setter_entry,*single_registration_entry,*single_threshold_back;
__attribute__((naked)) static void single_setter_observer(void){__asm__ volatile("pushfl\n incl _single_setters\n popfl\n jmp *_single_setter_entry");}
__attribute__((naked)) static void single_registration_observer(void){__asm__ volatile("pushfl\n incl _single_registrations\n popfl\n jmp *_single_registration_entry");}
__attribute__((naked)) static void single_threshold_observer(void){__asm__ volatile("movl %eax,_single_threshold\n cmpl %eax,%ebx\n jmp *_single_threshold_back");}
static int __cdecl single_observe(int bound){
 if(selection_count>=2)die("selection RNG capacity");SeverityDraw*d=selection_draws+selection_count++;d->site=(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5;d->bound=bound;state(d->before);d->result=((int (__cdecl*)(int))va(0x90cfc0))(bound);state(d->after);return d->result;
}
#include "action_single_event_main.inc"
