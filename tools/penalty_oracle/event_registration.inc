/* Shared native ownership fixture: original CRT mode 0 -> real private heap.
 * Caller provides image, va/get32/put32/put16. No allocation/free is faked. */
#pragma pack(push,1)
typedef struct {uint32_t token,payload,size,next,previous;unsigned char data[6];} RegNode;
typedef struct {uint32_t present,count,head,tail,cursor,n;RegNode nodes[9];} RegSnap;
typedef struct {uint32_t site,size,token;} RegAlloc;
#pragma pack(pop)
static HANDLE reg_heap;
static LPVOID (WINAPI *reg_real_alloc)(HANDLE,DWORD,SIZE_T);
static BOOL (WINAPI *reg_real_free)(HANDLE,DWORD,LPVOID);
static void *reg_header,*reg_nodes[9],*reg_payloads[9],*reg_owned[32];
static unsigned char reg_freed[32];
static unsigned reg_n,reg_owned_count,reg_api_count,reg_new_count,reg_free_count;
static uint32_t reg_api_sizes[3],reg_free_tokens[19];
static RegAlloc reg_allocs[3];static void *reg_new_ptrs[3];
__attribute__((used)) static uint32_t reg_steps;
__attribute__((used)) static void *reg_iter_entry;
__attribute__((naked)) static void reg_observe_iter(void){__asm__ volatile("pushfl\n incl _reg_steps\n popfl\n jmp *_reg_iter_entry");}
static uint32_t reg_token(void *p){
 if(!p)return 0;if(p==reg_header)return 1;
 for(unsigned i=0;i<reg_n;i++){if(p==reg_nodes[i])return 100+i;if(p==reg_payloads[i])return 200+i;}
 die("unregistered list identity");return 0;
}
static void reg_remember(void *p){if(!p||reg_owned_count>=32)die("private allocation");reg_owned[reg_owned_count]=p;reg_freed[reg_owned_count++]=0;}
static LPVOID WINAPI reg_heap_alloc(HANDLE h,DWORD flags,SIZE_T size){
 if(h!=reg_heap||flags||reg_api_count>=3)die("HeapAlloc contract");
 void *p=reg_real_alloc(h,flags,size);reg_remember(p);reg_api_sizes[reg_api_count++]=(uint32_t)size;return p;
}
static BOOL WINAPI reg_heap_free(HANDLE h,DWORD flags,LPVOID p){
 if(h!=reg_heap||flags||reg_free_count>=19)die("HeapFree contract");
 unsigned i;for(i=0;i<reg_owned_count;i++)if(reg_owned[i]==p)break;
 if(i==reg_owned_count||reg_freed[i])die("unknown/double free");reg_freed[i]=1;
 reg_free_tokens[reg_free_count++]=reg_token(p);if(!reg_real_free(h,flags,p))die("real HeapFree failed");return TRUE;
}
static void * __cdecl reg_observe_new(unsigned size){
 if(reg_new_count>=3)die("new call count");unsigned i=reg_new_count++;
 reg_allocs[i].site=(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5;reg_allocs[i].size=size;
 void *p=((void *(__cdecl*)(unsigned))va(0x944cf1))(size);reg_new_ptrs[i]=p;return p;
}
static void reg_patch(uint32_t a,void *target){if(*(unsigned char*)va(a)!=0xe8)die("CALL fingerprint");put32(va(a+1),(uint32_t)target-(uint32_t)va(a+5));}
static void reg_init_image(void){
 const uint32_t relocs[][2]={
#include "event_registration_relocations.inc"
 };for(unsigned i=0;i<sizeof(relocs)/sizeof(*relocs);i++){if(get32(va(relocs[i][0]))!=relocs[i][1])die("registration relocation");put32(va(relocs[i][0]),(uint32_t)va(relocs[i][1]));}
 reg_real_alloc=(void*)GetProcAddress(GetModuleHandleA("kernel32.dll"),"HeapAlloc");reg_real_free=(void*)GetProcAddress(GetModuleHandleA("kernel32.dll"),"HeapFree");
 if(!reg_real_alloc||!reg_real_free)die("resolve heap APIs");reg_iter_entry=va(0x68d1b0);
 put32(va(0xde4404),0);put32(va(0x967154),(uint32_t)reg_heap_alloc);put32(va(0x96715c),(uint32_t)reg_heap_free);
}
static void reg_fixture(RegSnap *s,uint32_t k){
 memset(s,0,sizeof(*s));unsigned v=k/256;s->n=v%9;s->present=s->n!=0||(v/9)%2;
 s->count=s->n&&v%11==0?65535:s->n;s->head=s->n?100:0;s->tail=s->n?100+s->n-1:0;s->cursor=s->n?100+v%s->n:0;
 for(unsigned i=0;i<s->n;i++){
  RegNode *node=s->nodes+i;node->token=100+i;node->payload=200+i;node->size=6;node->next=i+1<s->n?101+i:0;node->previous=i?99+i:0;
  put32(node->data,(v/9%4==3&&(i==0||i+1==s->n))?777:1000+i);
  node->data[4]=(unsigned char[]){0,1,6,9,10,50,127,128,255}[(v+i)%9];node->data[5]=(unsigned char)(int8_t[]){-128,-127,-101,-100,-1,0,1,50,99,100,101,126,127}[(v+i)%13];
 }
}
static void *reg_seed_alloc(unsigned size){void *p=reg_real_alloc(reg_heap,HEAP_ZERO_MEMORY,size);reg_remember(p);return p;}
static void reg_seed(const RegSnap *s){
 reg_heap=HeapCreate(0,0,0);if(!reg_heap)die("private heap");put32(va(0xde4400),(uint32_t)reg_heap);
 reg_n=s->n;reg_owned_count=reg_api_count=reg_new_count=reg_free_count=reg_steps=0;memset(reg_nodes,0,sizeof(reg_nodes));memset(reg_payloads,0,sizeof(reg_payloads));memset(reg_allocs,0,sizeof(reg_allocs));memset(reg_api_sizes,0,sizeof(reg_api_sizes));memset(reg_free_tokens,0,sizeof(reg_free_tokens));
 reg_header=s->present?reg_seed_alloc(14):NULL;
 for(unsigned i=0;i<reg_n;i++){reg_nodes[i]=reg_seed_alloc(14);reg_payloads[i]=reg_seed_alloc(6);memcpy(reg_payloads[i],s->nodes[i].data,6);}
 for(unsigned i=0;i<reg_n;i++){
  unsigned char *n=reg_nodes[i];put32(n,(uint32_t)reg_payloads[i]);put16(n+4,6);put32(n+6,i+1<reg_n?(uint32_t)reg_nodes[i+1]:0);put32(n+10,i?(uint32_t)reg_nodes[i-1]:0);
 }
 if(reg_header){unsigned char *h=reg_header;put16(h,(uint16_t)s->count);put32(h+2,reg_n?(uint32_t)reg_nodes[0]:0);put32(h+6,reg_n?(uint32_t)reg_nodes[reg_n-1]:0);put32(h+10,s->cursor?(uint32_t)reg_nodes[s->cursor-100]:0);}
}
static void reg_hooks(int observed){
 const uint32_t news[]={0x62be25,0x68d0f1,0x68d137,0x68cfd6};
 for(unsigned i=0;i<4;i++)reg_patch(news[i],observed?(void*)reg_observe_new:va(0x944cf1));
 reg_patch(0x62be5f,observed?(void*)reg_observe_iter:va(0x68d1b0));reg_patch(0x62be77,observed?(void*)reg_observe_iter:va(0x68d1b0));
}
static void reg_snapshot(RegSnap *out,void *header){
 memset(out,0,sizeof(*out));reg_header=header;if(!header)return;out->present=1;
 unsigned char *h=header;out->count=(uint16_t)(h[0]|h[1]<<8);
 void *p=(void*)get32(h+2);unsigned seen=0;
 while(p){if(seen>=9)die("cycle/oversized list");if(seen>=reg_n){reg_nodes[seen]=p;reg_payloads[seen]=(void*)get32(p);reg_n=seen+1;}if(reg_nodes[seen]!=p)die("node identity/order changed");seen++;p=(void*)get32((char*)p+6);}
 if(seen!=reg_n)die("lost node");out->n=seen;
 out->head=reg_token((void*)get32(h+2));out->tail=reg_token((void*)get32(h+6));out->cursor=reg_token((void*)get32(h+10));
 for(unsigned i=0;i<seen;i++){
  unsigned char *n=reg_nodes[i];RegNode *r=out->nodes+i;r->token=reg_token(n);r->payload=reg_token((void*)get32(n));r->size=(uint16_t)(n[4]|n[5]<<8);if(r->size!=6)die("payload size");r->next=reg_token((void*)get32(n+6));r->previous=reg_token((void*)get32(n+10));memcpy(r->data,(void*)get32(n),6);
 }
 for(unsigned i=0;i<reg_new_count;i++)reg_allocs[i].token=reg_token(reg_new_ptrs[i]);
}
static void reg_cleanup(void){
 if(reg_header){((void (__attribute__((thiscall))*)(void*))va(0x68d040))(reg_header);((void (__cdecl*)(void*))va(0x944c94))(reg_header);}
 if(reg_free_count!=reg_owned_count)die("allocation leak");for(unsigned i=0;i<reg_owned_count;i++)if(!reg_freed[i])die("not freed");
 if(!HeapValidate(reg_heap,0,NULL)||!HeapDestroy(reg_heap))die("heap validation/destruction");
}
