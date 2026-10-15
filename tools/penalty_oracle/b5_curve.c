#define main scaling_main
#include "main.c"
#undef main
static uint32_t evaluate(void *entry,unsigned char *object,int high,unsigned short cw) {
 unsigned short before,after;
 __asm__ volatile("fnstcw %0":"=m"(before));__asm__ volatile("fldcw %0"::"m"(cw));
 __asm__ volatile("pushl %%ebp\n\txorl %%ebp,%%ebp\n\tsubl $96,%%esp\n\tcall *%%edi\n\taddl $96,%%esp\n\tpopl %%ebp"
 :"+b"(high),"+D"(entry):"S"(object):"eax","ecx","edx","memory","cc","st","st(1)");
 __asm__ volatile("fnstcw %0":"=m"(after));__asm__ volatile("fldcw %0"::"m"(before));if(after!=cw)die("cw changed");uint32_t result;memcpy(&result,object+0xb5,4);return result;
}
static uint32_t input_bits(unsigned i) {
 unsigned j=i&16383;
 switch(i>>14) {
 case 0:return j;
 case 1:return 0x3f800000u+j-8192u;
 case 2:return 0x41800000u+j-8192u;
 case 3:return 0x2f800000u+(uint32_t)(((uint64_t)j*1664525+1013904223)%0x18000001u);
 default:return 0x47800000u-16383u+j;
 }
}
int main(int argc,char **argv) {
 if(argc!=3)die("usage");unsigned char *image=map_image(argv[1]);
 const uint32_t sites[]={0x6ed02c,0x6ed037,0x6ed03d,0x6ed04b,0x6ed06a,0x6ed070,0x6ed07b};
 for(unsigned i=0;i<sizeof(sites)/sizeof(*sites);i++){uint32_t a;memcpy(&a,image+sites[i]-0x400000+2,4);if(a<0x967000||a>0x96e000)die("constant");a=(uint32_t)image+a-0x400000;memcpy(image+sites[i]-0x400000+2,&a,4);}
 const uint32_t globals[]={0x94606f,0x94608c,0x94607c,0x946099};
 for(unsigned i=0;i<sizeof(globals)/sizeof(*globals);i++){uint32_t a;memcpy(&a,image+globals[i]-0x400000,4);if(a!=0xde2f84&&a!=0xad6c28)die("pow global");a=(uint32_t)image+a-0x400000;memcpy(image+globals[i]-0x400000,&a,4);}
 uint32_t runtime_mode;memcpy(&runtime_mode,image+0x9e2f84,4);if(runtime_mode!=0)die("unsupported CRT runtime mode");
 image[0x2ed087]=0xc3;FlushInstructionCache(GetCurrentProcess(),image,0x700000);
 const unsigned short modes[]={0x007f,0x027f,0x037f};unsigned char object[512]={0};
 FILE *out=fopen(argv[2],"wb");if(!out)die("open");
 for(int mode=0;mode<3;mode++)for(unsigned i=0;i<81920;i++)for(int high=0;high<2;high++) {
  uint32_t bits=input_bits(i);memcpy(object+0xb5,&bits,4);uint32_t value=evaluate(image+0x2ed026,object,high,modes[mode]);
  if(fwrite(&value,4,1,out)!=1)die("write");
 }
 if(fclose(out))die("close");fprintf(stderr,"completed b5 curve\n");return 0;
}
