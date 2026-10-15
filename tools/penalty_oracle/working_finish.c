#define main scaling_main
#include "main.c"
#undef main
static uint32_t evaluate(void *entry,unsigned char *object,int human,unsigned short cw) {
 unsigned short before,after;
 __asm__ volatile("fnstcw %0":"=m"(before));__asm__ volatile("fldcw %0"::"m"(cw));
 __asm__ volatile("pushl %%ebp\n\txorl %%ebp,%%ebp\n\tsubl $96,%%esp\n\tcall *%%edi\n\taddl $96,%%esp\n\tpopl %%ebp"
 :"+a"(human),"+D"(entry):"S"(object):"ebx","ecx","edx","memory","cc","st","st(1)");
 __asm__ volatile("fnstcw %0":"=m"(after));__asm__ volatile("fldcw %0"::"m"(before));if(after!=cw)die("cw changed");uint32_t result;memcpy(&result,object+0x7d,4);return result;
}
static void putptr(unsigned char *dst,void *p) {uint32_t v=(uint32_t)p;memcpy(dst,&v,4);}
static void one(FILE *out,unsigned char *image,unsigned char *object,unsigned char *match,unsigned char *leader,unsigned char *staff,int profile,int path,int raw,uint16_t mask,unsigned short cw) {
 const float bases[]={0,-0.0f,-0.225f,-0.1f,0.1f,-1.3f,20,65536,-65536,0.0000152587890625f,-0.0000152587890625f,5.5f,0.125f,-0.125f,1.0f,-1.0f};
 const int16_t words[]={-32768,-256,-128,-1,0,1,10,20,40,100,127,128,255,256,32766,32767};
 const int slots[]={0,10,-1,11,127,-128,1,5,9,2};
 int side=profile%2,slot=slots[path];object[0x27]=side;object[0x19]=(unsigned char)slot;
 int human=path==0?1:path==1?255:path==2?-1:0;
 int no_match=path==0;
 putptr(object+0x19e,no_match?NULL:match);
 putptr(match+0x904d+side*0xd0,path==3?NULL:leader);
 putptr(leader+0x69,path==4?NULL:staff);
 memcpy(staff+4,&words[profile],2);staff[0x21]=(unsigned char)raw;
 for(int s=0;s<2;s++)for(int i=0;i<11;i++){uint16_t m=s==side?mask:(uint16_t)~mask;memcpy(match+0x930f+s*0x18e3+i*2,&m,2);}
 memcpy(object+0x7d,&bases[profile],4);
 uint32_t result=evaluate(image+0x2ecb0c,object,human,cw);
 if(fwrite(&result,4,1,out)!=1)die("write");
}
int main(int argc,char **argv) {
 if(argc!=3)die("usage");unsigned char *image=map_image(argv[1]);
 const uint32_t sites[]={0x544431,0x544437,0x544441,0x54444b,0x544451,0x544457,0x544466,0x544473,0x544482,0x54448c,0x6ecb52,0x6ecb60,0x6ecb6c,0x6ecbaf,0x6ecbbb,0x6ecbc1};
 for(unsigned i=0;i<sizeof(sites)/sizeof(*sites);i++){uint32_t a;memcpy(&a,image+sites[i]-0x400000+2,4);if(a<0x967000||a>0x96e000)die("constant");a=(uint32_t)image+a-0x400000;memcpy(image+sites[i]-0x400000+2,&a,4);}
 image[0x2ecbca]=0xc3;FlushInstructionCache(GetCurrentProcess(),image,0x700000);
 unsigned char object[512]={0},leader[128]={0},staff[128]={0};unsigned char *match=calloc(1,0x10000);if(!match)die("allocate");
 for(int s=0;s<2;s++)putptr(match+0x8ebc+s*4,match+0x930f+s*0x18e3);
 const unsigned short modes[]={0x007f,0x027f,0x037f};
 FILE *out=fopen(argv[2],"wb");if(!out)die("open");
 for(int mode=0;mode<3;mode++) {
  for(int profile=0;profile<16;profile++)for(int path=0;path<10;path++)for(int raw=0;raw<256;raw++)one(out,image,object,match,leader,staff,profile,path,raw,(uint16_t)(raw+(profile<<8)),modes[mode]);
  for(int mask=0;mask<65536;mask++)one(out,image,object,match,leader,staff,mask%16,6+mask%4,(mask*29)&255,(uint16_t)mask,modes[mode]);
 }
 if(fclose(out))die("close");free(match);fprintf(stderr,"completed working finish\n");return 0;
}
