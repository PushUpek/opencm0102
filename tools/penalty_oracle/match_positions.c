#define CM_BASE_NO_MAIN
#include "base.c"
static int16_t run_full(unsigned char *object,unsigned short cw,unsigned update) {
    unsigned short before,after;
    void *entry=fragment;
    __asm__ volatile("fnstcw %0" : "=m"(before));
    __asm__ volatile("fldcw %0" :: "m"(cw));
    __asm__ volatile("subl $64, %%esp\n\tmovb %%al, 24(%%esp)\n\tcall *%%edi\n\taddl $64, %%esp"
        : "+a"(update),"+D"(entry) : "S"(object) : "ebx","ecx","edx","memory","cc","st","st(1)");
    __asm__ volatile("fnstcw %0" : "=m"(after));
    __asm__ volatile("fldcw %0" :: "m"(before));
    if(after!=cw) die("full fragment changed control word");
    int16_t result;memcpy(&result,object+0x37,2);return result;
}


typedef uint16_t (__attribute__((thiscall)) *Reader)(void *,void *);
static void read_tactic(FILE *in,unsigned char *t) {
 uint32_t n;unsigned char data[4096];
 if(fread(&n,4,1,in)!=1 || n<1373 || n>sizeof(data) || fread(data,1,n,in)!=n)die("read tactic");
 memcpy(t+0x12d,data+258,22);memcpy(t+0x14e,data+291,22);
}
int main(int argc,char **argv) {
 if(argc!=4)die("usage: match positions original bundle output");
    unsigned char *image=map_image(argv[1]);
    fragment=image+0x2eecbe;
    uint32_t sites[]={0x6eecd7,0x6eecdd,0x6ef036,0x6ef03c,0x6ef042,0x6ef08a,
                     0x6ef216,0x6ef258,0x6ef29a,0x6ef2e9,0x6ef32f,0x6ef42c};
    for(unsigned i=0;i<sizeof(sites)/sizeof(*sites);i++) {
        uint32_t address;memcpy(&address,image+sites[i]-0x400000+2,4);
        if(address<0x960000 || address>0x970000)die("unexpected full constant");
        address=(uint32_t)image+address-0x400000;
        memcpy(image+sites[i]-0x400000+2,&address,4);
    }
    FlushInstructionCache(GetCurrentProcess(),image+0x2eecbe,0x930);
    unsigned char object[512]={0},attributes[128]={0};
    unsigned char *match=calloc(1,0x10000);if(!match)die("allocate context");
    uint32_t ptr=(uint32_t)attributes;memcpy(object+0x6d,&ptr,4);
    ptr=(uint32_t)match;memcpy(object+0x19e,&ptr,4);
    for(int side=0;side<2;side++) {
        ptr=(uint32_t)(match+0x930f+side*0x18e3);memcpy(match+0x8ebc+side*4,&ptr,4);
        ptr=(uint32_t)(match+0x9330+side*0x18e3);memcpy(match+0x8ec4+side*4,&ptr,4);
    }

 FILE *in=fopen(argv[2],"rb"),*out=fopen(argv[3],"wb");if(!in||!out)die("open");
 Reader readers[3]={(Reader)(image+0x2c38c0),(Reader)(image+0x2c38f0),(Reader)(image+0x2c3920)};
 uint32_t count;if(fread(&count,4,1,in)!=1 || count>1000)die("count");
 unsigned short modes[]={0x007f,0x027f,0x037f};
 for(uint32_t i=0;i<count;i++) {
  for(int side=0;side<2;side++)read_tactic(in,match+0x91e2+side*0x18e3);
  for(int side=0;side<2;side++)for(int slot=0;slot<256;slot++)for(int alt=0;alt<256;alt++) {
   object[0x27]=side;object[0x19]=slot;object[0x1a]=alt;
   for(int r=0;r<3;r++){uint16_t v=readers[r](match,object);if(fwrite(&v,2,1,out)!=1)die("write reader");}
  }
  for(int mode=0;mode<3;mode++)for(int profile=0;profile<16;profile++)for(int side=0;side<2;side++)for(int slot=0;slot<11;slot++)for(int flags=0;flags<4;flags++) {
   object[0x27]=side;object[0x19]=slot;object[0x1a]=(slot+5)%11;
   for(int j=0;j<12;j++)attributes[0xf+j]=profile==0?0:profile==1?20:(profile*7+j*11+profile*j*3)%21;
   uint64_t flag=(flags&1)?UINT64_C(0xfedcba9800200001):UINT64_C(0xfedcba9800000001);
   memcpy(match+0xaa6d+side*0x18e3+slot*8,&flag,8);
   float versatility=1+(profile+slot)%20;memcpy(object+0xed,&versatility,4);
   unsigned char initial=(unsigned char)(254+profile*23);match[0xaf]=initial;match[0xb0]=initial;
   int16_t v=run_full(object,modes[mode],(flags>>1)&1);
   if(match[0xaf+1-side]!=initial)die("other side counter changed");
   if(fwrite(&v,2,1,out)!=1 || fwrite(match+0xaf,1,2,out)!=2)die("write penalty");
  }
 }
 if(fclose(in)||fclose(out))die("close");free(match);VirtualFree(image,0,MEM_RELEASE);
 fprintf(stderr,"completed %lu match position pairs\n",(unsigned long)count);return 0;
}
