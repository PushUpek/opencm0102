#define main unused_penalty_main
#include "main.c"
#undef main
typedef uint64_t (__attribute__((thiscall)) *FlagsFn)(void *);
static uint32_t rng=0x7163c0;
static uint32_t next_value(void){rng=rng*1664525u+1013904223u;return rng;}
int main(int argc,char **argv){
 if(argc!=3)die("usage tactical_flags original output");unsigned char *image=map_image(argv[1]);FlagsFn fn=(FlagsFn)(image+0x3163c0);
 unsigned char *match=calloc(1,65536),*saved=malloc(65536),player[446]={0},saved_player[446];if(!match||!saved)die("memory");uint32_t pointer=(uint32_t)match;memcpy(player+0x19e,&pointer,4);
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x31474c46,32,512};fwrite(header,4,3,out);
 for(int pattern=0;pattern<32;pattern++){
  for(int side=0;side<2;side++)for(int slot=-128;slot<=127;slot++){
   uint64_t value=((uint64_t)next_value()<<32)|next_value();value^=UINT64_C(1)<<((pattern*2+side)%64);memcpy(match+0xaa6d+side*0x18e3+slot*8,&value,8);fwrite(&value,8,1,out);
  }
  memcpy(saved,match,65536);
  for(int side=0;side<2;side++)for(int slot=-128;slot<=127;slot++){
   player[0x27]=side;player[0x19]=slot;memcpy(saved_player,player,446);uint64_t value=fn(player);unsigned char metadata[]={side,(unsigned char)slot};fwrite(metadata,2,1,out);fwrite(&value,8,1,out);
   if(memcmp(player,saved_player,446))die("player changed");
  }
  if(memcmp(match,saved,65536))die("match changed");
 }
 if(ferror(out)||fclose(out))die("close");fprintf(stderr,"tactical_flags cases=16384\n");return 0;
}
