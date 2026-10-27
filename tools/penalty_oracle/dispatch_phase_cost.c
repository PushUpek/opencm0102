/* 007130BA..007130CF: actual CRT pow, multiply by the original double, FTOL.
 * Keep the f80 result on-stack until the original multiply/FTOL; no FSTP64. */
#define main unused_penalty_main
#include "main.c"
#undef main
static void rebase(unsigned char *image,unsigned offset,uint32_t expected){uint32_t v;memcpy(&v,image+offset,4);if(v!=expected)die("phase relocation");v=(uint32_t)image+expected-0x400000;memcpy(image+offset,&v,4);}
int main(int argc,char **argv){
 if(argc!=3)die("phase cost usage");unsigned char *image=map_image(argv[1]);
 rebase(image,0x54606f,0xde2f84);rebase(image,0x54607c,0xad6c28);rebase(image,0x5461f5,0xad6c20);
 double exponent,multiplier;memcpy(&exponent,image+0x568930,8);memcpy(&multiplier,image+0x56d828,8);if(exponent!=3.||multiplier!= -200.)die("phase constants");
 void *power=image+0x545ff0,*ftol=image+0x545640;unsigned short saved,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(saved));
 FILE *f=fopen(argv[2],"wb");if(!f)die("phase output");uint32_t header[]={0x31504344,1536,24};fwrite(header,4,3,f);
 for(int phase= -128;phase<=127;phase++)for(unsigned pc=0;pc<3;pc++)for(uint32_t flag=0;flag<2;flag++){
  memcpy(image+0x9e2f84,&flag,4);unsigned short cw,before,after;int32_t cost;
  __asm__ volatile("fnclex\n fldcw %1\n fnstsw %0":"=m"(before):"m"(modes[pc]):"memory");
  __asm__ volatile("fildl %1\n fldl %2\n call *%%edi\n fmull %3\n call *%%esi":"=a"(cost):"m"(phase),"m"(exponent),"m"(multiplier),"D"(power),"S"(ftol):"ecx","edx","memory","cc","st","st(1)","st(2)","st(3)");
  __asm__ volatile("fnstcw %0\n fnstsw %1":"=m"(cw),"=m"(after));if(cw!=modes[pc]||((before^after)&0x3800))die("phase CW/TOP");
  uint32_t row[]={(uint32_t)phase,(uint32_t[]){24,53,64}[pc],flag,(uint32_t)cost,cw,(before^after)&0x3800};if(fwrite(row,4,6,f)!=6)die("phase write");
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(ferror(f)||fclose(f))die("phase close");return 0;
}
