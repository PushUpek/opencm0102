/* Original 006F93F8..006F9427, stopped before RNG(20). */
#define main unused_penalty_main
#include "main.c"
#undef main
int main(int argc,char **argv){
 if(argc!=3)die("usage: reception-ratio original output");unsigned char *image=map_image(argv[1]),*entry=image+0x2f93f8;
 if(memcmp(entry,"\x8a\x47\x04\x84\xc0\x74\x20",7)||image[0x2f9427]!=0x6a)die("reception ratio fingerprint");image[0x2f9427]=0xc3;
 unsigned char player[446]={0};unsigned short cws[]={0x7f,0x27f,0x37f};
 uint32_t header[]={0x31524352,256*256*3,16};FILE*out=fopen(argv[2],"wb");if(!out||fwrite(header,4,3,out)!=3)die("reception ratio header");
 for(unsigned successes=0;successes<256;successes++)for(unsigned attempts=0;attempts<256;attempts++)for(unsigned p=0;p<3;p++){
  player[4]=attempts;player[5]=successes;unsigned char before[446];memcpy(before,player,446);
  unsigned short saved,after,top0,top1;uint32_t value;
  __asm__ volatile("fnstcw %0; fnstsw %1; fnclex; fldcw %2":"=m"(saved),"=m"(top0):"m"(cws[p]));
  __asm__ volatile("subl $0x100,%%esp\n call *%%ebx\n movl 0x50(%%esp),%%eax\n addl $0x100,%%esp":"=a"(value):"D"(player),"b"(entry):"ecx","edx","memory","cc","st","st(1)");
  __asm__ volatile("fnstcw %0; fnstsw %1; fldcw %2":"=m"(after),"=m"(top1):"m"(saved));
  if(after!=cws[p]||((top0^top1)&0x3800)||memcmp(player,before,446))die("reception ratio invariants");
  uint32_t row[]={(uint32_t[]){24,53,64}[p],successes,attempts,value};if(fwrite(row,4,4,out)!=4)die("reception ratio row");
 }
 if(fclose(out))die("reception ratio close");return 0;
}
