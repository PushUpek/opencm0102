/* Original English/default formatter and grammar, all current3013 keys. */
#define CRT_HEAP_LIBRARY
#include "crt_heap.c"
static LONG WINAPI multi_fault(EXCEPTION_POINTERS*e){fprintf(stderr,"multi fault va=%08lx\n",e->ContextRecord->Eip-(DWORD)image+0x400000);ExitProcess(2);return EXCEPTION_CONTINUE_SEARCH;}
int main(int argc,char**argv){if(argc!=3)die("usage");image=map_image(argv[1]);AddVectoredExceptionHandler(1,multi_fault);const uint32_t rel[][2]={
#include "localization_relocations.inc"
#include "grammar_english_relocations.inc"
#include "diagnostic_text_relocations.inc"
#include "crt_memcpy_relocations.inc"
};for(unsigned j=0;j<sizeof(rel)/sizeof(*rel);j++){uint32_t old=get32(va(rel[j][0]));if(old!=rel[j][1]&&old!=(uint32_t)va(rel[j][1]))die("reloc");put32(va(rel[j][0]),(uint32_t)va(rel[j][1]));}put32(va(0xad8fd0),(uint32_t)va(get32(va(0xad8fd0))));put32(va(0xb679f4),0);put32(va(0xde3048),0);
const uint32_t keys[]={0x98811c,0x988170,0x9881a0,0x9881d4,0x988208,0x988248,0x988310,0x9883e0,0x9884cc,0x9885a4,0x988698,0x9887bc,0x9888b4,0x988990,0x988a88,0x988b9c,0x988ccc};const char*names[][3]={{"Player","Liverpool","England"},{"James","Arsenal","Italy"},{"O'Brien","Paris","USA"},{"100% Fit","two  spaces","Germany"},{"  ALAN","JAMES","France"},{"A","Aston Villa","Japan"},{"abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789X","Norwich","Spain"},{"shearer","Newcastle","Brazil"}};
FILE*f=fopen(argv[2],"wb");if(!f)die("out");uint32_t hdr[]={0x314d4c43,272,1236};fwrite(hdr,4,3,f);
for(unsigned k=0;k<272;k++){uint32_t head[]={k,keys[k/8%17],k/136?0xffffffff:0,0,0};char args[3][64]={{0}},out[1024];for(unsigned j=0;j<3;j++)strcpy(args[j],names[k%8][j]);memset(out,0xa5,1024);put32(va(0x9eb2dc),head[2]);uint32_t before=seh();unsigned short cw0,cw1,sw0,sw1;__asm__ volatile("fnstcw %0;fnstsw %1":"=m"(cw0),"=m"(sw0));const char*key=va(head[1]);unsigned grammar=0;for(const char*p=key;*p;p++)grammar+=*p=='{';grammar/=2;void*ret;
 if(grammar==0)ret=((void*(__cdecl*)(void*,const char*,...))va(0x66f4e0))(out,key,args[0],args[1],args[2]);
 else if(grammar==1)ret=((void*(__cdecl*)(void*,const char*,...))va(0x66f4e0))(out,key,100,100,args[0],args[1],args[2]);
 else if(grammar==2)ret=((void*(__cdecl*)(void*,const char*,...))va(0x66f4e0))(out,key,100,100,100,100,args[0],args[1],args[2]);else die("grammar count");__asm__ volatile("fnstcw %0;fnstsw %1":"=m"(cw1),"=m"(sw1));if((char*)ret<out||(char*)ret>out+1||before!=seh()||cw0!=cw1||((sw0^sw1)&0x3800)||!memchr(out,0,sizeof(out))){fprintf(stderr,"case=%u ret=%p out=%p seh=%x/%x cw=%x/%x sw=%x/%x\n",k,ret,out,before,seh(),cw0,cw1,sw0,sw1);die("contract");}head[3]=strlen(out);head[4]=(uint32_t)((char*)ret-out);if(fwrite(head,sizeof(head),1,f)!=1||fwrite(args,sizeof(args),1,f)!=1||fwrite(out,sizeof(out),1,f)!=1)die("write");}if(fclose(f))die("close");return 0;}
