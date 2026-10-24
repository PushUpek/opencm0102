/* Original3013 distribution and CRT mode0, including later allocation failures.
 * OS imports seed new bytes A5 for deterministic memory; original queue initializes
 * its own ID/marker fields. No game process or executable file is patched. */
#ifndef QUEUE_ALLOCATION_FILL
#define QUEUE_ALLOCATION_FILL 0xa5
#endif
#ifndef QUEUE_INITIAL_BYTE
#define QUEUE_INITIAL_BYTE(offset) QUEUE_ALLOCATION_FILL
#endif
#define CRT_HEAP_LIBRARY
#include "crt_heap.c"
__attribute__((used)) static void *q_entry,*q_message_arg,*q_target_arg,*q_context_arg,*q_direct_staff_arg;
__attribute__((used)) static uint32_t q_broadcast_mode,q_direct_mode,q_saved_sp,q_abi_ok,q_result;
__attribute__((naked)) static void q_execute(void){__asm__ volatile(
"pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_q_saved_sp\n movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n cmpl $0,_q_direct_mode\n je 4f\n pushl $0\n pushl _q_direct_staff_arg\n jmp 3f\n 4: cmpl $0,_q_broadcast_mode\n jne 3f\n pushl _q_target_arg\n 3: pushl _q_message_arg\n movl _q_context_arg,%ecx\n call *_q_entry\n movl %eax,_q_result\n movl $0,_q_abi_ok\n cmpl _q_saved_sp,%esp\n jne 1f\n cmpl $0x12345678,%ebp\n jne 1f\n cmpl $0x23456789,%ebx\n jne 1f\n cmpl $0x3456789a,%esi\n jne 1f\n cmpl $0x456789ab,%edi\n jne 1f\n movl $1,_q_abi_ok\n 1: movl _q_saved_sp,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}

#pragma pack(push,1)
typedef struct{uint32_t in[12];unsigned char before[223],after[223];uint32_t out[10],staff[16],parts[16][3];unsigned char slots[16][223];uint32_t hashes[16],journal[16][4];}LateRow;
#pragma pack(pop)
static LateRow *current;
static unsigned char people[32*110],clubs[16][581],nation[160] __attribute__((unused)),human[16*0xa6ef],old_bytes[3200*223],initial_bytes[3200*223] __attribute__((unused));
static uint32_t state[5],parts[16][3],diagnostics,selected_count,post_count,allocated_total,alloc_count,fail_at;
static unsigned char *owner;
static void hook(uint32_t a,void*fn){unsigned char*p=va(a);*p=0xe9;put32(p+1,(uint32_t)fn-(uint32_t)(p+5));}
static void patch(uint32_t a,void*fn){if(*(unsigned char*)va(a)!=0xe8)die("CALL fingerprint");put32(va(a+1),(uint32_t)fn-(uint32_t)va(a+5));}
static int __cdecl diagnostic(void){diagnostics++;return 0;}
static void forbidden(void){die("unexpected formatter");}
static void *resize_os(HANDLE h,DWORD flags,void*old,uint32_t bytes,int is_realloc){
 if(h!=heap||flags||old!=owner||alloc_count>=16||bytes!=((state[1]*223+15)&~15u))die("OS resize contract");
 unsigned index=alloc_count++;int success=alloc_count!=fail_at;
 current->journal[index][0]=is_realloc?2:1;current->journal[index][1]=state[1]*223;current->journal[index][2]=bytes;current->journal[index][3]=success;
 if(!success)return NULL;
 uint32_t old_size=allocated_total*223;if(old_size)memcpy(old_bytes,old,old_size);
 unsigned char*p=is_realloc?HeapReAlloc(heap,flags,old,bytes):HeapAlloc(heap,flags,bytes);if(!p)die("unexpected real OS failure");
 if(old_size&&memcmp(old_bytes,p,old_size))die("OS prefix changed");
 for(uint32_t j=old_size;j<bytes;j++)p[j]=QUEUE_INITIAL_BYTE(j);owner=p;allocated_total=state[1];return p;
}
static void* WINAPI late_alloc(HANDLE h,DWORD f,SIZE_T size){return resize_os(h,f,NULL,size,0);}
static void* WINAPI late_realloc(HANDLE h,DWORD f,void*p,SIZE_T size){return resize_os(h,f,p,size,1);}
static int __attribute__((thiscall)) enqueue(void*self,void*msg,void*person,int zero){
 uint32_t j=((uint32_t)person-(uint32_t)people)/110-16;if(self!=state||msg!=q_message_arg||zero||j>=16||selected_count>=16)die("enqueue args");current->staff[selected_count++]=j;
 return ((int(__attribute__((thiscall))*)(void*,void*,void*,int))va(0x785d40))(self,msg,person,zero);
}
static int __attribute__((thiscall)) post(void*self,void*person){post_count++;int r=((int(__attribute__((thiscall))*)(void*,void*))va(0x5fd210))(self,person);if(r)die("post not suppressed");return r;}
static uint32_t hash(const unsigned char*p,uint32_t size){uint32_t h=2166136261u;for(uint32_t j=0;j<size;j++)h=(h^p[j])*16777619u;return h;}
#ifndef QUEUE_HEAP_LATE_LIBRARY
int main(int argc,char**argv){
 if(argc!=3||sizeof(LateRow)!=4678)die("usage/layout");image=map_image(argv[1]);setup_crt();
 const uint32_t rel[][2]={
#include "parent_event_distribution_relocations.inc"
 };for(unsigned j=0;j<sizeof(rel)/sizeof(*rel);j++){if(get32(va(rel[j][0]))!=rel[j][1])die("queue relocation");put32(va(rel[j][0]),(uint32_t)va(rel[j][1]));}
 const uint32_t diag[]={0x944cff,0x90d130,0x944c9f,0x5e8290};for(unsigned j=0;j<4;j++)hook(diag[j],diagnostic);hook(0x784100,forbidden);patch(0x786500,enqueue);patch(0x786831,enqueue);patch(0x785fab,post);
 put32(va(0x967154),(uint32_t)late_alloc);put32(va(0x967160),(uint32_t)late_realloc);put32(va(0xae2364),32);put32(va(0xae23bc),(uint32_t)people);put32(va(0xdd6bec),0);uint32_t hm[]={(uint32_t)human,16};memset(human,0,sizeof(human));put32(va(0xb63c98),(uint32_t)hm);
 FILE*f=fopen(argv[2],"wb");if(!f)die("output");uint32_t header[]={0x314c4851,10880,sizeof(LateRow)};fwrite(header,4,3,f);
 for(uint32_t k=0;k<10880;k++){
  LateRow q={0};current=&q;uint32_t domain=k/8,profile=k%8,pattern=domain%8,total=(uint32_t[]){0,100,200,800,1600}[domain/8%5];fail_at=domain/40%17+1;q_broadcast_mode=domain/680;q_direct_mode=0;
  uint32_t*v=q.in;v[0]=k;v[1]=q_broadcast_mode;v[2]=fail_at;v[3]=total;v[4]=pattern;v[5]=profile==0?0xffffffff:profile==1?0:k*19731973;v[6]=profile<4?0:v[5]+1;v[7]=profile%3;v[8]=profile%2;v[9]=profile==1?0xffffffff:k;v[11]=profile;
  heap=HeapCreate(0,0,0);if(!heap)die("heap");put32(va(0xde4400),(uint32_t)heap);put32(va(0xde3008),0);put32(va(0xde300c),0);allocated_total=total;owner=total?HeapAlloc(heap,0,total*223):NULL;if(total&&!owner)die("old allocation");if(total)memset(owner,0xa5,total*223);alloc_count=diagnostics=selected_count=post_count=0;
  memset(people,0x69,sizeof(people));memset(clubs,0x69,sizeof(clubs));memset(nation,0x69,sizeof(nation));
  for(unsigned j=0;j<16;j++){
   unsigned char*p=people+(16+j)*110;put32(p,16+j);p[0x5f]=1;put32(p+0x39,(uint32_t)clubs[j]);put32(p+0x24,0);put32(clubs[j]+0x53,(uint32_t)nation);
   int existing=j*100<total&&(pattern==0?0:pattern==1?1:pattern==2?j%2==0:pattern==3?j%2:pattern==4?j<8:pattern==5?j>=8:pattern==6?j==profile:j!=profile);
   unsigned pos=(profile*13+j*7)%100;parts[j][0]=existing?j*100:0xffffffff;parts[j][1]=existing?j*100+pos:0xffffffff;parts[j][2]=existing?v[9]+j:0;
   if(existing){v[10]|=1u<<j;uint32_t prev=pos?pos-1:99;put32(owner+(j*100+prev)*223+214,v[7]==0?v[5]+1:v[7]==1?v[6]:v[5]^0x1234);put32(owner+(j*100+pos)*223+218,v[8]);}
  }
  if(total)memcpy(initial_bytes,owner,total*223);
  for(unsigned j=0;j<223;j++)q.before[j]=(unsigned char)(k+j*3);put32(q.before,3013);put32(q.before+214,v[6]);memcpy(q.after,q.before,223);
  state[0]=(uint32_t)owner;state[1]=total;state[2]=(uint32_t)parts;state[3]=0;state[4]=v[5];put32(va(0xb67a34),0x12345678);q_context_arg=state;q_message_arg=q.after;q_target_arg=nation;q_entry=va(q_broadcast_mode?0x786780:0x7863f0);
  unsigned short cw0,cw1,sw0,sw1;uint32_t seh0=seh();__asm__ volatile("fnstcw %0;fnstsw %1":"=m"(cw0),"=m"(sw0));q_execute();__asm__ volatile("fnstcw %0;fnstsw %1":"=m"(cw1),"=m"(sw1));if(!q_abi_ok||cw0!=cw1||((sw0^sw1)&0x3800)||seh()!=seh0)die("late ABI/CW/TOP/SEH");
  int lost=state[0]==0;if(lost!=(alloc_count==fail_at)||!HeapValidate(heap,0,NULL)||(owner&&!HeapValidate(heap,0,owner)))die("ownership/loss");
  for(unsigned j=0;j<16;j++){
   int existing=(v[10]>>j)&1;unsigned pos=existing?(profile*13+j*7)%100:0,start=parts[j][0];
   if(existing)memcpy(initial_bytes+(j*100+pos)*223,owner+(j*100+pos)*223,223);
   if(start!=0xffffffff&&start+100<=allocated_total){memcpy(q.slots[j],owner+(start+pos)*223,223);q.hashes[j]=hash(owner+start*223,22300);if(!existing)for(unsigned n=1;n<100;n++){unsigned char expected[223];memset(expected,0xa5,223);put32(expected+214,0);put32(expected+218,1);if(memcmp(expected,owner+(start+n)*223,223))die("new untouched slot");}}
  }
  if(total&&memcmp(initial_bytes,owner,total*223))die("old bytes outside destinations");
  q.out[0]=selected_count;q.out[1]=q_result;q.out[2]=state[4];q.out[3]=diagnostics;q.out[4]=post_count;q.out[5]=state[1];q.out[6]=allocated_total;q.out[7]=lost;q.out[8]=get32(va(0xb67a34));q.out[9]=alloc_count;memcpy(q.parts,parts,sizeof(parts));
  unsigned busy=0;PROCESS_HEAP_ENTRY e;memset(&e,0,sizeof(e));while(HeapWalk(heap,&e))if(e.wFlags&PROCESS_HEAP_ENTRY_BUSY){busy++;if(e.lpData!=owner)die("unexpected live allocation");}if(GetLastError()!=ERROR_NO_MORE_ITEMS||busy!=(owner!=NULL))die("heap ownership journal");
  if(fwrite(&q,sizeof(q),1,f)!=1)die("write");if(!HeapDestroy(heap))die("destroy");
 }
 if(fclose(f))die("close");VirtualFree(image,0,MEM_RELEASE);return 0;
}

#endif
