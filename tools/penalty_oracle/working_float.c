#define main scaling_main
#include "main.c"
#undef main

static uint32_t evaluate(void *entry,unsigned char *object,uint32_t modifier,unsigned short cw,int offset) {
 unsigned short before,after;__asm__ volatile("fnstcw %0":"=m"(before));
 __asm__ volatile("fldcw %0"::"m"(cw));
 __asm__ volatile("pushl %%ebp\n\txorl %%ebp, %%ebp\n\tsubl $96, %%esp\n\tmovl %%eax,16(%%esp)\n\tcall *%%edi\n\taddl $96, %%esp\n\tpopl %%ebp"
 : "+a"(modifier),"+D"(entry):"S"(object):"ebx","ecx","edx","memory","cc","st","st(1)");
 __asm__ volatile("fnstcw %0":"=m"(after));__asm__ volatile("fldcw %0"::"m"(before));
 if(after!=cw)die("control word changed");
 uint32_t result;memcpy(&result,object+offset,4);return result;
}
int main(int argc,char **argv) {
 if(argc!=3)die("usage: working original output");
 unsigned char *image=map_image(argv[1]);
 const uint32_t sites[]={0x6ecd13,0x6ecd1f,0x6ecf20,0x6ecf2c};
 for(int i=0;i<4;i++) {
  uint32_t a;memcpy(&a,image+sites[i]-0x400000+2,4);
  if(a!=0x967880 && a!=0x9689a0)die("unexpected constant");
  a=(uint32_t)image+a-0x400000;memcpy(image+sites[i]-0x400000+2,&a,4);
 }
 image[0x2ecd32]=0xc3;image[0x2ecf3f]=0xc3;
 FlushInstructionCache(GetCurrentProcess(),image+0x2eccf0,0x300);
 unsigned char object[512]={0},attributes[128]={0};uint32_t ptr=(uint32_t)attributes;memcpy(object+0x6d,&ptr,4);
 const unsigned short modes[]={0x007f,0x027f,0x037f};
 const uint32_t mods[]={0,0x80000000,0x2f800000,0xaf800000,0x3dcccccd,0xbdcccccd,0x3eb33333,0xbeb33333,0x3f000001,0xbf000001,0x41800001,0xc1800001,0x47800000,0xc7800000,0x37800001,0xb7800001};
 const int16_t commons[]={-32768,-1,0,1,150,151,32766,32767};
 FILE *out=fopen(argv[2],"wb");if(!out)die("open");
 for(int mode=0;mode<3;mode++) {
  for(int ci=0;ci<8;ci++)for(int mod=0;mod<16;mod++)for(int sk=-128;sk<=127;sk++) {
   memcpy(object+0x3b,&commons[ci],2);attributes[0x24]=sk;attributes[0x2a]=sk;
   for(int field=0;field<2;field++){uint32_t result=evaluate(image+(field?0x2ecef7:0x2eccf0),object,mods[mod],modes[mode],field?0xa5:0x91);if(fwrite(&result,4,1,out)!=1)die("write");}
  }
  for(int mod=2;mod<6;mod++)for(int common=-32768;common<=32767;common++) {
   int16_t c=common;memcpy(object+0x3b,&c,2);attributes[0x24]=0;attributes[0x2a]=0;
   for(int field=0;field<2;field++){uint32_t result=evaluate(image+(field?0x2ecef7:0x2eccf0),object,mods[mod],modes[mode],field?0xa5:0x91);if(fwrite(&result,4,1,out)!=1)die("write");}
  }
 }
 if(fclose(out))die("close");fprintf(stderr,"completed working float\n");return 0;
}
