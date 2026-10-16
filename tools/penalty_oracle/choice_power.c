/* Reachable positive integer domain of 006C76A1..006C76BD. */
#define main unused_penalty_main
#include "main.c"
#undef main
#pragma pack(push,1)
typedef struct {uint8_t count,pc,math_flag,depth,sticky;int32_t result;unsigned char power[10],scaled[10];} Row;
#pragma pack(pop)
unsigned char observed_power[10],observed_scaled[10];void *power_trampoline;
__attribute__((naked)) static void observe_power(void){__asm__ volatile("fstpt _observed_power\n fldt _observed_power\n jmp *_power_trampoline");}
__attribute__((naked)) static void observe_scaled(void){__asm__ volatile("fstpt _observed_scaled\n fldt _observed_scaled\n ret");}
static void put32(unsigned char *p,uint32_t v){memcpy(p,&v,4);}
static void rebase(unsigned char *image,unsigned offset,uint32_t expected){uint32_t v;memcpy(&v,image+offset,4);if(v!=expected)die("relocation fingerprint");put32(image+offset,(uint32_t)image+expected-0x400000);}
static void call_patch(unsigned char *p,void *fn){p[0]=0xe8;put32(p+1,(uint32_t)fn-(uint32_t)(p+5));}
int main(int argc,char **argv){
 if(argc!=3||sizeof(Row)!=29)die("usage/layout");unsigned char *image=map_image(argv[1]);
 const unsigned char expected[]={0xdb,0x84,0x24,0x80,0,0,0,0xdd,0x05,0x30,0x89,0x96,0,0xe8,0x3d,0xe9,0x27,0,0xdc,0x0d,0xa8,0x88,0x96,0,0xe8,0x82,0xdf,0x27,0};if(memcmp(image+0x2c76a1,expected,sizeof(expected)))die("complete caller fingerprint");
 rebase(image,0x2c76aa,0x968930);rebase(image,0x2c76b5,0x9688a8);rebase(image,0x54606f,0xde2f84);rebase(image,0x54607c,0xad6c28);
 double exponent,scale;memcpy(&exponent,image+0x568930,8);memcpy(&scale,image+0x5688a8,8);if(exponent!=3||scale!=100)die("constants");
 // Masked exceptions and positive finite outputs cannot reach CRT error callbacks.
 unsigned char *multiply=image+0x2c76b3;
 if(memcmp(multiply,"\xdc\x0d",2)||memcmp(image+0x2c76be,"\x8b\xcf",2))die("fragment fingerprint");
 unsigned char *trampoline=VirtualAlloc(NULL,32,MEM_RESERVE|MEM_COMMIT,PAGE_EXECUTE_READWRITE);if(!trampoline)die("trampoline");memcpy(trampoline,multiply,6);call_patch(trampoline+6,observe_scaled);trampoline[11]=0xc3;power_trampoline=trampoline;call_patch(multiply,observe_power);multiply[5]=0x90;image[0x2c76be]=0xc3;
 unsigned char *fn=image+0x2c76a1;unsigned short old,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(old));FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x31575043,180,29};fwrite(header,4,3,out);
 for(unsigned count=0;count<3;count++)for(unsigned pc=0;pc<3;pc++)for(unsigned flag=0;flag<2;flag++)for(unsigned depth=0;depth<5;depth++)for(unsigned sticky=0;sticky<2;sticky++){
 Row r={0};r.count=count;r.pc=(uint8_t[]){24,53,64}[pc];r.math_flag=flag;r.depth=depth;r.sticky=sticky;put32(image+0x9e2f84,flag);int base=3-count,result;
 __asm__ volatile("fnclex\n fldcw %0"::"m"(modes[pc]));
 if(sticky){double a=1,b=3;__asm__ volatile("fldl %0\n fdivl %1\n fstp %%st(0)"::"m"(a),"m"(b):"st");}
 for(unsigned d=0;d<depth;d++){double sentinel=123+d;__asm__ volatile("fldl %0"::"m"(sentinel):"st");}
 unsigned short before,after,cw;__asm__ volatile("fnstsw %0":"=m"(before));
 // The original FILD reads its caller-local at ESP+80h. CALL pushes 4 bytes.
 __asm__ volatile("subl $144,%%esp\n movl %%ebx,124(%%esp)\n call *%%edi\n addl $144,%%esp":"=a"(result):"b"(base),"D"(fn):"ecx","edx","memory","cc","st","st(1)","st(2)","st(3)");
 __asm__ volatile("fnstsw %0\n fnstcw %1":"=m"(after),"=m"(cw));if(cw!=modes[pc]||((before^after)&0x3800))die("x87 control/stack");
 for(unsigned d=depth;d>0;d--){double sentinel;__asm__ volatile("fstpl %0":"=m"(sentinel)::"st");if(sentinel!=123+d-1)die("sentinel");}
 r.result=result;memcpy(r.power,observed_power,10);memcpy(r.scaled,observed_scaled,10);fwrite(&r,sizeof(r),1,out);
 }
 __asm__ volatile("fnclex\n fldcw %0"::"m"(old));if(ferror(out)||fclose(out))die("close");return 0;
}
