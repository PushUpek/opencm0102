/* Real 00703B25..00703BEB classification instructions; controlled RNG returns. */
#define main unused_penalty_main
#include "main.c"
#undef main
static unsigned draws,variant;
static int32_t seen_bound,seen_draw;
static int32_t __attribute__((cdecl)) draw_value(int32_t bound){
 if(++draws!=1||bound<=0)die("shot choice unexpected draw");
 seen_bound=bound;seen_draw=variant?((bound-1)<10?bound-1:10):0;return seen_draw;
}
static void put32(void *p,uint32_t value){memcpy(p,&value,4);}
static unsigned __attribute__((naked,cdecl)) classify(void *entry,int32_t score,int32_t threshold,uint32_t style){
 __asm__ volatile("pushl %ebp\n pushl %edi\n subl $0x100,%esp\n movl 0x10c(%esp),%edi\n movl 0x110(%esp),%ebp\n movl 0x114(%esp),%eax\n movl %eax,0x60(%esp)\n movl 0x118(%esp),%eax\n movl %eax,0x18(%esp)\n call *%edi\n movzbl 0x0c(%esp),%eax\n addl $0x100,%esp\n popl %edi\n popl %ebp\n ret");
}
int main(int argc,char **argv){
 if(argc!=3)die("usage: shot-result-choice original output");unsigned char *image=map_image(argv[1]);
 unsigned char *entry=image+0x303b25,*rng=image+0x50cfc0;
 if(memcmp(entry,"\x8b\x44\x24\x64\x66\x3b\xe8",7)||image[0x303beb]!=0x8a||image[0x303b32]!=0xe8)die("shot choice fingerprint");
 image[0x303beb]=0xc3;rng[0]=0xe9;put32(rng+1,(uint32_t)draw_value-(uint32_t)(rng+5));
 const uint32_t count=65536*2*2*2;FILE *out=fopen(argv[2],"wb");uint32_t header[]={0x31435253,count,28};
 if(!out||fwrite(header,4,3,out)!=3)die("shot choice header");unsigned total=0;
 for(int score=-32768;score<=32767;score++)for(int threshold=120;threshold<=240;threshold+=120)for(unsigned style=0;style<2;style++)for(variant=0;variant<2;variant++){
  draws=0;seen_bound=seen_draw=0;unsigned result=classify(entry,score,threshold,style);
  uint32_t row[]={(uint32_t)score,(uint32_t)threshold,style,(uint32_t)seen_draw,result,(uint32_t)seen_bound,draws};
  if(fwrite(row,4,7,out)!=7)die("shot choice row");total++;
 }
 if(total!=count||fclose(out))die("shot choice close");return 0;
}
