/* Original CRT modes2/3, initialized pools, small/large realloc transitions. */
#define CRT_HEAP_LIBRARY
#include "crt_heap.c"
static void *regions[64];static SIZE_T region_sizes[64];static unsigned nr;
static LPVOID WINAPI virtual_alloc_api(LPVOID address,SIZE_T size,DWORD type,DWORD protection){void*p=VirtualAlloc(address,size,type,protection);if(p&&(type&MEM_RESERVE)){if(nr>=64)die("regions");regions[nr]=p;region_sizes[nr++]=size;}return p;}
static uint32_t block_class(void*p){if(!p)return 0;for(unsigned j=0;j<nr;j++)if((uintptr_t)p>(uintptr_t)regions[j]&&(uintptr_t)p<(uintptr_t)regions[j]+region_sizes[j])return 1;return 2;}
static LONG WINAPI fault_info(EXCEPTION_POINTERS*e){fprintf(stderr,"CRT fault va=%08lx eax=%08lx ebx=%08lx ecx=%08lx edx=%08lx\n",e->ContextRecord->Eip-(DWORD)image+0x400000,e->ContextRecord->Eax,e->ContextRecord->Ebx,e->ContextRecord->Ecx,e->ContextRecord->Edx);ExitProcess(2);return EXCEPTION_CONTINUE_SEARCH;}
int main(int argc,char**argv){
 if(argc!=3)die("usage");image=map_image(argv[1]);AddVectoredExceptionHandler(1,fault_info);const uint32_t rel[][2]={
#include "crt_small_relocations.inc"
#include "crt_memcpy_relocations.inc"
 };for(unsigned j=0;j<sizeof(rel)/sizeof(*rel);j++){if(get32(va(rel[j][0]))!=rel[j][1])die("relocation");put32(va(rel[j][0]),(uint32_t)va(rel[j][1]));}
 HMODULE kernel=GetModuleHandleA("kernel32.dll");const uint32_t iat[]={0x967108,0x96710c,0x967154,0x96715c,0x967160,0x9670b8,0x967138};const char*names[]={"VirtualAlloc","VirtualFree","HeapAlloc","HeapFree","HeapReAlloc","GetLastError","GetModuleHandleA"};for(unsigned j=0;j<7;j++){void*p=(void*)GetProcAddress(kernel,names[j]);if(!p)die("import");put32(va(iat[j]),(uint32_t)p);}put32(va(0x967108),(uint32_t)virtual_alloc_api);
 FILE*f=fopen(argv[2],"wb");if(!f)die("out");uint32_t header[]={0x31534843,450,44};fwrite(header,4,3,f);
 const uint32_t sz[]={0,1,15,16,17,223,479,480,481,496,1008,1016,1017,1024,22300};
 for(uint32_t k=0;k<450;k++){
  uint32_t mode=k/225+2,oldsize=sz[k/15%15],newsize=sz[k%15],out[11]={k,mode,oldsize,newsize,0};heap=HeapCreate(0,0,0);if(!heap)die("heap");nr=0;memset(regions,0,sizeof(regions));put32(va(0xde4400),(uint32_t)heap);put32(va(0xde4404),mode);put32(va(0xde3008),0);put32(va(0xde300c),0);
  memset(va(0xde43e0),0,32);memset(va(0xad6d58),0,0x2020);put32(va(0xad6d58),(uint32_t)va(0xad6d58));put32(va(0xad6d5c),(uint32_t)va(0xad6d58));put32(va(0xad6d68),0xffffffff);put32(va(0xad8d78),(uint32_t)va(0xad6d58));put32(va(0xad8d7c),480);put32(va(0xde3010),0);
  int init=mode==2?((int(__cdecl*)(void))va(0x94968f))():((int(__cdecl*)(uint32_t))va(0x948b48))(1016);if(!init)die("pool init");
  uint32_t seh0=seh();unsigned short cw0,cw1,sw0,sw1;__asm__ volatile("fnstcw %0;fnstsw %1":"=m"(cw0),"=m"(sw0));entry=va(0x944e46);requested=oldsize;two=0;execute();if(!abi_ok||!result)die("small malloc");void*old=result;out[4]=block_class(old);for(uint32_t j=0;j<(oldsize?oldsize:1);j++)((unsigned char*)old)[j]=(unsigned char)(k+j*17);
  entry=va(0x945667);argument=old;requested=newsize;two=1;execute();if(!abi_ok||(!result&&newsize))die("small realloc");out[5]=block_class(result);out[6]=result!=NULL;out[7]=newsize?(oldsize<newsize?oldsize:newsize):0;for(uint32_t j=0;j<out[7];j++)if(((unsigned char*)result)[j]!=(unsigned char)(k+j*17))die("small preservation");out[8]=nr;out[9]=mode==2?480:1016;
  if(result)((void(__cdecl*)(void*))va(0x9452ca))(result);__asm__ volatile("fnstcw %0;fnstsw %1":"=m"(cw1),"=m"(sw1));if(cw0!=cw1||((sw0^sw1)&0x3800)||seh()!=seh0||!HeapValidate(heap,0,NULL))die("ABI/heap");out[10]=1;
  for(unsigned j=0;j<nr;j++){MEMORY_BASIC_INFORMATION m;if(VirtualQuery(regions[j],&m,sizeof(m))&&m.State!=MEM_FREE)if(!VirtualFree(regions[j],0,MEM_RELEASE))die("release virtual");}if(!HeapDestroy(heap))die("destroy");if(fwrite(out,sizeof(out),1,f)!=1)die("write");
 }
 if(fclose(f))die("close");VirtualFree(image,0,MEM_RELEASE);return 0;
}
