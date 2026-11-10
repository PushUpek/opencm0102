/* Actual006E6092..006E615F, real CRT FTOL and binary64 spill. */
#define main unused_penalty_main
#include "main.c"
#undef main
void *final_entry;
uint32_t final_data[10],final_result[2];
unsigned char final_staff[110],final_club[581],final_nation[290];
void final_invoke(void);void final_finish(void);
__asm__(".text\n.globl _final_invoke\n_final_invoke:\n"
 "push %ebx\npush %ebp\npush %esi\npush %edi\nsub $0xb0,%esp\n"
 "mov _final_data+4,%eax\nmov %eax,0x14(%esp)\n"
 "mov _final_data+8,%eax\nmov %eax,0x18(%esp)\n"
 "mov _final_data+12,%eax\nmov %eax,0x74(%esp)\n"
 "movl $_final_staff,0x64(%esp)\nxor %eax,%eax\n"
 "cmpl $0,_final_data+24\nje 1f\nmov $_final_club,%eax\n"
 "1:mov %eax,0x78(%esp)\njmp *_final_entry\n"
 ".globl _final_finish\n_final_finish:\n"
 "mov 0x14(%esp),%eax\nmov %eax,_final_result+4\n"
 "mov %esi,_final_result\n"
 "add $0xb0,%esp\npop %edi\npop %esi\npop %ebp\npop %ebx\nret\n");
static void wr(void*p,uint32_t v){memcpy(p,&v,4);}
int main(int argc,char**argv){
 if(argc!=3)die("usage: final score original output");unsigned char*image=map_image(argv[1]);
 unsigned rewritten=0;
 for(unsigned at=0x2e6092;at+4<=0x2e615f;at++){
  uint32_t v;memcpy(&v,image+at,4);
  if(v==0xae2364||v==0x9689b8){wr(image+at,(uint32_t)(image+v-0x400000));rewritten++;at+=3;}
 }
 if(rewritten!=2)die("final operand count");
 image[0x2e615f]=0xe9;wr(image+0x2e6160,(uint32_t)((unsigned char*)final_finish-image-0x2e6164));final_entry=image+0x2e6092;
 FILE*f=fopen(argv[2],"wb");uint32_t header[]={0x31465343,196608,48};if(!f||fwrite(header,4,3,f)!=3)die("final header");
 unsigned short saved;__asm__ volatile("fnstcw %0":"=m"(saved));
 for(unsigned pc=0;pc<3;pc++){
  unsigned short cw=(unsigned short)(0x7f+(pc==0?0:pc==1?0x200:0x300));__asm__ volatile("fnclex;fldcw %0"::"m"(cw));
  for(unsigned j=0;j<65536;j++){
   const int scores[]={-2147483647,-1000000,-101,-100,-1,0,1,99,100,101,1000000,16777217,2147483600};
   int score=j%2?(int)(j*137%20001)-10000:scores[(j/2)%13];
   uint32_t data[]={pc,(uint32_t)score,(uint32_t)((int)(j*73%801)-400),j%7==0?0x800:j%7==1?0x801:j*733,j%8,6,(j>>3)&1,(j>>4)&1,(j>>5)&1,(j>>6)&255};
   memcpy(final_data,data,40);wr(final_staff,data[4]);wr(image+0x6e2364,data[5]);
   uint32_t target=data[6]?(uint32_t)final_club:0;
   wr(final_staff+0x39,data[8]?target:target?(uint32_t)final_staff:(uint32_t)final_club);
   wr(final_club+0x53,data[7]?(uint32_t)final_nation:0);final_nation[0x11c]=(unsigned char)data[9];
   memset(final_result,0,sizeof(final_result));
   unsigned short top0,top1,after;__asm__ volatile("fnstsw %0":"=m"(top0));final_invoke();__asm__ volatile("fnstsw %0;fnstcw %1":"=m"(top1),"=m"(after));if(after!=cw||((top0^top1)&0x3800))die("final CW/TOP");
   if(fwrite(data,4,10,f)!=10||fwrite(final_result,4,2,f)!=2)die("final row");
  }
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(f))die("final close");return 0;
}
