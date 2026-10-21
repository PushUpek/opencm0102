/* Actual manager F1 square sequence and original ftol in a private PE. */
#define main unused_penalty_main
#include "main.c"
#undef main
#pragma pack(push,1)
typedef struct {uint32_t precision,field;int32_t score;unsigned char raw[10];} Row;
#pragma pack(pop)
unsigned char observed_value[10];void *original_ftol;
__attribute__((naked)) static void observe_value(void){__asm__ volatile("fstpt _observed_value\n fldt _observed_value\n jmp *_original_ftol");}
static void put32(void *p,uint32_t v){memcpy(p,&v,4);}
static void rebase(unsigned char *image,uint32_t operand,uint32_t expected){uint32_t value;memcpy(&value,image+operand-0x400000,4);if(value!=expected)die("numeric operand fingerprint");put32(image+operand-0x400000,(uint32_t)image+expected-0x400000);}
static void hook(unsigned char *image,uint32_t site){unsigned char *p=image+site-0x400000;uint32_t d;memcpy(&d,p+1,4);if(p[0]!=0xe8||site+5+d!=0x945640)die("ftol fingerprint");put32(p+1,(uint32_t)observe_value-(uint32_t)(p+5));}
int main(int argc,char **argv){
 if(argc!=3||sizeof(Row)!=22)die("usage/layout");unsigned char *image=map_image(argv[1]);original_ftol=image+0x545640;
 rebase(image,0x6c7103,0x96d410);double constant;memcpy(&constant,image+0x56d410,8);if(constant!=-5.0)die("manager constant");hook(image,0x6c7107);
 const unsigned char bytes[]={0xd9,0x85,0xf1,0,0,0,0xd9,0xc0,0xd8,0xc9,0xdc,0x0d};if(memcmp(image+0x2c70f7,bytes,sizeof(bytes))||memcmp(image+0x2c710c,"\x2b\xf8",2))die("manager sequence fingerprint");image[0x2c710c]=0xc3;
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x314d434e,12288,22};fwrite(header,4,3,out);unsigned short old,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(old));unsigned char subject[446]={0};
 for(unsigned pc=0;pc<3;pc++)for(unsigned i=0;i<4096;i++){
  Row r={0};r.precision=(uint32_t[]){24,53,64}[pc];uint32_t v=i*1664525u+1013904223u;r.field=i<24?(uint32_t[]){0,0x80000000,0x3f800000,0xbf800000,0x459c4000,0xc59c4000,0x45800001,0xc5800001,0x3f000000,0xbf000000,0x3f000001,0xbf000001,0x3f7c0a98,0xbf7c0a98,0x3f7fffff,0xbf7fffff,0x3e00d1b6,0xbe00d1b6,0x37800000,0xb7800000,0x3effffff,0xbeffffff,0x3d000001,0xbd000001}[i]:0x37800000+v%(0x459c4000-0x37800000+1);if(i>=24&&i%2)r.field|=0x80000000;memcpy(subject+0xf1,&r.field,4);
  __asm__ volatile("fldcw %0"::"m"(modes[pc]));unsigned short before,after,cw;__asm__ volatile("fnstsw %0":"=m"(before));void *fn=image+0x2c70f7;int32_t result;
  __asm__ volatile("pushl %%ebp\n movl %%ebx,%%ebp\n call *%%edi\n fstp %%st(0)\n popl %%ebp":"=a"(result):"b"(subject),"D"(fn):"ecx","edx","memory","cc","st","st(1)");r.score=result;memcpy(r.raw,observed_value,10);
  __asm__ volatile("fnstsw %0\n fnstcw %1":"=m"(after),"=m"(cw));if(cw!=modes[pc]||((before^after)&0x3800))die("manager control");fwrite(&r,sizeof(r),1,out);
 }
 __asm__ volatile("fldcw %0"::"m"(old));if(ferror(out)||fclose(out))die("close");return 0;
}
