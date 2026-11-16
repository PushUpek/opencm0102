/* Actual CRT 00945FF0, positive exponent1.5; no game process. */
#define main unused_penalty_main
#include "main.c"
#undef main
static void *power;
static uint64_t input;
__attribute__((used))static const double exponent=1.5;
static unsigned char result[10];
__attribute__((naked))static void execute(void){__asm__ volatile(
 "pushl %eax\n pushl %ecx\n pushl %edx\n fldl _input\n fldl _exponent\n call *_power\n fstpt _result\n popl %edx\n popl %ecx\n popl %eax\n ret");}
int main(int argc,char**argv){
 if(argc!=3)die("domestic power usage");unsigned char*image=map_image(argv[1]);
 uint32_t sites[]={0x94606f,0x94607c,0x9461f5,0x94bd0c,0x94bd1c,0x94bd2d},targets[]={0xde2f84,0xad6c28,0xad6c20,0x9715dc,0x9715cc,0x9715ec};
 for(unsigned i=0;i<6;i++){uint32_t original;memcpy(&original,image+sites[i]-0x400000,4);if(original!=targets[i])die("power fingerprint");uint32_t address=(uint32_t)(image+targets[i]-0x400000);memcpy(image+sites[i]-0x400000,&address,4);}
 power=image+0x545ff0;uint32_t zero=0;memcpy(image+0x9e2f84,&zero,4);
 FILE*f=fopen(argv[2],"wb");uint32_t header[]={0x31575044,8192,18};if(!f||fwrite(header,4,3,f)!=3)die("header");
 unsigned short saved,cw=0x27f;__asm__ volatile("fnstcw %0":"=m"(saved));
 for(unsigned i=0;i<8192;i++){
  double v=i==0?0.5499:i==1?0.25:0.01+(double)(i*7919%999900)/10000.0;
  memcpy(&input,&v,8);unsigned short before,after,got;
  __asm__ volatile("fnclex;fldcw %1;fnstsw %0":"=m"(before):"m"(cw));execute();
  __asm__ volatile("fnstsw %0;fnstcw %1":"=m"(after),"=m"(got));if(got!=cw||((before^after)&0x3800))die("power CW/TOP");
  if(fwrite(&input,8,1,f)!=1||fwrite(result,10,1,f)!=1)die("row");
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(f))die("close");return 0;
}
