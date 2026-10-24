/* Queue calls original mode0 realloc. Windows HeapAlloc/ReAlloc return NULL;
 * diagnostics are counted adapters. No continuation on the lost buffer. */
#define CRT_HEAP_LIBRARY
#include "crt_heap.c"
#pragma pack(push,1)
typedef struct{uint32_t in[8],out[10];unsigned char before[223],after[223];uint32_t parts[16][3];}QRow;
#pragma pack(pop)
static unsigned char people[32*110],clubs[16][581],nation[160];static uint32_t state[5],parts[16][3],diagnostics;
__attribute__((used))static void *qentry,*qmessage,*qperson;__attribute__((used))static uint32_t mode;
static void hook(uint32_t a,void*fn){unsigned char*p=va(a);*p=0xe9;put32(p+1,(uint32_t)fn-(uint32_t)(p+5));}
static int __cdecl diagnostic(void){diagnostics++;return 0;}
static void forbidden(void){die("unexpected formatter");}
__attribute__((naked))static void qexecute(void){__asm__ volatile(
 "pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n"
 "cmpl $0,_mode\n jne 1f\n pushl $0\n pushl _qperson\n jmp 2f\n 1: cmpl $1,_mode\n je 2f\n pushl _qperson\n 2: pushl _qmessage\n movl $_state,%ecx\n call *_qentry\n movl %eax,_result\n movl $0,_abi_ok\n cmpl _saved_sp,%esp\n jne 3f\n cmpl $0x12345678,%ebp\n jne 3f\n cmpl $0x23456789,%ebx\n jne 3f\n cmpl $0x3456789a,%esi\n jne 3f\n cmpl $0x456789ab,%edi\n jne 3f\n movl $1,_abi_ok\n 3: movl _saved_sp,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
static uint32_t hash(const unsigned char*p,uint32_t size){uint32_t h=2166136261u;for(uint32_t j=0;j<size;j++)h=(h^p[j])*16777619u;return h;}
int main(int argc,char**argv){
 if(argc!=3||sizeof(QRow)!=710)die("usage/layout");image=map_image(argv[1]);setup_crt();
 const uint32_t rel[][2]={
#include "parent_event_distribution_relocations.inc"
 };for(unsigned j=0;j<sizeof(rel)/sizeof(*rel);j++){if(get32(va(rel[j][0]))!=rel[j][1])die("queue relocation");put32(va(rel[j][0]),(uint32_t)va(rel[j][1]));}
 const uint32_t diag[]={0x944cff,0x90d130,0x944c9f,0x5e8290};for(unsigned j=0;j<4;j++)hook(diag[j],diagnostic);hook(0x784100,forbidden);
 put32(va(0xae2364),32);put32(va(0xae23bc),(uint32_t)people);
 FILE*f=fopen(argv[2],"wb");if(!f)die("output");uint32_t header[]={0x31464851,1920,sizeof(QRow)};fwrite(header,4,3,f);
 for(uint32_t k=0;k<1920;k++){
  QRow q={0};uint32_t staff=(k/8)%16,total=(uint32_t[]){0,100,200,800,1600}[(k/128)%5];mode=k/640;q.in[0]=k;q.in[1]=mode;q.in[2]=staff;q.in[3]=total;q.in[4]=k%8==0?0xffffffff:k*19731973;q.in[5]=k%8<4?0:k^0x1234;q.in[6]=k%8==1?0xffffffff:k;q.in[7]=k^0x87654321;
  memset(&row,0,sizeof(row));row.budget=0xffffffff;row.handler=0;attempts=callbacks=diagnostics=0;heap=HeapCreate(0,0,0);if(!heap)die("heap");put32(va(0xde4400),(uint32_t)heap);put32(va(0xde3008),0);put32(va(0xde300c),0);
  old_pointer=total?HeapAlloc(heap,0,total*223):NULL;if(total&&!old_pointer)die("old allocation");if(total)memset(old_pointer,0xa5,total*223);uint32_t oldhash=hash(old_pointer,total*223);
  memset(people,0x69,sizeof(people));memset(clubs,0x69,sizeof(clubs));memset(nation,0x69,sizeof(nation));for(unsigned j=0;j<16;j++){unsigned char*p=people+(16+j)*110;put32(p,16+j);p[0x5f]=j>=staff;put32(p+0x39,(uint32_t)clubs[j]);put32(p+0x24,0);put32(clubs[j]+0x53,(uint32_t)nation);parts[j][0]=parts[j][1]=0xffffffff;parts[j][2]=q.in[6]+j;}
  state[0]=(uint32_t)old_pointer;state[1]=total;state[2]=(uint32_t)parts;state[3]=0;state[4]=q.in[4];put32(va(0xb67a34),q.in[7]);
  for(unsigned j=0;j<223;j++)q.before[j]=(unsigned char)(k+j*3);put32(q.before,3013);put32(q.before+214,q.in[5]);memcpy(q.after,q.before,223);qmessage=q.after;qperson=mode==2?(void*)nation:people+(16+staff)*110;qentry=va(mode==0?0x785d40:mode==1?0x786780:0x7863f0);
  unsigned short cw0,cw1,sw0,sw1;uint32_t seh0=seh();__asm__ volatile("fnstcw %0;fnstsw %1":"=m"(cw0),"=m"(sw0));qexecute();__asm__ volatile("fnstcw %0;fnstsw %1":"=m"(cw1),"=m"(sw1));if(!abi_ok||cw0!=cw1||((sw0^sw1)&0x3800)||seh()!=seh0)die("queue ABI/CW/TOP/SEH");
  if(row.count!=1||row.events[0].result||hash(old_pointer,total*223)!=oldhash||!HeapValidate(heap,0,NULL))die("failed allocation contract");if(total&&!HeapValidate(heap,0,old_pointer))die("old pointer lost ownership");
  q.out[0]=(uint32_t)result;q.out[1]=state[1];q.out[2]=state[4];q.out[3]=state[0]==0;q.out[4]=get32(va(0xb67a34));q.out[5]=diagnostics;q.out[6]=row.events[0].kind;q.out[7]=row.events[0].size;q.out[8]=total!=0;q.out[9]=oldhash;memcpy(q.parts,parts,sizeof(parts));if(fwrite(&q,sizeof(q),1,f)!=1)die("write");if(!HeapDestroy(heap))die("destroy");
 }
 if(fclose(f))die("close");VirtualFree(image,0,MEM_RELEASE);return 0;
}
