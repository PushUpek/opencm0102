/* Actual006E0609..006E0B81 with real CRT00945FF0; raw local-frame inputs. */
#define main scaling_main
#include "main.c"
#undef main
static uint32_t rd(const void*p){uint32_t v;memcpy(&v,p,4);return v;}
static void wr(void*p,uint32_t v){memcpy(p,&v,4);}
static unsigned char*image;
static LONG CALLBACK fault(EXCEPTION_POINTERS*p){fprintf(stderr,"formation balance fault=%08lx access=%08lx\n",(unsigned long)((unsigned char*)p->ExceptionRecord->ExceptionAddress-image+0x400000),(unsigned long)p->ExceptionRecord->ExceptionInformation[1]);ExitProcess(2);return EXCEPTION_CONTINUE_SEARCH;}
__attribute__((naked))static void invoke(void*frame __attribute__((unused)),void*entry __attribute__((unused))){__asm__ volatile(
 "pushl %ebp\n movl %esp,%ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl 8(%ebp),%eax\n movl 12(%ebp),%edx\n movl %edx,0x6c(%eax)\n leal 4(%eax),%esp\n movl 0x68(%eax),%ecx\n movzbl 0x1f(%eax),%ebx\n xorl %edx,%edx\n call *0x6c(%eax)\n fstp %st(0)\n leal -12(%ebp),%esp\n popl %edi\n popl %esi\n popl %ebx\n leave\n ret");}
#pragma pack(push,1)
typedef struct{uint16_t primary[11],secondary[11];int32_t ratings[35];unsigned char statistics[40];int32_t denominator;uint32_t style;uint64_t result;}Row;
#pragma pack(pop)
int main(int argc,char**argv){
 if(argc!=3||sizeof(Row)!=240)die("formation template usage");
 image=map_image(argv[1]);AddVectoredExceptionHandler(1,fault);
 const uint32_t relocs[][2]={
#include "coach_formation_template_relocations.inc"
 {0x94606f,0xde2f84},{0x94607c,0xad6c28},{0x9461f5,0xad6c20},{0x94bd0c,0x9715dc},{0x94bd1c,0x9715cc},{0x94bd2d,0x9715ec}};
 for(unsigned j=0;j<sizeof(relocs)/sizeof(*relocs);j++){void*p=image+relocs[j][0]-0x400000;if(rd(p)!=relocs[j][1])die("formation template operand fingerprint");wr(p,(uint32_t)(image+relocs[j][1]-0x400000));}
 wr(image+0x9e2f84,0);if(image[0x2e0b81]!=0x74)die("formation template end fingerprint");image[0x2e0b81]=0xc3;
 static unsigned char storage[0x2000],manager[0x605],team[208],tactics[6371],before[6371];unsigned char*frame=storage+0x1000;
 wr(manager+0x5fd,1);wr(manager+0x5f9,(uint32_t)tactics);
 FILE*f=fopen(argv[2],"wb");uint32_t header[]={0x31544643,8192,240};if(!f||fwrite(header,4,3,f)!=3)die("formation template header");
 unsigned short saved;__asm__ volatile("fnstcw %0":"=m"(saved));
 for(unsigned j=0;j<8192;j++){
  Row r={0};
  for(unsigned k=0;k<11;k++){
   r.primary[k]=(uint16_t)((1u<<((j*17+k*7)%7))|(0x80u<<((j*31+k*3)%5)));
   r.secondary[k]=(uint16_t)(j%3?1u<<((j*23+k*5)%7):0);
   // Include multiple simultaneous bits to check native priority order.
   if(j%11==0)r.primary[k]|=0x10a;
   if(j%13==0)r.secondary[k]|=0x24;
   memcpy(tactics+0x12d+k*2,&r.primary[k],2);memcpy(tactics+0x14e + k*2,&r.secondary[k],2);
  }
  for(unsigned k=0;k<35;k++)r.ratings[k]=(int32_t)((j*7919+k*113)%60001)-20000;
  int16_t weight=(int16_t)(j*97);memcpy(r.statistics+2,&weight,2);
  for(unsigned k=0;k<3;k++){double metric=((int)((j*103+k*79)%10001)-2000)/997.0;memcpy(r.statistics+16+k*8,&metric,8);}
  r.denominator=2000+j*109%100000;r.style=j/5%7;wr(manager,(uint32_t)r.statistics);memcpy(before,tactics,6371);
  memset(frame,0,0x100);frame[0x1f]=(unsigned char)r.style;wr(frame+0x2c,(uint32_t)team);wr(frame+0x40,(uint32_t)&r.result);wr(frame+0x48,0xffffffff);wr(frame+0x60,(uint32_t)r.denominator);wr(frame+0x68,(uint32_t)manager);memcpy(frame+0x78,r.ratings,140);
  unsigned short cw=0x27f,sw0,sw1,after;__asm__ volatile("fnclex;fldcw %1;fnstsw %0":"=m"(sw0):"m"(cw));invoke(frame,image+0x2e0609);__asm__ volatile("fnstcw %0;fnstsw %1":"=m"(after),"=m"(sw1));
  if(after!=cw||((sw0^sw1)&0x3800))die("formation template CW/TOP");
  if(memcmp(before,tactics,6371)||memcmp(frame+0x78,r.ratings,140))die("formation template input footprint");
  if(fwrite(&r,sizeof(r),1,f)!=1)die("formation template row");
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(f))die("formation template close");fprintf(stderr,"completed formation template8192\n");return 0;
}
