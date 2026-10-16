#define main scaling_main
#include "main.c"
#undef main
typedef void (__attribute__((thiscall)) *Parent)(void *,signed char);
int main(int argc,char **argv) {
 if(argc!=3)die("usage: derived head/seed original output");
 unsigned char *image=map_image(argv[1]);uint32_t v;
 unsigned char object[512]={0},player[128]={0};v=(uint32_t)player;memcpy(object+0x6d,&v,4);
 const unsigned short modes[]={0x7f,0x27f,0x37f};
 FILE *out=fopen(argv[2],"wb");if(!out)die("open");
 const unsigned char entry[]={0x83,0xec,8,0x53,0x55,0x56,0x57,0x8b,0xf1,0x8a,0x9e,0xe4,1,0,0,0x0f,0xbe,0xc3,0x89,0x44,0x24,0x1c,0xe9};
 unsigned char *q=image+0x2eecb0;memcpy(q,entry,sizeof(entry));q+=sizeof(entry);v=(uint32_t)(image+0x2ef840)-(uint32_t)(q+4);memcpy(q,&v,4);
 unsigned constants=0;
 for(uint32_t a=0x6ef840;a+6<=0x6efa25;a++)if(image[a-0x400000]==0xdc && (image[a-0x400000+1]==5 || image[a-0x400000+1]==0x0d)) {
  uint32_t old;memcpy(&old,image+a-0x400000+2,4);if(old==0x9688b0 || old==0x968968 || old==0x967890){v=(uint32_t)image+old-0x400000;memcpy(image+a-0x400000+2,&v,4);constants++;a+=5;}
 }
 if(constants!=28)die("head constant count");
 const unsigned char stop[]={0x5f,0x5e,0x5d,0x5b,0x83,0xc4,8,0xc2,4,0};memcpy(image+0x2efa25,stop,sizeof(stop));FlushInstructionCache(GetCurrentProcess(),image,0x700000);
 const uint32_t bits[]={0,0x80000000,0x2f800000,0xaf800000,0x3d4ccccd,0xbd4ccccd,0x3f7fffff,0xbf7fffff,0x45800001,0xc5800001,0x477fffff,0xc77fffff,0x47800000,0xc7800000,0x4b7fffff,0xcb7fffff};
 for(int mode=0;mode<3;mode++)for(int profile=0;profile<16;profile++)for(int pattern=0;pattern<8;pattern++)for(int raw=0;raw<256;raw++) {
  object[0x1e4]=(unsigned char)raw;
  for(int j=0;j<34;j++){v=bits[(raw+profile*j+pattern)%16];memcpy(object+0x71+j*4,&v,4);}
  unsigned short before,after;__asm__ volatile("fnstcw %0":"=m"(before));__asm__ volatile("fldcw %0"::"m"(modes[mode]));((Parent)(image+0x2eecb0))(object,0);__asm__ volatile("fnstcw %0":"=m"(after));__asm__ volatile("fldcw %0"::"m"(before));if(after!=modes[mode])die("cw changed");
  if(fwrite(object+0x11a,2,6,out)!=6)die("write");
 }
 if(fclose(out))die("close");VirtualFree(image,0,MEM_RELEASE);fprintf(stderr,"completed derived_head\n");return 0;
}
