/* Original 006DFE1A..006DFEA4 including original CRT pow; private PE only. */
#define main unused_penalty_main
#include "main.c"
#undef main
static void *entry,*staff_pointer;
static double input,output;
__attribute__((naked)) static void execute(void){__asm__ volatile("pushl %ebx\n pushl %esi\n pushl %edi\n subl $256,%esp\n fldl _input\n fstpl 0x3c(%esp)\n fldl _input\n movl _staff_pointer,%eax\n call *_entry\n fstpl _output\n addl $256,%esp\n popl %edi\n popl %esi\n popl %ebx\n ret");}
static void relocate(unsigned char *image,unsigned at,unsigned expected){uint32_t v;memcpy(&v,image+at-0x400000,4);if(v!=expected)die("manager relocation");v=(uint32_t)(image+expected-0x400000);memcpy(image+at-0x400000,&v,4);}
int main(int argc,char **argv){
 if(argc!=3)die("usage: manager original output");unsigned char *image=map_image(argv[1]);
 const uint32_t at[]={0x6dfe2f,0x6dfe35,0x6dfe47,0x6dfe5e,0x6dfe73,0x6dfe7b,0x6dfe87,0x94606f,0x94607c,0x9461f5};
 const uint32_t target[]={0x96d438,0x967890,0x968950,0x968ef0,0x969028,0x968968,0x967890,0xde2f84,0xad6c28,0xad6c20};
 for(unsigned i=0;i<sizeof(at)/sizeof(at[0]);i++)relocate(image,at[i],target[i]);
 if(image[0x2dfe1a]!=0x0f||image[0x2dfea4]!=0x66)die("manager fingerprint");image[0x2dfea4]=0xc3;entry=image+0x2dfe1a;
 unsigned char staff[34]={0};staff_pointer=staff;unsigned short saved,cw=0x27f,after,top0,top1;
 __asm__ volatile("fnstcw %0; fnclex; fldcw %1":"=m"(saved):"m"(cw));
 FILE *f=fopen(argv[2],"wb");uint32_t header[]={0x31474d52,81920,20};if(!f||fwrite(header,4,3,f)!=3)die("manager header");
 for(int field=1;field<=20;field++)for(int j=0;j<4096;j++){
  staff[14]=field;input=(double)(j-1024)/512.0;
  __asm__ volatile("fnstsw %0":"=m"(top0));execute();
  __asm__ volatile("fnstcw %0; fnstsw %1":"=m"(after),"=m"(top1));if(after!=cw||((top0^top1)&0x3800))die("manager CW/TOP");
  if(fwrite(&field,4,1,f)!=1||fwrite(&input,8,1,f)!=1||fwrite(&output,8,1,f)!=1)die("manager row");
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(f))die("manager close");return 0;
}
