#define main scaling_main
#include "main.c"
#undef main
#include "working_99_fixture.h"
int main(int argc,char **argv) {
 if(argc!=3)die("usage");unsigned char *image=map_image(argv[1]);setup99(image);
 setup99_power(image);
 image[0x2ecef7]=0xc3;FlushInstructionCache(GetCurrentProcess(),image,0x700000);
 unsigned char object[512]={0},attributes[128]={0},related[128]={0},*match=calloc(1,0x10000);if(!match)die("match");uint32_t ptr=(uint32_t)attributes;memcpy(object+0x6d,&ptr,4);ptr=(uint32_t)related;memcpy(object+0xf9,&ptr,4);
 for(int side=0;side<2;side++){ptr=(uint32_t)(match+0x930f+side*0x18e3);memcpy(match+0x8ebc+side*4,&ptr,4);ptr=(uint32_t)(match+0x9330+side*0x18e3);memcpy(match+0x8ec4+side*4,&ptr,4);}
 const uint16_t seconds[]={0,0x80,0x800,0x880,0x8a0,0x8ac,0x20,0xffff};
 const unsigned short modes[]={0x007f,0x027f,0x037f};FILE *out=fopen(argv[2],"wb");if(!out)die("open");
 for(int mode=0;mode<3;mode++){
  for(int ci=0;ci<8;ci++)for(int mod=0;mod<16;mod++)for(int raw=0;raw<256;raw++)for(int gate=0;gate<8;gate++)one99(out,image,object,attributes,match,related,ci,mod,raw,(uint16_t)(raw+(mod<<8)),seconds[mod%8],gate%2,gate/2,modes[mode]);
  for(int mask=0;mask<65536;mask++)for(int gate=0;gate<8;gate++)one99(out,image,object,attributes,match,related,mask%8,3+mask%13,(mask*29)&255,(uint16_t)mask,(uint16_t)(((mask<<5)|(mask>>11))^0x880),gate%2,gate/2,modes[mode]);
 }
 if(fclose(out))die("close");free(match);fprintf(stderr,"completed working 99\n");return 0;
}
