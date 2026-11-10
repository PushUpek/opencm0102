/* Original 00703C88..00703CE6, including original FTOL; no RNG. */
#define main unused_penalty_main
#include "main.c"
#undef main
static void __attribute__((naked,cdecl)) evaluate(void *entry __attribute__((unused)),void *player __attribute__((unused)),unsigned value __attribute__((unused)),unsigned action __attribute__((unused))){
 __asm__ volatile("pushl %esi\n pushl %edi\n subl $0x700,%esp\n movl 0x70c(%esp),%edi\n movl 0x710(%esp),%esi\n movl 0x714(%esp),%ecx\n movb %cl,0xc(%esp)\n movl 0x718(%esp),%eax\n movb %al,0x694(%esp)\n call *%edi\n addl $0x700,%esp\n popl %edi\n popl %esi\n ret");
}
int main(int argc,char **argv){
 if(argc!=3)die("usage: shot target bonus original output");unsigned char *image=map_image(argv[1]);
 unsigned char *entry=image+0x303c88;const unsigned char fp[]={0x8a,0x56,0x0b,0xfe,0xc2,0x80,0xf9,0x0e};
 if(memcmp(entry,fp,sizeof(fp))||image[0x303ce6]!=0x80)die("bonus fingerprint");
 uint32_t constant;memcpy(&constant,image+0x303cd5,4);if(constant!=0x968968)die("bonus constant");constant=(uint32_t)(image+0x568968);memcpy(image+0x303cd5,&constant,4);image[0x303ce6]=0xc3;
 FILE *out=fopen(argv[2],"wb");uint32_t header[]={0x31425453,65536*3,24};if(!out||fwrite(header,4,3,out)!=3)die("bonus header");
 unsigned char player[446],before[446];unsigned short modes[]={0x7f,0x27f,0x37f};unsigned values[]={1,14,15};
 for(unsigned k=0;k<65536;k++)for(unsigned pc=0;pc<3;pc++){
  memset(player,0xa5,sizeof(player));uint16_t initial=k;memcpy(player+0x35,&initial,2);player[0xb]=k>>8;memcpy(before,player,sizeof(player));unsigned value=values[k%3],action=k%5==0?51:k%256;
  unsigned short saved,after,top0,top1;__asm__ volatile("fnstcw %0; fnstsw %1; fnclex; fldcw %2":"=m"(saved),"=m"(top0):"m"(modes[pc]));
  evaluate(entry,player,value,action);
  __asm__ volatile("fnstcw %0; fnstsw %1; fldcw %2":"=m"(after),"=m"(top1):"m"(saved));if(after!=modes[pc]||((top0^top1)&0x3800))die("bonus CW/TOP");
  uint16_t result;memcpy(&result,player+0x35,2);unsigned counter=player[0xb];memcpy(before+0x35,player+0x35,2);before[0xb]=player[0xb];if(memcmp(before,player,sizeof(player)))die("bonus footprint");
  uint32_t row[]={(unsigned[]){24,53,64}[pc],k,value,action,result,counter};if(fwrite(row,4,6,out)!=6)die("bonus row");
 }
 if(fclose(out))die("bonus close");return 0;
}
