/* Original 006BCBD0 including real list allocation/copies. Private heap mode 0. */
#define main unused_penalty_main
#include "main.c"
#undef main
static void put32p(unsigned char *p,uint32_t v){memcpy(p,&v,4);}
static uint32_t seedp;
static uint32_t nextp(void){seedp=seedp*1664525u+1013904223u;return seedp;}
static void normalize(unsigned char *out,const unsigned char *p,unsigned char *match){
 memcpy(out,p,446);uint32_t m;memcpy(&m,p+0x19e,4);if(m && m!=(uint32_t)match)die("foreign match");put32p(out+0x19e,m!=0);
 for(int k=0;k<4;k++){uint32_t v;memcpy(&v,p+0x1ae + k*4,4);if(v){uint32_t d=v-(uint32_t)(match+0x4796);if(d%446 || d/446>=12){if(k<(signed char)p[0x101])die("foreign used link");continue;}v=d/446+1;}put32p(out+0x1ae + k*4,v);}
}
typedef unsigned char (__attribute__((thiscall)) *PressureFn)(void *,void *,int16_t *,void *);
typedef void (__attribute__((thiscall)) *AppendFn)(void *,void *,int);
int main(int argc,char **argv){
 if(argc!=3)die("usage pressure original output");unsigned char *image=map_image(argv[1]);
 const uint32_t relocations[][2]={
#include "pressure_relocations.inc"
 };
 for(unsigned k=0;k<sizeof(relocations)/sizeof(relocations[0]);k++){uint32_t a;memcpy(&a,image+relocations[k][0],4);if(a!=relocations[k][1])die("relocation fingerprint");put32p(image+relocations[k][0],(uint32_t)(image+a-0x400000));}
 HANDLE heap=HeapCreate(0,0,0);if(!heap)die("private heap");put32p(image+0x9e4400,(uint32_t)heap);put32p(image+0x9e4404,0);put32p(image+0x567154,(uint32_t)HeapAlloc);
 FlushInstructionCache(GetCurrentProcess(),image,0x600000);
 PressureFn fn=(PressureFn)(image+0x2bcbd0);AppendFn append=(AppendFn)(image+0x28d0d0);
 unsigned char *match=calloc(1,65536),*saved=malloc(65536),tactics[44],roles[256],norm[446];if(!match || !saved)die("memory");
 put32p(match+0x8ebc,(uint32_t)tactics);put32p(match+0x8ec0,(uint32_t)(tactics+22));
 uint32_t offsets[]={0x6d6c30,0x9e1f60,0x9e1f5c},rng[3],rng_after[3];for(int k=0;k<3;k++)memcpy(rng+k,image+offsets[k],4);
 unsigned short old,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(old));
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x32535250,1536};fwrite(header,4,2,out);unsigned appended=0;
 for(int mode=0;mode<3;mode++){seedp=0x6bcbd0;
  for(int n=0;n<512;n++){
   memset(match+0x215e,0,108*90);
   for(int k=0;k<44;k++)tactics[k]=0;for(int k=0;k<22;k++){uint16_t word=nextp()%5;memcpy(tactics+k*2,&word,2);}
   for(int k=0;k<256;k++)roles[k]=nextp()>>24;
   for(int i=0;i<12;i++){
    unsigned char *p=match+0x4796+i*446;for(int k=0;k<446;k++)p[k]=nextp()>>24;
    p[0x19]=(n<32)?i%11:(nextp()%8==0?255:nextp()%128);p[0x27]=i?1:0;p[0x101]=0;p[0x102]=4;p[0x103]=5;
    put32p(p+0x19e,(uint32_t)match);for(int k=0;k<4;k++)put32p(p+0x1ae + k*4,0);
   }
   unsigned char *subject=match+0x4796;subject[0x27]=n&1;subject[0x107]=n<32?0:nextp()>>24;int16_t value=n<32?0:(int16_t)(nextp()>>16);memcpy(subject+0x19c,&value,2);
   unsigned char count=n<32?(n==0?0:11):nextp()%14; if(count==12)count=255;if(count==13)count=128;
   subject[0x101]=n<32?(n%3==0?4:0):nextp()%5;
   for(int k=0;k<4;k++)put32p(subject+0x1ae + k*4,(uint32_t)(subject+(k+1)*446));
   for(int i=1;i<12;i++){
    unsigned char *p=subject+i*446;p[0x27]=1-subject[0x27];
    if(n<32){p[0x2b]=0;p[0x108]=10;p[0x10a]=(unsigned char)(n-8);uint16_t flags=0x100;memcpy(p+0x198,&flags,2);memset(tactics,0,44);}
   }
   for(int side=0;side<2;side++)memcpy(match+0x9796+side*0x18e3,roles+side*128,128);
   if(n>=32)for(int i=1;i<12;i++)if(i>(signed char)subject[0x101] && nextp()%7==0)put32p(subject+i*446+0x19e,0);
   /* Real live records carry opaque packed data in unread link slots. */
   if(n%4==1)for(int i=0;i<12;i++){unsigned char *p=subject+i*446;if((signed char)p[0x101]<4)put32p(p+0x1ba,(uint32_t[]){0x1e000,0x804e000,0x52aa0000,0xffff}[i%4]);}
   unsigned char ids[11];for(int i=0;i<11;i++)ids[i]=n%17==16?1:1+(i+n%11)%11;
   unsigned other=1-subject[0x27];unsigned char *cell=match+0x215e + (5+4*12)*90;cell[0x58+other]=count;for(int i=0;i<11;i++)put32p(cell+other*44+i*4,(uint32_t)(subject+ids[i]*446));
   unsigned char list[14]={0};unsigned char list_present=n%5!=1,existing=n%7==0 && list_present;
   if(existing)append(list,subject+11*446,446);
   uint32_t precision=mode==0?24:mode==1?53:64;fwrite(&precision,4,1,out);
   for(int i=0;i<12;i++){normalize(norm,subject+i*446,match);fwrite(norm,446,1,out);}fwrite(tactics,44,1,out);fwrite(roles,256,1,out);fwrite(&count,1,1,out);fwrite(&list_present,1,1,out);fwrite(&existing,1,1,out);fwrite(ids,11,1,out);
   memcpy(saved,match,65536);unsigned char saved_tactics[44];memcpy(saved_tactics,tactics,44);int16_t sum=0x5a5a;unsigned short before,after,cw;
   __asm__ volatile("fldcw %0"::"m"(modes[mode]));
   /* Separate output constraint avoids reading an uninitialized C value. */
   __asm__ volatile("fnstsw %0":"=m"(before));unsigned char result=fn(match,subject,&sum,list_present?list:NULL);
   __asm__ volatile("fnstsw %0\n fnstcw %1":"=m"(after),"=m"(cw));
   for(int k=0;k<3;k++)memcpy(rng_after+k,image+offsets[k],4);
   if(memcmp(saved,match,65536)||memcmp(saved_tactics,tactics,44)||memcmp(rng,rng_after,12)||((before^after)&0x3800)||cw!=modes[mode])die("unexpected state change");
   int16_t length;memcpy(&length,list,2);if(length<0||length>3)die("list count");fwrite(&result,1,1,out);fwrite(&sum,2,1,out);fwrite(&length,2,1,out);
   uint32_t node,last=0;memcpy(&node,list+2,4);for(int k=0;k<3;k++){
    if(k<length){if(!node)die("short chain");unsigned char *p=(void *)node;uint32_t data,next,prev;int16_t size;memcpy(&data,p,4);memcpy(&size,p+4,2);memcpy(&next,p+6,4);memcpy(&prev,p+10,4);if(size!=446||prev!=last)die("node fields");normalize(norm,(void *)data,match);fwrite(norm,446,1,out);last=node;node=next;}
    else {memset(norm,0,446);fwrite(norm,446,1,out);}
   }
   uint32_t tail,extra;memcpy(&tail,list+6,4);memcpy(&extra,list+10,4);if(node||tail!=last||extra)die("list shape");appended+=length-existing;
   memcpy(&node,list+2,4);while(node){unsigned char *p=(void *)node;uint32_t data,next;memcpy(&data,p,4);memcpy(&next,p+6,4);if(!HeapFree(heap,0,(void *)data)||!HeapFree(heap,0,p))die("free original allocation");node=next;}
  }
 }
 __asm__ volatile("fldcw %0"::"m"(old));if(fclose(out)||!HeapDestroy(heap))die("close heap");fprintf(stderr,"pressure original cases=1536 appended=%u\n",appended);return 0;
}
