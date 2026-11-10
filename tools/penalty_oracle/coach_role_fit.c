/* Actual006E3076..006E3623 slice with explicit register/stack inputs. */
#define main unused_penalty_main
#include "main.c"
#undef main
void *role_fit_entry;
unsigned char role_fit_attributes[70];
uint32_t role_fit_role,role_fit_other,role_fit_actual,role_fit_policy;
int role_fit_invoke(void);
void role_fit_finish(void);
__asm__(
 ".text\n.globl _role_fit_invoke\n_role_fit_invoke:\n"
 "push %ebx\npush %ebp\npush %esi\npush %edi\nsub $0xa0,%esp\n"
 "xor %edi,%edi\nxor %ebp,%ebp\nmovl $0,0x18(%esp)\n"
 "mov _role_fit_role,%eax\nmov %eax,0x70(%esp)\n"
 "mov _role_fit_other,%eax\nmov %eax,0x98(%esp)\n"
 "mov _role_fit_policy,%eax\nmov %eax,0x74(%esp)\n"
 "mov $_role_fit_attributes,%esi\nmov _role_fit_actual,%eax\n"
 "jmp *_role_fit_entry\n"
 ".globl _role_fit_finish\n_role_fit_finish:\n"
 "mov 0x18(%esp),%eax\nadd $0xa0,%esp\n"
 "pop %edi\npop %esi\npop %ebp\npop %ebx\nret\n");

int main(int argc,char**argv){
 if(argc!=3)die("usage: coach role fit original output");
 unsigned char*image=map_image(argv[1]);
 if(image[0x2e3076]!=0x89||image[0x2e3623]!=0xf6)die("role fit fingerprint");
 // Rebase only the immutable table and half constant in this slice.
 unsigned tables=0,halves=0;
 for(unsigned at=0x2e3076;at+4<=0x2e3623;at++){
  uint32_t operand;memcpy(&operand,image+at,4);
  if(operand==0xa15cfc||operand==0x968968){
   if(operand==0xa15cfc)tables++;else halves++;
   operand=(uint32_t)(image+operand-0x400000);memcpy(image+at,&operand,4);at+=3;
  }
 }
 if(tables!=19||halves!=2)die("role fit relocation count");
 image[0x2e3623]=0xe9;int32_t jump=(int32_t)((unsigned char*)role_fit_finish-(image+0x2e3628));memcpy(image+0x2e3624,&jump,4);
 role_fit_entry=image+0x2e3076;
 FILE*f=fopen(argv[2],"wb");uint32_t header[]={0x31465243,196608,96};if(!f||fwrite(header,4,3,f)!=3)die("role fit header");
 unsigned short saved;__asm__ volatile("fnstcw %0":"=m"(saved));
 uint32_t rng=0x6e3076;
 for(unsigned pc=0;pc<3;pc++){
  unsigned short cw=(unsigned short)(0x7f+(pc==0?0:pc==1?0x200:0x300));__asm__ volatile("fnclex;fldcw %0"::"m"(cw));
  for(unsigned j=0;j<65536;j++){
   unsigned char row[96]={0};uint32_t value;
   for(unsigned i=0;i<70;i++){rng=rng*1664525+1013904223;role_fit_attributes[i]=(unsigned char)((rng>>16)%21);}
   // Side bonuses are signed bytes in the original.
   role_fit_attributes[0x30]=(unsigned char)(j*73);role_fit_attributes[0x3b]=(unsigned char)(j*29);
   role_fit_role=j&8191;role_fit_other=(j>>13)==0?0:(j>>13)==1?role_fit_role:((j*733+17)&8191);
   role_fit_actual=(j>>4)%3==0?0:(j>>4)%3==1?1:2;
   role_fit_policy=((j>>13)&1?0x200:0)|((j>>14)&1?0x400:0);
   memcpy(row,&pc,4);memcpy(row+4,&role_fit_role,4);memcpy(row+8,&role_fit_other,4);memcpy(row+12,&role_fit_actual,4);memcpy(row+16,&role_fit_policy,4);memcpy(row+20,role_fit_attributes,70);
   typedef unsigned(__cdecl*Role)(void*);uint16_t queried=(uint16_t)((Role)(image+0x1b7d20))(role_fit_attributes);memcpy(row+90,&queried,2);
   unsigned short top0,top1,after;__asm__ volatile("fnstsw %0":"=m"(top0));value=(uint32_t)role_fit_invoke();__asm__ volatile("fnstsw %0;fnstcw %1":"=m"(top1),"=m"(after));
   if(after!=cw||((top0^top1)&0x3800))die("role fit CW/TOP");
   memcpy(row+92,&value,4);if(fwrite(row,1,96,f)!=96)die("role fit row");
  }
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(f))die("role fit close");return 0;
}
