#define main scaling_main
#include "main.c"
#undef main
typedef void (__attribute__((thiscall)) *Fragment)(void *);
int main(int argc,char **argv) {
 if(argc!=3)die("usage: link-flags original output");
 unsigned char *image=map_image(argv[1]);
 const unsigned char prologue[]={0x83,0xec,0x54,0x53,0x55,0x56,0x57,0x8b,0xf1,0x8b,0xae,0xa2,0x01,0,0,0xe9};
 unsigned char *q=image+0x2ec010;memcpy(q,prologue,sizeof(prologue));q+=sizeof(prologue);uint32_t rel=(uint32_t)(image+0x2ee45b)-(uint32_t)(q+4);memcpy(q,&rel,4);
 const uint32_t sites[]={0x6ee478,0x6ee48b,0x6ee4c0,0x6ee4e5,0x6ee4f7};
 for(unsigned i=0;i<5;i++){uint32_t a;memcpy(&a,image+sites[i]-0x400000+2,4);if(a<0x960000||a>0x970000)die("constant");a=(uint32_t)image+a-0x400000;memcpy(image+sites[i]-0x400000+2,&a,4);}
 unsigned char object[512]={0},staff[128]={0},link[80]={0},other[128]={0};uint32_t v=(uint32_t)staff;memcpy(object+0x69,&v,4);v=(uint32_t)link;memcpy(object+0x1a2,&v,4);
 const uint32_t ends[]={0x6ee497,0x6ee4cc,0x6ee503};unsigned char saved[3][32];for(int i=0;i<3;i++)memcpy(saved[i],image+ends[i]-0x400000,32);
 const unsigned short modes[]={0x7f,0x27f,0x37f};
 const uint32_t extras[]={0,0x17,0x2088,0x38da00,0x38fa9f,0xffffffff,0x40000,0x40};
 const int16_t strengths[]={-32768,4249,4250,4251,32767,0};
 const uint32_t values[]={0,0x80000000,0x37800000,0xb7800000,0x3f800001,0xbf800001,0x4b000001,0xcb000001,0x03800000,0x83800000,0x7b800000,0xfb800000};
 FILE *out=fopen(argv[2],"wb");if(!out)die("open");
 for(int phase=0;phase<3;phase++){
  for(int j=0;j<3;j++)memcpy(image+ends[j]-0x400000,saved[j],32);
  const unsigned char end[]={0x5f,0x5e,0x5d,0x5b,0x83,0xc4,0x54,0xc3};memcpy(image+ends[phase]-0x400000,end,sizeof(end));FlushInstructionCache(GetCurrentProcess(),image,0x700000);
  for(int mode=0;mode<3;mode++)for(int pattern=0;pattern<40;pattern++)for(int quality=0;quality<256;quality++)for(int raw=0;raw<48;raw++){
   uint32_t flags=pattern<32?1u<<pattern:extras[pattern-32];memcpy(link+0x45,&flags,4);
   staff[0x5b]=(unsigned char)quality;staff[0x57]=(unsigned char)(raw*7-128);
   int has_other=(flags&0x2088)!=0||raw%2;v=has_other?(uint32_t)other:0;memcpy(staff+0x61,&v,4);memcpy(other+0xb,&strengths[raw%6],2);
   v=values[raw%12];memcpy(object+0xf5,&v,4);
   unsigned short before,after;__asm__ volatile("fnstcw %0":"=m"(before));__asm__ volatile("fldcw %0"::"m"(modes[mode]));((Fragment)(image+0x2ec010))(object);__asm__ volatile("fnstcw %0":"=m"(after));__asm__ volatile("fldcw %0"::"m"(before));if(after!=modes[mode])die("cw changed");
   if(fwrite(object+0xf5,4,1,out)!=1)die("write");
  }
 }
 if(fclose(out))die("close");VirtualFree(image,0,MEM_RELEASE);fprintf(stderr,"completed link flags\n");return 0;
}
