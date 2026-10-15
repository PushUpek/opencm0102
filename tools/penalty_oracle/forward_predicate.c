#define main scaling_main
#include "main.c"
#undef main
typedef unsigned char (__attribute__((thiscall)) *Predicate)(void *);
typedef unsigned char (__attribute__((thiscall)) *MatchPredicate)(void *,int);
int main(int argc,char **argv) {
 if(argc!=3)die("usage");unsigned char *image=map_image(argv[1]),*match=calloc(1,0x10000);if(!match)die("match");
 Predicate predicate=(Predicate)(image+0x1b8960);MatchPredicate select=(MatchPredicate)(image+0x2d5af0);
 FILE *out=fopen(argv[2],"wb");if(!out)die("open");
 for(int side=0;side<2;side++)for(int half=0;half<2;half++)for(int slot=0;slot<11;slot++)for(int raw=0;raw<65536;raw++) {
  for(int s=0;s<2;s++)for(int h=0;h<2;h++)for(int i=0;i<11;i++){uint16_t mask=s==side?0:(raw&1?0x8c0:0x880);memcpy(match+0x91e2+s*0x18e3+(h?0x14e:0x12d)+i*2,&mask,2);}
  uint16_t mask=raw;memcpy(match+0x91e2+side*0x18e3+(half?0x14e:0x12d)+slot*2,&mask,2);
  unsigned char a=predicate(match+0x91e2+side*0x18e3),b=select(match,side?(half?255:1):0);
  if(fwrite(&a,1,1,out)!=1||fwrite(&b,1,1,out)!=1)die("write");
 }
 if(fclose(out))die("close");free(match);fprintf(stderr,"completed forward predicate\n");return 0;
}
