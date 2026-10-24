/* Native66F4E0+9470CE+947C67, original English fallback, six templates
 * with one name and no grammatical braces. No formatter adapter. */
#define CRT_HEAP_LIBRARY
#include "crt_heap.c"
static LONG WINAPI localization_fault(EXCEPTION_POINTERS*e){fprintf(stderr,"localization fault va=%08lx\n",e->ContextRecord->Eip-(DWORD)image+0x400000);ExitProcess(2);return EXCEPTION_CONTINUE_SEARCH;}
int main(int argc,char**argv){if(argc!=3)die("usage");image=map_image(argv[1]);AddVectoredExceptionHandler(1,localization_fault);const uint32_t rel[][2]={
#include "localization_relocations.inc"
#include "diagnostic_text_relocations.inc"
#include "crt_memcpy_relocations.inc"
};for(unsigned j=0;j<sizeof(rel)/sizeof(*rel);j++){uint32_t old=get32(va(rel[j][0]));if(old!=rel[j][1]&&old!=(uint32_t)va(rel[j][1]))die("reloc");put32(va(rel[j][0]),(uint32_t)va(rel[j][1]));}put32(va(0xad8fd0),(uint32_t)va(get32(va(0xad8fd0))));put32(va(0xb679f4),0);
const uint32_t keys[]={0x988170,0x9881a0,0x9881d4,0x988208,0x988248,0x9884cc};const char*names[]={"","A","Al","Alan Shearer","O'Brien","100% Fit","two  spaces","ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789X"};FILE*f=fopen(argv[2],"wb");if(!f)die("out");uint32_t hdr[]={0x31504c43,96,1100};fwrite(hdr,4,3,f);
for(unsigned k=0;k<96;k++){uint32_t header[]={k,keys[k/8%6],k/48?0:0xffffffff};char name[64]={0},out[1024];strcpy(name,names[k%8]);memset(out,0xa5,sizeof(out));put32(va(0x9eb2dc),header[2]);uint32_t before=seh();unsigned short cw0,cw1,sw0,sw1;__asm__ volatile("fnstcw %0;fnstsw %1":"=m"(cw0),"=m"(sw0));void*p=((void*(__cdecl*)(void*,const char*,...))va(0x66f4e0))(out,va(header[1]),name);__asm__ volatile("fnstcw %0;fnstsw %1":"=m"(cw1),"=m"(sw1));if(p!=out||before!=seh()||cw0!=cw1||((sw0^sw1)&0x3800)||!memchr(out,0,sizeof(out)))die("formatter contract");if(fwrite(header,sizeof(header),1,f)!=1||fwrite(name,sizeof(name),1,f)!=1||fwrite(out,sizeof(out),1,f)!=1)die("write");}if(fclose(f))die("close");return 0;}
