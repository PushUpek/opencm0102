/* Original 006CC070 with the complete applicable 006CD3D0 mode-2 path. */
#define main unused_penalty_main
#include "main.c"
#undef main
typedef unsigned char (__attribute__((thiscall)) *CorridorFn)(void *,int,int,int,int);
static uint32_t rnd_state;
static uint32_t next_value(void){rnd_state=rnd_state*1664525u+1013904223u;return rnd_state;}
static void put_value(unsigned char *p,uint32_t v){memcpy(p,&v,4);}
int main(int argc,char **argv){
 if(argc!=3)die("usage corridor original output");unsigned char *image=map_image(argv[1]);
 const unsigned offsets[]={0x2cc33b,0x2cc475};for(int k=0;k<2;k++){uint32_t old;memcpy(&old,image+offsets[k],4);if(old!=0xa15e44)die("distance relocation fingerprint");put_value(image+offsets[k],(uint32_t)(image+0x615e44));}
 CorridorFn fn=(CorridorFn)(image+0x2cc070);unsigned char *match=calloc(1,65536),*saved=malloc(65536);if(!match||!saved)die("memory");
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x31524f43,36,23328};fwrite(header,4,3,out);
 unsigned short old,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(old));
 unsigned calls=0,wrapped=0;uint32_t rng_before[3];memcpy(rng_before,image+0x6d6c30,4);memcpy(rng_before+1,image+0x9e1f60,4);memcpy(rng_before+2,image+0x9e1f5c,4);
 for(int mode=0;mode<3;mode++)for(int scenario=0;scenario<12;scenario++){
  rnd_state=0xcc070u+scenario;memset(match,0,65536);
  for(int i=0;i<40;i++){unsigned char *p=match+0x4796+i*446;p[0x19]=scenario==0?0:(unsigned char[]){0,1,10,11,127,128,255}[next_value()%7];p[0x2b]=scenario==0?0:(unsigned char[]){0,1,2,127,128,255}[next_value()%6];}
  uint32_t pc=mode==0?24:mode==1?53:64;fwrite(&pc,4,1,out);
  for(int side=0;side<2;side++)for(int cell=0;cell<108;cell++){
   unsigned char *c=match+0x215e + cell*90;unsigned char count=scenario==0?11:(unsigned char[]){0,1,2,7,11,128,255}[next_value()%7];c[0x58+side]=count;fwrite(&count,1,1,out);
   for(int k=0;k<11;k++){unsigned id=next_value()%40;unsigned char *p=match+0x4796+id*446;put_value(c+side*44+k*4,(uint32_t)p);fwrite(p+0x19,1,1,out);fwrite(p+0x2b,1,1,out);}
  }
  memcpy(saved,match,65536);__asm__ volatile("fldcw %0"::"m"(modes[mode]));
  for(int side=0;side<2;side++){
   match[0x8eae]=side;saved[0x8eae]=side;
   for(int from=0;from<108;from++)for(int to=0;to<108;to++){
    unsigned char query[]={side,from/12,from%12,to/12,to%12};unsigned short cw,before,after;__asm__ volatile("fnstsw %0":"=m"(before));
    unsigned char value=fn(match,query[1],query[2],query[3],query[4]);__asm__ volatile("fnstsw %0\n fnstcw %1":"=m"(after),"=m"(cw));
    if(cw!=modes[mode] || ((before^after)&0x3800))die("x87 control");fwrite(query,5,1,out);fwrite(&value,1,1,out);calls++;if(value>=128)wrapped++;
   }
   if(memcmp(saved,match,65536))die("unexpected match write");
  }
 }
 uint32_t rng_after[3];memcpy(rng_after,image+0x6d6c30,4);memcpy(rng_after+1,image+0x9e1f60,4);memcpy(rng_after+2,image+0x9e1f5c,4);if(memcmp(rng_before,rng_after,12))die("RNG changed");
 __asm__ volatile("fldcw %0"::"m"(old));if(ferror(out)||fclose(out))die("close");fprintf(stderr,"corridor cases=%u high_byte_results=%u\n",calls,wrapped);return 0;
}
