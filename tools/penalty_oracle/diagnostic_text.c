/* Actual splitpath944CFF, version90D130 and sprintf944C9F/947C67. No GUI. */
#define CRT_HEAP_LIBRARY
#include "crt_heap.c"
static LONG WINAPI fault_info(EXCEPTION_POINTERS*e){fprintf(stderr,"diagnostic fault va=%08lx eax=%08lx ebx=%08lx ecx=%08lx edx=%08lx\n",e->ContextRecord->Eip-(DWORD)image+0x400000,e->ContextRecord->Eax,e->ContextRecord->Ebx,e->ContextRecord->Ecx,e->ContextRecord->Edx);ExitProcess(2);return EXCEPTION_CONTINUE_SEARCH;}
#pragma pack(push,1)
typedef struct{uint32_t k,line,length;char path[256],drive[256],dir[256],name[256],ext[256],text[512];}TextRow;
#pragma pack(pop)
int main(int argc,char**argv){
 if(argc!=3)die("usage");image=map_image(argv[1]);AddVectoredExceptionHandler(1,fault_info);const uint32_t rel[][2]={
#include "diagnostic_text_relocations.inc"
#include "crt_memcpy_relocations.inc"
 };for(unsigned j=0;j<sizeof(rel)/sizeof(*rel);j++){if(get32(va(rel[j][0]))!=rel[j][1])die("relocation");put32(va(rel[j][0]),(uint32_t)va(rel[j][1]));}
 put32(va(0xad8fd0),(uint32_t)va(get32(va(0xad8fd0))));
 FILE*f=fopen(argv[2],"wb");if(!f)die("out");uint32_t header[]={0x31545844,256,sizeof(TextRow)};fwrite(header,4,3,f);
 const char*paths[]={"E:\\dev\\CM3\\cm3 00-01\\cm3\\code\\news.cpp","news.cpp","C:news.cpp","/tmp/cm/news.cpp","C:\\dir.with.dot\\news.cpp","C:\\news",".hidden","C:\\dir\\name.part.cpp","","C:\\dir\\","abc.","a/b\\c.cpp","C:\\CM 01 02\\news.cpp","Z:/Mixed/path/file.CPP","name..ext","no_extension"};
 for(uint32_t k=0;k<256;k++){
  TextRow r={0};r.k=k;r.line=(uint32_t[]){0,8045,8349,6355,0x7fffffff,0x80000000,0xffffffff,123456789}[k%8];strcpy(r.path,paths[k/16]);memset(r.drive,0xa5,256);memset(r.dir,0xa5,256);memset(r.name,0xa5,256);memset(r.ext,0xa5,256);memset(r.text,0xa5,512);
  unsigned short cw0,cw1,sw0,sw1;uint32_t seh0=seh();__asm__ volatile("fnstcw %0;fnstsw %1":"=m"(cw0),"=m"(sw0));
  ((void(__cdecl*)(const char*,char*,char*,char*,char*))va(0x944cff))(r.path,r.drive,r.dir,r.name,r.ext);
  const char*version=((const char*(__cdecl*)(void))va(0x90d130))();r.length=((int(__cdecl*)(char*,const char*,...))va(0x944c9f))(r.text,(const char*)va(0x9870e8),version,r.name,r.ext,r.line);
  __asm__ volatile("fnstcw %0;fnstsw %1":"=m"(cw1),"=m"(sw1));if(cw0!=cw1||((sw0^sw1)&0x3800)||seh()!=seh0||strlen(r.text)!=r.length)die("text contract");if(fwrite(&r,sizeof(r),1,f)!=1)die("write");
 }
 if(fclose(f))die("close");VirtualFree(image,0,MEM_RELEASE);return 0;
}
