/* Complete original 006CBAD0 / 006BD5B0 closures; no substituted predicates. */
#define main unused_penalty_main
#include "main.c"
#undef main
#pragma pack(push,1)
typedef struct {int8_t slot;uint8_t side;int8_t x,y;uint8_t has_match;} GuardPlayer;
typedef struct {int8_t counts[2][108];GuardPlayer players[40];uint16_t tactics[2][11];uint8_t subject,mode;uint32_t precision;uint8_t neighbor,clear;} GuardRow;
#pragma pack(pop)
static void put32(unsigned char *p,uint32_t v){memcpy(p,&v,4);}
static uint32_t seed=0x6cbad0;
static uint32_t next_value(void){seed=seed*1664525u+1013904223u;return seed;}
int main(int argc,char **argv){
 if(argc!=3||sizeof(GuardRow)!=468)die("usage/layout");unsigned char *image=map_image(argv[1]);
 typedef unsigned char (__attribute__((thiscall)) *NeighborFn)(void *,void *);typedef unsigned char (__attribute__((thiscall)) *ClearFn)(void *,void *,int);
 NeighborFn neighbor=(NeighborFn)(image+0x2cbad0);ClearFn clear=(ClearFn)(image+0x2bd5b0);
 unsigned char *match=calloc(1,65536),*saved=malloc(65536);if(!match||!saved)die("memory");unsigned short old,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(old));
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x31444746,55296,468};fwrite(header,4,3,out);unsigned cases=0,neighbor_true=0,clear_true=0;
 uint32_t rng_before[3],rng_after[3];memcpy(rng_before,image+0x6d6c30,4);memcpy(rng_before+1,image+0x9e1f60,4);memcpy(rng_before+2,image+0x9e1f5c,4);
 for(int side=0;side<2;side++)for(int x=0;x<9;x++)for(int y=0;y<12;y++)for(unsigned mask=0;mask<8;mask++)for(int m=0;m<4;m++)for(int pattern=0;pattern<8;pattern++){
  GuardRow row={0};row.subject=side*20;row.mode=(unsigned char[]){0,1,2,255}[m];int pc=cases%3;row.precision=pc==0?24:pc==1?53:64;memset(match,0,65536);
  for(int i=0;i<40;i++){GuardPlayer *p=row.players+i;p->slot=(i&1)?-128:-1;p->side=i/20;p->x=(int8_t)(next_value()>>24);p->y=(int8_t)(next_value()>>24);p->has_match=1;}
  GuardPlayer *subject=row.players+row.subject;subject->x=x;subject->y=y;
  for(int s=0;s<2;s++)for(int slot=0;slot<11;slot++)row.tactics[s][slot]=(uint16_t[]){0,1,2,3,256,257,65535}[next_value()%7];
  int other=1-side,forward_y=y+(side?-1:1);row.counts[other][y+x*12]=(int8_t[]){0,1,-1,-128}[pattern%4];
  if(forward_y>=0 && forward_y<=11){for(int k=0;k<3;k++){int nx=x+(int[]){1,-1,0}[k];if(nx>=0&&nx<9)row.counts[other][forward_y+nx*12]=(mask&(1u<<k))?(int8_t[]){1,-1,-128,127}[(pattern+m)%4]:0;}}
  // Own-side decoy must never block the opposite-roster scan.
  GuardPlayer *own=row.players+side*20+19;own->slot=0;own->x=x;own->y=forward_y;row.tactics[side][0]=0;
  if(pattern!=0){GuardPlayer *p=row.players+other*20+(mask%2?19:0);p->slot=pattern==7?11:0;p->x=pattern==3?x+1:x;p->y=pattern==2?y:forward_y;row.tactics[other][0]=pattern==4||pattern==6?1:pattern==5?257:0;if(pattern==6)p->has_match=0;if(pattern==5){p->side=side;row.tactics[side][0]=257;}}
  for(int i=0;i<40;i++){unsigned char *p=match+0x4796+i*446;GuardPlayer *v=row.players+i;p[0x19]=v->slot;p[0x27]=v->side;p[0x102]=v->x;p[0x103]=v->y;put32(p+0x19e,v->has_match?(uint32_t)match:0);}
  for(int s=0;s<2;s++)for(int cell=0;cell<108;cell++)match[0x215e + cell*90+0x58+s]=row.counts[s][cell];
  put32(match+0x8ebc,(uint32_t)row.tactics[0]);put32(match+0x8ec0,(uint32_t)row.tactics[1]);memcpy(saved,match,65536);uint16_t saved_tactics[2][11];memcpy(saved_tactics,row.tactics,44);unsigned char *p=match+0x4796+row.subject*446;
  unsigned short before,after,cw;__asm__ volatile("fldcw %0"::"m"(modes[pc]));__asm__ volatile("fnstsw %0":"=m"(before));row.neighbor=neighbor(match,p);row.clear=clear(match,p,row.mode);__asm__ volatile("fnstsw %0\n fnstcw %1":"=m"(after),"=m"(cw));
  if(row.neighbor>1||row.clear>1||memcmp(saved,match,65536)||memcmp(saved_tactics,row.tactics,44))die("state/result");if(cw!=modes[pc]||((before^after)&0x3800))die("x87 control");fwrite(&row,sizeof(row),1,out);cases++;neighbor_true+=row.neighbor;clear_true+=row.clear;
 }
 memcpy(rng_after,image+0x6d6c30,4);memcpy(rng_after+1,image+0x9e1f60,4);memcpy(rng_after+2,image+0x9e1f5c,4);if(memcmp(rng_before,rng_after,12))die("RNG changed");__asm__ volatile("fldcw %0"::"m"(old));if(ferror(out)||fclose(out))die("close");fprintf(stderr,"guards cases=%u neighbor_true=%u clear_true=%u\n",cases,neighbor_true,clear_true);return 0;
}
