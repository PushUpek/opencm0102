/* Exhaustive byte-domain original position predicates, no substituted calls. */
#define main unused_penalty_main
#include "main.c"
#undef main
typedef unsigned char (__attribute__((thiscall)) *OneFn)(void *);
typedef unsigned char (__attribute__((thiscall)) *TwoFn)(void *,int);
int main(int argc,char **argv){
 if(argc!=3)die("usage position_predicates original output");unsigned char *image=map_image(argv[1]);
 OneFn half=(OneFn)(image+0x30dfa0),end=(OneFn)(image+0x30df40),own=(OneFn)(image+0x30def0),wide=(OneFn)(image+0x30df20);TwoFn box=(TwoFn)(image+0x2f5b20);
 unsigned char player[446],saved[446];for(unsigned k=0;k<446;k++)player[k]=(unsigned char)(k*37+11);
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x31535050,65536,256,262144};fwrite(header,4,4,out);
 unsigned short cw_before,cw_after,sw_before,sw_after;__asm__ volatile("fnstcw %0\n fnstsw %1":"=m"(cw_before),"=m"(sw_before));
 for(int side=0;side<256;side++)for(int y=0;y<256;y++){
  player[0x27]=side;player[0x103]=y;memcpy(saved,player,446);unsigned char row[]={side,y,half(player),end(player),own(player)};
  if(memcmp(saved,player,446))die("predicate writes");fwrite(row,5,1,out);
 }
 for(int x=0;x<256;x++){player[0x102]=x;memcpy(saved,player,446);unsigned char row[]={x,wide(player)};if(memcmp(saved,player,446))die("wide writes");fwrite(row,2,1,out);}
 const unsigned char selectors[]={0,1,2,255};for(unsigned selector=0;selector<4;selector++)for(int x=0;x<256;x++)for(int y=0;y<256;y++){
  player[0x102]=x;player[0x103]=y;memcpy(saved,player,446);unsigned char row[]={selectors[selector],x,y,box(player,selectors[selector])};if(memcmp(saved,player,446))die("box writes");fwrite(row,4,1,out);
 }
 __asm__ volatile("fnstcw %0\n fnstsw %1":"=m"(cw_after),"=m"(sw_after));if(cw_before!=cw_after || ((sw_before^sw_after)&0x3800))die("x87 changed");
 if(ferror(out)||fclose(out))die("close");fprintf(stderr,"position rows=327936 outputs=459008\n");return 0;
}
