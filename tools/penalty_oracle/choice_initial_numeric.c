/* Original two numeric sequences in a bounded finite domain, no substitute FP. */
#define main unused_penalty_main
#include "main.c"
#undef main
#pragma pack(push,1)
typedef struct {uint32_t precision,distance;int16_t word35;uint32_t field4d;int32_t distance_score,quality_score;unsigned char distance_raw[10],quality_raw[10];} Row;
#pragma pack(pop)
unsigned char observed_value[10];void *original_ftol;
__attribute__((naked)) static void observe_value(void){__asm__ volatile("fstpt _observed_value\n fldt _observed_value\n jmp *_original_ftol");}
static void put32(void *p,uint32_t v){memcpy(p,&v,4);}
static void rebase(unsigned char *image,uint32_t operand,uint32_t expected){uint32_t value;memcpy(&value,image+operand-0x400000,4);if(value!=expected)die("numeric operand fingerprint");put32(image+operand-0x400000,(uint32_t)image+expected-0x400000);}
static void hook(unsigned char *image,uint32_t site){unsigned char *p=image+site-0x400000;uint32_t d;memcpy(&d,p+1,4);if(p[0]!=0xe8||site+5+d!=0x945640)die("ftol fingerprint");put32(p+1,(uint32_t)observe_value-(uint32_t)(p+5));}
int main(int argc,char **argv){
 if(argc!=3||sizeof(Row)!=42)die("usage/layout");unsigned char *image=map_image(argv[1]);original_ftol=image+0x545640;
 rebase(image,0x6c6e51,0x969580);rebase(image,0x6c6e57,0x968db0);rebase(image,0x6c6ec3,0x968da8);rebase(image,0x6c6ec9,0x96d22c);hook(image,0x6c6e5b);hook(image,0x6c6ecd);
 if(memcmp(image+0x2c6e60,"\x8b\xcd",2)||memcmp(image+0x2c6ed2,"\x89\x44\x24\x1c",4))die("numeric return fingerprint");image[0x2c6e60]=0xc3;image[0x2c6ed2]=0xc3;
 unsigned short old,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(old));unsigned char subject[446]={0};
 const int16_t words[]={-32768,-15001,-15000,-1,0,1,14999,15000,15001,32767,-30000,-16384,8191,8192,16384,30000};const uint32_t fields[]={0,0x3f800001,0xbf800001,0x459c4000,0xc59c4000,0x2f800000,0xaf800000,0x3eaaaaab,0xbeaaaaab,0x45800001,0xc5800001,0x3effffff,0x46000000,0x460ca000,0x4611556c,0x461c4000,0x46800000,0x47000000,0xc61c4000,0xc7000000};
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x3149434e,104640,42};fwrite(header,4,3,out);
 for(unsigned pc=0;pc<3;pc++)for(unsigned dist=0;dist<109;dist++)for(unsigned w=0;w<16;w++)for(unsigned f=0;f<20;f++){
  Row r={0};r.precision=(uint32_t[]){24,53,64}[pc];if(dist<108)memcpy(&r.distance,image+0x615e44+dist*4,4);else r.distance=0x459c4000;r.word35=words[w];r.field4d=fields[f];memcpy(subject+0x35,&r.word35,2);memcpy(subject+0x4d,&r.field4d,4);__asm__ volatile("fldcw %0"::"m"(modes[pc]));unsigned short before,after,cw;__asm__ volatile("fnstsw %0":"=m"(before));
  void *fn=image+0x2c6e47;uint32_t distance=r.distance;int32_t result;
  __asm__ volatile("subl $160,%%esp\n movl %%ebx,28(%%esp)\n call *%%edi\n addl $160,%%esp":"=a"(result):"b"(distance),"D"(fn):"ecx","edx","memory","cc","st","st(1)");r.distance_score=result;memcpy(r.distance_raw,observed_value,10);
  fn=image+0x2c6eb2;
  __asm__ volatile("pushl %%ebp\n movl %%ebx,%%ebp\n subl $160,%%esp\n call *%%edi\n addl $160,%%esp\n popl %%ebp":"=a"(result):"b"(subject),"D"(fn):"ecx","edx","memory","cc","st","st(1)");r.quality_score=result;memcpy(r.quality_raw,observed_value,10);
  __asm__ volatile("fnstsw %0\n fnstcw %1":"=m"(after),"=m"(cw));if(cw!=modes[pc]||((before^after)&0x3800))die("numeric control");fwrite(&r,sizeof(r),1,out);
 }
 __asm__ volatile("fldcw %0"::"m"(old));if(ferror(out)||fclose(out))die("close");return 0;
}
