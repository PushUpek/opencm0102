/* Real006E50AD..006E5232 and real0062C3D0; exits before injury mutation. */
#define main unused_penalty_main
#include "main.c"
#undef main
void*condition_entry;uint32_t condition_data[16],condition_result[4];unsigned char condition_staff[110],condition_player[446],condition_match[65536];
void condition_invoke(void);void condition_normal(void);void condition_slot(void);void condition_low(void);void condition_middle(void);void condition_disabled(void);
__asm__(".text\n.globl _condition_invoke\n_condition_invoke:\n"
 "push %ebx\npush %ebp\npush %esi\npush %edi\nsub $0xb0,%esp\n"
 "mov _condition_data+4,%eax\nmov %eax,0x74(%esp)\nand $0x800,%eax\nmov %eax,0x40(%esp)\n"
 "mov _condition_data+8,%eax\nmov %eax,0x14(%esp)\nmov _condition_data+12,%eax\nmov %eax,0x18(%esp)\n"
 "xor %eax,%eax\ncmpl $0,_condition_data+16\nje 1f\nmov $_condition_player,%eax\n1:mov %eax,0x6c(%esp)\n"
 "mov _condition_data+36,%eax\nmov %eax,0x44(%esp)\nmovl $_condition_staff,0x64(%esp)\n"
 "mov _condition_data+52,%eax\nmov %eax,0x88(%esp)\nmov _condition_data+56,%eax\nmov %eax,0x8c(%esp)\n"
 "mov _condition_data+60,%eax\nmov %eax,0x94(%esp)\njmp *_condition_entry\n"
 ".globl _condition_normal\n_condition_normal:\nmov 0x98(%esp),%eax\nmov %eax,_condition_result+4\njmp _condition_leave\n"
 ".globl _condition_slot\n_condition_slot:\nmovl $-1000000,_condition_result+12\nmovl $1,_condition_result+8\njmp _condition_leave\n"
 ".globl _condition_low\n_condition_low:\nsub $500000,%eax\n"
 ".globl _condition_middle\n_condition_middle:\nmov %eax,_condition_result+12\nmovl $1,_condition_result+8\nmov %edi,_condition_result+4\njmp _condition_leave\n"
 ".globl _condition_disabled\n_condition_disabled:\n"
 "_condition_leave:\nmov 0x14(%esp),%eax\nmov %eax,_condition_result\n"
 "add $0xb0,%esp\npop %edi\npop %esi\npop %ebp\npop %ebx\nret\n");
static void wr(void*p,uint32_t v){memcpy(p,&v,4);}static void w16(void*p,uint16_t v){memcpy(p,&v,2);}
static void jump(unsigned char*image,unsigned at,void*target){image[at-0x400000]=0xe9;wr(image+at-0x400000+1,(uint32_t)((unsigned char*)target-image-at+0x400000-5));}
int main(int argc,char**argv){
 if(argc!=3)die("usage: coach condition original output");unsigned char*image=map_image(argv[1]);
 const uint32_t constants[]={0xb63d28,0xae2364,0x96a5c0};unsigned rewritten=0;const uint32_t spans[][2]={{0x6e50ad,0x6e5232},{0x62c3d0,0x62c400}};
 for(unsigned k=0;k<2;k++)for(unsigned at=spans[k][0]-0x400000;at+4<=spans[k][1]-0x400000;at++){uint32_t v;memcpy(&v,image+at,4);for(unsigned j=0;j<3;j++)if(v==constants[j]){wr(image+at,(uint32_t)(image+v-0x400000));rewritten++;at+=3;break;}}
 if(rewritten!=4)die("condition operand count");
 jump(image,0x6e5232,condition_normal);jump(image,0x6e50c7,condition_slot);jump(image,0x6e5189,condition_low);jump(image,0x6e62cd,condition_middle);jump(image,0x6e526f,condition_disabled);condition_entry=image+0x2e50ad;
 unsigned char recovery[31]={0};uint32_t manager=0;wr(image+0x763d28,(uint32_t)&manager);wr(condition_player+0x19e,(uint32_t)condition_match);
 FILE*f=fopen(argv[2],"wb");uint32_t header[]={0x31435343,196608,80};if(!f||fwrite(header,4,3,f)!=3)die("condition header");
 unsigned short saved;__asm__ volatile("fnstcw %0":"=m"(saved));
 for(unsigned pc=0;pc<3;pc++){
  unsigned short cw=(unsigned short)(0x7f+(pc==0?0:pc==1?0x200:0x300));__asm__ volatile("fnclex;fldcw %0"::"m"(cw));
  for(unsigned j=0;j<65536;j++){
   float energy=(float)((int)(j*97%18001)-1000)*0.75f,reserve=(float)((int)(j*31%4001)-2000)*0.25f;uint32_t eb,rb;memcpy(&eb,&energy,4);memcpy(&rb,&reserve,4);
   /* Real binary32 normals/subnormals and signed zero; no rounded decimal input. */
   const uint32_t edges[]={0,0x80000000,1,0x80000001,0x7fffff,0x807fffff,0x800000,0x80800000,0x2ba00000,0xaba00000,0x2f7fffff,0xaf7fffff,0x2f800000,0xaf800000,0x3f800000,0xbf800000};
   if((j&3)==0)rb=edges[(j>>2)&15];
   else rb=((j&1)?0x80000000u:0)|(((j>>4)%96)<<23)|((j*2654435761u)&0x7fffff);
   const float energies[]={0.0f,1.0f,3499.5f,5749.99951171875f,5750.0f,8999.9990234375f,9000.0f,9999.9990234375f,10000.0f,-0.75f,32767.0f,32768.0f};
   if((j&7)==0){energy=energies[(j>>3)%12];memcpy(&eb,&energy,4);}
   uint32_t data[]={pc,(j%17==0?0x800:0)|(j%5==0?0x200000:0),(uint32_t)((int)(j*17%1001)-500),(uint32_t)((int)(j*73%501)-200),j%11!=0,(unsigned char)((j/13)%15-2),eb,rb,j%3==0?495:j%3==1?990:0,(uint16_t)((int)(j*113%22001)-1000),(uint16_t)((int)(j*59%7001)-3000),j%8,6,j%7==0?0x8000:j%7==1?0x2000:0,j*733,j%2?0x100:0};memcpy(condition_data,data,64);
   wr(condition_staff,data[11]);wr(image+0x6e2364,data[12]);manager=(uint32_t)recovery-data[11]*31;w16(recovery+12,(uint16_t)data[10]);condition_player[0x19]=(unsigned char)data[5];wr(condition_player+0x4d,eb);wr(condition_player+0x59,rb);w16(condition_match+0x8ed4,(uint16_t)data[8]);memset(condition_result,0,sizeof(condition_result));
   unsigned short top0,top1,after;__asm__ volatile("fnstsw %0":"=m"(top0));condition_invoke();__asm__ volatile("fnstsw %0;fnstcw %1":"=m"(top1),"=m"(after));if(after!=cw||((top0^top1)&0x3800))die("condition CW/TOP");
   if(fwrite(data,4,16,f)!=16||fwrite(condition_result,4,4,f)!=4)die("condition row");
  }
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(f))die("condition close");return 0;
}
