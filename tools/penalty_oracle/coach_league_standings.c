/* Original0048F150 calling actual004A4850 on sorted/cache-NULL raw rows. */
#define COACH_LEAGUE_NO_MAIN
#include "coach_league_eligibility.c"
#pragma pack(push,1)
typedef struct { Row base; unsigned char stats[0x56a],entries[8][0x76]; uint32_t club_id; } StandingRow;
#pragma pack(pop)
int main(int argc,char**argv){
 if(argc!=3||sizeof(StandingRow)!=3149)die("league standings layout");image=map_image(argv[1]);
 const uint32_t relocs[][2]={
#include "coach_league_relocations.inc"
#include "domestic_lookup_relocations.inc"
 };for(unsigned j=0;j<sizeof(relocs)/sizeof(*relocs);j++){if(rd(va(relocs[j][0]))!=relocs[j][1])die("standings operand");wr(va(relocs[j][0]),(uint32_t)va(relocs[j][1]));}
 uint32_t special[]={0x9cf794,0x9cf684,0x9cf798,0x9cf6b0,0x9cf5d8,0x9cf548};for(unsigned j=0;j<6;j++)wr(va(special[j]),10+j);
 FILE*f=fopen(argv[2],"wb");uint32_t header[]={0x32474c43,32768,sizeof(StandingRow)};if(!f||fwrite(header,4,3,f)!=3)die("standings header");
 for(unsigned j=0;j<32768;j++){
  StandingRow row={0};Row*r=&row.base;uint32_t competition=j%16==0?373:j%16==1?374:j%40,secondary[2]={0,0};
  uint32_t v[]={j%17!=0,j%19!=0,1,competition,500,j%23==0,0x20002000,j};memcpy(r->v,v,sizeof(v));
  r->league[0x30]=(unsigned char)((j/2)%4-2);r->league[0x44]=j%7==0?0:255;wr(r->league+4,0x20000100);wr(r->league+8,0x20001000);wr(r->league+0xc,0x20000200);
  for(unsigned child=0;child<2;child++){
   unsigned char*c=r->children[child];c[0x43]=(unsigned char)(1+(j+child)%3);int16_t count=(int16_t)((j/13+child)%4-1);memcpy(c+0x3e,&count,2);wr(c+0xa7,j%11==0?0:0x20000300+child*0x100);wr(c+0xb1,j%11==0?0:0x20000300+child*0x100);
   unsigned stride=c[0x43]==1?6:59;
   for(unsigned k=0;k<2;k++){unsigned char*m=r->members[child]+k*stride;wr(m,j%3==k?0x20002000:0x20002004);m[0x37<stride?0x37:4]=(unsigned char)((j/3)%12-2);if(stride==59){m[0x39]=(unsigned char)(j%3);m[0x3a]=(unsigned char)((j/3)%3);}}
  }
  if(j%5==0){r->league[0x43]=r->children[0][0x43];memcpy(r->league+0x3e,r->children[0]+0x3e,2);wr(r->league+0xa7,rd(r->children[0]+0xa7));wr(r->league+0xb1,rd(r->children[0]+0xb1));}
  unsigned count=j%9;wr(row.stats+0xc,0x20001100);wr(row.stats+0x14,count);row.stats[0x18]=255;
  for(unsigned k=0;k<count;k++){wr(row.entries[k],(uint32_t)(int32_t)((int)k*37-150));row.entries[k][0x74]=(j/9+k)%4;row.entries[k][0x75]=(j/36+k)%4;}
  row.club_id=count&&j%3?rd(row.entries[(j*13)%count]):100000+j;
  unsigned char league[181],children[2][181],stats[0x56a],entries[8][0x76];void*pointers[2]={children[0],children[1]};memcpy(league,r->league,181);memcpy(children,r->children,sizeof(children));memcpy(stats,row.stats,sizeof(stats));memcpy(entries,row.entries,sizeof(entries));
  wr(stats+0xc,(uint32_t)entries);wr(league+4,(uint32_t)&competition);wr(league+8,(uint32_t)stats);wr(league+0xc,(uint32_t)pointers);wr(league+0xa7,rd(r->league+0xa7)?(uint32_t)r->members[0]:0);wr(league+0xb1,rd(r->league+0xb1)?(uint32_t)r->members[0]:0);
  for(unsigned k=0;k<2;k++){for(unsigned t=0;t<2;t++){unsigned stride=children[k][0x43]==1?6:59;unsigned char*m=r->members[k]+t*stride;if(rd(m)==0x20002000)wr(m,(uint32_t)&row.club_id);}wr(children[k]+0xa7,rd(r->children[k]+0xa7)?(uint32_t)r->members[k]:0);wr(children[k]+0xb1,rd(r->children[k]+0xb1)?(uint32_t)r->members[k]:0);}
  secondary[1]=r->v[5]?(uint32_t)&competition:0;wr(va(0xb74434),r->v[0]);wr(va(0xae2c74),r->v[1]?(uint32_t)secondary:0);wr(va(0xae2378),r->v[4]);
  typedef unsigned(__attribute__((thiscall))*Eligible)(void*,void*);r->result=((Eligible)va(0x48f150))(league,&row.club_id);
  /* Corpus pointers are opaque canonical tokens, never native addresses. */
  for(unsigned k=0;k<2;k++)for(unsigned t=0;t<2;t++){unsigned stride=children[k][0x43]==1?6:59;unsigned char*m=r->members[k]+t*stride;if(rd(m)==(uint32_t)&row.club_id)wr(m,0x20002000);}
  if(memcmp(stats,row.stats,12)||stats[0x18]!=255||memcmp(entries,row.entries,sizeof(entries)))die("standings footprint");
  if(fwrite(&row,sizeof(row),1,f)!=1)die("standings row");
 }
 if(fclose(f))die("standings close");return 0;
}
