#define main scaling_main
#include "main.c"
#undef main

static uint32_t evaluate(void *entry,unsigned char *object,uint32_t modifier,unsigned short cw,int offset,int common,int age) {
 unsigned short before,after;__asm__ volatile("fnstcw %0":"=m"(before));
 __asm__ volatile("fldcw %0"::"m"(cw));
 __asm__ volatile("pushl %%ebp\n\txorl %%ebp, %%ebp\n\tsubl $96, %%esp\n\tmovl %%eax,16(%%esp)\n\tmovl %%ecx,%%eax\n\tmovl %%edx,%%ecx\n\txorl %%ebx,%%ebx\n\tcall *%%edi\n\taddl $96, %%esp\n\tpopl %%ebp"
 : "+a"(modifier),"+D"(entry),"+c"(common),"+d"(age):"S"(object):"ebx","memory","cc","st","st(1)");
 __asm__ volatile("fnstcw %0":"=m"(after));__asm__ volatile("fldcw %0"::"m"(before));
 if(after!=cw)die("control word changed");
 uint32_t result;memcpy(&result,object+offset,4);return result;
}
int main(int argc,char **argv) {
 if(argc!=3)die("usage");unsigned char *image=map_image(argv[1]);
 const uint32_t sites[]={0x6ecaa3,0x6ecab7,0x6ecad4};
 for(int i=0;i<3;i++){uint32_t a;memcpy(&a,image+sites[i]-0x400000+2,4);a=(uint32_t)image+a-0x400000;memcpy(image+sites[i]-0x400000+2,&a,4);}
 image[0x2ecadd]=0xc3;FlushInstructionCache(GetCurrentProcess(),image+0x2eca84,0x60);
 unsigned char object[512]={0},attributes[128]={0};uint32_t ptr=(uint32_t)attributes;memcpy(object+0x6d,&ptr,4);
 const unsigned short modes[]={0x007f,0x027f,0x037f};
 const int ages[]={-128,0,36,37,127};
 const float mods[]={0,0.0000152587890625f,-0.0000152587890625f,0.125f,5.5f,20,65536,-65536};
 FILE *out=fopen(argv[2],"wb");if(!out)die("open");
 for(int mode=0;mode<3;mode++)for(int age=0;age<5;age++)for(int mod=0;mod<8;mod++)for(int sk=-128;sk<=127;sk++)for(int k=0;k<7;k++){
  const int commons[]={-32768,-1,0,150,151,32766,32767};int common=commons[k];attributes[0x1e]=sk;
  uint32_t bits;memcpy(&bits,&mods[mod],4);
  uint32_t result=evaluate(image+0x2eca84,object,bits,modes[mode],0x7d,common,ages[age]);
  if(fwrite(&result,4,1,out)!=1)die("write");
 }
 if(fclose(out))die("close");fprintf(stderr,"completed working base\n");return 0;
}
