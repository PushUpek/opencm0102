/* Execute original dispatcher instructions 00711046..00711095, private PE only. */
#define main unused_penalty_main
#include "main.c"
#undef main
static void put32_step(unsigned char *p,uint32_t v){memcpy(p,&v,4);}
__attribute__((naked)) static void execute_step(void *subject __attribute__((unused)),void *fragment __attribute__((unused)),void *out __attribute__((unused))) {
 __asm__ volatile(".intel_syntax noprefix\n"
  "push ebp\n push ebx\n push esi\n push edi\n"
  "mov esi,[esp+20]\n mov ebp,[esp+24]\n mov edi,[esp+28]\n"
  "sub esp,0x300\n call ebp\n add esp,0x300\n"
  "pop edi\n pop esi\n pop ebx\n pop ebp\n ret\n .att_syntax prefix");
}
int main(int argc,char **argv) {
 if(argc!=3)die("usage: spatial_preparation original output");
 unsigned char *image=map_image(argv[1]);
 const uint32_t at[]={0x2c39b0,0x2c39ed,0x2c3a5e,0x2c3a72,0x2f09e5},expected[]={0x9689a0,0x968970,0x9689a0,0x968940,0xa15e44};
 for(int i=0;i<5;i++){uint32_t a;memcpy(&a,image+at[i],4);if(a!=expected[i])die("dependency fingerprint");put32_step(image+at[i],(uint32_t)(image+expected[i]-0x400000));}
 if(memcmp(image+0x311046,"\x8a\x5e\x27",3) || memcmp(image+0x311096,"\x8a\x56\x27",3))die("step boundary fingerprint");
 unsigned char *exit=VirtualAlloc(NULL,4096,MEM_COMMIT|MEM_RESERVE,PAGE_EXECUTE_READWRITE);if(!exit)die("exit allocation");
 /* Capture the original float32 stack local and AL; return to the bridge. */
 const unsigned char capture[]={0x8b,0x54,0x24,0x60,0x89,0x17,0x88,0x47,0x04,0xc3};memcpy(exit,capture,sizeof(capture));
 image[0x311096]=0xe9;put32_step(image+0x311097,(uint32_t)(exit-(image+0x31109b)));
 FlushInstructionCache(GetCurrentProcess(),image,0x320000);FlushInstructionCache(GetCurrentProcess(),exit,sizeof(capture));
 unsigned char *match=calloc(1,0x9000),*saved=malloc(0x9000);uint16_t tactics[2][11]={{0}},saved_tactics[2][11];
 if(!match || !saved)die("allocation");
 put32_step(match+0x8ebc,(uint32_t)tactics[0]);put32_step(match+0x8ec0,(uint32_t)tactics[1]);
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");unsigned calls=0;
 const uint32_t rng_offsets[]={0x6d6c30,0x9e1f60,0x9e1f5c};uint32_t rng_before[3],rng_after[3];
 for(int i=0;i<3;i++)memcpy(&rng_before[i],image+rng_offsets[i],4);
 unsigned short old,cw,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(old));
 for(int mode=0;mode<3;mode++) {
  __asm__ volatile("fldcw %0"::"m"(modes[mode]));
  for(int side=0;side<2;side++)for(int scenario=0;scenario<13;scenario++)
  for(int sy=0;sy<12;sy++)for(int sx=0;sx<9;sx++)for(int ty=0;ty<12;ty++)for(int tx=0;tx<9;tx++) {
   for(int i=0;i<40;i++){unsigned char *p=match+0x4796+i*0x1be;memset(p,0,0x1be);p[0x19]=255;p[0x27]=i/20;put32_step(p+0x19e,(uint32_t)match);}
   memset(tactics,0,sizeof(tactics));
   unsigned char *subject=match+0x4796+side*0x22d8;subject[0x102]=tx;subject[0x103]=ty;
   int other=1-side;unsigned char *p=match+0x4796+other*0x22d8+(scenario==9?19:0)*0x1be;
   p[0x19]=0;p[0x102]=sx;p[0x103]=sy;
   if(scenario==0)p[0x19]=255;
   if(scenario==2)tactics[other][0]=1;
   if(scenario==3)tactics[other][0]=2;
   if(scenario==4)tactics[other][0]=3;
   if(scenario==5)p[0x2b]=1;
   if(scenario==6)tactics[other][0]=256;
   if(scenario==7)tactics[other][0]=257;
   if(scenario==8){unsigned char *q=p+0x1be;q[0x19]=1;q[0x102]=tx;q[0x103]=ty;}
   if(scenario==10){p[0x19]=11;tactics[other][0]=1;}
   if(scenario==11){put32_step(p+0x19e,0);tactics[other][0]=1;}
   if(scenario==12)for(int i=0;i<20;i++){unsigned char *q=p+i*0x1be;q[0x19]=0;q[0x102]=tx;q[0x103]=ty;}
   memcpy(saved,match,0x9000);memcpy(saved_tactics,tactics,sizeof(tactics));unsigned char result[5]={0};
   unsigned short before_status,after_status;__asm__ volatile("fnstsw %0":"=m"(before_status));
   execute_step(subject,image+0x311046,result);
   for(int i=0;i<3;i++)memcpy(&rng_after[i],image+rng_offsets[i],4);
   __asm__ volatile("fnstsw %0":"=m"(after_status));
   if(((before_status^after_status)&0x3800)!=0 || memcmp(saved,match,0x9000) || memcmp(saved_tactics,tactics,sizeof(tactics)) || memcmp(rng_before,rng_after,sizeof(rng_before)) || result[4]>60)die("step state/stack changed");
   if(fwrite(result,1,5,out)!=5)die("write");calls++;
  }
  __asm__ volatile("fnstcw %0":"=m"(cw));if(cw!=modes[mode])die("control word changed");
 }
 __asm__ volatile("fldcw %0"::"m"(old));if(fclose(out))die("close");
 fprintf(stderr,"spatial original cases=%u private_rng=[%lu,%lu,%lu]\n",calls,(unsigned long)rng_before[0],(unsigned long)rng_before[1],(unsigned long)rng_before[2]);free(saved);free(match);VirtualFree(exit,0,MEM_RELEASE);VirtualFree(image,0,MEM_RELEASE);return 0;
}
