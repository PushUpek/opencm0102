/* Original counter partition only; expiry call is a boundary observer. */
#define main unused_penalty_main
#include "main.c"
#undef main
__attribute__((used)) static void *entry;
__attribute__((used)) static uint32_t elapsed,days,low,high,sp,frame,values[4],calls,call_ok;
__attribute__((used)) static unsigned char injury[48],staff[110];
__attribute__((used)) static uint32_t manager[3];
__attribute__((naked)) static void expire_boundary(void){__asm__ volatile(
 "incl _calls\n cmpl $_manager,%ecx\n jne 1f\n cmpl $_staff,4(%esp)\n jne 1f\n cmpl $1,8(%esp)\n jne 1f\n movl $1,_call_ok\n 1: ret $8");}
__attribute__((naked)) static void finish(void){__asm__ volatile(
 "cmpl _frame,%esp\n jne 1f\n movl 0x10(%esp),%eax\n movl %eax,_values\n movl 0x14(%esp),%eax\n movl %eax,_values+4\n"
 "movl 0x18(%esp),%eax\n movl %eax,_values+8\n movl 0x1c(%esp),%eax\n movl %eax,_values+12\n"
 "1: movl _sp,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
__attribute__((naked)) static void execute(void){__asm__ volatile(
 "pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_sp\n subl $0x60,%esp\n movl %esp,_frame\n"
 "movl $0,0x10(%esp)\n movl $0,0x14(%esp)\n movl $0,0x18(%esp)\n movl $0,0x1c(%esp)\n movl $_staff,0x50(%esp)\n"
 "movl $_manager,%ebp\n movl $_injury,%edi\n movl _elapsed,%esi\n movl _days,%eax\n movl _low,%ecx\n jmp *_entry");}
static void put32(void *p,uint32_t x){memcpy(p,&x,4);}
int main(int argc,char **argv){
 if(argc!=3)return 1;
 unsigned char *image=map_image(argv[1]);entry=image+0x62c83a-0x400000;
 unsigned char *end=image+0x62cb35-0x400000;*end=0xe9;put32(end+1,(uint32_t)finish-(uint32_t)(end+5));
 unsigned char *expiry=image+0x62e700-0x400000;*expiry=0xe9;put32(expiry+1,(uint32_t)expire_boundary-(uint32_t)(expiry+5));
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x31505241,65536,40};fwrite(header,4,3,out);
 const int32_t counts[]={0,1,2,3,7,14,15,16,29,30,31,99,100,365,366,4096};
 const int16_t thresholds[]={-32768,-4096,-1,0,1,2,7,14,15,16,30,100,365,366,4096,32767};
 for(uint32_t k=0;k<65536;k++){
  elapsed=counts[k%16];days=counts[k/16%16];low=(uint32_t)(int32_t)thresholds[k/256%16];high=(uint32_t)(int32_t)thresholds[k/4096];
  memset(injury,0x5a,sizeof(injury));memcpy(injury+0x28,&high,2);memcpy(injury+0x2a,&low,2);memset(staff,0x69,sizeof(staff));
  unsigned char before[48];memcpy(before,injury,48);calls=call_ok=0;memset(values,0xa5,sizeof(values));
  unsigned short cw0,cw1,sw0,sw1;uint32_t seh0,seh1;
  __asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw0),"=m"(sw0),"=r"(seh0));execute();
  __asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw1),"=m"(sw1),"=r"(seh1));
  if(cw0!=cw1||((sw0^sw1)&0x3800)||seh0!=seh1||memcmp(before,injury,48)||calls>1||(calls&&!call_ok))die("boundary/x87/SEH");
  uint32_t row[]={k,elapsed,days,low,high,values[0],values[1],values[2],values[3],calls};if(fwrite(row,4,10,out)!=10)die("write");
 }
 if(fclose(out))die("close");
 VirtualFree(image,0,MEM_RELEASE);return 0;
}
