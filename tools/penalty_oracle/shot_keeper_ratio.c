/* Original ratio/boost and mutually exclusive keeper flags; no RNG. */
#define main unused_penalty_main
#include "main.c"
#undef main
static uint32_t get32(const void *p){uint32_t v;memcpy(&v,p,4);return v;}
static void put32(void *p,uint32_t v){memcpy(p,&v,4);}
static uint32_t __attribute__((naked,cdecl)) ratio_eval(void *entry __attribute__((unused)),void *player __attribute__((unused)),int score __attribute__((unused)),int keeper __attribute__((unused))){
 __asm__ volatile("pushl %ebp\n pushl %edi\n pushl %esi\n pushl %ebx\n subl $0x100,%esp\n movl 0x114(%esp),%eax\n movl 0x118(%esp),%esi\n movl 0x11c(%esp),%edi\n movl 0x120(%esp),%ebp\n call *%eax\n movl 0x18(%esp),%eax\n addl $0x100,%esp\n popl %ebx\n popl %esi\n popl %edi\n popl %ebp\n ret");
}
static uint32_t __attribute__((naked,cdecl)) flags_eval(void *entry __attribute__((unused)),int rating __attribute__((unused)),unsigned blocked __attribute__((unused))){
 __asm__ volatile("pushl %ebx\n subl $0x100,%esp\n movl 0x108(%esp),%ebx\n movl 0x110(%esp),%eax\n movb %al,0x10(%esp)\n movb $0,0x15(%esp)\n movb $0,0x16(%esp)\n movl 0x10c(%esp),%eax\n call *%ebx\n movzbl 0x15(%esp),%eax\n movzbl 0x16(%esp),%edx\n shll $8,%edx\n orl %edx,%eax\n addl $0x100,%esp\n popl %ebx\n ret");
}
int main(int argc,char **argv){
 if(argc!=3)die("usage: shot keeper ratio original output");unsigned char *image=map_image(argv[1]);
 unsigned char *entry=image+0x306cba,*flags=image+0x30241b;
 if(memcmp(entry,"\x03\xef\x85\xed\x89\x6c\x24\x6c",8)||image[0x306d2c]!=0x8a||image[0x306dfd]!=0x8a||memcmp(flags,"\x8a\x4c\x24\x14\x89\x44\x24\x38",8)||image[0x30243f]!=0x8b)die("keeper fingerprint");
 const uint32_t reloc[][2]={{0x706cf1,0x96d80c},{0x706d0f,0x9689a8},{0x706d1d,0x96d808}};
 for(unsigned j=0;j<3;j++){unsigned char *p=image+reloc[j][0]-0x400000;if(get32(p)!=reloc[j][1])die("keeper constant");put32(p,(uint32_t)(image+reloc[j][1]-0x400000));}
 image[0x306d2c]=image[0x306dfd]=image[0x30243f]=0xc3;
 unsigned char player[446]={0},match[4]={0},before[446];unsigned short modes[]={0x7f,0x27f,0x37f};
 const int edges[]={0,1,50,51,52,60,61,62,67,68,69,70,71,72,99,100};
 const int fixed[]={0,260,261,375,376,-1,-32768,32767};
 const unsigned count=65536*3+32*5*3;uint32_t header[]={0x31524b53,count,32};FILE *out=fopen(argv[2],"wb");if(!out||fwrite(header,4,3,out)!=3)die("keeper header");
 for(unsigned k=0;k<65536+32*5;k++)for(unsigned pc=0;pc<3;pc++){
  int16_t score,keeper;unsigned context,blocked;
  if(k<65536){score=(int16_t)k;switch(k%4){case 0:keeper=score;break;case 1:keeper=(int16_t)-score;break;case 2:keeper=(int16_t)(k*7919+12345);break;default:keeper=fixed[k/4%8];}context=k/16%5;blocked=k/80%2;
  }else{unsigned edge=(k-65536)/5;context=(k-65536)%5;int sign=edge<16?1:-1;score=sign*edges[edge%16];keeper=sign*(100-edges[edge%16]);blocked=edge/16;}
  match[1]=(unsigned char[]){0,0,2,8,255}[context];put32(player+0x19e,context?(uint32_t)match:0);memcpy(before,player,sizeof(player));unsigned char original_match[4];memcpy(original_match,match,4);
  unsigned short saved,after,top0,top1;__asm__ volatile("fnstcw %0; fnstsw %1; fnclex; fldcw %2":"=m"(saved),"=m"(top0):"m"(modes[pc]));
  uint32_t result=ratio_eval(entry,player,score,keeper),bits=flags_eval(flags,keeper,blocked);
  __asm__ volatile("fnstcw %0; fnstsw %1; fldcw %2":"=m"(after),"=m"(top1):"m"(saved));if(after!=modes[pc]||((top0^top1)&0x3800))die("keeper CW/TOP");
  if(memcmp(player,before,sizeof(player))||memcmp(match,original_match,4))die("keeper footprint");
  uint32_t row[]={(unsigned[]){24,53,64}[pc],(uint32_t)(int32_t)score,(uint32_t)(int32_t)keeper,context!=0,match[1],blocked,result,bits};
  if(fwrite(row,4,8,out)!=8)die("keeper row");
 }
 if(fclose(out))die("keeper close");return 0;
}
