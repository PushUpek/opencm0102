#define main unused_penalty_main
#include "main.c"
#undef main
#pragma pack(push,1)
typedef struct {int16_t action;int8_t sx,sy,tx,ty;int16_t current,match,table;uint32_t argument,field;uint8_t state;int8_t a,b;uint8_t pc;uint8_t value;int16_t output;uint8_t called;int32_t threshold;int16_t delta;} Row;
#pragma pack(pop)
volatile uint32_t observed_called,observed_threshold;volatile uint16_t observed_delta;
__attribute__((naked)) static void observe(void){__asm__ volatile("movl %eax,_observed_threshold\n movw %di,_observed_delta\n movl $1,_observed_called\n movl %eax,%ecx\n negl %ecx\n cmpw %ax,%di\n ret");}
static uint32_t seed=0x713e90;static uint32_t next_value(void){seed=seed*1664525u+1013904223u;return seed;}
static void put32(unsigned char *p,uint32_t v){memcpy(p,&v,4);}
static void rebase(unsigned char *image,unsigned offset,uint32_t expected){uint32_t v;memcpy(&v,image+offset,4);if(v!=expected)die("relocation fingerprint");put32(image+offset,(uint32_t)image+expected-0x400000);}
int main(int argc,char **argv){
 if(argc!=3||sizeof(Row)!=34)die("usage/layout");unsigned char *image=map_image(argv[1]);
 rebase(image,0x313f66,0x96d84c);rebase(image,0x313f72,0x96d848);rebase(image,0x2cb6f8,0xb67c30);
 unsigned char *hook=image+0x313f7d;if(memcmp(hook,"\x8b\xc8\xf7\xd9\x66\x3b\xf8",7))die("observer fingerprint");hook[0]=0xe8;put32(hook+1,(uint32_t)observe-(uint32_t)(hook+5));hook[5]=hook[6]=0x90;
 typedef unsigned char (__attribute__((thiscall)) *Fn)(void *,int,int,int,int,int,float,void *);Fn fn=(Fn)(image+0x313e90);
 unsigned char subject[446]={0},aux[64]={0},match[0x8ee0]={0};put32(subject+0x6d,(uint32_t)aux);put32(subject+0x19e,(uint32_t)match);
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x31444341,196608,34};fwrite(header,4,3,out);
 unsigned short modes[]={0x7f,0x27f,0x37f},old;__asm__ volatile("fnstcw %0":"=m"(old));
 for(unsigned k=0;k<65536;k++)for(unsigned pc=0;pc<3;pc++){
 Row r={0};r.action=k;r.pc=(unsigned char[]){24,53,64}[pc];r.sx=k%9;r.sy=(k/9)%12;r.tx=(k/108)%9;r.ty=(k/972)%12;if(k%5==0){r.tx=r.sx;r.ty=r.sy;}
 r.current=next_value()>>16;r.match=next_value()>>16;r.table=next_value()>>16;
 // Same operands across the three PCs; cancellation near integer thresholds.
 uint32_t saved_seed=seed;seed=k*1664525u+1013904223u;r.current=next_value()>>16;r.match=next_value()>>16;r.table=next_value()>>16;
 r.argument=(uint32_t[]){0,0x3f800000,0x40a00000,0x40800001,0x3eaaaaab,0x459c4000,0xc0800001,0x2f800000}[k%8];
 r.field=(uint32_t[]){0,0x3f800001,0xc0800001,0x3eaaaaab,0x459c4000,0xc59c4000,0x2f800000}[k%7];r.state=k>>8;r.a=k;r.b=k>>8;seed=saved_seed;
 memcpy(subject+0x19a,&r.current,2);memcpy(match+0x8ed8,&r.match,2);memcpy(subject+0xe5,&r.field,4);subject[0x2c]=r.state;aux[0x30]=r.a;aux[0x3b]=r.b;
 int index=(r.ty-r.sy)+24*(r.tx-r.sx);memcpy(image+0x767c30+index*2,&r.table,2);float argument;memcpy(&argument,&r.argument,4);
 uint16_t words[]={0xa55a,0xdead,0x5aa5};observed_called=observed_threshold=observed_delta=0;
 unsigned char saved_subject[446];memcpy(saved_subject,subject,446);__asm__ volatile("fldcw %0"::"m"(modes[pc]));unsigned short before,after,cw;__asm__ volatile("fnstsw %0":"=m"(before));
 r.value=fn(subject,r.action,r.sx,r.sy,r.tx,r.ty,argument,words+1);r.output=words[1];r.called=observed_called;r.threshold=observed_threshold;r.delta=observed_delta;
 __asm__ volatile("fnstsw %0\n fnstcw %1":"=m"(after),"=m"(cw));if(words[0]!=0xa55a||words[2]!=0x5aa5||memcmp(saved_subject,subject,446)||cw!=modes[pc]||((before^after)&0x3800))die("write/control");fwrite(&r,sizeof(r),1,out);
 }
 __asm__ volatile("fldcw %0"::"m"(old));if(ferror(out)||fclose(out))die("close");return 0;
}
