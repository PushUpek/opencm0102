/* Inspect actual CRT power's FSTP double for bounded integer bases, not a table of answers. */
#define main unused_penalty_main
#include "main.c"
#undef main
static void rebase(unsigned char *image,unsigned offset,uint32_t expected){uint32_t v;memcpy(&v,image+offset,4);if(v!=expected)die("power relocation");v=(uint32_t)image+expected-0x400000;memcpy(image+offset,&v,4);}
static LONG WINAPI power_fault(EXCEPTION_POINTERS *p){fprintf(stderr,"power fault %lx at %p\n",p->ExceptionRecord->ExceptionCode,p->ExceptionRecord->ExceptionAddress);ExitProcess(9);return EXCEPTION_EXECUTE_HANDLER;}
int main(int argc,char **argv){
 SetErrorMode(SEM_FAILCRITICALERRORS|SEM_NOGPFAULTERRORBOX);SetUnhandledExceptionFilter(power_fault);
 if(argc!=3)die("usage power original output");unsigned char *image=map_image(argv[1]);rebase(image,0x54606f,0xde2f84);rebase(image,0x54607c,0xad6c28);rebase(image,0x5461f5,0xad6c20);
 FILE *out=fopen(argv[2],"wb");if(!out)die("power output");unsigned short old,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(old));double exponent=3.;void *fn=image+0x545ff0;
 for(int n=0;n<=32;n++)for(unsigned pc=0;pc<3;pc++)for(unsigned flag=0;flag<2;flag++){
  memcpy(image+0x9e2f84,&flag,4);double value=0;unsigned char extended[10];unsigned short before,after,cw;
  __asm__ volatile("fnclex\n fldcw %0"::"m"(modes[pc]));__asm__ volatile("fnstsw %0":"=m"(before));
  __asm__ volatile("fildl %1\n fldl %2\n call *%%edi\n fstpt %0":"=m"(extended):"m"(n),"m"(exponent),"D"(fn):"eax","ecx","edx","memory","cc","st","st(1)","st(2)","st(3)");
  __asm__ volatile("fldt %1\n fstpl %0":"=m"(value):"m"(extended):"st");__asm__ volatile("fnstsw %0\n fnstcw %1":"=m"(after),"=m"(cw));if(cw!=modes[pc]||((before^after)&0x3800))die("power control");
  uint32_t row[]={n,(uint32_t[]){24,53,64}[pc],flag};fwrite(row,4,3,out);fwrite(&value,8,1,out);fwrite(extended,10,1,out);
 }
 __asm__ volatile("fldcw %0"::"m"(old));if(ferror(out)||fclose(out))die("power close");return 0;
}
