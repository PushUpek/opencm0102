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
 const unsigned char entry[]={0x83,0xec,8,0x53,0x55,0x56,0x57,0x8b,0xf1,0x0f,0xbe,0xae,0xe4,1,0,0,0xe9};
 unsigned char *q=image+0x2eecb0;memcpy(q,entry,sizeof(entry));q+=sizeof(entry);v=(uint32_t)(image+0x2efc1c)-(uint32_t)(q+4);memcpy(q,&v,4);
 unsigned constants=0;
 for(uint32_t a=0x6efc1c;a+6<=0x6f0426;a++)if(image[a-0x400000]==0xdc && (image[a-0x400000+1]==5 || image[a-0x400000+1]==0x0d)) {
  uint32_t old;memcpy(&old,image+a-0x400000+2,4);if(old==0x9688b0 || old==0x968968 || old==0x967890 || old==0x96d728 || old==0x96d720 || old==0x96d718 || old==0x968e00){v=(uint32_t)image+old-0x400000;memcpy(image+a-0x400000+2,&v,4);constants++;a+=5;}
 }
 if(constants!=104)die("opening constant count");
 const uint32_t ends[]={0x2efec8,0x2f01f1,0x2f0426};unsigned char saved[3][10];for(int i=0;i<3;i++)memcpy(saved[i],image+ends[i],10);
 const uint32_t offsets[]={0x136,0x138,0x13a,0x13c,0x13e,0x142,0x146,0x148,0x14a,0x14c,0x150,0x14e,0x152,0x154,0x156,0x192,0x158,0x15a,0x194,0x15c,0x140,0x15e,0x160,0x162,0x166,0x168,0x16a,0x16e,0x16c,0x178,0x172,0x174,0x170,0x176,0x17a,0x17c,0x17e,0x180,0x182,0x184,0x144,0x186,0x188,0x164,0x18a};
 const uint32_t bits[]={0,0x80000000,0x2f800000,0xaf800000,0x3d4ccccd,0xbd4ccccd,0x3f7fffff,0xbf7fffff,0x45800001,0xc5800001,0x477fffff,0xc77fffff,0x47800000,0xc7800000,0x4b7fffff,0xcb7fffff};
 for(int phase=0;phase<3;phase++) {
  for(int i=0;i<3;i++)memcpy(image+ends[i],saved[i],10);
  const unsigned char stop[]={0x5f,0x5e,0x5d,0x5b,0x83,0xc4,8,0xc2,4,0};memcpy(image+ends[phase],stop,sizeof(stop));FlushInstructionCache(GetCurrentProcess(),image,0x700000);
 for(int mode=0;mode<3;mode++)for(int profile=0;profile<16;profile++)for(int pattern=0;pattern<8;pattern++)for(int raw=0;raw<256;raw++) {
  object[0x1e4]=(unsigned char)raw;
  for(int j=0;j<34;j++){v=bits[(raw+profile*j+pattern)%16];memcpy(object+0x71+j*4,&v,4);}
  unsigned short before,after;__asm__ volatile("fnstcw %0":"=m"(before));__asm__ volatile("fldcw %0"::"m"(modes[mode]));((Parent)(image+0x2eecb0))(object,0);__asm__ volatile("fnstcw %0":"=m"(after));__asm__ volatile("fldcw %0"::"m"(before));if(after!=modes[mode])die("cw changed");
  int count=phase==0?8:phase==1?25:45;for(int i=0;i<count;i++)if(fwrite(object+offsets[i],2,1,out)!=1)die("write");
 }
 }
 if(fclose(out))die("close");VirtualFree(image,0,MEM_RELEASE);fprintf(stderr,"completed derived_tail\n");return 0;
}
