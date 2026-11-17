#define main scaling_main
#include "main.c"
#undef main
typedef int8_t (__cdecl *Link)(void *,void *);
typedef int (__cdecl *Source)(void *,void *,void *);
static int16_t evaluate(Source source,void *object,void *club,unsigned short cw) {
 unsigned short before,after,sw0,sw1;__asm__ volatile("fnstcw %0":"=m"(before));__asm__ volatile("fldcw %0"::"m"(cw));
 __asm__ volatile("fnstsw %0":"=m"(sw0));int result=source(NULL,object,club);__asm__ volatile("fnstsw %0":"=m"(sw1));__asm__ volatile("fnstcw %0":"=m"(after));__asm__ volatile("fldcw %0"::"m"(before));if(after!=cw||((sw0^sw1)&0x3800))die("CW/TOP changed");return (int16_t)result;
}

static unsigned char *captain_image;
static LONG CALLBACK captain_fault(EXCEPTION_POINTERS*p){fprintf(stderr,"captain fault original=%08lx access=%08lx\n",(unsigned long)((unsigned char*)p->ExceptionRecord->ExceptionAddress-captain_image+0x400000),(unsigned long)p->ExceptionRecord->ExceptionInformation[1]);ExitProcess(2);return EXCEPTION_CONTINUE_SEARCH;}
int main(int argc,char **argv) {
 if(argc!=3)die("usage: refresh modifier original output");
 unsigned char *image=map_image(argv[1]);captain_image=image;AddVectoredExceptionHandler(1,captain_fault);
 const uint32_t operands[]={0x53ce9a,0x53cea3,0x53ceb6,0x53cec5,0x4cf610,0x4cf625};
 for(unsigned i=0;i<sizeof(operands)/sizeof(*operands);i++){uint32_t a;memcpy(&a,image+operands[i]-0x400000,4);if(a<0xae1000||a>0xae3000)die("global");a=(uint32_t)image+a-0x400000;memcpy(image+operands[i]-0x400000,&a,4);}
 uint32_t v=16;memcpy(image+0x6e2364,&v,4);v=100;memcpy(image+0x6e235c,&v,4);v=5;memcpy(image+0x6e2350,&v,4);
 unsigned char db[16*79]={0},links[160]={0},manager[4],object[512]={0},staff[128]={0},player[128]={0},club[0x250]={0},record[128]={0};
 unsigned char *match=calloc(1,0x10000);if(!match)die("allocate");
 v=(uint32_t)db;memcpy(image+0x6e2d0c,&v,4);v=(uint32_t)links;memcpy(manager,&v,4);v=(uint32_t)manager;memcpy(image+0x6e1050,&v,4);
 v=(uint32_t)staff;memcpy(object+0x69,&v,4);v=(uint32_t)player;memcpy(object+0x6d,&v,4);memcpy(staff+0x61,&v,4);v=(uint32_t)match;memcpy(object+0x19e,&v,4);v=(uint32_t)record;memcpy(match+0x4792,&v,4);
 const uint32_t source_sites[]={0x6e1d6c,0x6e1d72,0x6e1d7c,0x6e1d9f,0x6e1dea,0x6e1df3,0x6e1e0a,0x6e1e16,0x6e1e22,0x6e1e2e,0x6e1e3a,0x6e1e46,0x6e1e52,0x6e1e76,0x6e1e98,0x6e1ea7,0x6e1ead,0x6e1eb3,0x6e1ed8,0x6e1ede,0x6e1eee,0x6e1f0f,0x6e1f26,0x6e1f3d,0x6e1f54,0x6e1f8f,0x6e1fb1,0x6e1fbb};
 for(unsigned i=0;i<sizeof(source_sites)/sizeof(*source_sites);i++){uint32_t a;memcpy(&a,image+source_sites[i]-0x400000+2,4);if(a<0x967000||a>0x96e000)die("source constant");a=(uint32_t)image+a-0x400000;memcpy(image+source_sites[i]-0x400000+2,&a,4);}
 const uint32_t extra[]={0x6e1dc2,0x6e1e87,0x53b97c,0x53b988,0x54cdb4,0x54ce36,0x54ce42,0x54cec4,0x54ced0,0x54cf3d};
 for(unsigned i=0;i<sizeof(extra)/sizeof(*extra);i++){uint32_t a;memcpy(&a,image+extra[i]-0x400000,4);if(a<0xae1000||a>0xae3000)die("source global");a=(uint32_t)image+a-0x400000;memcpy(image+extra[i]-0x400000,&a,4);}
 image[0x6e2418]=1;
 v=(uint32_t)(image+0x2e1fd8);memcpy(image+0x2e1e02,&v,4);
 for(int j=0;j<9;j++){memcpy(&v,image+0x2e1fd8+j*4,4);if(v<0x6e1e06||v>0x6e1e5c)die("source jump");v=(uint32_t)image+v-0x400000;memcpy(image+0x2e1fd8+j*4,&v,4);}
 Source source=(Source)(image+0x2e1cf0);FlushInstructionCache(GetCurrentProcess(),image,0x700000);
 Link helper=(Link)(image+0x13ce90);
 const unsigned short modes[]={0x007f,0x027f,0x037f};
 const float floats[]={0,0.0000152587890625f,-0.0000152587890625f,0.125f,5.5f,20,65536,-65536};
 const int16_t bases[]={-32768,-1,0,29,30,31,150,32767};
 FILE *out=fopen(argv[2],"wb");if(!out)die("open");
 for(int mode=0;mode<3;mode++)for(int profile=0;profile<16;profile++)for(int path=0;path<8;path++)if(path!=6)for(int raw=0;raw<256;raw++) {
  int modern=path==0;uint32_t id=modern?16:profile;memcpy(staff,&id,4);
  int32_t first=path==3?-1:0,second=path==4?-1:1;memcpy(db+profile*79,&first,4);memcpy(db+profile*79+4,&second,4);db[profile*79+10]=(unsigned char)(profile*17);
  id=path==7?90:42;memcpy(club,&id,4);v=path==6?0:(uint32_t)club;memcpy(record+0x1c,&v,4);memcpy(record+0x20,&v,4);
  id=(path==2||path==4||path==5)?7:42;memcpy(links+4,&id,4);id=path==5?8:42;memcpy(links+84,&id,4);links[79]=(unsigned char)raw;links[159]=(unsigned char)(255-raw);
  object[0x27]=profile%2;
  int16_t reputation=bases[profile%8],club_rep=(int16_t)(profile*4703-32768);memcpy(player+0xd,&reputation,2);memcpy(club+0x80,&club_rep,2);
  player[0x2f]=(unsigned char)raw;staff[0x18]=(unsigned char)(profile+14);staff[0x59]=(unsigned char)(raw-100);staff[0x5b]=(unsigned char)(profile-4);staff[0x22]=(unsigned char)(profile*17);
  links[0x44]=(unsigned char)(profile*23);links[0x94]=(unsigned char)(255-profile*13);
  int16_t today_day=profile*31,birth_day=profile*17;uint16_t today_year=2001+profile%3,birth_year=1995+profile%8;
  memcpy(image+0x6e2c90,&today_day,2);memcpy(image+0x6e2c92,&today_year,2);memcpy(staff+0x3e,&birth_day,2);memcpy(staff+0x40,&birth_year,2);
  int8_t h=helper(staff,club);int16_t result=evaluate(source,object,club,modes[mode]);
  if(fwrite(&result,2,1,out)!=1 || fwrite(&h,1,1,out)!=1)die("write");
 }
 if(fclose(out))die("close");free(match);VirtualFree(image,0,MEM_RELEASE);fprintf(stderr,"completed captain score\n");return 0;
}
