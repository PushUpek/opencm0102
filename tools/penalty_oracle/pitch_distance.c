/* Execute the original geometry lookup in a private PE; no game access. */
#define main unused_penalty_main
#include "main.c"
#undef main
typedef long double (__attribute__((thiscall)) *Distance)(void *,int,int);
int main(int argc,char **argv) {
 if(argc!=3)die("usage: pitch_distance original output");
 unsigned char *image=map_image(argv[1]);
 uint32_t address;memcpy(&address,image+0x2f09e5,4);
 if(address!=0xa15e44 || memcmp(image+0x615ff4,"CM3_MATCH_ENGINE",16))die("geometry build fingerprint");
 address=(uint32_t)(image+0x615e44);memcpy(image+0x2f09e5,&address,4);
 FlushInstructionCache(GetCurrentProcess(),image+0x2f09b0,0x3d);
 Distance distance=(Distance)(image+0x2f09b0);
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");
 unsigned char player[0x104]={0};unsigned short before,after;
 __asm__ volatile("fnstcw %0":"=m"(before));
 unsigned short modes[]={0x7f,0x27f,0x37f};unsigned count=0;
 for(unsigned m=0;m<3;m++) {
  __asm__ volatile("fldcw %0"::"m"(modes[m]));
  for(int y=0;y<12;y++)for(int x=0;x<9;x++)for(int ty=0;ty<12;ty++)for(int tx=0;tx<9;tx++) {
   player[0x102]=x;player[0x103]=y;
   float result=(float)distance(player,tx,ty);
   if(fwrite(&result,4,1,out)!=1)die("write");count++;
  }
  __asm__ volatile("fnstcw %0":"=m"(after));if(after!=modes[m])die("control word changed");
 }
 __asm__ volatile("fldcw %0"::"m"(before));
 if(fclose(out))die("close");VirtualFree(image,0,MEM_RELEASE);
 fprintf(stderr,"geometry calls=%u\n",count);return 0;
}
