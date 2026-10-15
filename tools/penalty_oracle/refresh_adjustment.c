#define main scaling_main
#include "main.c"
#undef main
static int8_t evaluate(void *entry,unsigned char *object,void *match,int16_t value) {
 uint32_t a=(uint16_t)value,b=0;
 __asm__ volatile("cmpw $10, %%ax\n\tcall *%%edi"
 : "+a"(a),"+b"(b),"+D"(entry),"+c"(match):"S"(object):"edx","memory","cc");
 return (int8_t)b;
}
int main(int argc,char **argv) {
 if(argc!=3)die("usage: refresh adjustment original output");
 unsigned char *image=map_image(argv[1]);image[0x2ec4cd]=0xc3;
 FlushInstructionCache(GetCurrentProcess(),image+0x2ec3f0,0x100);
 unsigned char object[512]={0},staff[128]={0};unsigned char *match=calloc(1,0x10000);if(!match)die("allocate");
 uint32_t ptr=(uint32_t)staff;memcpy(object+0x69,&ptr,4);
 for(int side=0;side<2;side++){ptr=(uint32_t)(match+0x930f+side*0x18e3);memcpy(match+0x8ebc+side*4,&ptr,4);}
 FILE *out=fopen(argv[2],"wb");if(!out)die("open");
 const int masks[]={0,0,1,0x101};
 for(int axis=0;axis<2;axis++)for(int profile=0;profile<16;profile++)for(int mode=0;mode<4;mode++)for(int v=-32768;v<=32767;v++) {
  int16_t other=(int16_t)(profile*4703-32768),f33=axis?other:v,f31=axis?v:other;
  memcpy(object+0x33,&f33,2);memcpy(object+0x31,&f31,2);
  staff[0x58]=(unsigned char)(profile*17);staff[0x5a]=(unsigned char)(255-profile*13);staff[0x5b]=(unsigned char)(profile*29);
  int side=profile%2,slot=profile%11;object[0x27]=side;object[0x19]=slot;
  uint16_t mask=masks[mode];memcpy(match+0x930f+side*0x18e3+slot*2,&mask,2);
  int8_t result=evaluate(image+0x2ec3f0,object,mode?match:NULL,f33);
  if(fwrite(&result,1,1,out)!=1)die("write");
 }
 if(fclose(out))die("close");free(match);VirtualFree(image,0,MEM_RELEASE);fprintf(stderr,"completed refresh adjustment\n");return 0;
}
