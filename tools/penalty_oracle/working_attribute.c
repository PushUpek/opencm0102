#define main scaling_main
#include "main.c"
#undef main
#include "human_control_fixture.h"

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
 unsigned char manager[8]={0};unsigned char *states=hc_setup(image,manager);
 const uint32_t sites[]={0x6ecaa3,0x6ecab7,0x6ecad4,0x544431,0x544437,0x544441,0x54444b,0x544451,0x544457,0x544466,0x544473,0x544482,0x54448c,0x6ecb52,0x6ecb60,0x6ecb6c,0x6ecbaf,0x6ecbbb,0x6ecbc1};
 for(unsigned i=0;i<sizeof(sites)/sizeof(*sites);i++){uint32_t a;memcpy(&a,image+sites[i]-0x400000+2,4);if(a<0x967000||a>0x96e000)die("constant");a=(uint32_t)image+a-0x400000;memcpy(image+sites[i]-0x400000+2,&a,4);}
 // Capture original local +0x30 high flag only after the final original store.
 const unsigned char tail[]={0x8b,0x44,0x24,0x30,0x89,0x86,0xc0,0x01,0,0,0xc3};memcpy(image+0x2ecbca,tail,sizeof(tail));
 FlushInstructionCache(GetCurrentProcess(),image,0x700000);
 unsigned char object[512]={0},attributes[128]={0},record[128]={0},clubs[2][0x250]={{0}},humans[2][128]={{0}},leaders[2][128]={{0}},staff[2][128]={{0}};
 unsigned char *match=calloc(1,0x10000);if(!match)die("match");hc_ptr(object+0x6d,attributes);hc_ptr(object+0x19e,match);hc_ptr(match+0x4792,record);
 for(int side=0;side<2;side++){hc_ptr(record+0x1c+side*4,clubs[side]);hc_ptr(match+0x8ebc+side*4,match+0x930f+side*0x18e3);}
 const unsigned short modes[]={0x007f,0x027f,0x037f};
 const int16_t commons[]={-32768,-1,0,150,151,32766,32767};
 const int16_t words[]={-32768,-256,-128,-1,0,1,10,20,40,100,127,128,255,256,32766,32767};
 const signed char ages[]={-128,0,36,37,127};
 const float mods[]={0,0.0000152587890625f,-0.0000152587890625f,0.125f,5.5f,20,65536,-65536};
 FILE *out=fopen(argv[2],"wb");if(!out)die("open");
 for(int mode=0;mode<3;mode++)for(int profile=0;profile<16;profile++)for(int path=0;path<16;path++)for(int raw=0;raw<256;raw++) {
  int side=profile%2,slot=path==13?-1:path==14?11:path==15?127:profile%11;
  object[0x27]=side;object[0x19]=(unsigned char)slot;attributes[0x1e]=(unsigned char)raw;
  int present=path!=0&&path!=7&&path<13;
  int id=path==1?15:path==8?-1:path==4||path==12?17:path==5||path==11?47:path==6?32:path==9?31:16;
  int ex=path==3?1:path==5?-1:path==9?(-2147483647-1):0,bl=path==4?1:path==5?-1:0;
  int club_id=path==10?95:path==11?99:3;
  hc_club(clubs[side],humans[side],states,club_id,present,id,ex,bl);
  hc_club(clubs[1-side],humans[1-side],states,4,0,15,0,0);
  for(int s=0;s<2;s++){
   hc_ptr(match+0x904d+s*0xd0,(s==side&&path==7)?NULL:leaders[s]);hc_ptr(leaders[s]+0x69,(s==side&&path==8)?NULL:staff[s]);
   int16_t word=words[s==side?profile:15-profile];memcpy(staff[s]+4,&word,2);staff[s][0x21]=(unsigned char)(s==side?255-raw:raw);
   for(int i=0;i<11;i++){uint16_t mask=(uint16_t)(raw+(profile<<8));if(s!=side)mask^=0xffff;memcpy(match+0x930f+s*0x18e3+i*2,&mask,2);}
  }
  uint32_t bits;memcpy(&bits,&mods[profile%8],4);int common=commons[profile%7];
  uint32_t result=evaluate(image+0x2eca84,object,bits,modes[mode],0x7d,common,ages[profile%5]);
  if(fwrite(&result,4,1,out)!=1||fwrite(object+0x1c0,4,1,out)!=1)die("write");
 }
 if(fclose(out))die("close");free(match);free(states);fprintf(stderr,"completed working attribute\n");return 0;
}
