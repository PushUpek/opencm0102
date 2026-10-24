/* Loop observers are passive; outgoing event calls terminate the bounded run. */
__attribute__((used))static void *normal_correction_resume,*normal_ftol_entry,*normal_return_resume;
__attribute__((used))static uint32_t normal_meta[19];
__attribute__((used,noinline))static void normal_capture(unsigned side,const unsigned char*frame){
 if(side>1)die("normal side");uint32_t*m=normal_meta+side*6;m[0]=1;m[1]=get32(frame+0x18);m[2]=get32(frame+0x1c);m[3]=(uint32_t)(int32_t)(int8_t)frame[0x14];m[4]=(uint32_t)(int32_t)(int8_t)frame[0x15];
}
__attribute__((naked))static void normal_correction_observer(void){__asm__ volatile("pushfl\n pushal\n leal 36(%esp),%eax\n pushl %eax\n pushl %esi\n call _normal_capture\n addl $8,%esp\n popal\n popfl\n jmp *_normal_correction_resume");}
__attribute__((naked))static void normal_ftol_observer(void){__asm__ volatile("call *_normal_ftol_entry\n pushfl\n pushl %ecx\n imull $24,%esi,%ecx\n movl %eax,_normal_meta+20(%ecx)\n popl %ecx\n popfl\n ret");}
__attribute__((naked))static void normal_return_observer(void){__asm__ volatile("movl $1,_normal_meta+72\n jmp *_normal_return_resume");}
__attribute__((naked))static void normal_event_stop(void){__asm__ volatile("pushal\n movl 32(%esp),%eax\n subl _image,%eax\n addl $0x400000-5,%eax\n movl %eax,_normal_meta+48\n leal 36(%esp),%esi\n movl $_normal_meta+52,%edi\n movl $4,%ecx\n rep movsl\n popal\n movl %esi,_normal_meta+68\n addl $20,%esp\n jmp *_low_return_epilogue");}
static void normal_setup(void){
 const uint32_t reloc[][2]={
#include "action_loop_correction_relocations.inc"
#include "action_loop_selection_relocations.inc"
 };for(unsigned j=0;j<sizeof(reloc)/sizeof(*reloc);j++)apply_extra(reloc[j][0],reloc[j][1]);
 normal_correction_resume=entry_hook(0x6d038f,(unsigned char[]){0x68,0x50,0xc3,0,0},5,normal_correction_observer);
 normal_return_resume=entry_hook(0x6d0576,(unsigned char[]){0x5f,0x5e,0x5d,0x5b,0x83,0xc4,0x18},7,normal_return_observer);
 normal_ftol_entry=va(0x945640);call_hook(0x6d03a8,0x945640,normal_ftol_observer);
 const uint32_t rng[]={0x6d0394,0x6d03e0,0x6d0474,0x6d04e8};for(unsigned j=0;j<4;j++)call_hook(rng[j],0x90cfc0,observe_tactic_rng);
 const uint32_t calls[]={0x6d04c5,0x6d055f,0x6d0595,0x6d05b9,0x6d05dd,0x6d0601,0x6d0625,0x6d0649,0x6d066d,0x6d0691,0x6d06c1,0x6d06f1,0x6d0721,0x6d0751,0x6d0781,0x6d07b1,0x6d07e1,0x6d0811,0x6d0841};
 for(unsigned j=0;j<19;j++){unsigned char*p=va(calls[j]);if(p[0]!=0xe8||get32(p+1)+calls[j]+5!=0x6d0980)die("normal event CALL");put32(p+1,(uint32_t)normal_event_stop-(uint32_t)(p+5));}
}
