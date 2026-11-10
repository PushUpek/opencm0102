/* Original restart delay factor, then original 00716450, private PE only. */
#define main unused_penalty_main
#include "main.c"
#undef main
static void *entry,*player_pointer;static int delay;
__attribute__((naked))static void execute(void){__asm__ volatile("pushl %ebx\n pushl %esi\n pushl %edi\n subl $256,%esp\n movl _delay,%eax\n movl %eax,0x20(%esp)\n movl _player_pointer,%esi\n call *_entry\n addl $256,%esp\n popl %edi\n popl %esi\n popl %ebx\n ret");}
static void relocate(unsigned char *image,unsigned at,unsigned expected){uint32_t v;memcpy(&v,image+at-0x400000,4);if(v!=expected)die("energy relocation");v=(uint32_t)(image+expected-0x400000);memcpy(image+at-0x400000,&v,4);}
int main(int argc,char **argv){
 if(argc!=3)die("usage: energy original output");unsigned char *image=map_image(argv[1]);
 relocate(image,0x6c5796,0x96d3d8);relocate(image,0x6c579c,0x967890);relocate(image,0x716495,0x9688a8);
 if(image[0x2c578d]!=0xdb||image[0x2c57a8]!=0x81)die("energy fingerprint");image[0x2c57a8]=0xc3;entry=image+0x2c578d;
 unsigned char player[446],before[446],staff[110]={0};player_pointer=player;uint32_t ptr=(uint32_t)staff;
 unsigned short saved,cw,modes[]={0x7f,0x27f,0x37f},after,top0,top1;__asm__ volatile("fnstcw %0":"=m"(saved));
 FILE *f=fopen(argv[2],"wb");uint32_t header[]={0x31454452,491520,20};if(!f||fwrite(header,4,3,f)!=3)die("energy header");
 const uint32_t special[]={0x00800000,0x80000000,0x3f800001,0x42c7ffff,0x42c80000,0x42c80001,0xc0000000,0x42c60000};
 for(int field=-128;field<128;field++)for(delay=0;delay<10;delay++)for(int j=0;j<64;j++)for(int pc=0;pc<3;pc++){
  memset(player,0xa5,sizeof(player));memcpy(player+0x69,&ptr,4);staff[0x5d]=field;
  uint32_t raw;if(j<56){float value=j*2.0f;memcpy(&raw,&value,4);}else raw=special[j-56];memcpy(player+0x1a2,&raw,4);memcpy(before,player,sizeof(player));cw=modes[pc];
  __asm__ volatile("fnclex; fldcw %1; fnstsw %0":"=m"(top0):"m"(cw));execute();
  __asm__ volatile("fnstcw %0; fnstsw %1":"=m"(after),"=m"(top1));if(after!=cw||((top0^top1)&0x3800))die("energy CW/TOP");
  uint32_t output;memcpy(&output,player+0x1a2,4);memcpy(before+0x1a2,&output,4);if(memcmp(before,player,sizeof(player)))die("energy footprint");
  uint32_t row[]={(unsigned[]){24,53,64}[pc],field,delay,raw,output};if(fwrite(row,4,5,f)!=5)die("energy row");
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(f))die("energy close");return 0;
}
