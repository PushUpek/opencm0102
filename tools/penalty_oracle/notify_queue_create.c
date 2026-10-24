/* Original route-0 new partition and growth; harness CRT allocation boundary. */
#define main unused_penalty_main
#include "main.c"
#undef main
__attribute__((used)) static void *entry;
__attribute__((used)) static uint32_t route,result,saved_sp,abi_ok,state[5];
__attribute__((used)) static unsigned char club[581],message[223];
__attribute__((naked)) static void execute(void){__asm__ volatile(
 "pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n"
 "movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n"
 "pushl _route\n pushl $0\n pushl $0\n pushl $0\n pushl $_club\n pushl $_message\n movl $_state,%ecx\n call *_entry\n movl %eax,_result\n movl $0,_abi_ok\n"
 "cmpl _saved_sp,%esp\n jne 1f\n cmpl $0x12345678,%ebp\n jne 1f\n cmpl $0x23456789,%ebx\n jne 1f\n"
 "cmpl $0x3456789a,%esi\n jne 1f\n cmpl $0x456789ab,%edi\n jne 1f\n movl $1,_abi_ok\n"
 "1: movl _saved_sp,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
static unsigned char *image,*queue,before[22300],human[0xa6ef],person[110];
static void put32(void *p,uint32_t v){memcpy(p,&v,4);}
static void __cdecl forbidden(void){die("excluded queue branch");}
static void hook(uint32_t a){unsigned char *p=image+a-0x400000;*p=0xe9;put32(p+1,(uint32_t)forbidden-(uint32_t)(p+5));}
static uint32_t alloc_calls,alloc_bytes;
static void *__cdecl resize_queue(void *old,uint32_t size){
 if(old!=queue||(size!=22300&&size!=44600))die("allocation contract");
 unsigned char *p=malloc(size);if(!p)die("allocation");memset(p,0xa5,size);
 if(old){memcpy(p,old,size-22300);free(old);}queue=p;alloc_calls++;alloc_bytes=size;return p;
}
static uint32_t hash_bytes(const unsigned char *p,unsigned n){uint32_t h=2166136261u;for(unsigned j=0;j<n;j++)h=(h^p[j])*16777619u;return h;}
#pragma pack(push,1)
typedef struct{uint32_t k,pos,unread,counter,result,next,new_unread,new_counter;uint32_t start,total,alloc_calls,alloc_bytes,block_hash;unsigned char input[223],previous[223],destination[223],output[223],slot[223];}Row;
#pragma pack(pop)
int main(int argc,char **argv){
 if(argc!=3||sizeof(Row)!=1167)return 1;
 image=map_image(argv[1]);entry=image+0x786090-0x400000;
 const uint32_t relocs[][2]={
#include "notify_queue_relocations.inc"
#include "notify_gate_relocations.inc"
 };for(unsigned j=0;j<sizeof(relocs)/sizeof(*relocs);j++){uint32_t v;memcpy(&v,image+relocs[j][0]-0x400000,4);if(v!=relocs[j][1])die("relocation");put32(image+relocs[j][0]-0x400000,(uint32_t)(image+relocs[j][1]-0x400000));}
 {unsigned char *p=image+0x945667-0x400000;*p=0xe9;put32(p+1,(uint32_t)resize_queue-(uint32_t)(p+5));}hook(0x784100);hook(0x944cff);hook(0x90d130);hook(0x944c9f);hook(0x5e8290);
 memset(club,0x69,sizeof(club));memset(person,0,sizeof(person));put32(person,16);put32(club+0xcf,(uint32_t)person);memset(human,0,sizeof(human));
 uint32_t hm[2]={(uint32_t)human,1},partition[3];put32(image+0xb63c98-0x400000,(uint32_t)hm);put32(image+0xae2364-0x400000,32);image[0xdd6bec-0x400000]=image[0xdd6bed-0x400000]=0;
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x3241514e,1024,1167};fwrite(header,4,3,out);
 for(uint32_t k=0;k<1024;k++){
  Row row;memset(&row,0,sizeof(row));row.k=k;row.pos=0;row.unread=0;row.counter=k/384==0?0xffffffff:k/384==1?0x7fffffff:k*0x19731973u;
  uint32_t old_total=k%2?100:0;queue=old_total?malloc(22300):NULL;if(old_total&&!queue)die("old allocation");
  if(old_total){memset(queue,0xa5,22300);memcpy(before,queue,22300);}
  for(unsigned j=0;j<223;j++)message[j]=(unsigned char)(k+j*73);
  put32(message,2001);put32(message+214,k/128%2?k*17:0);
  memcpy(row.input,message,223);memset(row.previous,0xa5,223);put32(row.previous+214,0);put32(row.previous+218,1);memcpy(row.destination,row.previous,223);
  partition[0]=0xffffffff;partition[1]=0xffffffff;partition[2]=0;state[0]=(uint32_t)queue;state[1]=old_total;state[2]=(uint32_t)partition;state[3]=0x19731973;state[4]=row.counter;route=k*0x12345600u;alloc_calls=alloc_bytes=0;
  unsigned short cw0,cw1,sw0,sw1;uint32_t seh0,seh1;
  __asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw0),"=m"(sw0),"=r"(seh0));execute();
  __asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw1),"=m"(sw1),"=r"(seh1));
  if(!abi_ok||cw0!=cw1||((sw0^sw1)&0x3800)||seh0!=seh1||result!=1||partition[0]!=old_total||state[0]!=(uint32_t)queue||state[1]!=old_total+100||state[2]!=(uint32_t)partition||state[3]!=0x19731973||alloc_calls!=1||alloc_bytes!=(old_total+100)*223)die("ABI/state/allocation");
  if(old_total&&memcmp(before,queue,22300))die("old partition changed");
  for(unsigned j=1;j<100;j++){
   unsigned char expected[223];memset(expected,0xa5,223);put32(expected+214,0);put32(expected+218,1);
   if(memcmp(expected,queue+(old_total+j)*223,223))die("fresh slot init");
  }
  memcpy(row.slot,queue+old_total*223,223);row.result=result;row.next=partition[1];row.new_unread=partition[2];row.new_counter=state[4];memcpy(row.output,message,223);
  row.start=partition[0];row.total=state[1];row.alloc_calls=alloc_calls;row.alloc_bytes=alloc_bytes;row.block_hash=hash_bytes(queue+old_total*223,22300);
  free(queue);queue=NULL;
  if(fwrite(&row,sizeof(row),1,out)!=1)die("write");
 }
 if(fclose(out))die("close");
 VirtualFree(image,0,MEM_RELEASE);return 0;
}
