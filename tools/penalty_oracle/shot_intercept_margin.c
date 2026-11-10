/* Original integer block, with the RNG argument still occupying its slot. */
#define main unused_penalty_main
#include "main.c"
#undef main
static void *entry;static int score,attempt,scaled;
__attribute__((naked))static void enter(void){__asm__ volatile("pushl $0\n jmp *_entry");}
static LONG WINAPI margin_fault(EXCEPTION_POINTERS*e){fprintf(stderr,"margin fault eip=%08lx\n",e->ContextRecord->Eip);ExitProcess(2);return EXCEPTION_CONTINUE_SEARCH;}
__attribute__((naked))static int execute(void){__asm__ volatile("pushl %ebp\n pushl %edi\n subl $64,%esp\n movl _scaled,%eax\n movl %eax,0x10(%esp)\n movl $36,0x14(%esp)\n movl _score,%ebp\n movl _attempt,%edi\n call _enter\n movswl %di,%eax\n addl $64,%esp\n popl %edi\n popl %ebp\n ret");}
int main(int argc,char **argv){
 if(argc!=3)die("usage: margin original output");unsigned char *image=map_image(argv[1]);AddVectoredExceptionHandler(1,margin_fault);
 if(image[0x30e2db]!=0xb8||image[0x30e2e2]!=0x8b||image[0x30e2f4]!=0x66)die("margin fingerprint");
 image[0x30e2f4]=0xc3;entry=image+0x30e2db;
 FILE *f=fopen(argv[2],"wb");uint32_t header[]={0x314d4953,196608,16};if(!f||fwrite(header,4,3,f)!=3)die("margin header");
 unsigned short saved,modes[]={0x7f,0x27f,0x37f},after,top0,top1;__asm__ volatile("fnstcw %0":"=m"(saved));
 for(unsigned k=0;k<65536;k++)for(unsigned pc=0;pc<3;pc++){
  score=(int16_t)k;attempt=(int16_t)(k*7919+12345);scaled=(int32_t)(k*104729u+0x80001234u);
  __asm__ volatile("fnclex; fldcw %1; fnstsw %0":"=m"(top0):"m"(modes[pc]));int result=execute();
  __asm__ volatile("fnstcw %0; fnstsw %1":"=m"(after),"=m"(top1));if(after!=modes[pc]||((top0^top1)&0x3800))die("margin CW/TOP");
  int32_t row[]={score,attempt,scaled,result};if(fwrite(row,4,4,f)!=4)die("margin row");
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(f))die("margin close");return 0;
}
