/* Complete real006E4321..006E4860, real CRT conversion. */
#define main unused_penalty_main
#include "main.c"
#undef main
void*tactical_entry;unsigned char tactical_info[70];uint32_t tactical_data[7],tactical_result;
void tactical_invoke(void);void tactical_finish(void);
__asm__(".text\n.globl _tactical_invoke\n_tactical_invoke:\n"
 "push %ebx\npush %ebp\npush %esi\npush %edi\nsub $0xb0,%esp\n"
 "mov $_tactical_info,%esi\nmov _tactical_data+4,%eax\nmov %eax,0x74(%esp)\n"
 "mov _tactical_data+8,%eax\nmov %eax,0x88(%esp)\nmov _tactical_data+12,%eax\nmov %eax,0x8c(%esp)\n"
 "mov _tactical_data+16,%eax\nmov %eax,0x90(%esp)\nmov _tactical_data+20,%eax\nmov %eax,0x94(%esp)\n"
 "mov _tactical_data+24,%eax\nmov %eax,0x14(%esp)\njmp *_tactical_entry\n"
 ".globl _tactical_finish\n_tactical_finish:\nmov 0x14(%esp),%eax\nmov %eax,_tactical_result\n"
 "add $0xb0,%esp\npop %edi\npop %esi\npop %ebp\npop %ebx\nret\n");
static void wr(void*p,uint32_t v){memcpy(p,&v,4);}
int main(int argc,char**argv){
 if(argc!=3)die("usage: tactical score original output");unsigned char*image=map_image(argv[1]);
 const uint32_t constants[]={0x96d5e8,0x96a670,0x968fe8,0x968e00,0x96d5e0};unsigned rewritten=0;
 for(unsigned at=0x2e4321;at+4<=0x2e4860;at++){
  uint32_t v;memcpy(&v,image+at,4);for(unsigned k=0;k<5;k++)if(v==constants[k]){wr(image+at,(uint32_t)(image+v-0x400000));rewritten++;at+=3;break;}
 }
 if(rewritten!=11)die("tactical operand count");image[0x2e4860]=0xe9;wr(image+0x2e4861,(uint32_t)((unsigned char*)tactical_finish-image-0x2e4865));tactical_entry=image+0x2e4321;
 FILE*f=fopen(argv[2],"wb");uint32_t header[]={0x31545343,196608,104},rng=0x6e4321;if(!f||fwrite(header,4,3,f)!=3)die("tactical header");
 unsigned short saved;__asm__ volatile("fnstcw %0":"=m"(saved));
 for(unsigned pc=0;pc<3;pc++){
  unsigned short cw=(unsigned short)(0x7f+(pc==0?0:pc==1?0x200:0x300));__asm__ volatile("fnclex;fldcw %0"::"m"(cw));
  for(unsigned j=0;j<65536;j++){
   unsigned char row[104]={0};uint32_t opts=j%4==0?1u<<((j/4)%32):j%4==1?0:j%4==2?j*0x9e3779b9u:0xffffffffu;
   tactical_data[0]=pc;tactical_data[1]=j%17?0x8000:0;tactical_data[2]=opts;tactical_data[3]=j*733;tactical_data[4]=(j/17)%8;tactical_data[5]=j*113;tactical_data[6]=(uint32_t)((int)(j*31%1001)-500);memcpy(row,tactical_data,28);
   for(unsigned k=0;k<70;k++){rng=rng*1664525+1013904223;tactical_info[k]=(unsigned char)(rng>>16);}memcpy(row+28,tactical_info,70);
   unsigned short top0,top1,after;__asm__ volatile("fnstsw %0":"=m"(top0));tactical_invoke();__asm__ volatile("fnstsw %0;fnstcw %1":"=m"(top1),"=m"(after));if(after!=cw||((top0^top1)&0x3800))die("tactical CW/TOP");
   memcpy(row+100,&tactical_result,4);if(fwrite(row,1,104,f)!=104)die("tactical row");
  }
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(f))die("tactical close");return 0;
}
