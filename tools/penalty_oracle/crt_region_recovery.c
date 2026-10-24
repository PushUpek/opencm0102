/* Region failures AFTER successful pool use. Native invariants, no full Odin
 * allocator claim. Windows failures are injected only for new reserve/commit. */
#define CRT_POOL_STRESS_LIBRARY
#include "crt_pool_stress.c"
static void*active_blocks[32768];static unsigned deny_type,denied,virtual_calls;
static LPVOID WINAPI deny_region(LPVOID address,SIZE_T size,DWORD type,DWORD protection){virtual_calls++;if(type&deny_type){denied++;return NULL;}return virtual_alloc_api(address,size,type,protection);}
int main(int argc,char**argv){if(argc!=3)die("usage");image=map_image(argv[1]);AddVectoredExceptionHandler(1,fault_info);const uint32_t rel[][2]={
#include "crt_small_relocations.inc"
#include "crt_memcpy_relocations.inc"
#include "crt_memmove_relocations.inc"
};for(unsigned j=0;j<sizeof(rel)/sizeof(*rel);j++){if(get32(va(rel[j][0]))!=rel[j][1])die("reloc");put32(va(rel[j][0]),(uint32_t)va(rel[j][1]));}
 HMODULE kernel=GetModuleHandleA("kernel32.dll");const uint32_t iat[]={0x967108,0x96710c,0x967154,0x96715c,0x967160,0x9670b8,0x967138};const char*names[]={"VirtualAlloc","VirtualFree","HeapAlloc","HeapFree","HeapReAlloc","GetLastError","GetModuleHandleA"};for(unsigned j=0;j<7;j++)put32(va(iat[j]),(uint32_t)GetProcAddress(kernel,names[j]));
 FILE*f=fopen(argv[2],"wb");if(!f)die("output");uint32_t hdr[]={0x32465243,8,64};fwrite(hdr,4,3,f);
 for(unsigned k=0;k<8;k++){uint32_t mode=k/4+2,size=k%2?480:223;deny_type=k/2%2?MEM_COMMIT:MEM_RESERVE;denied=virtual_calls=0;reset_pool(mode);put32(va(0x967108),(uint32_t)virtual_alloc_api);int initialized=mode==2?((int(__cdecl*)(void))va(0x94968f))():((int(__cdecl*)(uint32_t))va(0x948b48))(1016);if(!initialized)die("init");uint32_t out[16]={k,mode,size,deny_type,32768,0};
 for(unsigned j=0;j<32768;j++){if(j==128)put32(va(0x967108),(uint32_t)deny_region);if(j==20000){put32(va(0x967108),(uint32_t)virtual_alloc_api);out[12]=denied;out[13]=virtual_calls;}active_blocks[j]=((void*(__cdecl*)(uint32_t))va(0x944e46))(size);if(!active_blocks[j])die("fallback malloc");out[5]+=block_class(active_blocks[j])==1;out[6]+=block_class(active_blocks[j])==2;for(unsigned z=0;z<size;z++)((unsigned char*)active_blocks[j])[z]=pattern(j,z);}
 for(unsigned j=0;j<32768;j++){if(j%257==0){uint32_t grown=size+2048;void*p=((void*(__cdecl*)(void*,uint32_t))va(0x945667))(active_blocks[j],grown);if(!p)die("recovery grow");for(unsigned z=0;z<size;z++)if(((unsigned char*)p)[z]!=pattern(j,z))die("recovery grow bytes");p=((void*(__cdecl*)(void*,uint32_t))va(0x945667))(p,size);if(!p)die("recovery shrink");active_blocks[j]=p;out[14]++;out[15]+=size;}for(unsigned z=0;z<size;z++)if(((unsigned char*)active_blocks[j])[z]!=pattern(j,z))die("region failure damaged allocation");((void(__cdecl*)(void*))va(0x9452ca))(active_blocks[j]);}
 out[7]=denied;out[8]=virtual_calls;out[9]=32768*size;out[10]=32768;out[11]=nr;if(!denied||!out[6]||out[5]+out[6]!=32768)die("failure path not covered");cleanup_pool();if(fwrite(out,sizeof(out),1,f)!=1)die("write");fprintf(stderr,"region %u/8\n",k+1);
 }if(fclose(f))die("close");return 0;}
