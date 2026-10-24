/* Real low-field branch and original helper; observation never supplies answers. */
__attribute__((used))static void *low_compare,*low_normal_entry,*low_return_epilogue,*low_event_entry,*low_admit_resume;
__attribute__((used))static uint32_t low_normal_hit,low_calls,low_entered,low_args[4];
static uint32_t low_risk_rng[3];
__attribute__((naked))static void low_normal_stop(void){__asm__ volatile("movl $1,_low_normal_hit\n jmp *_low_return_epilogue");}
__attribute__((naked))static void low_admit_observer(void){__asm__ volatile("movl $1,_low_entered\n jmp *_low_admit_resume");}
__attribute__((naked))static void low_event_observer(void){__asm__ volatile("pushfl\n pushal\n incl _low_calls\n leal 40(%esp),%esi\n movl $_low_args,%edi\n movl $4,%ecx\n rep movsl\n popal\n popfl\n jmp *_low_event_entry");}
static void low_setup(void){
 const uint32_t reloc[][2]={
#include "action_event_relocations.inc"
 {0x6d00e4,0x96d40c}
 };for(unsigned j=0;j<sizeof(reloc)/sizeof(*reloc);j++)apply_extra(reloc[j][0],reloc[j][1]);
 low_compare=va(0x6d00e2);low_normal_entry=va(0x6d0107);low_return_epilogue=va(0x6d0846);low_event_entry=va(0x6d0980);
 late_stop(0x6d0107,(unsigned char[]){0x8a,0x44,0x24,0x3c,0x84},low_normal_stop);
 low_admit_resume=entry_hook(0x6d09f2,(unsigned char[]){0x8b,0x44,0x24,0x1c,0x85,0xc0},6,low_admit_observer);
 call_hook(0x6d00f8,0x6d0980,low_event_observer);
 const uint32_t rng[]={0x6d099d,0x6d09ae,0x6d0a41,0x6d0a6c};for(unsigned j=0;j<4;j++)call_hook(rng[j],0x90cfc0,observe_tactic_rng);
}
