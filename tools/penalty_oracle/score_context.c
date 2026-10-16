/* Complete original 006CE310; distinct output pointers as in dispatcher. */
#define main unused_penalty_main
#include "main.c"
#undef main
#pragma pack(push,1)
typedef struct {uint8_t side,mode,home,away,previous_home,previous_away;int16_t fixture_type;uint16_t flags;int16_t period;} ScoreInput;
#pragma pack(pop)
typedef unsigned char (__attribute__((thiscall)) *ScoreFn)(void *,unsigned char,unsigned char *,unsigned char *,unsigned char *,unsigned char *,unsigned char *,unsigned char);
static uint32_t seed=0xCE310;
static uint32_t next_input(void){seed=seed*1664525u+1013904223u;return seed;}
int main(int argc,char **argv){
 if(argc!=3)die("usage: score_context original output");
 unsigned char *image=map_image(argv[1]),*match=calloc(1,0x10000),fixture[0x50]={0},saved[0x10000];
 if(!match || sizeof(ScoreInput)!=12)die("allocation/layout");uint32_t ptr=(uint32_t)fixture;memcpy(match+0x4792,&ptr,4);
 ScoreFn fn=(ScoreFn)(image+0x2ce310);FILE *out=fopen(argv[2],"wb");if(!out)die("output");
 uint32_t header[]={0x31524353,262144};fwrite(header,4,2,out);
 uint32_t rng_before[3],rng_after[3],offsets[]={0x6d6c30,0x9e1f60,0x9e1f5c};for(int k=0;k<3;k++)memcpy(rng_before+k,image+offsets[k],4);
 for(unsigned group=0;group<4;group++)for(unsigned i=0;i<65536;i++){
  ScoreInput input={0};
  input.side=next_input()>>24;input.mode=next_input()>>24;input.home=next_input()>>24;input.away=next_input()>>24;
  input.previous_home=next_input()>>24;input.previous_away=next_input()>>24;input.fixture_type=next_input()>>16;input.flags=next_input()>>16;input.period=next_input()>>16;
  if(group==0){input.fixture_type=(int16_t)i;input.home=7;input.away=8;input.previous_home=3;input.previous_away=2;input.flags=0;input.period=1000;input.side=i&1;input.mode=(i>>1)&1;}
  if(group==1){input.home=i&255;input.away=i>>8;input.side=(i>>1)&1;input.mode=i&1;input.previous_home=3;input.previous_away=2;input.flags=(i>>2)&4;input.fixture_type=3;input.period=990;}
  if(group==2){input.previous_home=i&255;input.previous_away=i>>8;input.home=7;input.away=8;input.side=i&1;input.mode=(i>>1)&1;input.flags=(i&4)?0x4000:0;input.period=(i&8)?990:991;input.fixture_type=13;}
  match[0xf5bd]=input.home;match[0xf5f3]=input.away;memcpy(match+0x8ed4,&input.period,2);
  fixture[0x4b]=input.previous_home;fixture[0x4c]=input.previous_away;memcpy(fixture+0x30,&input.fixture_type,2);memcpy(fixture+0x38,&input.flags,2);
  unsigned char result[6];memset(result,0xa5,sizeof(result));memcpy(saved,match,sizeof(saved));unsigned char fixture_before[0x50];memcpy(fixture_before,fixture,sizeof(fixture));
  result[5]=fn(match,input.side,result,result+1,result+2,result+3,result+4,input.mode);
  for(int k=0;k<3;k++)memcpy(rng_after+k,image+offsets[k],4);
  if(memcmp(saved,match,sizeof(saved)) || memcmp(fixture_before,fixture,sizeof(fixture)) || memcmp(rng_before,rng_after,sizeof(rng_before)))die("unexpected memory/RNG write");
  if(fwrite(&input,12,1,out)!=1 || fwrite(result,6,1,out)!=1)die("record write");
 }
 if(fclose(out))die("close");fprintf(stderr,"score-context original cases=262144\n");return 0;
}
