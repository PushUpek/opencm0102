/* Actual0048F150 +007E6F20 +005C6710, bounded to NULL standings. */
#define main unused_penalty_main
#include "main.c"
#undef main
static unsigned char*image;
static void*va(uint32_t a){return image+a-0x400000;}
static uint32_t rd(const void*p){uint32_t v;memcpy(&v,p,4);return v;}
static void wr(void*p,uint32_t v){memcpy(p,&v,4);}
#pragma pack(push,1)
typedef struct{uint32_t v[8];unsigned char league[181],children[2][181],members[2][118];uint32_t result;} Row;
#pragma pack(pop)
#ifndef COACH_LEAGUE_NO_MAIN
int main(int argc,char**argv){
 if(argc!=3||sizeof(Row)!=815)die("league usage/layout");image=map_image(argv[1]);
 const uint32_t relocs[][2]={
#include "coach_league_relocations.inc"
 };for(unsigned j=0;j<sizeof(relocs)/sizeof(*relocs);j++){if(rd(va(relocs[j][0]))!=relocs[j][1])die("league fingerprint");wr(va(relocs[j][0]),(uint32_t)va(relocs[j][1]));}
 uint32_t special[]={0x9cf794,0x9cf684,0x9cf798,0x9cf6b0,0x9cf5d8,0x9cf548};for(unsigned j=0;j<6;j++)wr(va(special[j]),10+j);
 FILE*f=fopen(argv[2],"wb");uint32_t header[]={0x31474c43,32768,815};if(!f||fwrite(header,4,3,f)!=3)die("league header");
 for(unsigned j=0;j<32768;j++){
  Row r;memset(&r,0,sizeof(r));uint32_t competition[1]={j%16==0?373:j%16==1?374:j%40},secondary[2]={0,0};
  uint32_t v[]={j%17!=0,j%19!=0,1,competition[0],500,j%23==0,0x20002000,j};memcpy(r.v,v,sizeof(v));
  r.league[0x30]=(unsigned char)((j/2)%4-2);r.league[0x44]=j%7==0?0:255;wr(r.league+4,0x20000100);wr(r.league+0xc,0x20000200);
  for(unsigned child=0;child<2;child++){
   unsigned char*c=r.children[child];c[0x43]=(unsigned char)(1+(j+child)%3);int16_t count=(int16_t)((j/13+child)%4-1);memcpy(c+0x3e,&count,2);wr(c+0xa7,j%11==0?0:0x20000300+child*0x100);wr(c+0xb1,j%11==0?0:0x20000300+child*0x100);
   unsigned stride=c[0x43]==1?6:59;
   for(unsigned k=0;k<2;k++){unsigned char*m=r.members[child]+k*stride;wr(m,j%3==k?0x20002000:0x20002004);m[0x37<stride?0x37:4]=(unsigned char)((j/3)%12-2);if(stride==59){m[0x39]=(unsigned char)(j%3);m[0x3a]=(unsigned char)((j/3)%3);}}
  }
  /* Also exercise the -1 iteration's main-league membership lists. */
  if(j%5==0){r.league[0x43]=r.children[0][0x43];memcpy(r.league+0x3e,r.children[0]+0x3e,2);wr(r.league+0xa7,rd(r.children[0]+0xa7));wr(r.league+0xb1,rd(r.children[0]+0xb1));}
  unsigned char league[181],children[2][181];void*pointers[2]={children[0],children[1]};memcpy(league,r.league,181);memcpy(children,r.children,sizeof(children));wr(league+4,(uint32_t)competition);wr(league+0xc,(uint32_t)pointers);wr(league+0xa7,rd(r.league+0xa7)?(uint32_t)r.members[0]:0);wr(league+0xb1,rd(r.league+0xb1)?(uint32_t)r.members[0]:0);
  for(unsigned k=0;k<2;k++){wr(children[k]+0xa7,rd(r.children[k]+0xa7)?(uint32_t)r.members[k]:0);wr(children[k]+0xb1,rd(r.children[k]+0xb1)?(uint32_t)r.members[k]:0);}
  secondary[1]=r.v[5]?(uint32_t)competition:0;wr(va(0xb74434),r.v[0]);wr(va(0xae2c74),r.v[1]?(uint32_t)secondary:0);wr(va(0xae2378),r.v[4]);
  typedef unsigned(__attribute__((thiscall))*Eligible)(void*,void*);
  r.result=((Eligible)va(0x48f150))(league,(void*)(uintptr_t)r.v[6]);
  if(fwrite(&r,sizeof(r),1,f)!=1)die("league row");
 }
 if(fclose(f))die("league close");return 0;
}
#endif
