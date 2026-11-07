/* Private 006FA490 execution, stopped at the original acceptance call.
 * Scripted bounded draws are explicit inputs, not recorded helper answers. */
#define main unused_penalty_main
#include "main.c"
#undef main
#include <setjmp.h>
static jmp_buf stop;
static unsigned char *target_image,*current_player;
static uint32_t seed,draw_count,draws[8][3];
static unsigned char result[8];
static uint16_t expected_control;
static int __cdecl bounded(int bound){
 if(bound<1||draw_count>=8)die("target draw domain");
 uint32_t site=(uint32_t)__builtin_return_address(0)-(uint32_t)target_image+0x400000-5;
 int value=(int)(seed*101+37*(draw_count+1))%bound;
 draws[draw_count][0]=site;draws[draw_count][1]=bound;draws[draw_count][2]=value;draw_count++;
 return value;
}
static unsigned char __attribute__((thiscall)) accept_target(void *player,int sx,int sy,int command,unsigned char *moved,int other,int tx,int ty){
 uint16_t control;__asm__ volatile("fnstcw %0":"=m"(control));if(control!=expected_control)die("target control word");
 if(player!=current_player||(int8_t)sx!=(int8_t)current_player[0x102]||(int8_t)sy!=(int8_t)current_player[0x103]||other!=0||*moved!=1)die("accept arguments");
 result[0]=(unsigned char)command;result[1]=(unsigned char)tx;result[2]=(unsigned char)ty;
 result[3]=*moved;result[4]=current_player[0x2b];result[5]=(unsigned char)draw_count;
 longjmp(stop,1);
}
static void put(void *p,uint32_t v){memcpy(p,&v,4);}
static void relocate(unsigned char *image,uint32_t address,uint32_t expected){
 uint32_t actual;memcpy(&actual,image+address-0x400000,4);if(actual!=expected)die("target operand");
 put(image+address-0x400000,(uint32_t)(image+expected-0x400000));
}
typedef void (__attribute__((thiscall)) *Target)(void *,int,int);
int main(int argc,char **argv){
 if(argc!=3)die("arguments");
 target_image=map_image(argv[1]);
 relocate(target_image,0x6fa55b,0xa15e44);relocate(target_image,0x6f09e5,0xa15e44);relocate(target_image,0x6fa56e,0x9688a0);
 unsigned char *rng=target_image+0x50cfc0;rng[0]=0xe9;put(rng+1,(uint32_t)bounded-(uint32_t)(rng+5));
 unsigned char *call=target_image+0x2fab59;if(call[0]!=0xe8)die("accept call opcode");put(call+1,(uint32_t)accept_target-(uint32_t)(call+5));
 FlushInstructionCache(GetCurrentProcess(),target_image,0x700000);
 unsigned char *arena=calloc(1,65536),player[446]={0};if(!arena)die("arena");current_player=player;put(player+0x19e,(uint32_t)arena);
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x31544753,0};fwrite(header,4,2,out);
 const int16_t angles[]={-32768,-1,0,40,41,49,50,130,131,139,140,180,181,220,221,229,230,310,311,319,320,359,360,32767};
 const unsigned char phases[]={0,1,4,255};const uint16_t controls[]={0x7f,0x27f,0x37f};
 for(unsigned angle=0;angle<sizeof(angles)/sizeof(*angles);angle++)for(int side=0;side<2;side++)for(int x=0;x<9;x++)for(int y=0;y<12;y++)for(int phase=0;phase<4;phase++)for(int variant=0;variant<2;variant++)for(int flag=0;flag<2;flag++)for(unsigned pattern=0;pattern<4;pattern++){
  seed=pattern;draw_count=0;memset(draws,0,sizeof(draws));memset(result,0,sizeof(result));
  player[0x27]=(unsigned char)side;player[0x102]=(unsigned char)x;player[0x103]=(unsigned char)y;player[0x10b]=(unsigned char)flag;player[0x2b]=pattern<2?255:0;memcpy(player+0x19a,&angles[angle],2);
  arena[0x8ea7]=(unsigned char)((x+pattern)%9);arena[0x8ea8]=(unsigned char)((y+pattern*3)%12);arena[0x8ea9]=pattern&1?255:0;
  expected_control=controls[pattern%3];__asm__ volatile("fnclex; fldcw %0"::"m"(expected_control));
  if(!setjmp(stop)){((Target)(target_image+0x2fa490))(player,phases[phase],variant);die("target returned before acceptance");}
  unsigned char row[20]={(unsigned char)side,(unsigned char)x,(unsigned char)y,phases[phase],(unsigned char)variant,(unsigned char)flag,arena[0x8ea9],arena[0x8ea7],arena[0x8ea8],(unsigned char)pattern};
  memcpy(row+10,&angles[angle],2);memcpy(row+12,result,8);
  if(fwrite(row,1,20,out)!=20||fwrite(draws,1,sizeof(draws),out)!=sizeof(draws))die("write");header[1]++;
 }
 if(fseek(out,0,SEEK_SET)||fwrite(header,4,2,out)!=2||fclose(out))die("close");
 printf("selection target cases=%lu\n",(unsigned long)header[1]);return 0;
}
