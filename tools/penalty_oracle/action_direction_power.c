/* Execute the original power/multiply/divide/ftol block, without RNG. */
#define main unused_penalty_main
#include "main.c"
#undef main
static unsigned char*image;
static void*va(uint32_t a){return image+a-0x400000;}
static uint32_t get32(void*p){uint32_t v;memcpy(&v,p,4);return v;}
static void put32(void*p,uint32_t v){memcpy(p,&v,4);}
__attribute__((used))static void*entry,*staff_pointer;
__attribute__((used))static uint32_t scale,same,bound;
__attribute__((naked))static void execute(void){__asm__ volatile("pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n subl $64,%esp\n movl _scale,%eax\n movl %eax,0x24(%esp)\n movl _staff_pointer,%edx\n movl $0x1234,%edi\n movl $0x1235,%ebx\n cmpl $0,_same\n je 1f\n movl %edi,%ebx\n 1: call *_entry\n movl %eax,_bound\n addl $64,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
int main(int argc,char**argv){
 if(argc!=3)die("usage");image=map_image(argv[1]);
 const uint32_t sites[]={0x6e99a5,0x94606f,0x94607c,0x9461f5},targets[]={0x968940,0xde2f84,0xad6c28,0xad6c20};
 for(unsigned j=0;j<4;j++){if(get32(va(sites[j]))!=targets[j])die("relocation");put32(va(sites[j]),(uint32_t)va(targets[j]));}
 if(*(unsigned char*)va(0x6e99cb)!=0x50)die("stop");*(unsigned char*)va(0x6e99cb)=0xc3;entry=va(0x6e9993);
 unsigned char staff[110]={0};staff_pointer=staff;unsigned short old,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(old));
 FILE*f=fopen(argv[2],"wb");if(!f)die("output");uint32_t header[]={0x31574441,3072,24};fwrite(header,4,3,f);
 for(unsigned n=0;n<128;n++)for(unsigned box=0;box<2;box++)for(same=0;same<2;same++)for(unsigned pc=0;pc<3;pc++)for(unsigned flag=0;flag<2;flag++){
  scale=box?5:20;staff[0x5c]=n;put32(va(0xde2f84),flag);unsigned short cw,sw0,sw1;
  __asm__ volatile("fnclex; fldcw %1; fnstsw %0":"=m"(sw0):"m"(modes[pc]));execute();__asm__ volatile("fnstcw %0; fnstsw %1":"=m"(cw),"=m"(sw1));if(cw!=modes[pc]||((sw0^sw1)&0x3800))die("CW/TOP");
  uint32_t row[]={n,box,same,(unsigned[]){24,53,64}[pc],flag,bound};fwrite(row,4,6,f);
 }
 __asm__ volatile("fldcw %0"::"m"(old));if(fclose(f))die("close");return 0;
}
