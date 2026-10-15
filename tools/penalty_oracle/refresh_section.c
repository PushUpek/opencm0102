#define main scaling_main
#include "main.c"
#undef main
typedef int8_t (__cdecl *Link)(void *,void *);
static uint32_t evaluate(void *entry,unsigned char *object,uint32_t earlier,uint32_t ctx,int correction,unsigned short cw) {
 unsigned short before,after;uint32_t result;uint32_t b=(unsigned char)correction;
 __asm__ volatile("fnstcw %0":"=m"(before));__asm__ volatile("fldcw %0"::"m"(cw));
 __asm__ volatile("pushl %%ebp\n\tsubl $96,%%esp\n\tmovl %%eax,20(%%esp)\n\tmovl %%ecx,24(%%esp)\n\tmovl $0,16(%%esp)\n\tcall *%%edi\n\tmovl 16(%%esp),%%edx\n\taddl $96,%%esp\n\tpopl %%ebp"
 :"=d"(result),"+a"(earlier),"+b"(b),"+c"(ctx),"+D"(entry):"S"(object):"memory","cc","st","st(1)");
 __asm__ volatile("fnstcw %0":"=m"(after));__asm__ volatile("fldcw %0"::"m"(before));if(after!=cw)die("cw changed");return result;
}
int main(int argc,char **argv) {
 if(argc!=3)die("usage: refresh modifier original output");
 unsigned char *image=map_image(argv[1]);
 const uint32_t sites[]={0x6ec685,0x6ec745,0x6ec70a,0x6ec719,0x6ec827,0x6ec836,0x6ec84f,0x6ec886,0x6ec8b1,0x6ec9a0,0x6ec9b4,0x6ec9bc,0x6ec9ed,0x6eca69,0x6eca6f};
 for(unsigned i=0;i<sizeof(sites)/sizeof(*sites);i++){uint32_t a;memcpy(&a,image+sites[i]-0x400000+2,4);if(a<0x967000||a>0x96e000)die("constant");a=(uint32_t)image+a-0x400000;memcpy(image+sites[i]-0x400000+2,&a,4);}
 const uint32_t operands[]={0x6ec669,0x6ec756,0x53ce9a,0x53cea3,0x53ceb6,0x53cec5,0x4cf610,0x4cf625,0x53b97c,0x53b988,0x6ec905,0x6eca0c};
 for(unsigned i=0;i<sizeof(operands)/sizeof(*operands);i++){uint32_t a;memcpy(&a,image+operands[i]-0x400000,4);if(a<0xae1000||a>0xae3000)die("global");a=(uint32_t)image+a-0x400000;memcpy(image+operands[i]-0x400000,&a,4);}
 uint32_t v=16;memcpy(image+0x6e2364,&v,4);v=100;memcpy(image+0x6e235c,&v,4);v=5;memcpy(image+0x6e2350,&v,4);
 unsigned char db[16*79]={0},links[160]={0},manager[4],object[512]={0},staff[128]={0},player[128]={0},club[0x250]={0},record[128]={0},competition[128]={0},related[128]={0};
 unsigned char *match=calloc(1,0x10000);if(!match)die("allocate");
 v=(uint32_t)db;memcpy(image+0x6e2d0c,&v,4);v=(uint32_t)links;memcpy(manager,&v,4);v=(uint32_t)manager;memcpy(image+0x6e1050,&v,4);
 v=(uint32_t)staff;memcpy(object+0x69,&v,4);v=(uint32_t)player;memcpy(object+0x6d,&v,4);v=(uint32_t)match;memcpy(object+0x19e,&v,4);v=(uint32_t)record;memcpy(match+0x4792,&v,4);
 for(int side=0;side<2;side++){v=(uint32_t)(match+0x930f+side*0x18e3);memcpy(match+0x8ebc+side*4,&v,4);}
 v=(uint32_t)related;memcpy(object+0xf9,&v,4);
 image[0x2eca84]=0xc3;FlushInstructionCache(GetCurrentProcess(),image,0x700000);
 Link helper=(Link)(image+0x13ce90);
 const unsigned short modes[]={0x007f,0x027f,0x037f};
 const float floats[]={0,0.0000152587890625f,-0.0000152587890625f,0.125f,5.5f,20,65536,-65536};
 const int16_t bases[]={-32768,-1,0,29,30,31,150,32767};
 FILE *out=fopen(argv[2],"wb");if(!out)die("open");
 for(int mode=0;mode<3;mode++)for(int profile=0;profile<16;profile++)for(int path=0;path<8;path++)for(int cfg=0;cfg<12;cfg++)for(int raw=0;raw<256;raw++) {
  int modern=path==0;uint32_t id=modern?16:profile;memcpy(staff,&id,4);
  int32_t first=path==3?-1:0,second=path==4?-1:1;memcpy(db+profile*79,&first,4);memcpy(db+profile*79+4,&second,4);db[profile*79+10]=(unsigned char)(profile*17);
  id=path==7?90:42;memcpy(club,&id,4);v=path==6?0:(uint32_t)club;memcpy(record+0x1c,&v,4);memcpy(record+0x20,&v,4);
  id=(path==2||path==4||path==5)?7:42;memcpy(links+4,&id,4);id=path==5?8:42;memcpy(links+84,&id,4);links[79]=(unsigned char)raw;links[159]=(unsigned char)(255-raw);
  object[0x27]=profile%2;object[0x100]=(unsigned char)(profile*29);object[0x17]=(unsigned char)(profile*17);object[0x118]=(unsigned char)(255-profile*13);object[0x119]=(unsigned char)(profile*31);
  player[0x21]=(unsigned char)(profile*19);memcpy(player+5,&bases[profile%8],2);
  int side=profile%2,slot=profile%11;object[0x19]=slot;
  const uint16_t masks[]={0,1,0x101,1};uint16_t mask=masks[raw%4];memcpy(match+0x930f+side*0x18e3+slot*2,&mask,2);
  int16_t cv=cfg==2?0:cfg==9?32767:cfg==11?40:12;
  signed char age=cfg==3?24:cfg==5?19:cfg==6?21:cfg==7?22:cfg==8?23:cfg==10?-128:18;
  signed char ability=cfg==11?127:4;player[0xf]=cfg==4?20:0;
  staff[0x18]=(unsigned char)age;staff[0x5a]=(unsigned char)ability;
  record[0x3a]=cfg==0?6:8;v=cfg==1?0:(uint32_t)competition;memcpy(record+0x14,&v,4);memcpy(competition+0x69,&cv,2);
  id=cfg%2?90:89;memcpy(related,&id,4);
  int strength=ability*150;if(player[0xf]!=20){if(age>21)strength+=750;else if(age>18)strength+=250;}
  strength=(int16_t)strength;int target=(int16_t)(cv*500);
  const int deficits[]={0,1249,1250,1251,2499,2500,2501,4500};
  int16_t pv=(int16_t)(target-strength-deficits[profile%8]);memcpy(player+0xd,&pv,2);
  int16_t cap=profile==15?32767:(int16_t)(profile*5309-32768);memcpy(player+7,&cap,2);
  uint32_t a,b;memcpy(&a,&floats[profile%8],4);memcpy(&b,&floats[(profile+3)%8],4);
  int8_t h=helper(staff,path==6?NULL:club);
  uint32_t modifier=evaluate(image+0x2ec647,object,a,b,(signed char)(profile*23),modes[mode]);
  if(fwrite(object+0x3b,2,1,out)!=1 || fwrite(&modifier,4,1,out)!=1 || fwrite(&h,1,1,out)!=1)die("write");
 }
 if(fclose(out))die("close");free(match);VirtualFree(image,0,MEM_RELEASE);fprintf(stderr,"completed refresh section\n");return 0;
}
