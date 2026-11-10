/* Two original x87 keeper-rating blocks. RNG is a controlled external call. */
#define main unused_penalty_main
#include "main.c"
#undef main
static int controlled_draw,observed_bound;
static int __attribute__((cdecl)) random_value(int bound){observed_bound=bound;return controlled_draw;}
static int __attribute__((naked,cdecl)) evaluate(void *entry __attribute__((unused)),int rating __attribute__((unused)),int variance __attribute__((unused))){
 __asm__ volatile("pushl %edi\n subl $0x100,%esp\n movl 0x108(%esp),%eax\n movl 0x10c(%esp),%edi\n movl 0x110(%esp),%edx\n movl %edx,0x28(%esp)\n call *%eax\n addl $0x100,%esp\n popl %edi\n ret");
}
static void relocate(unsigned char *image,unsigned at,unsigned expected){uint32_t v;memcpy(&v,image+at-0x400000,4);if(v!=expected)die("rating constant");v=(uint32_t)(image+expected-0x400000);memcpy(image+at-0x400000,&v,4);}
int main(int argc,char **argv){
 if(argc!=3)die("usage: keeper rating original output");unsigned char *image=map_image(argv[1]);
 if(image[0x3008cf]!=0x0f||image[0x300919]!=0xd9||image[0x300ab4]!=0x0f||image[0x300b88]!=0x5f)die("rating fingerprint");
 relocate(image,0x7008e0,0x968e40);relocate(image,0x700900,0x968e80);relocate(image,0x700b77,0x96d698);relocate(image,0x700b7f,0x968ea8);
 int32_t jump=(unsigned char *)random_value-(image+0x3008ef);memcpy(image+0x3008eb,&jump,4);
 image[0x300919]=image[0x300b88]=0xc3;
 unsigned short modes[]={0x7f,0x27f,0x37f};FILE *out=fopen(argv[2],"wb");uint32_t header[]={0x31524b42,65536*3,28};if(!out||fwrite(header,4,3,out)!=3)die("rating header");
 for(unsigned k=0;k<65536;k++)for(unsigned pc=0;pc<3;pc++){
  int16_t ability=k,variance=(int16_t)(k*7919+12345);controlled_draw=0;observed_bound=0;
  unsigned short saved,after,top0,top1;__asm__ volatile("fnstcw %0; fnstsw %1; fnclex; fldcw %2":"=m"(saved),"=m"(top0):"m"(modes[pc]));
  /* First read the real RNG bound; then supply a valid endpoint/interior draw. */
  evaluate(image+0x3008cf,ability,variance);int bound=observed_bound;
  if(bound>0)controlled_draw=k%3==0?0:k%3==1?bound-1:(int)(k%(unsigned)bound);
  int first=evaluate(image+0x3008cf,ability,variance);
  int final=evaluate(image+0x300ab4,(int16_t)first,variance);
  __asm__ volatile("fnstcw %0; fnstsw %1; fldcw %2":"=m"(after),"=m"(top1):"m"(saved));if(after!=modes[pc]||((top0^top1)&0x3800))die("rating CW/TOP");
  uint32_t row[]={(unsigned[]){24,53,64}[pc],(int32_t)ability,(int32_t)variance,controlled_draw,bound,first,(int32_t)(int16_t)final};if(fwrite(row,4,7,out)!=7)die("rating row");
 }
 if(fclose(out))die("rating close");return 0;
}
