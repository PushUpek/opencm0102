/* Original 0070E062..0070E0A3, including its real ftol helper. */
#define main unused_penalty_main
#include "main.c"
#undef main
static void put32(void *p,uint32_t value){memcpy(p,&value,4);}
static uint32_t get32(const void *p){uint32_t value;memcpy(&value,p,4);return value;}
static int32_t evaluate(void *entry,int32_t input,uint32_t distance,unsigned short cw){
 unsigned short saved,after,top0,top1;
 __asm__ volatile("fnstcw %0; fnstsw %1; fnclex; fldcw %2":"=m"(saved),"=m"(top0):"m"(cw));
 uint32_t result=distance;
 __asm__ volatile("subl $0x300,%%esp\n movl %%edx,0x234(%%esp)\n leal 1f,%%ecx\n pushl %%ecx\n pushl $0\n jmp *%%edi\n 1: addl $0x300,%%esp"
  :"+a"(input),"+d"(result):"D"(entry):"ecx","memory","cc","st","st(1)");
 __asm__ volatile("fnstcw %0; fnstsw %1; fldcw %2":"=m"(after),"=m"(top1):"m"(saved));
 if(after!=cw||((top0^top1)&0x3800))die("intercept CW/TOP");
 return (int32_t)result;
}
int main(int argc,char **argv){
 if(argc!=3)die("usage: shot-intercept-roll original output");
 unsigned char *image=map_image(argv[1]),*entry=image+0x30e062;
 if(memcmp(entry,"\xd9\x84\x24\x3c\x02\x00\x00\xdc\x05",9)||get32(entry+9)!=0x967890||get32(image+0x30e07a)!=0x9689a0||image[0x30e0a3]!=0x8b)die("intercept fingerprint");
 put32(entry+9,(uint32_t)(image+0x567890));put32(image+0x30e07a,(uint32_t)(image+0x5689a0));image[0x30e0a3]=0xc3;
 const uint32_t rolls[]={0,1,2,99,100,1799,0xffffffff,0xffffff9c,0xffff8000,32767,65535,65536,0x12348000,0x12347fff,0x80000000,0x7fffffff,3,7,9,10,14,15,25,59,60,120,200,300,400,500,1000,1800};
 const uint32_t extra[]={0xbf800000,0xc0000000,0x80000000,0x447a0000,0x3fb47ae0,0x3fb47ae2};
 FILE *out=fopen(argv[2],"wb");uint32_t count=(114*32+65536)*3,header[]={0x31524953,count,16};
 if(!out||fwrite(header,4,3,out)!=3)die("intercept header");
 const unsigned short cws[]={0x7f,0x27f,0x37f};unsigned written=0;
 for(unsigned d=0;d<115;d++){
  uint32_t distance=d<108?get32(image+0x615e44+d*4):d<114?extra[d-108]:0x3fb47ae1;
  unsigned total=d==114?65536:32;
  for(unsigned k=0;k<total;k++)for(unsigned p=0;p<3;p++){
   int32_t roll=d==114?(int32_t)(int16_t)k:(int32_t)rolls[k];
   uint32_t row[]={(uint32_t[]){24,53,64}[p],distance,(uint32_t)roll,(uint32_t)evaluate(entry,roll,distance,cws[p])};
   if(fwrite(row,4,4,out)!=4)die("intercept row");written++;
  }
 }
 if(written!=count||fclose(out))die("intercept close");return 0;
}
