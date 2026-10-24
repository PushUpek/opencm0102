/* Original CRT modes2/3, initialized pools, small/large realloc transitions. */
#define CRT_HEAP_LIBRARY
#include "crt_heap.c"
static void *regions[64];static SIZE_T region_sizes[64];static unsigned nr;
static LPVOID WINAPI virtual_alloc_api(LPVOID address,SIZE_T size,DWORD type,DWORD protection){void*p=VirtualAlloc(address,size,type,protection);if(p&&(type&MEM_RESERVE)){if(nr>=64)die("regions");regions[nr]=p;region_sizes[nr++]=size;}return p;}
static uint32_t block_class(void*p){if(!p)return 0;for(unsigned j=0;j<nr;j++)if((uintptr_t)p>(uintptr_t)regions[j]&&(uintptr_t)p<(uintptr_t)regions[j]+region_sizes[j])return 1;return 2;}
static LONG WINAPI fault_info(EXCEPTION_POINTERS*e){fprintf(stderr,"CRT fault va=%08lx eax=%08lx ebx=%08lx ecx=%08lx edx=%08lx\n",e->ContextRecord->Eip-(DWORD)image+0x400000,e->ContextRecord->Eax,e->ContextRecord->Ebx,e->ContextRecord->Ecx,e->ContextRecord->Edx);ExitProcess(2);return EXCEPTION_CONTINUE_SEARCH;}
/* Multi-block fragmentation oracle: no allocation adapters after init. */
static void *blocks[16384];static uint32_t lengths[16384];
static uint32_t init_budget,init_allocs,init_reserves,init_commits,init_frees;
static void* WINAPI init_heap_api(HANDLE h,DWORD flags,SIZE_T size){init_allocs++;return init_budget==1?NULL:HeapAlloc(h,flags,size);}
static LPVOID WINAPI init_virtual_api(LPVOID address,SIZE_T size,DWORD type,DWORD prot){if(type&MEM_RESERVE){init_reserves++;if(init_budget==2)return NULL;}if(type&MEM_COMMIT){init_commits++;if(init_budget==3)return NULL;}return virtual_alloc_api(address,size,type,prot);}
static BOOL WINAPI init_virtual_free(LPVOID p,SIZE_T size,DWORD type){init_frees++;return VirtualFree(p,size,type);}
static unsigned char pattern(unsigned slot,unsigned index){return (unsigned char)(slot*31+index*17);}
static void verify_block(unsigned j){for(unsigned z=0;z<lengths[j];z++)if(((unsigned char*)blocks[j])[z]!=pattern(j,z))die("stress bytes");}
static void reset_pool(uint32_t mode){heap=HeapCreate(0,0,0);if(!heap)die("heap");nr=0;put32(va(0xde4400),(uint32_t)heap);put32(va(0xde4404),mode);put32(va(0xde3008),0);put32(va(0xde300c),0);memset(va(0xde43e0),0,32);memset(va(0xad6d58),0,0x2020);put32(va(0xad6d58),(uint32_t)va(0xad6d58));put32(va(0xad6d5c),(uint32_t)va(0xad6d58));put32(va(0xad6d68),0xffffffff);put32(va(0xad8d78),(uint32_t)va(0xad6d58));put32(va(0xad8d7c),480);put32(va(0xde3010),0);}
static void cleanup_pool(void){for(unsigned j=0;j<nr;j++){MEMORY_BASIC_INFORMATION m;if(VirtualQuery(regions[j],&m,sizeof(m))&&m.State!=MEM_FREE)if(!VirtualFree(regions[j],0,MEM_RELEASE))die("region cleanup");}if(!HeapValidate(heap,0,NULL)||!HeapDestroy(heap))die("heap cleanup");}
#ifndef CRT_POOL_STRESS_LIBRARY
int main(int argc,char**argv){
 if(argc!=3)die("usage");image=map_image(argv[1]);AddVectoredExceptionHandler(1,fault_info);const uint32_t rel[][2]={
#include "crt_small_relocations.inc"
#include "crt_memcpy_relocations.inc"
#include "crt_memmove_relocations.inc"
 };for(unsigned j=0;j<sizeof(rel)/sizeof(*rel);j++){if(get32(va(rel[j][0]))!=rel[j][1])die("reloc");put32(va(rel[j][0]),(uint32_t)va(rel[j][1]));}
 HMODULE kernel=GetModuleHandleA("kernel32.dll");const uint32_t iat[]={0x967108,0x96710c,0x967154,0x96715c,0x967160,0x9670b8,0x967138};const char*names[]={"VirtualAlloc","VirtualFree","HeapAlloc","HeapFree","HeapReAlloc","GetLastError","GetModuleHandleA"};for(unsigned j=0;j<7;j++)put32(va(iat[j]),(uint32_t)GetProcAddress(kernel,names[j]));put32(va(0x967108),(uint32_t)virtual_alloc_api);
 FILE*f=fopen(argv[2],"wb");if(!f)die("out");uint32_t hdr[]={0x31535043,32,56};fwrite(hdr,4,3,f);
 for(unsigned k=0;k<32;k++){uint32_t mode=k<24?k/12+2:(k-24)/4+2,size=(uint32_t[]){16,223,480,1016}[k/3%4],n=(uint32_t[]){256,4096,16384}[k%3];uint32_t out[14]={k,mode,size,n,0};reset_pool(mode);
 init_budget=k<24?0:(k-24)%4;init_allocs=init_reserves=init_commits=init_frees=0;put32(va(0x967108),(uint32_t)init_virtual_api);put32(va(0x96710c),(uint32_t)init_virtual_free);put32(va(0x967154),(uint32_t)init_heap_api);
 int initialized=mode==2?((int(__cdecl*)(void))va(0x94968f))()!=0:((int(__cdecl*)(uint32_t))va(0x948b48))(1016)!=0;
 out[4]=init_budget;out[5]=initialized;out[6]=init_allocs;out[7]=init_reserves;out[8]=init_commits;out[9]=init_frees;
 put32(va(0x967108),(uint32_t)virtual_alloc_api);put32(va(0x96710c),(uint32_t)VirtualFree);put32(va(0x967154),(uint32_t)HeapAlloc);
 if(k<24){if(!initialized)die("init");for(unsigned j=0;j<n;j++){blocks[j]=((void*(__cdecl*)(uint32_t))va(0x944e46))(size);if(!blocks[j])die("malloc");lengths[j]=size;for(unsigned z=0;z<size;z++)((unsigned char*)blocks[j])[z]=pattern(j,z);out[10]+=block_class(blocks[j])==1;out[11]+=block_class(blocks[j])==2;}
 for(unsigned j=0;j<n;j++)verify_block(j);
 for(unsigned j=0;j<n;j+=2){((void(__cdecl*)(void*))va(0x9452ca))(blocks[j]);blocks[j]=NULL;}
 for(unsigned j=1;j<n;j+=2){uint32_t target=j%4==1?size/2:size+1024;void*p=((void*(__cdecl*)(void*,uint32_t))va(0x945667))(blocks[j],target);if(!p)die("realloc");blocks[j]=p;uint32_t kept=target<size?target:size;for(unsigned z=0;z<kept;z++)if(((unsigned char*)p)[z]!=pattern(j,z))die("realloc preserved");out[12]+=kept;lengths[j]=target;for(unsigned z=0;z<target;z++)((unsigned char*)p)[z]=pattern(j,z);}
 for(unsigned j=0;j<n;j+=2){blocks[j]=((void*(__cdecl*)(uint32_t))va(0x944e46))(size);if(!blocks[j])die("refill");lengths[j]=size;for(unsigned z=0;z<size;z++)((unsigned char*)blocks[j])[z]=pattern(j,z);}
 for(unsigned j=0;j<n;j++){verify_block(j);((void(__cdecl*)(void*))va(0x9452ca))(blocks[j]);}out[13]=n;
 }else if(!initialized){PROCESS_HEAP_ENTRY e;memset(&e,0,sizeof(e));while(HeapWalk(heap,&e))if(e.wFlags&PROCESS_HEAP_ENTRY_BUSY)die("failed init heap leak");for(unsigned j=0;j<nr;j++){MEMORY_BASIC_INFORMATION m;if(VirtualQuery(regions[j],&m,sizeof(m))&&m.State!=MEM_FREE)die("failed init virtual leak");}}
 cleanup_pool();if(fwrite(out,sizeof(out),1,f)!=1)die("write");fprintf(stderr,"stress %u/32\n",k+1);
 }if(fclose(f))die("close");return 0;}

#endif
