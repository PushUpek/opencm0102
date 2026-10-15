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
 const int skills[]={0,1,10,20,-128,127};
 const float modifiers[]={0,0.0000152587890625f,-0.0000152587890625f,0.125f,5.5f,20,65536,-65536};
 FILE *out=fopen(argv[2],"wb");if(!out)die("open");
 for(int mode=0;mode<3;mode++)for(int sk=0;sk<6;sk++)for(int mod=0;mod<8;mod++)for(int v=-32768;v<=32767;v++) {
  int16_t common=v;memcpy(object+0x3b,&common,2);attributes[0x24]=skills[sk];attributes[0x2a]=skills[sk];
  uint32_t bits;memcpy(&bits,&modifiers[mod],4);
  for(int field=0;field<2;field++) {
   uint32_t result=evaluate(image+(field?0x2ecef7:0x2eccf0),object,bits,modes[mode],field?0xa5:0x91);
   if(fwrite(&result,4,1,out)!=1)die("write");
  }
 }
 if(fclose(out))die("close");VirtualFree(image,0,MEM_RELEASE);fprintf(stderr,"completed working attributes\n");return 0;
}
