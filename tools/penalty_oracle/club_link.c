#define main scaling_main
#include "main.c"
#undef main
#include "club_alias_fixture.h"
typedef void *(__attribute__((thiscall)) *Lookup)(void *,void *,void *);
typedef int8_t (__cdecl *Adjustment)(void *,void *);
int main(int argc,char **argv){
 if(argc!=3)die("usage");unsigned char *image=map_image(argv[1]);unsigned char clubs[132*581]={0},club[0x250]={0},staff[128]={0},db[16*79]={0},links[160]={0},manager[4]={0};uint32_t country=11,v;
 ca_setup(image,clubs);
 const uint32_t refs[]={0x4cf610,0x4cf625,0x53ce9a,0x53cea3,0x53ceb6,0x53cec5};for(int i=0;i<6;i++){uint32_t a;memcpy(&a,image+refs[i]-0x400000,4);a=(uint32_t)image+a-0x400000;memcpy(image+refs[i]-0x400000,&a,4);}
 v=16;memcpy(image+0x6e2364,&v,4);v=100;memcpy(image+0x6e235c,&v,4);v=5;memcpy(image+0x6e2350,&v,4);v=(uint32_t)db;memcpy(image+0x6e2d0c,&v,4);v=(uint32_t)links;memcpy(manager,&v,4);v=(uint32_t)manager;memcpy(image+0x6e1050,&v,4);
 for(int i=0;i<132;i++)memcpy(clubs+i*581,&i,4);
 const int ids[]={3,89,90,95},staffids[]={0,15,16,127};Lookup lookup=(Lookup)(image+0xcf5f0);Adjustment adjust=(Adjustment)(image+0x13ce90);FlushInstructionCache(GetCurrentProcess(),image,0x700000);
 FILE *out=fopen(argv[2],"wb");if(!out)die("open");
 for(int path=0;path<16;path++)for(int profile=0;profile<4;profile++)for(int si=0;si<4;si++)for(int raw=0;raw<256;raw++){
  int id=ids[profile];memcpy(club,&id,4);memcpy(staff,staffids+si,4);int first=path==9?-1:0,second=path==10?-1:path==11?-2:path==15?99:1;for(int i=0;i<16;i++){memcpy(db+i*79,&first,4);memcpy(db+i*79+4,&second,4);}
  int a=4,b=4;if(path==0||path==4||path==15)a=id;if(path==1||path==4)b=id;if(path==2||path==6||path==7||path==8||path==10||path==11||(path>=12&&path<=14))a=2;if(path==3)b=2;memcpy(links+4,&a,4);memcpy(links+84,&b,4);links[79]=raw;links[159]=255-raw;
  ca_configure(image,path==6?id:path==7?0xffffffffu:path==8?0xfffffffeu:2,path==6?2:id);
  country=path==12?44:11;v=path==14?0:(uint32_t)&country;memcpy(club+0x53,&v,4);unsigned char flag=path==13?0:1+(raw%3)*127;club[0x244]=flag;
  void *s=raw/64==0?NULL:staff,*c=raw/64==1?NULL:club;void *result=lookup(manager,s,c);int32_t selected=result?((unsigned char *)result-links)/80:-1;uint32_t after_lookup=club[0x244];
  club[0x244]=flag;int32_t adjustment=adjust(staff,c);uint32_t output[]={(uint32_t)selected,after_lookup,(uint32_t)adjustment,club[0x244]};if(fwrite(output,4,4,out)!=4)die("write");
 }
 if(fclose(out))die("close");VirtualFree(image,0,MEM_RELEASE);fprintf(stderr,"completed club link\n");return 0;
}
