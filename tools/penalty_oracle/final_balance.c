#define main scaling_main
#include "main.c"
#undef main
typedef void (__attribute__((thiscall)) *Fragment)(void *);
int main(int argc,char **argv) {
 if(argc!=3)die("usage: final balance original output");
 unsigned char *image=map_image(argv[1]);
 const unsigned char prologue[]={0x83,0xec,0x54,0x53,0x55,0x56,0x57,0x8b,0xf1,0x8b,0x86,0xe0,0x01,0,0,0x89,0x44,0x24,0x2c,0xe9};
 unsigned char *q=image+0x2ec010;memcpy(q,prologue,sizeof(prologue));q+=sizeof(prologue);uint32_t v=(uint32_t)(image+0x2eebda)-(uint32_t)(q+4);memcpy(q,&v,4);
 const uint32_t sites[]={0x6eec01,0x6eec0b,0x6eec30,0x6eec5f,0x6eec69,0x6eec8e};
 for(int i=0;i<6;i++){uint32_t a;memcpy(&a,image+sites[i]-0x400000+2,4);if(a!=0x96d664 && a!=0x96afa8 && a!=0x96d660)die("constant");a=(uint32_t)image+a-0x400000;memcpy(image+sites[i]-0x400000+2,&a,4);}
 unsigned char object[512]={0},staff[128]={0},link[80]={0};v=(uint32_t)staff;memcpy(object+0x69,&v,4);
 const unsigned short modes[]={0x7f,0x27f,0x37f};
 const int32_t denominators[]={-2147483647-1,-1,0,1,39,40,41,100,3999,4000,4001,100000,2147483647,16777215,16777216,16777217};
 const int32_t numerators[]={-2147483647-1,-1,0,1,2,100,101,102,2147483647,16777215,16777216,16777217};
 const signed char attributes[]={-128,0,1,5,20,24,25,26,49,50,51,127};
 const uint32_t bits[]={0,0x80000000,0x2f800000,0xaf800000,0x3f800001,0xbf800001,0x41800001,0xc1800001,0x47800000,0xc7800000,0x4b000001,0xcb000001};
 unsigned char saved[8];memcpy(saved,image+0x2eec44,8);
 FILE *out=fopen(argv[2],"wb");if(!out)die("open");
 for(int phase=0;phase<2;phase++) {
  memcpy(image+0x2eec44,saved,8);if(phase==0){const unsigned char epilogue[]={0x5f,0x5e,0x5d,0x5b,0x83,0xc4,0x54,0xc3};memcpy(image+0x2eec44,epilogue,8);}FlushInstructionCache(GetCurrentProcess(),image,0x700000);
  for(int mode=0;mode<3;mode++)for(int profile=0;profile<16;profile++)for(int pattern=0;pattern<16;pattern++)for(int raw=0;raw<144;raw++) {
   int32_t n=numerators[raw%12],positive=numerators[(raw/12+pattern)%12];memcpy(link+0xc,&denominators[profile],4);memcpy(link+0x10,&n,4);memcpy(link+0x14,&positive,4);
   v=pattern%4==0?0:(uint32_t)link;memcpy(object+0x1e0,&v,4);staff[0x5b]=(unsigned char)attributes[(raw/12)%12];
   for(int j=0;j<34;j++){v=bits[(raw+j+pattern)%12];memcpy(object+0x71+j*4,&v,4);}
   unsigned short before,after;__asm__ volatile("fnstcw %0":"=m"(before));__asm__ volatile("fldcw %0"::"m"(modes[mode]));((Fragment)(image+0x2ec010))(object);__asm__ volatile("fnstcw %0":"=m"(after));__asm__ volatile("fldcw %0"::"m"(before));if(after!=modes[mode])die("cw changed");
   if(fwrite(object+0x71,4,34,out)!=34)die("write");
  }
 }
 if(fclose(out))die("close");VirtualFree(image,0,MEM_RELEASE);fprintf(stderr,"completed final balance\n");return 0;
}
