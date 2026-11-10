/* Original 006F2893..006F28EF, stopped before commentary. */
#define main unused_penalty_main
#include "main.c"
#undef main
static uint32_t bits(float value){uint32_t raw;memcpy(&raw,&value,4);return raw;}
static void put32(void *p,uint32_t value){memcpy(p,&value,4);}
static uint32_t get32(const void *p){uint32_t value;memcpy(&value,p,4);return value;}
int main(int argc,char **argv){
 if(argc!=3)die("usage: reserve original output");
 unsigned char *image=map_image(argv[1]),*entry=image+0x2f2893;
 const unsigned char expected[]={0xd9,0x86,0xa2,1,0,0,0xd8,0x0d,0xb8,0xd3,0x96,0};
 if(memcmp(entry,expected,sizeof(expected))||get32(image+0x2f28da)!=0x9688a8||image[0x2f28ef]!=0x8a)die("reserve fingerprint");
 if(get32(image+0x56d3b8)!=0x3f866666)die("reserve multiplier");
 put32(entry+8,(uint32_t)(image+0x56d3b8));put32(image+0x2f28da,(uint32_t)(image+0x5688a8));image[0x2f28ef]=0xc3;
 static const uint32_t patterns[]={0,0x80000000,0x3f800000,0xbf800000,0x42c80000,0xc2c80000,0x42c7ffff,0x42c80001,0x42be79e7,0x42be79e8,0x42be79e9,0x3eaaaaab,0x40000000,0x42480000,0x43000000,0xc3000000,0x00800000,0x80800000,0x7f7fffff,0xff7fffff,0x33800000,0xb3800000,0x47000000,0xc7000000};
 unsigned char player[446]={0},staff[110]={0};put32(player+0x69,(uint32_t)staff);
 unsigned short saved,cws[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(saved));
 FILE *out=fopen(argv[2],"wb");uint32_t count=256*27*3,header[]={0x31565243,count,20};if(!out||fwrite(header,4,3,out)!=3)die("reserve header");
 unsigned id=0;
 for(int trait=-128;trait<=127;trait++)for(unsigned pattern=0;pattern<27;pattern++){
  float scale;uint32_t multiplier=0x3f866666;memcpy(&scale,&multiplier,4);
  uint32_t crossing=bits((float)((2*(25-trait))/(double)scale));
  uint32_t input=pattern<24?patterns[pattern]:crossing+(pattern-25);
  if(pattern>=24&&crossing==0)input=(uint32_t[]){0x80000000,0,0x00800000}[pattern-24];
  for(unsigned precision=0;precision<3;precision++,id++){
   staff[0x5d]=(unsigned char)(int8_t)trait;put32(player+0x1a2,input);
   unsigned char before[446];memcpy(before,player,sizeof(before));
   unsigned short cw=cws[precision],after,top0,top1;
   __asm__ volatile("fnclex; fldcw %1; fnstsw %0":"=m"(top0):"m"(cw));
   __asm__ volatile("subl $64,%%esp\n call *%%edi\n addl $64,%%esp"::"S"(player),"D"(entry):"eax","ecx","edx","memory","cc","st","st(1)");
   __asm__ volatile("fnstcw %0; fnstsw %1; fldcw %2":"=m"(after),"=m"(top1):"m"(saved));
   if(after!=cw||((top0^top1)&0x3800))die("reserve CW/TOP");
   for(unsigned j=0;j<sizeof(player);j++)if((j<0x1a2||j>=0x1a6)&&player[j]!=before[j])die("reserve write footprint");
   uint32_t row[]={id,(uint32_t[]){24,53,64}[precision],(uint32_t)(int32_t)trait,input,get32(player+0x1a2)};
   if(fwrite(row,4,5,out)!=5)die("reserve row");
  }
 }
 if(id!=count||fclose(out))die("reserve close");return 0;
}
