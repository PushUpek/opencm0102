/* Original 00703FF7..007040B5, including original ftol and action tables. */
#define main unused_penalty_main
#include "main.c"
#undef main
static uint32_t get32(const void *p){uint32_t v;memcpy(&v,p,4);return v;}
static void put32(void *p,uint32_t v){memcpy(p,&v,4);}
static void __attribute__((naked,cdecl)) evaluate(void *entry,void *player,const uint32_t *row){
 __asm__ volatile("pushl %ebp\n pushl %esi\n pushl %edi\n pushl %ebx\n subl $0x700,%esp\n movl 0x714(%esp),%edi\n movl 0x718(%esp),%esi\n movl 0x71c(%esp),%ebx\n movl 4(%ebx),%eax\n movl %eax,0x694(%esp)\n movl 8(%ebx),%eax\n movl %eax,0x698(%esp)\n movl 12(%ebx),%eax\n movl %eax,0x34(%esp)\n movl 20(%ebx),%eax\n movl %eax,0x10(%esp)\n movl $0,0x0c(%esp)\n call *%edi\n addl $0x700,%esp\n popl %ebx\n popl %edi\n popl %esi\n popl %ebp\n ret");
}
int main(int argc,char **argv){
 if(argc!=3)die("usage: shot-outcome-intensity original output");unsigned char *image=map_image(argv[1]);
 unsigned char *entry=image+0x303ff7;
 if(memcmp(entry,"\x8a\x44\x24\x14\x0f\xbf\x6c\x24\x38",9)||get32(image+0x304035)!=0x70a784||get32(image+0x30403c)!=0x70a760||image[0x3040b5]!=0x0f)die("shot intensity fingerprint");
 put32(image+0x304035,(uint32_t)(image+0x30a784));put32(image+0x30403c,(uint32_t)(image+0x30a760));
 for(unsigned k=0;k<9;k++){uint32_t at=get32(image+0x30a760+k*4);if(at<0x704040||at>0x704080)die("intensity table");put32(image+0x30a760+k*4,(uint32_t)(image+at-0x400000));}
 for(unsigned at=0x704040;at<=0x704080;at+=8){uint32_t old=get32(image+at-0x400000+2);if(old<0x960000||old>0x970000)die("intensity constant");put32(image+at-0x400000+2,(uint32_t)(image+old-0x400000));}
 image[0x3040b5]=0xc3;
 unsigned char player[446]={0},match[65536]={0},baseline[65536]={0};put32(player+0x19e,(uint32_t)match);
 const int16_t values[]={-32768,-32767,-1535,-1001,-652,-240,-100,-1,0,1,9,10,14,15,25,26,60,61,100,120,239,240,241,260,274,375,500,1000,6500,32766,32767,200};
 const uint32_t totals[]={0,0x7fffffff,0x80000000,0xffffffff};const unsigned short cws[]={0x7f,0x27f,0x37f};
 uint32_t count=256*32*3,header[]={0x314f4953,count,32};FILE *out=fopen(argv[2],"wb");if(!out||fwrite(header,4,3,out)!=3)die("intensity header");
 for(unsigned action=0;action<256;action++)for(unsigned k=0;k<32;k++)for(unsigned p=0;p<3;p++){
  uint32_t row[]={(uint32_t[]){24,53,64}[p],action,(uint32_t)(int32_t)values[k],(uint32_t)(int32_t)values[(k*7+3)%32],(uint32_t)(int32_t)values[(k*11+5)%32],k%2,totals[k%4],0};
  put32(player+0x39,row[4]&65535);put32(match+0x4786,row[6]);memcpy(baseline,match,65536);unsigned char before[446];memcpy(before,player,446);
  unsigned short saved,after,top0,top1;__asm__ volatile("fnstcw %0; fnstsw %1; fnclex; fldcw %2":"=m"(saved),"=m"(top0):"m"(cws[p]));
  evaluate(entry,player,row);__asm__ volatile("fnstcw %0; fnstsw %1; fldcw %2":"=m"(after),"=m"(top1):"m"(saved));
  if(after!=cws[p]||((top0^top1)&0x3800))die("intensity CW/TOP");row[7]=get32(match+0x4786);put32(baseline+0x4786,row[7]);
  if(memcmp(match,baseline,65536)||memcmp(player,before,446))die("intensity write footprint");
  if(fwrite(row,4,8,out)!=8)die("intensity row");
 }
 if(fclose(out))die("intensity close");return 0;
}
