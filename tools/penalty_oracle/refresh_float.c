#define main scaling_main
#include "main.c"
#undef main
static uint32_t evaluate(void *entry,unsigned char *object,uint32_t earlier,unsigned short cw) {
 unsigned short before,after;uint32_t result;
 __asm__ volatile("fnstcw %0":"=m"(before));__asm__ volatile("fldcw %0"::"m"(cw));
 __asm__ volatile("subl $96, %%esp\n\tmovl %%eax,20(%%esp)\n\tmovl $0,24(%%esp)\n\tcall *%%edi\n\tmovl 24(%%esp),%%ebx\n\taddl $96,%%esp"
 :"=b"(result),"+a"(earlier),"+D"(entry):"S"(object):"ecx","edx","memory","cc","st","st(1)");
 __asm__ volatile("fnstcw %0":"=m"(after));__asm__ volatile("fldcw %0"::"m"(before));if(after!=cw)die("cw changed");return result;
}
int main(int argc,char **argv) {
 if(argc!=3)die("usage: refresh float original output");
 unsigned char *image=map_image(argv[1]);
 // Relocate every absolute x87 operand in this closed interval.
 const uint32_t sites[]={0x6ec50f,0x6ec51f,0x6ec529,0x6ec53a,0x6ec546,0x6ec552,0x6ec561,0x6ec588,0x6ec58e,0x6ec5a6,0x6ec5b6,0x6ec5c0,0x6ec5d1,0x6ec5dd,0x6ec5e9,0x6ec602,0x6ec624,0x6ec632};
 for(unsigned i=0;i<sizeof(sites)/sizeof(*sites);i++){uint32_t a;memcpy(&a,image+sites[i]-0x400000+2,4);if(a<0x967000||a>0x96e000)die("constant");a=(uint32_t)image+a-0x400000;memcpy(image+sites[i]-0x400000+2,&a,4);}
 image[0x2ec647]=0xc3;FlushInstructionCache(GetCurrentProcess(),image+0x2ec4cd,0x180);
 unsigned char object[512]={0},staff[128]={0},player[128]={0},record[128]={0},competition[128]={0};
 unsigned char *match=calloc(1,0x10000);if(!match)die("allocate");
 uint32_t ptr=(uint32_t)staff;memcpy(object+0x69,&ptr,4);ptr=(uint32_t)player;memcpy(object+0x6d,&ptr,4);ptr=(uint32_t)match;memcpy(object+0x19e,&ptr,4);
 ptr=(uint32_t)record;memcpy(match+0x4792,&ptr,4);ptr=(uint32_t)competition;memcpy(record+0x14,&ptr,4);
 for(int side=0;side<2;side++){ptr=(uint32_t)(match+0x930f+side*0x18e3);memcpy(match+0x8ebc+side*4,&ptr,4);}
 const unsigned short modes[]={0x007f,0x027f,0x037f},masks[]={0,1,0x101};
 const float earlier_values[]={0,0.0000152587890625f,-0.0000152587890625f,0.125f,5.5f,20,65536,-65536};
 FILE *out=fopen(argv[2],"wb");if(!out)die("open");
 for(int mode=0;mode<3;mode++)for(int profile=0;profile<16;profile++)for(int path=0;path<6;path++)for(int mi=0;mi<3;mi++)for(int counter=-128;counter<=127;counter++) {
  int side=profile%2,slot=profile%11;object[0x27]=side;object[0x19]=slot;
  staff[0x5b]=(unsigned char)(profile*17);player[0x2c]=(unsigned char)(255-profile*13);
  record[0x3a]=path==0?8:path==1?10:6;match[0]=path==2?1:0;
  int16_t v=path==3?12:path==5?32767:13;memcpy(competition+0x69,&v,2);
  match[0x1ad+side]=(unsigned char)counter;memcpy(match+0x930f+side*0x18e3+slot*2,&masks[mi],2);
  uint32_t earlier;memcpy(&earlier,&earlier_values[profile%8],4);
  uint32_t result=evaluate(image+0x2ec4cd,object,earlier,modes[mode]);if(fwrite(&result,4,1,out)!=1)die("write");
 }
 if(fclose(out))die("close");free(match);VirtualFree(image,0,MEM_RELEASE);fprintf(stderr,"completed refresh float\n");return 0;
}
