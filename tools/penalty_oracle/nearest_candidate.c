/* Original 006C3010 and its unmodified relative-call dependencies, private PE only. */
#define main unused_penalty_main
#include "main.c"
#undef main
typedef unsigned char (__attribute__((thiscall)) *Select)(void *,void *,int,int);
static void put32(unsigned char *p,uint32_t v){memcpy(p,&v,4);}
int main(int argc,char **argv) {
 if(argc!=3)die("usage: nearest_candidate original output");
 unsigned char *image=map_image(argv[1]);uint32_t a;
 memcpy(&a,image+0x2c303a,4);if(a!=0x9689a0)die("selector constant fingerprint");
 a=(uint32_t)(image+0x5689a0);put32(image+0x2c303a,a);
 memcpy(&a,image+0x2f09e5,4);if(a!=0xa15e44)die("geometry fingerprint");
 a=(uint32_t)(image+0x615e44);put32(image+0x2f09e5,a);
 FlushInstructionCache(GetCurrentProcess(),image,0x320000);
 Select select=(Select)(image+0x2c3010);
 unsigned char *match=calloc(1,0x9000),*saved=malloc(0x9000);uint16_t tactics[2][11]={{0}};
 if(!match || !saved)die("allocation");
 put32(match+0x8ebc,(uint32_t)tactics[0]);put32(match+0x8ec0,(uint32_t)tactics[1]);
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");
 unsigned short old,cw;__asm__ volatile("fnstcw %0":"=m"(old));
 unsigned short modes[]={0x7f,0x27f,0x37f};unsigned calls=0;
 for(unsigned mode=0;mode<3;mode++) {
  __asm__ volatile("fldcw %0"::"m"(modes[mode]));
  for(int side=0;side<2;side++)for(int scenario=0;scenario<12;scenario++)
  for(int sy=0;sy<12;sy++)for(int sx=0;sx<9;sx++)for(int ty=0;ty<12;ty++)for(int tx=0;tx<9;tx++) {
   for(int i=0;i<40;i++){unsigned char *p=match+0x4796+i*0x1be;memset(p,0,0x1be);p[0x19]=255;p[0x27]=i/20;put32(p+0x19e,(uint32_t)match);}
   memset(tactics,0,sizeof(tactics));
   unsigned char *subject=match+0x4796+side*0x22d8;
   unsigned char *other=subject+(scenario==9?19:1)*0x1be;
   subject[0x19]=0;subject[0x102]=sx;subject[0x103]=sy;
   tactics[side][0]=(scenario==7 || scenario==10)?1:scenario==8?2:0;
   other[0x19]=1;other[0x102]=tx;other[0x103]=ty;
   if(scenario==0 || scenario==6)other[0x19]=255;
   if(scenario==2 || scenario==7 || scenario==8){other[0x102]=sx;other[0x103]=sy;}
   if(scenario==3){other[0x102]=tx<4?8:0;other[0x103]=ty<6?11:0;}
   if(scenario==4)other[0x19]=255;
   if(scenario==5)other[0x2b]=1;
   if(scenario==10)other[0x19]=11;
   if(scenario==11){other[0x19]=255;other=match+0x4796+(1-side)*0x22d8;other[0x19]=0;other[0x102]=tx;other[0x103]=ty;}
   memcpy(saved,match,0x9000);
   unsigned char result=select(match,subject,tx,ty);
   if(result>1 || memcmp(saved,match,0x9000))die("selector wrote state or invalid AL");
   if(fwrite(&result,1,1,out)!=1)die("write");calls++;
  }
  __asm__ volatile("fnstcw %0":"=m"(cw));if(cw!=modes[mode])die("control word changed");
 }
 __asm__ volatile("fldcw %0"::"m"(old));
 if(fclose(out))die("close");fprintf(stderr,"selector original cases=%u\n",calls);
 free(saved);free(match);VirtualFree(image,0,MEM_RELEASE);return 0;
}
