/* Original complete side loop and its actual x87 helper, in a private PE. */
#define main unused_penalty_main
#include "main.c"
#undef main
static unsigned char *image;
static void *va(uint32_t a){return image+a-0x400000;}
static void put32(void *p,uint32_t x){memcpy(p,&x,4);}
static uint32_t get32(const void *p){uint32_t x;memcpy(&x,p,4);return x;}
__attribute__((used)) static uint32_t calls;
__attribute__((used)) static void *adjust_entry;
__attribute__((naked)) static void observe(void){__asm__ volatile("pushfl\n incl _calls\n popfl\n jmp *_adjust_entry");}
#pragma pack(push,1)
typedef struct {uint32_t id,precision,side,mask[2],before[40];int8_t staff[40];uint32_t after[40],calls;} Row;
#pragma pack(pop)
int main(int argc,char **argv){
 if(argc!=3||sizeof(Row)!=384)die("usage/layout");image=map_image(argv[1]);
 if(get32(va(0x716495))!=0x9688a8)die("constant fingerprint");put32(va(0x716495),(uint32_t)va(0x9688a8));
 double cap;memcpy(&cap,va(0x9688a8),8);if(cap!=100.0)die("cap");
 if(*(unsigned char*)va(0x6bb983)!=0xe8||0x6bb988+get32(va(0x6bb984))!=0x716450)die("call fingerprint");adjust_entry=va(0x716450);
 unsigned char *arena=calloc(1,65536),*snapshot=malloc(65536),*baseline=malloc(65536);if(!arena||!snapshot||!baseline)die("arena");
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x31415341,12288,sizeof(Row)};fwrite(header,4,3,out);
 unsigned short old,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(old));
 const uint32_t boundary[]={0,0x80000000,0x37800000,0xb7800000,0x3e00d1b6,0xbe00d1b6,0x3f000000,0xbf000000,0x3f800000,0xbf800000,0x4231c71c,0x4231c71d,0x42c80000,0x459c4000,0xc59c4000};
 for(unsigned k=0;k<12288;k++){
  unsigned v=k/3,pc=k%3;Row r={0};r.id=k;r.precision=(uint32_t[]){24,53,64}[pc];r.side=v%2;
  memset(arena,0x5a,65536);
  for(unsigned i=0;i<40;i++){
   unsigned t=v*1664525u+i*1013904223u;uint32_t bits=(v<80)?boundary[(v+i)%15]:0x37800000+t%(0x459c4000-0x37800000+1);if(v>=80&&t&1)bits|=0x80000000;
   r.before[i]=bits;r.staff[i]=(int8_t)((v+i*17)%256);unsigned char *p=arena+0x4796+i*446,*record=arena+0xa000+i*110;int present=v%17!=0&&(v%19==0||((v+i)%3)!=0);
   if(present)r.mask[i/20]|=1u<<(i%20);put32(p+0x69,present?(uint32_t)record:0);put32(p+0x1a2,bits);record[0x5d]=(unsigned char)r.staff[i];
  }
  memcpy(snapshot,arena,65536);uint32_t base_calls=0;
  for(unsigned pass=0;pass<2;pass++){
   memcpy(arena,snapshot,65536);calls=0;put32(va(0x6bb984),(uint32_t)(pass?(void*)observe:adjust_entry)-(uint32_t)va(0x6bb988));
   unsigned short sw0,sw1,cw;__asm__ volatile("fnclex\n fldcw %1\n fnstsw %0":"=m"(sw0):"m"(modes[pc]));
   typedef void (__attribute__((thiscall)) *Fn)(void*,int,uint32_t);((Fn)va(0x6bb950))(arena,r.side,0x40100000);
   __asm__ volatile("fnstsw %0\n fnstcw %1":"=m"(sw1),"=m"(cw));if(cw!=modes[pc]||((sw0^sw1)&0x3800))die("x87 control/TOP");
   if(!pass){memcpy(baseline,arena,65536);base_calls=__builtin_popcount(r.mask[r.side]);}else if(memcmp(baseline,arena,65536)||calls!=base_calls)die("observer changed result");
   memcpy(baseline,arena,65536);
   for(unsigned i=0;i<40;i++)put32(baseline+0x4796+i*446+0x1a2,r.before[i]);if(memcmp(baseline,snapshot,65536))die("unexpected write");
   if(!pass)memcpy(baseline,arena,65536);
  }
  r.calls=calls;for(unsigned i=0;i<40;i++)r.after[i]=get32(arena+0x4796+i*446+0x1a2);fwrite(&r,sizeof(r),1,out);
 }
 __asm__ volatile("fldcw %0"::"m"(old));if(ferror(out)||fclose(out))die("close");return 0;
}
