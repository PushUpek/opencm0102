/* Execute original dispatcher instructions 00711046..007110BA, private PE only. */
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
static uint32_t fixture_seed=0x571106;
static uint32_t next_fixture(void){fixture_seed=fixture_seed*1664525u+1013904223u;return fixture_seed;}
static int32_t index_of(unsigned char *match,uint32_t p){if(!p)return -1;uint32_t d=p-(uint32_t)(match+0x4796);if(d%0x1be || d/0x1be>=40)die("pointer outside captured roster");return d/0x1be;}
static void write32(FILE *f,uint32_t v){if(fwrite(&v,4,1,f)!=1)die("write32");}
int main(int argc,char **argv) {
 if(argc!=3)die("usage: role_cache_step original output");
 unsigned char *image=map_image(argv[1]);
 const uint32_t at[]={0x2c39b0,0x2c39ed,0x2c3a5e,0x2c3a72,0x2f09e5},expected[]={0x9689a0,0x968970,0x9689a0,0x968940,0xa15e44};
 for(int i=0;i<5;i++){uint32_t a;memcpy(&a,image+at[i],4);if(a!=expected[i])die("dependency fingerprint");put32_step(image+at[i],(uint32_t)(image+expected[i]-0x400000));}
 if(memcmp(image+0x311046,"\x8a\x5e\x27",3) || memcmp(image+0x3110bb,"\x8d\x4c\x24",3))die("step boundary fingerprint");
 unsigned char *exit=VirtualAlloc(NULL,4096,MEM_COMMIT|MEM_RESERVE,PAGE_EXECUTE_READWRITE);if(!exit)die("exit allocation");
 /* Capture return pointer, query locals and both zeroed scratch locals. */
 const unsigned char capture[]={0x89,0x47,0x08,0x8b,0x54,0x24,0x60,0x89,0x17,0x8a,0x44,0x24,0x2f,0x88,0x47,0x04,0x8a,0x44,0x24,0x49,0x88,0x47,0x0c,0x8b,0x44,0x24,0x4c,0x89,0x47,0x10,0xc3};memcpy(exit,capture,sizeof(capture));
 image[0x3110bb]=0xe9;put32_step(image+0x3110bc,(uint32_t)(exit-(image+0x3110c0)));
 FlushInstructionCache(GetCurrentProcess(),image,0x320000);FlushInstructionCache(GetCurrentProcess(),exit,sizeof(capture));
 unsigned char *match=calloc(1,0x10000),*saved=malloc(0x10000);uint16_t tactics[2][11]={{0}},saved_tactics[2][11];
 if(!match || !saved)die("allocation");
 put32_step(match+0x8ebc,(uint32_t)tactics[0]);put32_step(match+0x8ec0,(uint32_t)tactics[1]);
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");write32(out,0x32534352);write32(out,12288);
 const uint32_t rng_offsets[]={0x6d6c30,0x9e1f60,0x9e1f5c};uint32_t rng_before[3],rng_after[3];
 for(int i=0;i<3;i++)memcpy(&rng_before[i],image+rng_offsets[i],4);
 unsigned short old,cw,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(old));
 unsigned count=0;
 for(int mode=0;mode<3;mode++) {
  __asm__ volatile("fldcw %0"::"m"(modes[mode]));fixture_seed=0x571106;
  for(int n=0;n<4096;n++) {
   memset(tactics,0,sizeof(tactics));
   for(int side=0;side<2;side++)for(int slot=0;slot<11;slot++)tactics[side][slot]=slot==0?1:0;
   for(int i=0;i<40;i++) {
    unsigned char *p=match+0x4796+i*0x1be;memset(p,0,0x1be);
    p[0x19]=i%20<11?i%20:255;p[0x1a]=255;p[0x20]=255;p[0x27]=i/20;
    p[0x102]=next_fixture()%9;p[0x103]=next_fixture()%12;put32_step(p+0x19e,(uint32_t)match);
   }
   int subject=next_fixture()%40;put32_step(match+0xf59e,0);put32_step(match+0xf5a2,0);
   if(n>=16) {
    const signed char slots[]={-128,-2,-1,0,1,2,5,10,11,127},alt[]={-128,-1,0,1,5,10,11,127};
    const uint16_t words[]={0,1,2,3,257};
    for(int side=0;side<2;side++)for(int j=0;j<11;j++)tactics[side][j]=words[next_fixture()%5];
    for(int i=0;i<40;i++){unsigned char *p=match+0x4796+i*0x1be;p[0x19]=slots[next_fixture()%10];p[0x1a]=alt[next_fixture()%8];p[0x20]=(signed char)(next_fixture()%3)-1;p[0x2b]=next_fixture()%2;if(next_fixture()%9==0)put32_step(p+0x19e,0);}
    for(int side=0;side<2;side++)if(next_fixture()%3)put32_step(match+0xf59e + side*4,(uint32_t)(match+0x4796+(next_fixture()%40)*0x1be));
   } else for(int side=0;side<2;side++) {
    unsigned char *team=match+0x4796+side*0x22d8;
    if(n==0)for(int i=0;i<20;i++)team[i*0x1be + 0x19]=255;
    if(n==2)put32_step(match+0xf59e + side*4,(uint32_t)(team+5*0x1be));
    if(n==3)put32_step(match+0xf59e + side*4,(uint32_t)(team+19*0x1be));
    if(n==4 || n==9)for(int j=0;j<11;j++)tactics[side][j]=n==9?3:0;
    if(n>=5 && n<=8) {
     for(int i=0;i<20;i++)team[i*0x1be + 0x19]=255;
     team[0x19]=4;
     for(int i=18;i<20;i++){unsigned char *p=team+i*0x1be;p[0x19]=n==8?255:254;p[0x1a]=0;p[0x20]=n==7?0:255;}
     if(n==5)team[18*0x1be + 0x1a]=255;
    }
    if(n==10)put32_step(match+0xf59e + side*4,(uint32_t)(match+0x4796+(1-side)*0x22d8+5*0x1be));
    if(n==11)tactics[side][2]=1;
    if(n==12){team[0x19]=11;team[0x1be + 0x19]=10;for(int j=0;j<11;j++)tactics[side][j]=0;tactics[side][0]=1;}
    if(n==13){for(int i=0;i<20;i++)team[i*0x1be + 0x19]=255;put32_step(match+0xf59e + side*4,(uint32_t)(team+19*0x1be));}
    if(n==14){team[0x19]=127;for(int j=0;j<11;j++)tactics[side][j]=0;}
    if(n==15){team[0x27]=1-side;put32_step(team+0x19e,0);}
   }
   /* Dispatcher entry requires a valid subject match, unlike optional candidates. */
   put32_step(match+0x4796+subject*0x1be + 0x19e,(uint32_t)match);
   write32(out,mode==0?24:mode==1?53:64);write32(out,subject);
   for(int side=0;side<2;side++){uint32_t p;memcpy(&p,match+0xf59e + side*4,4);write32(out,index_of(match,p));}
   if(fwrite(tactics,1,44,out)!=44)die("tactics write");
   for(int i=0;i<40;i++) {unsigned char *p=match+0x4796+i*0x1be;uint32_t m;memcpy(&m,p+0x19e,4);unsigned char fields[]={p[0x19],p[0x1a],p[0x20],p[0x27],p[0x2b],p[0x102],p[0x103],m!=0};if(fwrite(fields,1,8,out)!=8)die("player write");}
   memcpy(saved,match,0x10000);memcpy(saved_tactics,tactics,sizeof(tactics));unsigned char result[20]={0};unsigned short status_before,status_after;
   __asm__ volatile("fnstsw %0":"=m"(status_before));
   execute_step(match+0x4796+subject*0x1be,image+0x311046,result);
   __asm__ volatile("fnstsw %0":"=m"(status_after));
   uint32_t scratch;memcpy(&scratch,result+16,4);if(result[12] || scratch || ((status_before^status_after)&0x3800))die("scratch or x87 TOP mismatch");
   if(fwrite(result,1,5,out)!=5)die("result write");uint32_t returned;memcpy(&returned,result+8,4);write32(out,index_of(match,returned));
   for(int side=0;side<2;side++){uint32_t p;memcpy(&p,match+0xf59e + side*4,4);write32(out,index_of(match,p));}
   for(int i=0;i<40;i++){unsigned char *p=match+0x4796+i*0x1be;if(fwrite(p+0x19,1,2,out)!=2)die("slots write");saved[0x4796+i*0x1be + 0x19]=p[0x19];saved[0x4796+i*0x1be + 0x1a]=p[0x1a];}
   memcpy(saved+0xf59e,match+0xf59e,8);
   for(int i=0;i<3;i++)memcpy(&rng_after[i],image+rng_offsets[i],4);
   if(memcmp(saved,match,0x10000) || memcmp(saved_tactics,tactics,sizeof(tactics)) || memcmp(rng_before,rng_after,sizeof(rng_before)))die("unexpected write");
   count++;
  }
  __asm__ volatile("fnstcw %0":"=m"(cw));if(cw!=modes[mode])die("control word changed");
 }
 __asm__ volatile("fldcw %0"::"m"(old));if(fclose(out))die("close");
 fprintf(stderr,"role-cache original cases=%u private_rng=[%u,%u,%u]\n",count,rng_before[0],rng_before[1],rng_before[2]);free(saved);free(match);VirtualFree(exit,0,MEM_RELEASE);VirtualFree(image,0,MEM_RELEASE);return 0;
}
