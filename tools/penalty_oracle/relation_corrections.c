#define main scaling_main
#include "main.c"
#undef main
typedef void (__attribute__((thiscall)) *Fragment)(void *);
int main(int argc,char **argv) {
 if(argc!=3)die("usage: relation corrections original output");
 unsigned char *image=map_image(argv[1]);
 // Original prologue, with a jump over already-verified prefix instructions.
 const unsigned char prologue[]={0x83,0xec,0x54,0x53,0x55,0x56,0x57,0x8b,0xf1,0x8b,0x86,0x9e,0x01,0,0,0xe9};
 unsigned char *q=image+0x2ec010;memcpy(q,prologue,sizeof(prologue));q+=sizeof(prologue);uint32_t v=(uint32_t)(image+0x2ee745)-(uint32_t)(q+4);memcpy(q,&v,4);
 // Only absolute float operands in the inspected instruction interval.
 unsigned count=0;
 for(uint32_t a=0x6ee745;a+6<=0x6eea76;a++)if(image[a-0x400000]==0xd8 && (image[a-0x400000+1]==5 || image[a-0x400000+1]==0x0d)) {
  uint32_t old;memcpy(&old,image+a-0x400000+2,4);
  if(old==0x968990 || old==0x96d668 || old==0x96afc4){v=(uint32_t)image+old-0x400000;memcpy(image+a-0x400000+2,&v,4);count++;a+=5;}
 }
 if(count!=14)die("constant count");
 unsigned char object[512]={0},staff[128]={0},record[128]={0};unsigned char *match=calloc(1,0x10000);if(!match)die("match");
 uint32_t relations[13]={0},objects[4]={7,7,7,7};
 v=(uint32_t)staff;memcpy(object+0x69,&v,4);v=(uint32_t)match;memcpy(object+0x19e,&v,4);v=(uint32_t)record;memcpy(match+0x4792,&v,4);
 const uint32_t ends[]={0x6ee82c,0x6ee919,0x6ee9b3,0x6eea76};unsigned char saved[4][16];for(int i=0;i<4;i++)memcpy(saved[i],image+ends[i]-0x400000,16);
 const unsigned short modes[]={0x7f,0x27f,0x37f};
 const signed char attributes[]={-128,0,1,5,20,24,25,26,49,50,51,127};
 const uint32_t bits[]={0,0x80000000,0x2f800000,0xaf800000,0x3f800001,0xbf800001,0x41800001,0xc1800001,0x47800000,0xc7800000,0x4b000001,0xcb000001};
 FILE *out=fopen(argv[2],"wb");if(!out)die("open");
 for(int phase=0;phase<4;phase++) {
  for(int i=0;i<4;i++)memcpy(image+ends[i]-0x400000,saved[i],16);
  const unsigned char epilogue[]={0x5f,0x5e,0x5d,0x5b,0x83,0xc4,0x54,0xc3};memcpy(image+ends[phase]-0x400000,epilogue,sizeof(epilogue));FlushInstructionCache(GetCurrentProcess(),image,0x700000);
  for(int mode=0;mode<3;mode++)for(int side=0;side<2;side++)for(int pattern=0;pattern<16;pattern++)for(int raw=0;raw<256;raw++) {
   object[0x27]=(unsigned char)side;staff[0x59]=(unsigned char)attributes[(raw/12)%12];staff[0x5b]=(unsigned char)attributes[raw%12];
   v=(raw/32)%4==1?0:(uint32_t)relations;memcpy(staff+0x65,&v,4);memset(relations,0,sizeof(relations));
   for(int g=0;g<4;g++)for(int j=0;j<3;j++) {
    int token=(pattern&(1<<g))?((raw/4)%4):((raw+j)%4);
    relations[1+g*3+j]=(raw/32)%4==2?0:(uint32_t)&objects[token];
   }
   for(int s=0;s<2;s++) {
    v=(raw/32)%4==3?0:(uint32_t)&objects[s];memcpy(record+0x1c+s*4,&v,4);
    v=(raw/32)%4==3?0:(uint32_t)&objects[2+s];memcpy(match+0x904d+s*0xd0,&v,4);
   }
   for(int j=0;j<34;j++){v=bits[(raw+j+pattern)%12];memcpy(object+0x71+j*4,&v,4);}
   unsigned short before,after;__asm__ volatile("fnstcw %0":"=m"(before));__asm__ volatile("fldcw %0"::"m"(modes[mode]));((Fragment)(image+0x2ec010))(object);__asm__ volatile("fnstcw %0":"=m"(after));__asm__ volatile("fldcw %0"::"m"(before));if(after!=modes[mode])die("cw changed");
   if(fwrite(object+0x71,4,34,out)!=34)die("write");
  }
 }
 if(fclose(out))die("close");free(match);VirtualFree(image,0,MEM_RELEASE);fprintf(stderr,"completed relation corrections\n");return 0;
}
