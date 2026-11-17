/* Original0070A910..A98C and AA7E..AAFE; controlled external RNG inputs.
 * Keeper lookup/response and the remainder are deliberately outside this test. */
#define main unused_penalty_main
#include "main.c"
#undef main
static int draws[3],calls;
static int __attribute__((cdecl)) controlled_random(int bound){
 static const int expected[]={2000,1000,4};
 if(calls>=3||bound!=expected[calls])die("keeper prefix RNG ABI");
 return draws[calls++];
}
static void rewrite_call(unsigned char*image,uint32_t site){
 if(image[site-0x400000]!=0xe8)die("keeper prefix call fingerprint");
 int32_t offset=(unsigned char*)controlled_random-(image+site-0x400000+5);
 memcpy(image+site-0x400000+1,&offset,4);
}
static int __attribute__((naked,cdecl)) classify(void*entry __attribute__((unused)),int score __attribute__((unused)),int high __attribute__((unused))){
 __asm__ volatile("pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n subl $0x40,%esp\n movl 0x54(%esp),%eax\n movl 0x58(%esp),%ebp\n movl 0x5c(%esp),%ebx\n call *%eax\n movzbl %bl,%eax\n addl $0x40,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");
}
typedef int(__attribute__((thiscall))*Prefix)(void*,uint32_t);
#pragma pack(push,1)
typedef struct{uint32_t distance;int32_t first,second,extra;uint32_t precision;int32_t threshold,score;uint32_t high;int32_t draw;uint32_t outcome,calls;}Row;
#pragma pack(pop)
int main(int argc,char**argv){
 if(argc!=3||sizeof(Row)!=44)die("usage: goal line keeper original output");
 unsigned char*image=map_image(argv[1]);uint32_t constant;
 memcpy(&constant,image+0x30a91f,4);if(constant!=0x9689a0)die("keeper prefix constant fingerprint");
 constant=(uint32_t)(image+constant-0x400000);memcpy(image+0x30a91f,&constant,4);
 rewrite_call(image,0x70a95b);rewrite_call(image,0x70a967);rewrite_call(image,0x70aa95);rewrite_call(image,0x70aac1);
 if(memcmp(image+0x30a98c,"\x8a\x56\x27",3)||memcmp(image+0x30aafe,"\x8b\x8e",2))die("keeper prefix endpoint fingerprint");
 /* Native prologue cleanup only, after the actual FDIV/FTOL. */
 memcpy(image+0x30a98c,"\x5f\x5e\x5d\x5b\x81\xc4\x14\x02\x00\x00\xc2\x04\x00",13);
 image[0x30aafe]=0xc3;
 static unsigned char match[65536],player[446];uint32_t pointer=(uint32_t)match;memcpy(player+0x19e,&pointer,4);
 FILE*f=fopen(argv[2],"wb");uint32_t header[]={0x31504b47,65536*3*2,44};if(!f||fwrite(header,4,3,f)!=3)die("keeper prefix header");
 const unsigned short modes[]={0x7f,0x27f,0x37f};
 for(unsigned j=0;j<65536;j++)for(unsigned pc=0;pc<3;pc++)for(unsigned high=0;high<2;high++){
  Row r={0};float distance=(j%997)/73.0f;memcpy(&r.distance,&distance,4);if(j%19==0)r.distance=0x80000000;
  r.first=(j*7919)%2000;r.second=(j*103)%1000;r.extra=(int8_t)(j*31);r.precision=(unsigned[]){24,53,64}[pc];r.score=(int16_t)j;r.high=high;r.draw=j%3==0?0:j%3==1?1:3;
  match[0x8eaa]=(unsigned char)r.extra;draws[0]=r.first;draws[1]=r.second;draws[2]=r.draw;calls=0;
  unsigned short saved,cw,top0,top1;__asm__ volatile("fnstcw %0;fnstsw %1;fnclex;fldcw %2":"=m"(saved),"=m"(top0):"m"(modes[pc]));
  r.threshold=(int16_t)((Prefix)(image+0x30a910))(player,r.distance);if(calls!=2)die("keeper prefix draw count");
  r.outcome=classify(image+0x30aa7e,r.score,high);r.calls=calls-2;
  __asm__ volatile("fnstcw %0;fnstsw %1;fldcw %2":"=m"(cw),"=m"(top1):"m"(saved));
  if(cw!=modes[pc]||((top0^top1)&0x3800))die("keeper prefix CW/TOP");
  if(fwrite(&r,sizeof(r),1,f)!=1)die("keeper prefix row");
 }
 if(fclose(f))die("keeper prefix close");fprintf(stderr,"completed goal line keeper393216\n");return 0;
}
