#define main scaling_main
#include "main.c"
#undef main

static uint32_t evaluate(void *entry,unsigned char *object,uint32_t modifier,unsigned short cw,int offset) {
 unsigned short before,after;__asm__ volatile("fnstcw %0":"=m"(before));
 __asm__ volatile("fldcw %0"::"m"(cw));
 __asm__ volatile("pushl %%ebp\n\txorl %%ebp, %%ebp\n\tsubl $96, %%esp\n\tmovl %%eax,16(%%esp)\n\tcall *%%edi\n\taddl $96, %%esp\n\tpopl %%ebp"
 : "+a"(modifier),"+D"(entry):"S"(object):"ebx","ecx","edx","memory","cc","st","st(1)");
 __asm__ volatile("fnstcw %0":"=m"(after));__asm__ volatile("fldcw %0"::"m"(before));
 if(after!=cw)die("control word changed");
 uint32_t result;memcpy(&result,object+offset,4);return result;
}
static void one(FILE *out,unsigned char *image,unsigned char *object,unsigned char *attributes,unsigned char *match,int ci,int mod,int raw,uint16_t mask,unsigned short cw) {
 const uint32_t mods[]={0,0x80000000,0x2f800000,0xaf800000,0x3dcccccd,0xbdcccccd,0x3eb33333,0xbeb33333,0x3f000001,0xbf000001,0x41800001,0xc1800001,0x47800000,0xc7800000,0x37800001,0xb7800001};
 const int16_t commons[]={-32768,-1,0,1,150,151,32766,32767};
 int side=ci%2,slot=mod==1?-1:mod==2?11:raw%11;uint32_t ptr=mod==0?0:(uint32_t)match;memcpy(object+0x19e,&ptr,4);object[0x27]=side;object[0x19]=slot;
 memcpy(object+0x3b,&commons[ci],2);attributes[0x26]=(unsigned char)raw;
 for(int s=0;s<2;s++)for(int j=0;j<11;j++){uint16_t m=s==side?mask:(uint16_t)~mask;memcpy(match+0x930f+s*0x18e3+j*2,&m,2);}
 uint32_t result=evaluate(image+0x2ecd32,object,mods[mod],cw,0x95);if(fwrite(&result,4,1,out)!=1)die("write");
}
int main(int argc,char **argv) {
 if(argc!=3)die("usage");unsigned char *image=map_image(argv[1]);
 const uint32_t sites[]={0x6ecd39,0x6ecd6b,0x6ecda5,0x6ecdb7};
 for(unsigned i=0;i<sizeof(sites)/sizeof(*sites);i++){uint32_t a;memcpy(&a,image+sites[i]-0x400000+2,4);if(a<0x967000||a>0x96e000)die("constant");a=(uint32_t)image+a-0x400000;memcpy(image+sites[i]-0x400000+2,&a,4);}
 image[0x2ecdca]=0xc3;FlushInstructionCache(GetCurrentProcess(),image,0x700000);
 unsigned char object[512]={0},attributes[128]={0},*match=calloc(1,0x10000);if(!match)die("match");uint32_t ptr=(uint32_t)attributes;memcpy(object+0x6d,&ptr,4);
 for(int side=0;side<2;side++){ptr=(uint32_t)(match+0x930f+side*0x18e3);memcpy(match+0x8ebc+side*4,&ptr,4);}
 const unsigned short modes[]={0x007f,0x027f,0x037f};FILE *out=fopen(argv[2],"wb");if(!out)die("open");
 for(int mode=0;mode<3;mode++){
  for(int ci=0;ci<8;ci++)for(int mod=0;mod<16;mod++)for(int raw=0;raw<256;raw++)one(out,image,object,attributes,match,ci,mod,raw,(uint16_t)(raw+(mod<<8)),modes[mode]);
  for(int mask=0;mask<65536;mask++)one(out,image,object,attributes,match,mask%8,3+mask%13,(mask*29)&255,(uint16_t)mask,modes[mode]);
 }
 if(fclose(out))die("close");free(match);fprintf(stderr,"completed working 95\n");return 0;
}
