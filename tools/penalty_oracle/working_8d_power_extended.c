#define main scaling_main
#include "main.c"
#undef main
static uint32_t evaluate(void *entry,unsigned char *object,int high,unsigned short cw) {
 unsigned short before,after;
 __asm__ volatile("fnstcw %0":"=m"(before));__asm__ volatile("fldcw %0"::"m"(cw));
 __asm__ volatile("pushl %%ebp\n\txorl %%ebp,%%ebp\n\tsubl $96,%%esp\n\tcall *%%edi\n\taddl $96,%%esp\n\tpopl %%ebp"
 :"+b"(high),"+D"(entry):"S"(object):"eax","ecx","edx","memory","cc","st","st(1)");
 __asm__ volatile("fnstcw %0":"=m"(after));__asm__ volatile("fldcw %0"::"m"(before));if(after!=cw)die("cw changed");uint32_t result;memcpy(&result,object+0x8d,4);return result;
}
static uint32_t input_bits(unsigned i) {
 unsigned j=i&16383;
 switch(i>>14) {
 case 0:return 0x41800000+j;
 case 1:return 0x42000000-8192+j;
 case 2:return 0x47800000-16383+j;
 default:return 0x41800000+(uint32_t)(((uint64_t)j*1664525+1013904223)%0x6000001);
 }
}
#define POWER_CASES (65536u+12u*65536u+15u*2049u+131072u)
static uint32_t extended_bits(unsigned i) {
 if(i<65536)return input_bits(i);i-=65536;
 if(i<12u*65536u){unsigned band=i/65536u,j=i%65536u;return ((131u+band)<<23)+j*128u+((j*73u)&127u);}i-=12u*65536u;
 if(i<15u*2049u){unsigned k=1+i/2049u;float center=(float)(16u+k*k*k*k);uint32_t b;memcpy(&b,&center,4);return b+(i%2049u)-1024u;}i-=15u*2049u;
 uint32_t x=i+0x9e3779b9u;x^=x>>16;x*=0x7feb352du;x^=x>>15;x*=0x846ca68bu;x^=x>>16;return 0x41800001u+x%0x6000000u;
}
int main(int argc,char **argv) {
 if(argc!=3)die("usage");unsigned char *image=map_image(argv[1]);
 const uint32_t sites[]={0x6eccbc,0x6eccd3,0x6eccd9,0x6ecce4};
 for(unsigned i=0;i<sizeof(sites)/sizeof(*sites);i++){uint32_t a;memcpy(&a,image+sites[i]-0x400000+2,4);if(a<0x967000||a>0x96e000)die("constant");a=(uint32_t)image+a-0x400000;memcpy(image+sites[i]-0x400000+2,&a,4);}
 const uint32_t globals[]={0x94606f,0x94608c,0x94607c,0x946099};
 for(unsigned i=0;i<sizeof(globals)/sizeof(*globals);i++){uint32_t a;memcpy(&a,image+globals[i]-0x400000,4);if(a!=0xde2f84&&a!=0xad6c28)die("pow global");a=(uint32_t)image+a-0x400000;memcpy(image+globals[i]-0x400000,&a,4);}
 uint32_t runtime_mode;memcpy(&runtime_mode,image+0x9e2f84,4);if(runtime_mode!=0)die("unsupported CRT runtime mode");
 image[0x2eccf0]=0xc3;FlushInstructionCache(GetCurrentProcess(),image,0x700000);
 const unsigned short modes[]={0x007f,0x027f,0x037f};unsigned char object[512]={0};
 FILE *out=fopen(argv[2],"wb");if(!out)die("open");
 for(int mode=0;mode<3;mode++)for(unsigned i=0;i<POWER_CASES;i++)for(int high=0;high<2;high++) {
  uint32_t bits=extended_bits(i);memcpy(object+0x8d,&bits,4);uint32_t value=evaluate(image+0x2eccb6,object,high,modes[mode]);
  if(fwrite(&value,4,1,out)!=1)die("write");
 }
 if(fclose(out))die("close");fprintf(stderr,"completed working 8d power extended\n");return 0;
}
