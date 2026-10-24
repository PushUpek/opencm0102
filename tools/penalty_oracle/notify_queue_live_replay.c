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
#pragma pack(push,1)
typedef struct{uint32_t k,pos,unread,counter,result,next,new_unread,new_counter;unsigned char input[223],previous[223],destination[223],output[223],slot[223];}Row;
#pragma pack(pop)
int main(int argc,char **argv){
 if(argc!=4)return 1;
 FILE *live=fopen(argv[2],"rb");uint32_t h[4];if(!live||fread(h,4,4,live)!=4||h[0]!=0x314c514e||h[1]>6400||h[2]>64)return 2;
 uint32_t *parts=malloc(h[2]*12);unsigned char *bytes=malloc(h[1]*223);if(!parts||!bytes)return 2;
 if(fread(parts,12,h[2],live)!=h[2]||fread(bytes,223,h[1],live)!=h[1]||fclose(live))return 2;
 unsigned sources[6400],owners[6400],matched=0;
 for(unsigned j=0;j<h[2];j++){int32_t start=(int32_t)parts[j*3];if(start<0||(uint32_t)start+100>h[1])continue;for(unsigned k=0;k<100;k++){uint32_t id;memcpy(&id,bytes+(start+k)*223,4);if(id==2001){if(matched>=6400)return 3;owners[matched]=j;sources[matched]=start+k;matched++;}}}
 if(!matched){fprintf(stderr,"no live message2001 in snapshot\n");return 3;}
 image=map_image(argv[1]);entry=image+0x786090-0x400000;
 const uint32_t relocs[][2]={
#include "notify_queue_relocations.inc"
#include "notify_gate_relocations.inc"
 };for(unsigned j=0;j<sizeof(relocs)/sizeof(*relocs);j++){uint32_t v;memcpy(&v,image+relocs[j][0]-0x400000,4);if(v!=relocs[j][1])die("relocation");put32(image+relocs[j][0]-0x400000,(uint32_t)(image+relocs[j][1]-0x400000));}
 hook(0x945667);hook(0x784100);hook(0x944cff);hook(0x90d130);hook(0x944c9f);hook(0x5e8290);
 memset(club,0,sizeof(club));memset(person,0,sizeof(person));put32(person,16);put32(club+0xcf,(uint32_t)person);memset(human,0,sizeof(human));
 uint32_t hm[2]={(uint32_t)human,1},partition[3];put32(image+0xb63c98-0x400000,(uint32_t)hm);put32(image+0xae2364-0x400000,32);image[0xdd6bec-0x400000]=image[0xdd6bed-0x400000]=0;
 FILE *out=fopen(argv[3],"wb");if(!out)die("output");uint32_t header[]={0x3151514e,matched*2,1147};fwrite(header,4,3,out);
 for(unsigned k=0;k<matched*2;k++){
  unsigned selected=owners[k/2],source=sources[k/2];
  Row row;memset(&row,0,sizeof(row));row.k=k;row.pos=parts[selected*3+1]-parts[selected*3];row.unread=parts[selected*3+2];row.counter=h[3];if(row.pos>=100)die("live position");
  memcpy(queue,bytes+parts[selected*3]*223,22300);memcpy(before,queue,sizeof(queue));memcpy(message,bytes+source*223,223);if(k%2)put32(message+214,0);
  unsigned prev=row.pos?row.pos-1:99;memcpy(row.input,message,223);memcpy(row.previous,queue+prev*223,223);memcpy(row.destination,queue+row.pos*223,223);
  partition[0]=0;partition[1]=row.pos;partition[2]=row.unread;state[0]=(uint32_t)queue;state[1]=100;state[2]=(uint32_t)partition;state[3]=0;state[4]=row.counter;route=0;
  unsigned short cw0,cw1,sw0,sw1;uint32_t seh0,seh1;
  __asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw0),"=m"(sw0),"=r"(seh0));execute();
  __asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw1),"=m"(sw1),"=r"(seh1));
  if(!abi_ok||cw0!=cw1||((sw0^sw1)&0x3800)||seh0!=seh1||result!=1)die("ABI");
  memcpy(row.slot,queue+row.pos*223,223);memcpy(before+row.pos*223,row.slot,223);if(memcmp(before,queue,sizeof(queue)))die("other slots");
  row.result=result;row.next=partition[1];row.new_unread=partition[2];row.new_counter=state[4];memcpy(row.output,message,223);if(fwrite(&row,sizeof(row),1,out)!=1)die("write");
 }
 if(fclose(out))die("close");
 free(parts);free(bytes);VirtualFree(image,0,MEM_RELEASE);return 0;
}
