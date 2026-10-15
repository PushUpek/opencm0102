#define main scaling_main
#include "main.c"
#undef main
typedef struct {int16_t day;uint16_t year;uint32_t tag;} Date;
typedef int32_t (__attribute__((thiscall)) *Difference)(Date *,uint32_t,uint32_t);
int main(int argc,char **argv) {
 if(argc!=3)die("usage: date difference original output");
 unsigned char *image=map_image(argv[1]);
 const uint32_t sites[]={0x54cdb4,0x54ce36,0x54ce42,0x54cec4,0x54ced0,0x54cf3d};
 for(unsigned i=0;i<sizeof(sites)/sizeof(*sites);i++){uint32_t a;memcpy(&a,image+sites[i]-0x400000,4);if(a<0xae2400||a>0xae2500)die("date global");a=(uint32_t)image+a-0x400000;memcpy(image+sites[i]-0x400000,&a,4);}
 image[0x6e2418]=1; // Skip only CRT atexit registration; date loops are original.
 FlushInstructionCache(GetCurrentProcess(),image+0x14cdb0,0x1b0);
 Difference diff=(Difference)(image+0x14cdb0);
 const int years[]={0,1,4,99,100,399,400,1899,1900,1999,2000,2001,2099,2100,65534,65535};
 FILE *out=fopen(argv[2],"wb");if(!out)die("open");unsigned count=0;
 for(int p=0;p<16;p++)for(int delta=-1;delta<=1;delta++) {
  int second=years[p]+delta;if(second<0||second>65535)continue;
  for(int day=-32768;day<=32767;day++) {
   Date first={(int16_t)day,(uint16_t)years[p],0xdeadbeef};Date other={(int16_t)(p*4703-32768),(uint16_t)second,0x12345678};uint32_t packed;memcpy(&packed,&other,4);
   int32_t result=diff(&first,packed,other.tag);if(fwrite(&result,4,1,out)!=1)die("write");count++;
  }
 }
 if(fclose(out))die("close");VirtualFree(image,0,MEM_RELEASE);fprintf(stderr,"completed date difference %u\n",count);return 0;
}
