#define main scaling_main
#include "main.c"
#undef main
static void evaluate(void *entry,unsigned char *object,uint32_t earlier,uint32_t context,unsigned short cw) {
 unsigned short before,after;
 __asm__ volatile("fnstcw %0":"=m"(before));__asm__ volatile("fldcw %0"::"m"(cw));
 __asm__ volatile("pushl %%ebp\n\tsubl $96,%%esp\n\tmovl %%eax,20(%%esp)\n\tmovl %%ebx,24(%%esp)\n\tcall *%%edi\n\taddl $96,%%esp\n\tpopl %%ebp"
 :"+a"(earlier),"+b"(context),"+D"(entry):"S"(object):"ecx","edx","memory","cc","st","st(1)");
 __asm__ volatile("fnstcw %0":"=m"(after));__asm__ volatile("fldcw %0"::"m"(before));if(after!=cw)die("cw changed");
}
static void emit(FILE *out,unsigned char *object){if(fwrite(object+0x3b,2,1,out)!=1)die("write");}
int main(int argc,char **argv) {
 if(argc!=3)die("usage: refresh common original output");
 unsigned char *image=map_image(argv[1]);
 const uint32_t constants[]={0x6ec685,0x6ec745,0x6ec8b1,0x6ec9ed,0x6eca69,0x6eca6f};
 for(unsigned i=0;i<sizeof(constants)/sizeof(*constants);i++){uint32_t a;memcpy(&a,image+constants[i]-0x400000+2,4);if(a<0x967000||a>0x96e000)die("constant");a=(uint32_t)image+a-0x400000;memcpy(image+constants[i]-0x400000+2,&a,4);}
 uint32_t threshold=1000;memcpy(image+0x6e2364,&threshold,4);
 uint32_t address=(uint32_t)(image+0x6e2364);memcpy(image+0x2ec667+2,&address,4);memcpy(image+0x2eca0b+1,&address,4);
 address=(uint32_t)(image+0x6e2d0c);memcpy(image+0x2ec755+1,&address,4);
 unsigned char database[16*79]={0};address=(uint32_t)database;memcpy(image+0x6e2d0c,&address,4);
 image[0x2ec69a]=0xc3;image[0x2ec78d]=0xc3;image[0x2ec8c4]=0xc3;image[0x2eca84]=0xc3;
 FlushInstructionCache(GetCurrentProcess(),image+0x2ec647,0x440);
 unsigned char object[512]={0},staff[128]={0},player[128]={0};unsigned char *match=calloc(1,0x10000);if(!match)die("allocate");
 address=(uint32_t)staff;memcpy(object+0x69,&address,4);address=(uint32_t)player;memcpy(object+0x6d,&address,4);
 for(int side=0;side<2;side++){address=(uint32_t)(match+0x930f+side*0x18e3);memcpy(match+0x8ebc+side*4,&address,4);}
 const unsigned short modes[]={0x007f,0x027f,0x037f},masks[]={0,0,1,0x101};
 const float floats[]={0,0.0000152587890625f,-0.0000152587890625f,0.125f,5.5f,20,65536,-65536};
 FILE *out=fopen(argv[2],"wb");if(!out)die("open");
 for(int mode=0;mode<3;mode++)for(int profile=0;profile<16;profile++)for(int modern=0;modern<2;modern++)for(int v=-32768;v<=32767;v++) {
  uint32_t id=modern?1000:profile;memcpy(staff,&id,4);database[profile*79+10]=(unsigned char)(profile*17);
  object[0x100]=(unsigned char)(profile*29);int16_t base=v;memcpy(player+5,&base,2);
  uint32_t earlier,context;memcpy(&earlier,&floats[profile%8],4);memcpy(&context,&floats[(profile+3)%8],4);
  evaluate(image+0x2ec647,object,earlier,context,modes[mode]);emit(out,object);
 }
 for(int mode=0;mode<3;mode++)for(int profile=0;profile<16;profile++)for(int v=-32768;v<=32767;v++) {
  int16_t common=v;memcpy(object+0x3b,&common,2);object[0x17]=(unsigned char)(profile*17);object[0x118]=(unsigned char)(255-profile*13);
  evaluate(image+0x2ec890,object,0,0,modes[mode]);emit(out,object);
 }
 for(int mode=0;mode<3;mode++)for(int profile=0;profile<16;profile++)for(int context=0;context<4;context++)for(int v=-32768;v<=32767;v++) {
  uint32_t id=profile%2?1000:profile;memcpy(staff,&id,4);
  int16_t common=v,base=(int16_t)(profile*4703-32768),cap=profile==15?32767:(int16_t)(profile*5309-32768);
  memcpy(object+0x3b,&common,2);memcpy(player+5,&base,2);memcpy(player+7,&cap,2);
  address=context?(uint32_t)match:0;memcpy(object+0x19e,&address,4);
  int side=profile%2,slot=profile%11;object[0x27]=side;object[0x19]=slot;
  memcpy(match+0x930f+side*0x18e3+slot*2,&masks[context],2);
  evaluate(image+0x2ec9c6,object,0,0,modes[mode]);emit(out,object);
 }
 if(fclose(out))die("close");free(match);VirtualFree(image,0,MEM_RELEASE);fprintf(stderr,"completed refresh common\n");return 0;
}
