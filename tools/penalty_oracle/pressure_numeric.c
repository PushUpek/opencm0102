/* Execute original unlinked arithmetic 006BCD55..006BCD6D, not a C rewrite. */
#define main unused_penalty_main
#include "main.c"
#undef main
__attribute__((naked)) static int calculate(int value __attribute__((unused)),int divisor __attribute__((unused)),void *code __attribute__((unused))){
 __asm__ volatile(".intel_syntax noprefix\n push ebx\n push esi\n push edi\n mov ebx,[esp+16]\n mov eax,[esp+20]\n mov edi,[esp+24]\n sub esp,0x80\n mov [esp+0x3c],ebx\n call edi\n add esp,0x80\n pop edi\n pop esi\n pop ebx\n ret\n .att_syntax prefix");
}
int main(int argc,char **argv){
 if(argc!=3)die("usage pressure_numeric original output");unsigned char *image=map_image(argv[1]);uint32_t operand;memcpy(&operand,image+0x2bcd5f,4);if(operand!=0x96d2e0 || image[0x2bcd6e]!=0x8b)die("numeric fingerprint");operand=(uint32_t)(image+0x56d2e0);memcpy(image+0x2bcd5f,&operand,4);image[0x2bcd6e]=0xc3;FlushInstructionCache(GetCurrentProcess(),image,0x600000);
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x314e5250,3146112};fwrite(header,4,2,out);
 unsigned short old,cw,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(old));
 for(int mode=0;mode<3;mode++){
  __asm__ volatile("fldcw %0"::"m"(modes[mode]));unsigned short before,after;__asm__ volatile("fnstsw %0":"=m"(before));
  for(int value=-4096;value<=4096;value++)for(int divisor=1;divisor<=128;divisor++){int result=calculate(value,divisor,image+0x2bcd55);if(fwrite(&result,4,1,out)!=1)die("write");}
  __asm__ volatile("fnstcw %0\n fnstsw %1":"=m"(cw),"=m"(after));if(cw!=modes[mode] || ((before^after)&0x3800))die("x87 change");
 }
 __asm__ volatile("fldcw %0"::"m"(old));if(fclose(out))die("close");fprintf(stderr,"pressure numeric cases=3146112\n");return 0;
}
