#define main scaling_main
#include "main.c"
#undef main
static int score(void *entry,unsigned char *staff,int field,unsigned short cw) {
 unsigned short before,after;int result;
 __asm__ volatile("fnstcw %0":"=m"(before));__asm__ volatile("fldcw %0"::"m"(cw));
 __asm__ volatile("pushl %3\n\tpushl %2\n\tcall *%1\n\taddl $8,%%esp"
 :"=a"(result):"D"(entry),"S"(staff),"b"(field):"ecx","edx","memory","cc","st","st(1)");
 __asm__ volatile("fnstcw %0":"=m"(after));__asm__ volatile("fldcw %0"::"m"(before));if(after!=cw)die("cw changed");return (int8_t)result;
}
int main(int argc,char **argv) {
 if(argc!=3)die("usage");unsigned char *image=map_image(argv[1]);
 const uint32_t sites[]={0x544431,0x544437,0x544441,0x54444b,0x544451,0x544457,0x544466,0x544473,0x544482,0x54448c};
 for(unsigned i=0;i<sizeof(sites)/sizeof(*sites);i++){uint32_t a;memcpy(&a,image+sites[i]-0x400000+2,4);if(a<0x967000||a>0x96e000)die("constant");a=(uint32_t)image+a-0x400000;memcpy(image+sites[i]-0x400000+2,&a,4);}
 FlushInstructionCache(GetCurrentProcess(),image,0x700000);
 const unsigned short modes[]={0x007f,0x027f,0x037f};const int bytes[]={-128,-1,0,1,10,20,127};unsigned char staff[128]={0};
 FILE *out=fopen(argv[2],"wb");if(!out)die("open");
 for(int mode=0;mode<3;mode++)for(int bi=0;bi<7;bi++)for(int w=-32768;w<=32767;w++){
  int16_t word=w;memcpy(staff+4,&word,2);int8_t result=score(image+0x144410,staff,bytes[bi],modes[mode]);if(fwrite(&result,1,1,out)!=1)die("write");
 }
 if(fclose(out))die("close");fprintf(stderr,"completed working staff score\n");return 0;
}
