/* Whole original006E2F20, bounded domestic policy; no helper outputs replaced. */
#define main unused_penalty_main
#include "main.c"
#undef main
static unsigned char*image;
static void*va(uint32_t a){return image+a-0x400000;}
static uint32_t rd(const void*p){uint32_t v;memcpy(&v,p,4);return v;}
static void wr(void*p,uint32_t v){memcpy(p,&v,4);}
static void w16(void*p,uint16_t v){memcpy(p,&v,2);}
static LONG CALLBACK fault(EXCEPTION_POINTERS*p){fprintf(stderr,"coach fault original=%08lx access=%08lx\n",(unsigned long)((unsigned char*)p->ExceptionRecord->ExceptionAddress-image+0x400000),(unsigned long)p->ExceptionRecord->ExceptionInformation[1]);ExitProcess(2);return EXCEPTION_CONTINUE_SEARCH;}
static void __cdecl unexpected_rng(void){die("unexpected RNG in domestic rating");}
#pragma pack(push,1)
typedef struct{uint32_t v[32];unsigned char info[70],recovery[31],injury[48],history[64];int32_t value;unsigned char after[31],scratch[8],coach[110],manager[34],link[80],season_row[14],season_flags[8];unsigned char nation_class,nation76;int32_t cache;}Row;
#pragma pack(pop)
int main(int argc,char**argv){
 if(argc!=3||sizeof(Row)!=636)die("domestic usage/layout");image=map_image(argv[1]);AddVectoredExceptionHandler(1,fault);
 const uint32_t relocs[][2]={
#include "coach_domestic_relocations.inc"
#include "recovery_relocations.inc"
 };for(unsigned j=0;j<sizeof(relocs)/sizeof(*relocs);j++){uint32_t old=rd(va(relocs[j][0])),value=(uint32_t)va(relocs[j][1]);if(old==relocs[j][1])wr(va(relocs[j][0]),value);else if(old!=value)die("domestic operand fingerprint");}
 for(unsigned j=0;j<22;j++){uint32_t old=rd(va(0x7c254c+j*4));if(old<0x7c21ad||old>0x7c253c)die("history table fingerprint");wr(va(0x7c254c+j*4),(uint32_t)va(old));}
 for(unsigned j=0;j<6;j++){uint32_t old=rd(va(0x7c3a28+j*4));if(old!=0x7c3987+(j==0?0:j*5-1))die("history kind table");wr(va(0x7c3a28+j*4),(uint32_t)va(old));}
 *(unsigned char*)va(0x90cfc0)=0xe9;wr(va(0x90cfc1),(uint32_t)unexpected_rng-(uint32_t)va(0x90cfc5));
 const uint32_t constants[]={0x544431,0x544437,0x544441,0x54444b,0x544451,0x544457,0x544466,0x544473,0x544482,0x54448c};
 for(unsigned k=0;k<10;k++){uint32_t old=rd(va(constants[k]+2));if(old<0x960000||old>=0xa00000)die("manager constant");wr(va(constants[k]+2),(uint32_t)va(old));}
 typedef int32_t(__cdecl*Score)(void*,void*,void*,uint32_t,uint32_t,void*,void*,void*,int,uint64_t,uint32_t,uint32_t,uint32_t,void*);
 static unsigned char season[0x942],season_flags[41*8],season_row[14];
 static unsigned char staff[110],live[446],match[65536],clubs[2][581],nation[290],team[208],database[41*79],links[80],recovery[41*31],indices[32*39],history_manager[52];uint32_t link_manager=(uint32_t)links,recovery_manager[3];
 wr(va(0xde1f54),(uint32_t)season);wr(season+0x86e,(uint32_t)season_flags);wr(va(0x8c7270),(uint32_t)va(0xae2364));
 wr(va(0x8c72a8),(uint32_t)va(0x8e55c0));
 wr(va(0x4cf5af),(uint32_t)va(0xae2364));wr(va(0x4cf5c5),(uint32_t)va(0xae2d0c));
 wr(season+0x93a,(uint32_t)season_row);wr(season+0x93e,1);nation[0x76]=14;nation[0x7f]=2;
 for(unsigned k=0;k<7;k++){uint32_t old=rd(va(0x6e6300+k*4));if(old<0x6e5c26||old>0x6e5dab)die("season switch fingerprint");wr(va(0x6e6300+k*4),(uint32_t)va(old));}
 wr(va(0xae1050),(uint32_t)&link_manager);wr(va(0xae2d0c),(uint32_t)database);wr(va(0xae23b4),(uint32_t)clubs);wr(va(0xb74350),(uint32_t)history_manager);wr(va(0xb63d28),(uint32_t)recovery_manager);
 wr(clubs[0],0);wr(clubs[1],1);wr(clubs[0]+0x53,(uint32_t)nation);nation[0x11c]=1;
 wr(live+0x19e,(uint32_t)match);wr(history_manager+0x30,(uint32_t)indices);
 unsigned char current[8]={200,0,0xd1,7,1,0,0,0},scratch[8]={0x57,0x13,0x68,0x24,0x11,0x77,0xaa,0x55};
 unsigned short saved;__asm__ volatile("fnstcw %0":"=m"(saved));FILE*f=fopen(argv[2],"wb");uint32_t header[]={0x31444343,49152,636},rng=0x6e2f20;if(!f||fwrite(header,4,3,f)!=3)die("domestic header");
 for(unsigned pc=0;pc<3;pc++)for(unsigned j=0;j<16384;j++){
  Row r;memset(&r,0,sizeof(r));float e=(float)(1000+j*97%10001),reserve=(float)(j*31%2001)-1000;uint32_t eb,rb;memcpy(&eb,&e,4);memcpy(&rb,&reserve,4);
  uint32_t v[]={pc,j&1?0x9a1cb:0x9a0cb,j%31!=0,j%37!=0,j%11!=0,j*733,j%13==0?40:2,32,17+j%30,j%3,j%5!=0,eb,rb,(unsigned char)((j/17)%14-2),j%20,(unsigned char)(j*37),(uint16_t)(j*31%14001-2000),j%1101,j%3==0?495:j%3==1?990:0,j&8191,(j/8192)?((j*733+17)&8191):0,j%4==0?1u<<((j/4)%32):j%4==1?0:j*0x9e3779b9u,j*733,(j/17)%8,j*113,j%7==0,j%4,j%11!=0,j%13!=0,j%32,32,j%5==0};memcpy(r.v,v,sizeof(v));
  for(unsigned k=0;k<70;k++){rng=rng*1664525+1013904223;r.info[k]=(unsigned char)((rng>>16)%21);}wr(r.info,v[29]);w16(r.info+5,(uint16_t)(50+j%151));w16(r.info+7,(uint16_t)(70+j/7%131));w16(r.info+9,(uint16_t)(j*113%11001));w16(r.info+11,(uint16_t)(j*97%11001));w16(r.info+13,(uint16_t)(j*73%11001));
  memcpy(r.recovery,current,8);w16(r.recovery+8,(uint16_t)(3000+j*73%7001));w16(r.recovery+10,(uint16_t)(5000+j*31%5001));w16(r.recovery+12,(uint16_t)(j*59%7001-3000));wr(r.recovery+14,v[31]?0:0xffffffff);
  memcpy(r.injury+0x20,current,8);w16(r.injury+0x20,197);w16(r.injury+0x28,(uint16_t)(j%21-3));w16(r.injury+0x2a,(uint16_t)(j%7));
  for(unsigned k=0;k<64;k++){rng=rng*1664525+1013904223;r.history[k]=(unsigned char)(rng>>16);}r.history[0]=j%21;r.history[32]=j/3%21;w16(r.history+14,(uint16_t)(j*97%32768));w16(r.history+46,(uint16_t)(j*113%32768));
  memset(staff,0,sizeof(staff));wr(staff,v[6]);staff[0x18]=(unsigned char)v[8];wr(staff+0x61,(uint32_t)r.info);wr(staff+0x39,(uint32_t)clubs[v[9]?1:0]);wr(clubs[1]+0x53,v[9]==1?(uint32_t)nation:(uint32_t)staff);
  live[0]=(unsigned char)v[14];live[0x19]=(unsigned char)v[13];live[0x1f]=(unsigned char)v[15];w16(live+0x35,(uint16_t)v[16]);wr(live+0x4d,v[11]);wr(live+0x59,v[12]);w16(match+0x8ed0,(uint16_t)v[17]);w16(match+0x8ed4,(uint16_t)v[18]);
  memset(team,0,sizeof(team));if(v[25])wr(team+0x3b,(uint32_t)staff);if(v[26])wr(team+6+(v[26]-1)*4,(uint32_t)staff);
  memset(links,0,sizeof(links));links[0x44]=(unsigned char)(j*17);wr(links+0x45,j%4==0?0:j%4==1?0x2808:j%4==2?0x20:0xffffffff);links[0x4f]=(unsigned char)((j/4%16)<<4);links[0x3e]=(unsigned char)(j*7);links[0x3f]=(unsigned char)(j*11);
  memset(database,0xff,sizeof(database));if(v[10]){wr(database+v[6]*79,0);wr(links+4,0);}wr(va(0xae2364),v[7]);wr(va(0xdd7120),v[5]);
  memset(indices,0xff,sizeof(indices));if(v[27])wr(indices+v[29]*39,0);if(v[28])wr(indices+v[29]*39+20,1);wr(history_manager+4,(uint32_t)r.history);wr(va(0xae236c),v[30]);
  memcpy(recovery+v[6]*31,r.recovery,31);recovery_manager[0]=(uint32_t)recovery;recovery_manager[1]=(uint32_t)r.injury;recovery_manager[2]=0;memcpy(va(0xae2c90),current,8);memcpy(va(0xae2428),scratch,8);*(unsigned char*)va(0xae249d)=1;*(unsigned char*)va(0xb63d10)=7;
  v[9]=0;r.v[9]=0;wr(staff+0x39,(uint32_t)clubs);
  for(unsigned k=0;k<34;k++)r.manager[k]=(unsigned char)((j*13+k*7)%21);
  w16(r.manager+4,(uint16_t)(j*67%20001-10000));
  wr(r.coach,3+j%13);wr(r.coach+0x39,(uint32_t)clubs);wr(r.coach+0x69,j%5?(uint32_t)r.manager:0);
  wr(clubs[0]+0xcf,(uint32_t)r.coach);wr(team+0x1b,(uint32_t)r.coach);wr(team+0x1f,j%5?(uint32_t)r.manager:0);
  memset(season_flags,0,sizeof(season_flags));season_flags[v[6]*8]=0x20;memset(season_row,0,14);wr(season_row,v[6]);wr(staff+0x1a,(uint32_t)nation);wr(va(0xae1080),0xfefefefe);
  unsigned short cw=(unsigned short)(0x7f+(pc==0?0:pc==1?0x200:0x300)),after,sw0,sw1;__asm__ volatile("fnclex;fldcw %1;fnstsw %0":"=m"(sw0):"m"(cw));
  r.value=((Score)va(0x6e2f20))(v[2]?staff:NULL,v[3]?r.info:NULL,v[4]?live:NULL,v[19],v[1],clubs,team,NULL,-1,(uint64_t)v[21]|(uint64_t)v[22]<<32,v[23],v[24],v[20],NULL);
  __asm__ volatile("fnstcw %0;fnstsw %1":"=m"(after),"=m"(sw1));if(after!=cw||((sw0^sw1)&0x3800))die("domestic CW/TOP");memcpy(r.after,recovery+v[6]*31,31);memcpy(r.scratch,va(0xae2428),8);wr(r.coach+0x39,0x3000);wr(r.coach+0x69,j%5?0x8000:0);memcpy(r.link,links,80);memcpy(r.season_row,season_row,14);memcpy(r.season_flags,season_flags+v[6]*8,8);r.nation_class=nation[0x7f];r.nation76=nation[0x76];uint32_t cache=rd(va(0xae1080));if(cache==0xfefefefe)r.cache=-2;else if(cache==(uint32_t)links)r.cache=0;else if(cache==0)r.cache=-1;else die("Unexpected cache pointer");if(fwrite(&r,sizeof(r),1,f)!=1)die("domestic row");
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(f))die("domestic close");return 0;
}
