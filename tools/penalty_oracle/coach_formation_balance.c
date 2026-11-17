/* Actual006E0A9A..006E0B81 with real CRT00945FF0; raw local-frame inputs. */
#define main scaling_main
#include "main.c"
#undef main
static uint32_t rd(const void*p){uint32_t v;memcpy(&v,p,4);return v;}
static void wr(void*p,uint32_t v){memcpy(p,&v,4);}
static unsigned char*image;
static LONG CALLBACK fault(EXCEPTION_POINTERS*p){fprintf(stderr,"formation balance fault=%08lx access=%08lx\n",(unsigned long)((unsigned char*)p->ExceptionRecord->ExceptionAddress-image+0x400000),(unsigned long)p->ExceptionRecord->ExceptionInformation[1]);ExitProcess(2);return EXCEPTION_CONTINUE_SEARCH;}
__attribute__((naked))static void invoke(void*frame __attribute__((unused)),void*entry __attribute__((unused))){__asm__ volatile(
 "pushl %ebp\n movl %esp,%ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl 8(%ebp),%eax\n movl 12(%ebp),%edx\n leal 4(%eax),%esp\n call *%edx\n fstp %st(0)\n leal -12(%ebp),%esp\n popl %edi\n popl %esi\n popl %ebx\n leave\n ret");}
#pragma pack(push,1)
typedef struct{uint32_t counts[4];uint64_t bias;int32_t sum,denominator;uint32_t style,pc;uint64_t result;}Row;
#pragma pack(pop)
int main(int argc,char**argv){
 if(argc!=3||sizeof(Row)!=48)die("formation balance usage");image=map_image(argv[1]);AddVectoredExceptionHandler(1,fault);
 const uint32_t relocs[][2]={
#include "coach_formation_balance_relocations.inc"
 {0x94606f,0xde2f84},{0x94607c,0xad6c28},{0x9461f5,0xad6c20},{0x94bd0c,0x9715dc},{0x94bd1c,0x9715cc},{0x94bd2d,0x9715ec}};
 for(unsigned j=0;j<sizeof(relocs)/sizeof(*relocs);j++){void*p=image+relocs[j][0]-0x400000;if(rd(p)!=relocs[j][1])die("formation balance operand fingerprint");wr(p,(uint32_t)(image+relocs[j][1]-0x400000));}
 wr(image+0x9e2f84,0);if(image[0x2e0b81]!=0x74)die("formation balance end fingerprint");image[0x2e0b81]=0xc3;
 static unsigned char storage[0x2000],before[0x100];unsigned char*frame=storage+0x1000;
 FILE*f=fopen(argv[2],"wb");uint32_t header[]={0x31424643,32768,48};if(!f||fwrite(header,4,3,f)!=3)die("formation balance header");unsigned short saved;__asm__ volatile("fnstcw %0":"=m"(saved));
 for(unsigned pc=1;pc<2;pc++)for(unsigned j=0;j<32768;j++){
  Row r={0};unsigned d=j%34,remaining=33-d,m=(j/34)%(remaining+1);remaining-=m;unsigned a=(j/1156)%(remaining+1),l=remaining-a;
  float counts[4]={d*0.5f,m*0.5f,a*0.5f,l*0.5f};memcpy(r.counts,counts,16);double bias=((int)(j%10000)-1000)/137.0;memcpy(&r.bias,&bias,8);
  r.sum=(int32_t)(j*7919%400001)-200000;r.denominator=2000+j*109%100000;r.style=j/5%7;r.pc=pc;
  memset(frame,0,0x100);memcpy(frame+0x18,&counts[0],4);memcpy(frame+0x20,&counts[1],4);memcpy(frame+0x44,&counts[2],4);memcpy(frame+0x28,&counts[3],4);memcpy(frame+0x30,&r.bias,8);memcpy(frame+0x24,&r.sum,4);memcpy(frame+0x60,&r.denominator,4);frame[0x1f]=r.style;wr(frame+0x40,(uint32_t)&r.result);wr(frame+0x48,0xffffffff);memcpy(before,frame,0x100);
  unsigned short cw=(unsigned short[]){0x7f,0x27f,0x37f}[pc],sw0,sw1,after;__asm__ volatile("fnclex;fldcw %1;fnstsw %0":"=m"(sw0):"m"(cw));invoke(frame,image+0x2e0a9a);__asm__ volatile("fnstcw %0;fnstsw %1":"=m"(after),"=m"(sw1));if(after!=cw||((sw0^sw1)&0x3800))die("formation balance CW/TOP");
  // Only the bounded body's documented difference local+3C and return slot
  // may change; caller inputs remain untouched.
  memcpy(before,frame,4);memcpy(before+0x3c,frame+0x3c,4);if(memcmp(before,frame,0x100))die("formation balance frame footprint");
  if(fwrite(&r,sizeof(r),1,f)!=1)die("formation balance row");
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(f))die("formation balance close");fprintf(stderr,"completed formation balance32768\n");return 0;
}
