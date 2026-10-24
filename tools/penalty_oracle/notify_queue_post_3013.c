/* Original route-0 dispatcher and preallocated ring writer. */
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
static unsigned char *image,queue[22300],before[22300],human[0xa6ef],person[110];
static void put32(void *p,uint32_t v){memcpy(p,&v,4);}
static void __cdecl forbidden(void){die("excluded queue branch");}
static void hook(uint32_t a){unsigned char *p=image+a-0x400000;*p=0xe9;put32(p+1,(uint32_t)forbidden-(uint32_t)(p+5));}
__attribute__((used)) static void *post_entry;
__attribute__((used)) static uint32_t post_calls;
__attribute__((naked)) static void observe_post(void){__asm__ volatile("pushfl\n incl _post_calls\n popfl\n jmp *_post_entry");}
#pragma pack(push,1)
typedef struct{uint32_t k,pos,unread,counter,result,next,new_unread,new_counter;uint32_t flag,word,relation,post_calls,text_byte;unsigned char input[223],previous[223],destination[223],output[223],slot[223];}Row;
#pragma pack(pop)
int main(int argc,char **argv){
 if(argc!=3||sizeof(Row)!=1167)return 1;
 image=map_image(argv[1]);entry=image+0x786090-0x400000;
 const uint32_t relocs[][2]={
#include "notify_queue_relocations.inc"
#include "notify_gate_relocations.inc"
#include "club_notify_relocations.inc"
#include "notify_queue_post_relocations.inc"
 };for(unsigned j=0;j<sizeof(relocs)/sizeof(*relocs);j++){uint32_t v;memcpy(&v,image+relocs[j][0]-0x400000,4);if(v!=relocs[j][1])die("relocation");put32(image+relocs[j][0]-0x400000,(uint32_t)(image+relocs[j][1]-0x400000));}
 hook(0x945667);hook(0x944cff);hook(0x90d130);hook(0x944c9f);hook(0x5e8290);
 memset(club,0x69,sizeof(club));memset(person,0,sizeof(person));put32(person,16);put32(club+0xcf,(uint32_t)person);memset(human,0,sizeof(human));
 uint32_t hm[2]={(uint32_t)human,1},partition[3];put32(image+0xb63c98-0x400000,(uint32_t)hm);put32(image+0xae2364-0x400000,32);image[0xdd6bec-0x400000]=image[0xdd6bed-0x400000]=0;
 post_entry=image+0x784100-0x400000;
 for(unsigned j=0;j<2;j++){unsigned char *p=image+(j?0x785fe8:0x785fd4)-0x400000;int32_t delta;memcpy(&delta,p+1,4);if(*p!=0xe8||p+5+delta!=(unsigned char*)post_entry)die("post call target");put32(p+1,(uint32_t)observe_post-(uint32_t)(p+5));}
 put32(club,23);put32(image+0xae2350-0x400000,8);put32(image+0xae235c-0x400000,32);
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x3150414e,4096,1167};fwrite(header,4,3,out);
 for(uint32_t k=0;k<4096;k++){
  Row row;memset(&row,0,sizeof(row));row.k=k;row.pos=k%100;row.unread=k%101;row.counter=k/1600==0?0xffffffff:k/1600==1?0x7fffffff:k*0x19731973u;
  row.flag=k/100%2;row.word=k/200%2;row.relation=k/400%2;post_calls=0;put32(human+0x9a01,row.flag);image[0xdd6bec-0x400000]=(unsigned char)row.word;put32(person+0x24,row.relation?(uint32_t)club:0);memset(image+0xde1f64-0x400000,0xa5,2000);
  memset(queue,0xa5,sizeof(queue));for(unsigned j=0;j<223;j++)message[j]=(unsigned char)(k+j*73);put32(message,3013);
  uint32_t id=k/400%2?k*17:0;put32(message+214,id);uint32_t effective=id?id:row.counter+1;
  unsigned prev=row.pos?row.pos-1:99;put32(queue+prev*223+214,k/100%4==0?effective:effective^0x1234);put32(queue+row.pos*223+218,k/800%2);
  memcpy(row.input,message,223);memcpy(row.previous,queue+prev*223,223);memcpy(row.destination,queue+row.pos*223,223);memcpy(before,queue,sizeof(queue));
  partition[0]=0;partition[1]=row.pos;partition[2]=row.unread;state[0]=(uint32_t)queue;state[1]=100;state[2]=(uint32_t)partition;state[3]=0x19731973;state[4]=row.counter;route=k*0x12345600u;
  unsigned short cw0,cw1,sw0,sw1;uint32_t seh0,seh1;
  __asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw0),"=m"(sw0),"=r"(seh0));execute();
  __asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw1),"=m"(sw1),"=r"(seh1));
  if(!abi_ok||cw0!=cw1||((sw0^sw1)&0x3800)||seh0!=seh1||result!=1||partition[0]!=0||state[0]!=(uint32_t)queue||state[1]!=100||state[2]!=(uint32_t)partition||state[3]!=0x19731973)die("ABI/state");
  memcpy(row.slot,queue+row.pos*223,223);memcpy(before+row.pos*223,row.slot,223);if(memcmp(before,queue,sizeof(queue)))die("unexpected ring write");
  row.post_calls=post_calls;row.text_byte=image[0xde1f64-0x400000];for(unsigned j=1;j<2000;j++)if(image[0xde1f64-0x400000+j]!=0xa5)die("unexpected text bytes");
  row.result=result;row.next=partition[1];row.new_unread=partition[2];row.new_counter=state[4];memcpy(row.output,message,223);
  if(fwrite(&row,sizeof(row),1,out)!=1)die("write");
 }
 if(fclose(out))die("close");
 VirtualFree(image,0,MEM_RELEASE);return 0;
}
