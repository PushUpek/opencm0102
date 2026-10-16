/* Complete 006CB780 and standalone 006FA1E0 / 006F4650; original closure. */
#define main unused_penalty_main
#include "main.c"
#undef main
#pragma pack(push,1)
typedef struct {int8_t slot;uint8_t side;int8_t x,y;uint8_t has_match;} GoalPlayer;
typedef struct {GoalPlayer players[40];uint16_t tactics[2][11];uint8_t subject;int8_t blocked;int16_t current,target;uint32_t precision,distance;uint8_t facing,result,threshold_called;uint32_t threshold;} GoalRow;
#pragma pack(pop)
__attribute__((used)) static volatile uint32_t observed_goal_threshold;
__attribute__((used)) static volatile unsigned char observed_goal_called;
__attribute__((naked)) static void observe_goal_threshold(void){__asm__ volatile(".intel_syntax noprefix\n push eax\n mov eax,[esp+0x1c]\n mov [_observed_goal_threshold],eax\n pop eax\n mov byte ptr [_observed_goal_called],1\n mov al,[edi+0x27]\n xor ecx,ecx\n ret\n .att_syntax prefix");}
static void put32(unsigned char *p,uint32_t v){memcpy(p,&v,4);}
static uint32_t seed;
static uint32_t next_value(void){seed=seed*1664525u+1013904223u;return seed;}
static void rebase(unsigned char *image,uint32_t start,uint32_t end,uint32_t old,unsigned expected){unsigned count=0;for(uint32_t p=start;p+4<=end;p++){uint32_t v;memcpy(&v,image+p-0x400000,4);if(v==old){put32(image+p-0x400000,(uint32_t)(image+old-0x400000));count++;p+=3;}}if(count!=expected)die("relocation count");}
int main(int argc,char **argv){
 if(argc!=3||sizeof(GoalRow)!=265)die("usage/layout");unsigned char *image=map_image(argv[1]);
 rebase(image,0x6fa1e0,0x6fa242,0xa15e44,2);rebase(image,0x6f09b0,0x6f09f0,0xa15e44,1);rebase(image,0x6f9f90,0x6fa137,0xb67c30,1);rebase(image,0x6cb780,0x6cb90b,0x968968,1);rebase(image,0x6cb780,0x6cb90b,0x967890,1);
 if(memcmp(image+0x2cb7fa,"\x8a\x47\x27\x33\xc9",5))die("observer fingerprint");image[0x2cb7fa]=0xe8;put32(image+0x2cb7fb,(uint32_t)observe_goal_threshold-(uint32_t)(image+0x2cb7ff));FlushInstructionCache(GetCurrentProcess(),image,0x400000);
 typedef float (__attribute__((thiscall)) *DistanceFn)(void *);typedef unsigned char (__attribute__((thiscall)) *FacingFn)(void *);typedef unsigned char (__attribute__((thiscall)) *GoalFn)(void *,void *);
 DistanceFn distance=(DistanceFn)(image+0x2fa1e0);FacingFn facing=(FacingFn)(image+0x2f4650);GoalFn goal=(GoalFn)(image+0x2cb780);
 unsigned char *match=calloc(1,65536),*saved=malloc(65536);if(!match||!saved)die("memory");uint32_t before_rng[3],after_rng[3];memcpy(before_rng,image+0x6d6c30,4);memcpy(before_rng+1,image+0x9e1f60,4);memcpy(before_rng+2,image+0x9e1f5c,4);
 unsigned short old,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(old));FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x314c4f47,98304,265};fwrite(header,4,3,out);unsigned results[3]={0},thresholds=0;
 for(int pc=0;pc<3;pc++){
  seed=0x6cb780;
  for(unsigned n=0;n<32768;n++){
   memset(match,0,65536);GoalRow row={0};unsigned side=n%2,pattern=(n/216)%16;row.subject=side*20;row.precision=pc==0?24:pc==1?53:64;
   for(int i=0;i<40;i++){row.players[i].slot=-1;row.players[i].side=i/20;row.players[i].x=next_value()%9;row.players[i].y=next_value()%12;row.players[i].has_match=1;}
   for(int s=0;s<2;s++)for(int k=0;k<11;k++)row.tactics[s][k]=(uint16_t[]){0,1,2,3,256,257,65535}[next_value()%7];
   GoalPlayer *subject=row.players+row.subject;subject->x=(n/2)%9;subject->y=(n/18)%12;subject->slot=(int8_t[]){-1,0,1,-1,-1,-1,-1,-1,11,127,-128,2,-1,0,1,-1}[pattern];row.tactics[side][0]=0;row.tactics[side][1]=1;
   unsigned opponent=(1-side)*20,own=side*20+19;int goal_y=side?0:11;
   if(pattern==3 || pattern==4 || pattern==5 || pattern==6 || pattern==7 || pattern==9){GoalPlayer *p=row.players+opponent;p->slot=pattern==7?11:pattern==9?2:0;p->x=4;p->y=goal_y;row.tactics[1-side][0]=pattern==4?1:pattern==5?257:pattern==6?1:0;if(pattern==6)p->has_match=0;if(pattern==9)p->side=side;}
   if(pattern==8 || pattern==10 || pattern==11){GoalPlayer *p=row.players+own;p->slot=pattern==10?127:0;p->x=4;p->y=goal_y;row.tactics[side][0]=pattern==11?1:0;}
   if(pattern>=12)row.blocked=(int8_t[]){1,-1,-128,127}[pattern-12];
   row.target=next_value()%360;const int deltas[]={0,1,74,75,76,179,180,181,359,-32768,32767};row.current=(int16_t)(row.target+deltas[(n/2)%11]);
   for(int i=0;i<40;i++){unsigned char *p=match+0x4796+i*446;GoalPlayer *v=row.players+i;p[0x19]=v->slot;p[0x27]=v->side;p[0x102]=v->x;p[0x103]=v->y;put32(p+0x19e,v->has_match?(uint32_t)match:0);}
   put32(match+0x8ebc,(uint32_t)row.tactics[0]);put32(match+0x8ec0,(uint32_t)row.tactics[1]);unsigned char *p=match+0x4796+row.subject*446;memcpy(p+0x19a,&row.current,2);match[0x8eae]=side;match[0x215e + (subject->y+subject->x*12)*90+0x58+(side==0)]=row.blocked;
   int table_index=goal_y-subject->y+(4-subject->x)*24;memcpy(image+0x767c30+table_index*2,&row.target,2);memcpy(saved,match,65536);uint16_t saved_tactics[2][11];memcpy(saved_tactics,row.tactics,44);observed_goal_called=0;observed_goal_threshold=0;
   unsigned short sw_before,sw_after,cw;__asm__ volatile("fldcw %0"::"m"(modes[pc]));__asm__ volatile("fnstsw %0":"=m"(sw_before));float d=distance(p);memcpy(&row.distance,&d,4);row.facing=facing(p);row.result=goal(match,p);__asm__ volatile("fnstsw %0\n fnstcw %1":"=m"(sw_after),"=m"(cw));if(cw!=modes[pc]||((sw_before^sw_after)&0x3800))die("x87 control");
   if(row.result>2 || memcmp(match,saved,65536)||memcmp(saved_tactics,row.tactics,44))die("unexpected result/write");row.threshold_called=observed_goal_called;row.threshold=observed_goal_threshold;results[row.result]++;thresholds+=row.threshold_called;fwrite(&row,sizeof(row),1,out);
  }
 }
 memcpy(after_rng,image+0x6d6c30,4);memcpy(after_rng+1,image+0x9e1f60,4);memcpy(after_rng+2,image+0x9e1f5c,4);if(memcmp(before_rng,after_rng,12))die("RNG changed");__asm__ volatile("fldcw %0"::"m"(old));if(ferror(out)||fclose(out))die("close");fprintf(stderr,"goal cases=98304 results=%u,%u,%u thresholds=%u\n",results[0],results[1],results[2],thresholds);return 0;
}
