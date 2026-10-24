/* Real CM CRT mode0; only Windows API imports and user new-handler are supplied.
 * Failure injection is at the OS boundary, never a replacement CRT result. */
#define main unused_penalty_main
#include "main.c"
#undef main
static unsigned char *image;static void *va(uint32_t a){return image+a-0x400000;}
static void put32(void*p,uint32_t x){memcpy(p,&x,4);}static uint32_t get32(void*p){uint32_t x;memcpy(&x,p,4);return x;}
typedef struct{uint32_t kind,size,result;}Event;
typedef struct{uint32_t k,domain,entry,size,old_size,budget,handler,success,old_live,preserved,count;Event events[16];}Row;
static Row row;static HANDLE heap;static void *old_pointer;static uint32_t attempts,callbacks;
static const uint32_t sizes[]={0,1,15,16,17,223,22300,44600,0xffffffe0,0xffffffe1};
static void record(uint32_t kind,uint32_t size,uint32_t result){if(row.count>=16)die("journal overflow");row.events[row.count++]=(Event){kind,size,result};}
static int fail(uint32_t size){attempts++;return size>1000000||row.budget==0xffffffff||attempts<=row.budget;}
static void* WINAPI alloc_api(HANDLE h,DWORD f,SIZE_T size){if(h!=heap||f)die("HeapAlloc arguments");void*p=fail(size)?NULL:HeapAlloc(h,f,size);if(!p&&size<=1000000&&attempts>row.budget&&row.budget!=0xffffffff)die("unexpected allocation failure");record(1,size,p!=NULL);return p;}
static void* WINAPI realloc_api(HANDLE h,DWORD f,void*p,SIZE_T size){if(h!=heap||f||p!=old_pointer)die("HeapReAlloc arguments");void*q=fail(size)?NULL:HeapReAlloc(h,f,p,size);if(!q&&size<=1000000&&attempts>row.budget&&row.budget!=0xffffffff)die("unexpected reallocation failure");record(2,size,q!=NULL);return q;}
static BOOL WINAPI free_api(HANDLE h,DWORD f,void*p){if(h!=heap||f||p!=old_pointer)die("HeapFree arguments");BOOL ok=HeapFree(h,f,p);if(!ok)die("free failed");record(3,0,1);return ok;}
static int __cdecl handler(uint32_t size){callbacks++;int result=row.handler==3?(callbacks<=2?1:0):row.handler==4?(callbacks<=4?-7:0):0;record(4,size,(uint32_t)result);return result;}
__attribute__((used))static void *entry,*argument,*result;__attribute__((used))static uint32_t requested,saved_sp,abi_ok,two;
__attribute__((naked))static void execute(void){__asm__ volatile(
 "pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n"
 "movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n"
 "pushl _requested\n cmpl $0,_two\n je 1f\n pushl _argument\n 1: call *_entry\n movl %eax,_result\n addl $4,%esp\n cmpl $0,_two\n je 2f\n addl $4,%esp\n 2: movl $0,_abi_ok\n cmpl _saved_sp,%esp\n jne 3f\n"
 "cmpl $0x12345678,%ebp\n jne 3f\n cmpl $0x23456789,%ebx\n jne 3f\n cmpl $0x3456789a,%esi\n jne 3f\n cmpl $0x456789ab,%edi\n jne 3f\n movl $1,_abi_ok\n"
 "3: movl _saved_sp,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
static uint32_t seh(void){uint32_t p;__asm__ volatile("movl %%fs:0,%0":"=r"(p));return p;}
static void setup_crt(void){
 const uint32_t reloc[][2]={
  {0x944e48,0xde3008},{0x944e85,0xde4404},{0x944eec,0xde4400},{0x944ef2,0x967154},
  {0x945698,0xde4404},{0x9458de,0xde4400},{0x9458e4,0x967160},{0x9458ee,0xde3008},
  {0x9452d7,0xde4404},{0x945326,0xde4400},{0x94532c,0x96715c},{0x94895c,0xde300c}};
 for(unsigned j=0;j<sizeof(reloc)/sizeof(*reloc);j++){if(get32(va(reloc[j][0]))!=reloc[j][1])die("relocation mismatch");put32(va(reloc[j][0]),(uint32_t)va(reloc[j][1]));}
 put32(va(0xde4404),0);put32(va(0x967154),(uint32_t)alloc_api);put32(va(0x967160),(uint32_t)realloc_api);put32(va(0x96715c),(uint32_t)free_api);
}
#ifndef CRT_HEAP_LIBRARY
int main(int argc,char**argv){
 if(argc!=3)return 1;image=map_image(argv[1]);
 setup_crt();
 FILE*out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x31485443,8000,sizeof(Row)};fwrite(header,4,3,out);
 for(uint32_t k=0;k<8000;k++){
  memset(&row,0,sizeof(row));row.k=k;row.domain=k/8;row.entry=row.domain/250;row.size=sizes[(row.domain/25)%10];row.budget=(uint32_t[]){0,1,2,3,0xffffffff}[(row.domain%25)/5];row.handler=row.domain%5;row.old_size=(uint32_t[]){1,15,16,17,223,22300,44600,65535}[k%8];
  heap=HeapCreate(0,0,0);if(!heap)die("heap");put32(va(0xde4400),(uint32_t)heap);put32(va(0xde3008),row.handler>=1&&row.handler<=3);put32(va(0xde300c),row.handler>=2?(uint32_t)handler:0);attempts=callbacks=0;old_pointer=NULL;
  if(row.entry==3){old_pointer=HeapAlloc(heap,0,row.old_size);if(!old_pointer)die("old allocation");for(uint32_t j=0;j<row.old_size;j++)((unsigned char*)old_pointer)[j]=(unsigned char)(k+j*17);}
  argument=old_pointer;requested=row.size;two=row.entry>=2;entry=va(row.entry==0?0x944e46:row.entry==1?0x944cf1:0x945667);
  unsigned short cw0,cw1,sw0,sw1;uint32_t seh0=seh();__asm__ volatile("fnstcw %0;fnstsw %1":"=m"(cw0),"=m"(sw0));execute();__asm__ volatile("fnstcw %0;fnstsw %1":"=m"(cw1),"=m"(sw1));if(!abi_ok||cw0!=cw1||((sw0^sw1)&0x3800)||seh()!=seh0)die("ABI/CW/TOP/SEH");
  row.success=result!=NULL;row.old_live=row.entry==3&&!result&&row.size!=0;
  if(row.entry==3&&row.size){unsigned char*p=result?result:old_pointer;row.preserved=result?(row.old_size<row.size?row.old_size:row.size):row.old_size;for(uint32_t j=0;j<row.preserved;j++)if(p[j]!=(unsigned char)(k+j*17))die("preservation");}
  if(result&&HeapSize(heap,0,result)<(row.size?row.size:1))die("result size");if(!HeapValidate(heap,0,NULL))die("heap validation");
  /* Enumerate busy entries rather than dereferencing an invalidated old pointer. */
  unsigned busy=0;PROCESS_HEAP_ENTRY e;memset(&e,0,sizeof(e));while(HeapWalk(heap,&e))if(e.wFlags&PROCESS_HEAP_ENTRY_BUSY){busy++;if(e.lpData!=(result?result:row.old_live?old_pointer:NULL))die("unexpected live allocation");}if(GetLastError()!=ERROR_NO_MORE_ITEMS||busy!=row.success+row.old_live)die("ownership");
  if(fwrite(&row,sizeof(row),1,out)!=1)die("write");if(!HeapDestroy(heap))die("destroy");
 }
 if(fclose(out))die("close");VirtualFree(image,0,MEM_RELEASE);return 0;
}

#endif
