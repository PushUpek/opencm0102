#define main scaling_main
#include "main.c"
#undef main
typedef int8_t (__cdecl *Link)(void *,void *);
typedef int (__attribute__((thiscall)) *Source)(void *);
static int8_t evaluate(Source source,void *object,unsigned short cw) {
 unsigned short before,after;__asm__ volatile("fnstcw %0":"=m"(before));__asm__ volatile("fldcw %0"::"m"(cw));
 int result=source(object);__asm__ volatile("fnstcw %0":"=m"(after));__asm__ volatile("fldcw %0"::"m"(before));if(after!=cw)die("cw changed");return (int8_t)result;
}

static uint32_t fragment_value(void *entry,unsigned char *object,unsigned char *selected,uint32_t arg,uint32_t bits,unsigned short cw) {
 unsigned short before,after;uint32_t result;
 __asm__ volatile("fnstcw %0":"=m"(before));__asm__ volatile("fldcw %0"::"m"(cw));
 __asm__ volatile("subl $96,%%esp\n\tmovl %%ecx,20(%%esp)\n\tmovl $0,32(%%esp)\n\tmovl $0,36(%%esp)\n\tcall *%%ebx\n\tmovl 20(%%esp),%%edx\n\taddl $96,%%esp"
 :"=d"(result),"+a"(arg),"+b"(entry),"+D"(selected),"+c"(bits):"S"(object):"memory","cc","st","st(1)");
 __asm__ volatile("fnstcw %0":"=m"(after));__asm__ volatile("fldcw %0"::"m"(before));if(after!=cw)die("fragment cw");return result;
}
static uint32_t context_value(void *entry,unsigned char *object,unsigned char *selected,uint32_t arg,uint32_t bits,unsigned short cw) {
 unsigned short before,after;uint32_t result;
 __asm__ volatile("fnstcw %0":"=m"(before));__asm__ volatile("fldcw %0"::"m"(cw));
 __asm__ volatile("subl $96,%%esp\n\tmovl %%ecx,20(%%esp)\n\tmovl $0,24(%%esp)\n\tmovl $0,32(%%esp)\n\tmovl $0,36(%%esp)\n\tcall *%%ebx\n\tmovl 24(%%esp),%%edx\n\taddl $96,%%esp"
 :"=d"(result),"+a"(arg),"+b"(entry),"+D"(selected),"+c"(bits):"S"(object):"memory","cc","st","st(1)");
 __asm__ volatile("fnstcw %0":"=m"(after));__asm__ volatile("fldcw %0"::"m"(before));if(after!=cw)die("fragment cw");return result;
}

int main(int argc,char **argv) {
 if(argc!=3)die("usage: refresh modifier original output");
 unsigned char *image=map_image(argv[1]);
 const uint32_t sites[]={0x6ec685,0x6ec745,0x6ec70a,0x6ec719,0x6ec827,0x6ec836,0x6ec84f};
 for(unsigned i=0;i<sizeof(sites)/sizeof(*sites);i++){uint32_t a;memcpy(&a,image+sites[i]-0x400000+2,4);if(a<0x967000||a>0x96e000)die("constant");a=(uint32_t)image+a-0x400000;memcpy(image+sites[i]-0x400000+2,&a,4);}
 const uint32_t operands[]={0x6ec669,0x6ec756,0x53ce9a,0x53cea3,0x53ceb6,0x53cec5,0x4cf610,0x4cf625};
 for(unsigned i=0;i<sizeof(operands)/sizeof(*operands);i++){uint32_t a;memcpy(&a,image+operands[i]-0x400000,4);if(a<0xae1000||a>0xae3000)die("global");a=(uint32_t)image+a-0x400000;memcpy(image+operands[i]-0x400000,&a,4);}
 uint32_t v=16;memcpy(image+0x6e2364,&v,4);v=100;memcpy(image+0x6e235c,&v,4);v=5;memcpy(image+0x6e2350,&v,4);
 unsigned char db[16*79]={0},links[160]={0},manager[4],object[512]={0},staff[128]={0},player[128]={0},club[0x250]={0},record[128]={0};
 unsigned char *match=calloc(1,0x10000);if(!match)die("allocate");
 v=(uint32_t)db;memcpy(image+0x6e2d0c,&v,4);v=(uint32_t)links;memcpy(manager,&v,4);v=(uint32_t)manager;memcpy(image+0x6e1050,&v,4);
 v=(uint32_t)staff;memcpy(object+0x69,&v,4);v=(uint32_t)player;memcpy(object+0x6d,&v,4);v=(uint32_t)match;memcpy(object+0x19e,&v,4);v=(uint32_t)record;memcpy(match+0x4792,&v,4);
 const uint32_t source_sites[]={0x6ebe0d,0x6ebe13,0x6ebe1d,0x6ebe40,0x6ebea6,0x6ebeaf,0x6ebec6,0x6ebed2,0x6ebede,0x6ebeea,0x6ebef6,0x6ebf02,0x6ebf0e,0x6ebf56,0x6ebf7b,0x6ebf88,0x6ebf8e,0x6ebf94,0x6ebfbb,0x6ebfc1,0x6ebfd1};
 for(unsigned i=0;i<sizeof(source_sites)/sizeof(*source_sites);i++){uint32_t a;memcpy(&a,image+source_sites[i]-0x400000+2,4);if(a<0x967000||a>0x96e000)die("source constant");a=(uint32_t)image+a-0x400000;memcpy(image+source_sites[i]-0x400000+2,&a,4);}
 const uint32_t extra[]={0x6ebe7b,0x6ebf69,0x53b97c,0x53b988,0x54cdb4,0x54ce36,0x54ce42,0x54cec4,0x54ced0,0x54cf3d};
 for(unsigned i=0;i<sizeof(extra)/sizeof(*extra);i++){uint32_t a;memcpy(&a,image+extra[i]-0x400000,4);if(a<0xae1000||a>0xae3000)die("source global");a=(uint32_t)image+a-0x400000;memcpy(image+extra[i]-0x400000,&a,4);}
 image[0x6e2418]=1;
 v=(uint32_t)(image+0x2ebfe4);memcpy(image+0x2ebebe,&v,4);
 for(int j=0;j<9;j++){memcpy(&v,image+0x2ebfe4+j*4,4);if(v<0x6ebec2||v>0x6ebf18)die("source jump");v=(uint32_t)image+v-0x400000;memcpy(image+0x2ebfe4+j*4,&v,4);}
 Source source=(Source)(image+0x2ebd70);
 const uint32_t earlier_sites[]={0x6ec0e3,0x6ec0ed,0x6ec24f,0x6ec25d,0x6ec26b,0x6ec27f,0x6ec28d,0x6ec29b,0x6ec2af,0x6ec2bd,0x6ec2cb,0x6ec2e3,0x6ec31a,0x6ec336,0x6ec33c,0x6ec3dc,0x6ec3e2};
 for(unsigned i=0;i<sizeof(earlier_sites)/sizeof(*earlier_sites);i++){uint32_t a;memcpy(&a,image+earlier_sites[i]-0x400000+2,4);if(a<0x967000||a>0x96e000)die("earlier constant");a=(uint32_t)image+a-0x400000;memcpy(image+earlier_sites[i]-0x400000+2,&a,4);}
 v=(uint32_t)(image+0x6e2c90);memcpy(image+0x2ec2f9,&v,4);
 const uint32_t context_sites[]={0x6ec50f,0x6ec51f,0x6ec529,0x6ec53a,0x6ec546,0x6ec552,0x6ec561,0x6ec588,0x6ec58e,0x6ec5a6,0x6ec5b6,0x6ec5c0,0x6ec5d1,0x6ec5dd,0x6ec5e9,0x6ec602,0x6ec624,0x6ec632};
 for(unsigned i=0;i<sizeof(context_sites)/sizeof(*context_sites);i++){uint32_t a;memcpy(&a,image+context_sites[i]-0x400000+2,4);if(a<0x967000||a>0x96e000)die("context constant");a=(uint32_t)image+a-0x400000;memcpy(image+context_sites[i]-0x400000+2,&a,4);}
 for(int side=0;side<2;side++){v=(uint32_t)(match+0x930f+side*0x18e3);memcpy(match+0x8ebc+side*4,&v,4);}
 unsigned char competition[128]={0};int16_t comp=13;memcpy(competition+0x69,&comp,2);v=(uint32_t)competition;memcpy(record+0x14,&v,4);
 image[0x2ec647]=0xc3;
 image[0x2ec0f7]=0xc3;image[0x2ec34a]=0xc3;image[0x2ec3f0]=0xc3;FlushInstructionCache(GetCurrentProcess(),image,0x700000);
 Link helper=(Link)(image+0x13ce90);
 const unsigned short modes[]={0x007f,0x027f,0x037f};
 const float floats[]={0,0.0000152587890625f,-0.0000152587890625f,0.125f,5.5f,20,65536,-65536};
 const int16_t bases[]={-32768,-1,0,29,30,31,150,32767};
 FILE *out=fopen(argv[2],"wb");if(!out)die("open");
 for(int mode=0;mode<3;mode++)for(int profile=0;profile<16;profile++)for(int path=0;path<8;path++)if(path!=6)for(int raw=0;raw<16;raw++)for(int age=-128;age<=127;age++) {
  int modern=path==0;uint32_t id=modern?16:profile;memcpy(staff,&id,4);
  int32_t first=path==3?-1:0,second=path==4?-1:1;memcpy(db+profile*79,&first,4);memcpy(db+profile*79+4,&second,4);db[profile*79+10]=(unsigned char)(profile*17);
  id=path==7?90:42;memcpy(club,&id,4);v=path==6?0:(uint32_t)club;memcpy(record+0x1c,&v,4);memcpy(record+0x20,&v,4);
  id=(path==2||path==4||path==5)?7:42;memcpy(links+4,&id,4);id=path==5?8:42;memcpy(links+84,&id,4);links[79]=(unsigned char)(raw*17);links[159]=(unsigned char)(255-raw*17);
  object[0x27]=profile%2;
  int16_t reputation=bases[profile%8],club_rep=(int16_t)(profile*4703-32768);memcpy(player+0xd,&reputation,2);memcpy(club+0x80,&club_rep,2);
  player[0x2f]=(unsigned char)(raw*17);staff[0x22]=(unsigned char)(profile*17);
  links[0x44]=(unsigned char)(profile*23);links[0x94]=(unsigned char)(255-profile*13);
  int16_t today_day=profile*31,birth_day=profile*17;uint16_t today_year=2001+profile%3,birth_year=1995+profile%8;
  memcpy(image+0x6e2c90,&today_day,2);memcpy(image+0x6e2c92,&today_year,2);memcpy(staff+0x3e,&birth_day,2);memcpy(staff+0x40,&birth_year,2);
  int8_t result=evaluate(source,object,modes[mode]);
  staff[0x18]=(unsigned char)age;staff[0x59]=(unsigned char)(profile*17);
  const signed char qualities[]={-128,-1,0,9,10,11,20,127};staff[0x5b]=(unsigned char)qualities[profile%8];
  int16_t team=(int16_t)(age*257);memcpy(match+0x1ce +(profile%2)*2,&team,2);
  uint32_t initial=fragment_value(image+0x2ec0c7,object,object,(unsigned char)result,0,modes[mode]);
  uint32_t adjusted=fragment_value(image+0x2ec244,object,object,(uint32_t)staff,initial,modes[mode]);
  uint32_t scaled=fragment_value(image+0x2ec3b7,object,object,0,adjusted,modes[mode]);
  object[0x19]=profile%11;uint16_t mask=profile%2?1:0;memcpy(match+0x930f+(profile%2)*0x18e3+(profile%11)*2,&mask,2);
  match[0x1ad+profile%2]=(unsigned char)(profile*17);record[0x3a]=profile%2?8:6;
  uint32_t ctx=context_value(image+0x2ec4cd,object,object,0,scaled,modes[mode]);
  if(fwrite(&result,1,1,out)!=1 || fwrite(&initial,4,1,out)!=1 || fwrite(&adjusted,4,1,out)!=1 || fwrite(&scaled,4,1,out)!=1 || fwrite(&ctx,4,1,out)!=1)die("write");
 }
 if(fclose(out))die("close");free(match);VirtualFree(image,0,MEM_RELEASE);fprintf(stderr,"completed refresh earlier\n");return 0;
}
