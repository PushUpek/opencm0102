/* Original list destructor and CRT free, using an actual private Windows heap.
 * No entrypoint, fake deallocation, or running-game memory is used. */
#define main unused_penalty_main
#include "main.c"
#undef main
static unsigned char *image;
static void *va(uint32_t a){return image+a-0x400000;}
static void put32(void *p,uint32_t v){memcpy(p,&v,4);}
static uint32_t get32(const void *p){uint32_t v;memcpy(&v,p,4);return v;}
static void *nodes[32],*payloads[32];
static uint32_t journal[64],actual[64],nj,na,n;
static HANDLE heap;
static BOOL (WINAPI *real_free)(HANDLE,DWORD,LPVOID);
static uint32_t token(void *p){
 if(!p)return 0;
 for(uint32_t i=0;i<n;i++){if(p==nodes[i])return 1001+i;if(p==payloads[i])return 2001+i;}
 die("unregistered free");return 0;
}
static void __cdecl observe(void *p){
 if(nj>=64)die("journal overflow");journal[nj++]=token(p);
 ((void (__cdecl *)(void *))va(0x944c94))(p);
}
static BOOL WINAPI observe_heap(HANDLE h,DWORD flags,LPVOID p){
 if(h!=heap||flags||na>=64)die("HeapFree contract");actual[na++]=token(p);
 if(!real_free(h,flags,p))die("HeapFree failed");return TRUE;
}
static void patch_call(uint32_t a,int observed){
 if(*(unsigned char*)va(a)!=0xe8)die("CALL opcode");
 put32(va(a+1),(uint32_t)(observed?(void*)observe:va(0x944c94))-(uint32_t)va(a+5));
}
__attribute__((used)) static void *entry,*list;
__attribute__((used)) static uint32_t saved_sp,abi_ok;
__attribute__((naked)) static void execute(void){__asm__ volatile(
 "pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n"
 "movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n"
 "movl _list,%ecx\n call *_entry\n movl $0,_abi_ok\n cmpl _saved_sp,%esp\n jne 1f\n"
 "cmpl $0x12345678,%ebp\n jne 1f\n cmpl $0x23456789,%ebx\n jne 1f\n"
 "cmpl $0x3456789a,%esi\n jne 1f\n cmpl $0x456789ab,%edi\n jne 1f\n movl $1,_abi_ok\n"
 "1: popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
int main(int argc,char **argv){
 if(argc!=3)return 1;image=map_image(argv[1]);entry=va(0x68d040);
 real_free=(void*)GetProcAddress(GetModuleHandleA("kernel32.dll"),"HeapFree");if(!real_free)die("resolve HeapFree");
 put32(va(0x9452d7),(uint32_t)va(0xde4404));put32(va(0x945326),(uint32_t)va(0xde4400));put32(va(0x94532c),(uint32_t)va(0x96715c));
 put32(va(0xde4404),0);
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");
 uint32_t header[]={0x314c574f,4096,280};fwrite(header,4,3,out);
 for(uint32_t k=0;k<4096;k++){
  uint32_t row[70]={k,k%33,(k*7919)&65535,0x81230000^k,0,0};n=row[1];
  for(int pass=0;pass<2;pass++){
   heap=HeapCreate(0,0,0);if(!heap)die("heap");put32(va(0xde4400),(uint32_t)heap);nj=na=0;
   memset(nodes,0,sizeof(nodes));memset(payloads,0,sizeof(payloads));
   for(uint32_t i=0;i<n;i++){
    nodes[i]=HeapAlloc(heap,HEAP_ZERO_MEMORY,14);if(!nodes[i])die("node allocation");
    if((k+i)%5){payloads[i]=HeapAlloc(heap,HEAP_ZERO_MEMORY,1+(k*17+i*31)%446);if(!payloads[i])die("payload allocation");}
   }
   for(uint32_t i=0;i<n;i++){
    unsigned char *p=nodes[i];put32(p,(uint32_t)payloads[i]);uint16_t size=(uint16_t)(k+i*999);memcpy(p+4,&size,2);
    put32(p+6,i+1<n?(uint32_t)nodes[i+1]:0);put32(p+10,i?(uint32_t)nodes[i-1]:0);
   }
   unsigned char guarded[46],before[46];memset(guarded,0xa5,sizeof(guarded));list=guarded+16;
   uint16_t count=(uint16_t)row[2];memcpy(list,&count,2);put32((char*)list+2,n?(uint32_t)nodes[0]:0);
   put32((char*)list+6,n?(uint32_t)nodes[n-1]:0x76543210);put32((char*)list+10,row[3]);memcpy(before,guarded,46);
   patch_call(0x68d013,pass);patch_call(0x68d060,pass);put32(va(0x96715c),(uint32_t)(pass?(void*)observe_heap:(void*)real_free));
   unsigned short cw0,cw1,sw0,sw1;__asm__ volatile("fnstcw %0; fnstsw %1":"=m"(cw0),"=m"(sw0));
   execute();__asm__ volatile("fnstcw %0; fnstsw %1":"=m"(cw1),"=m"(sw1));
   if(!abi_ok||cw0!=cw1||((sw0^sw1)&0x3800))die("ABI/x87");
   memset(before+18,0,4);if(memcmp(before,guarded,46))die("header/guard writes");
   if(!HeapValidate(heap,0,NULL))die("heap invalid");
   PROCESS_HEAP_ENTRY e;memset(&e,0,sizeof(e));while(HeapWalk(heap,&e)){
    if(e.wFlags&PROCESS_HEAP_ENTRY_BUSY)for(uint32_t i=0;i<n;i++){
     if(e.lpData==nodes[i]||(payloads[i]&&e.lpData==payloads[i]))die("busy registered allocation after destruction");
    }
   }
   if(GetLastError()!=ERROR_NO_MORE_ITEMS)die("HeapWalk failure");
   if(pass){
    row[4]=nj;row[5]=na;if(nj!=2*n)die("logical releases");
    uint32_t a=0;for(uint32_t i=0;i<n;i++){
     uint32_t p=payloads[i]?2001+i:0;if(journal[2*i]!=p||journal[2*i+1]!=1001+i)die("logical order");
     if(p&&actual[a++]!=p)die("actual payload order");if(actual[a++]!=1001+i)die("actual node order");
    }if(a!=na)die("actual count");memcpy(row+6,actual,na*4);
   }
   if(!HeapDestroy(heap))die("HeapDestroy");
  }
  if(fwrite(row,sizeof(row),1,out)!=1)die("write");
 }
 if(fclose(out))die("close");VirtualFree(image,0,MEM_RELEASE);return 0;
}
