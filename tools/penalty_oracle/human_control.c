#define main scaling_main
#include "main.c"
#undef main
#include "human_control_fixture.h"
typedef int (__cdecl *Resolver)(void *,int,int,void *,int);
int main(int argc,char **argv) {
 if(argc!=3)die("usage");unsigned char *image=map_image(argv[1]),manager[8]={0},club[0x250]={0},human[128]={0};unsigned char *states=hc_setup(image,manager);
 FlushInstructionCache(GetCurrentProcess(),image,0x700000);Resolver resolve=(Resolver)(image+0x200a50);
 const int ids[]={-1,0,15,16,17,31,32,47},clubs[]={0,89,90,94},flags[]={0,1,-1,(-2147483647-1)};
 FILE *out=fopen(argv[2],"wb");if(!out)die("open");
 for(int ci=0;ci<4;ci++)for(int present=0;present<2;present++)for(int id=0;id<8;id++)for(int ex=0;ex<4;ex++)for(int bl=0;bl<4;bl++) {
  hc_club(club,human,states,clubs[ci],present,ids[id],flags[ex],flags[bl]);int32_t value=resolve(club,0,1,NULL,0);if(fwrite(&value,4,1,out)!=1)die("write");
 }
 for(int club_id=95;club_id<=99;club_id++)for(int staff_id=16;staff_id<48;staff_id++) {
  hc_club(club,human,states,club_id,1,staff_id,0,0);int32_t value=resolve(club,0,1,NULL,0);if(fwrite(&value,4,1,out)!=1)die("write");
 }
 if(fclose(out))die("close");free(states);fprintf(stderr,"completed human control\n");return 0;
}
