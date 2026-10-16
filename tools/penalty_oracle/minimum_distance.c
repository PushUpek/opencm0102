/* Original 006C3950 in private PE, with all original relative-call dependencies. */
#define main unused_penalty_main
#include "main.c"
#undef main
typedef long double (__attribute__((thiscall)) *Minimum)(void *,int,int,int,int);
static void store32(unsigned char *p,uint32_t v){memcpy(p,&v,4);}
int main(int argc,char **argv) {
 if(argc!=3)die("usage: minimum_distance original output");
 unsigned char *image=map_image(argv[1]);
 const uint32_t operands[]={0x2c39b0,0x2c39ed,0x2f09e5},expected[]={0x9689a0,0x968970,0xa15e44};
 for(int i=0;i<3;i++){uint32_t a;memcpy(&a,image+operands[i],4);if(a!=expected[i])die("minimum fingerprint");store32(image+operands[i],(uint32_t)(image+expected[i]-0x400000));}
 FlushInstructionCache(GetCurrentProcess(),image,0x320000);
 Minimum minimum=(Minimum)(image+0x2c3950);
 unsigned char *match=calloc(1,0x9000),*saved=malloc(0x9000);uint16_t tactics[2][11]={{0}};
 if(!match || !saved)die("allocation");
 store32(match+0x8ebc,(uint32_t)tactics[0]);store32(match+0x8ec0,(uint32_t)tactics[1]);
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");
 unsigned short old,cw,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(old));
 unsigned calls=0;int flags[]={0,1,255};
 for(int mode=0;mode<3;mode++) {
  __asm__ volatile("fldcw %0"::"m"(modes[mode]));
  for(int side=0;side<2;side++)for(int scenario=0;scenario<12;scenario++)for(int f=0;f<3;f++)
  for(int sy=0;sy<12;sy++)for(int sx=0;sx<9;sx++)for(int ty=0;ty<12;ty++)for(int tx=0;tx<9;tx++) {
   for(int i=0;i<40;i++){unsigned char *p=match+0x4796+i*0x1be;memset(p,0,0x1be);p[0x19]=255;p[0x27]=i/20;store32(p+0x19e,(uint32_t)match);}
   memset(tactics,0,sizeof(tactics));
   unsigned char *p=match+0x4796+side*0x22d8+(scenario==9?19:0)*0x1be;
   p[0x19]=0;p[0x102]=sx;p[0x103]=sy;
   if(scenario==0)p[0x19]=255;
   if(scenario==2)tactics[side][0]=1;
   if(scenario==3)tactics[side][0]=2;
   if(scenario==4)tactics[side][0]=3;
   if(scenario==5)p[0x2b]=1;
   if(scenario==6)tactics[side][0]=256;
   if(scenario==7)tactics[side][0]=257;
   if(scenario==8){unsigned char *q=p+0x1be;q[0x19]=1;q[0x102]=tx;q[0x103]=ty;}
   if(scenario==10){p[0x19]=11;tactics[side][0]=1;}
   if(scenario==11){store32(p+0x19e,0);tactics[side][0]=1;}
   memcpy(saved,match,0x9000);
   float result=(float)minimum(match,side,tx,ty,flags[f]);
   if(memcmp(saved,match,0x9000))die("minimum wrote state");
   if(fwrite(&result,4,1,out)!=1)die("write");calls++;
  }
  __asm__ volatile("fnstcw %0":"=m"(cw));if(cw!=modes[mode])die("control word changed");
 }
 __asm__ volatile("fldcw %0"::"m"(old));if(fclose(out))die("close");
 fprintf(stderr,"minimum original cases=%u\n",calls);free(saved);free(match);VirtualFree(image,0,MEM_RELEASE);return 0;
}
