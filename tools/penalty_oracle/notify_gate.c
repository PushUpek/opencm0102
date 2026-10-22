/* Whole original 007875E0 direct-root gate, real policy/resolver/flag read. */
#define main unused_penalty_main
#include "main.c"
#undef main
__attribute__((used)) static void *entry;
__attribute__((used)) static uint32_t result,saved_sp,abi_ok,club_arg;
__attribute__((used)) static unsigned char club[581];
__attribute__((naked)) static void execute(void){__asm__ volatile(
 "pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n"
 "movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n"
 "pushl _club_arg\n call *_entry\n movl %eax,_result\n movl $0,_abi_ok\n"
 "cmpl _saved_sp,%esp\n jne 1f\n cmpl $0x12345678,%ebp\n jne 1f\n cmpl $0x23456789,%ebx\n jne 1f\n"
 "cmpl $0x3456789a,%esi\n jne 1f\n cmpl $0x456789ab,%edi\n jne 1f\n movl $1,_abi_ok\n"
 "1: movl _saved_sp,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}

static unsigned char *image,human[0xa6ef],human_before[0xa6ef];
static void put32(void *p,uint32_t v){memcpy(p,&v,4);}
static void __cdecl forbidden(void){die("excluded policy branch");}
static void hook(uint32_t a){unsigned char *p=image+a-0x400000;*p=0xe9;put32(p+1,(uint32_t)forbidden-(uint32_t)(p+5));}
int main(int argc,char **argv){
 if(argc!=3)return 1;
 image=map_image(argv[1]);entry=image+0x7875e0-0x400000;
 const uint32_t relocs[][2]={
#include "club_notify_relocations.inc"
#include "notify_gate_relocations.inc"
 };for(unsigned j=0;j<sizeof(relocs)/sizeof(*relocs);j++){uint32_t v;memcpy(&v,image+relocs[j][0]-0x400000,4);if(v!=relocs[j][1])die("relocation");put32(image+relocs[j][0]-0x400000,(uint32_t)(image+relocs[j][1]-0x400000));}
 hook(0x944cff);hook(0x90d130);hook(0x944c9f);hook(0x5e8290);hook(0x53b3d0);hook(0x5fd480);hook(0x5fd6b0);hook(0x540a50);
 uint32_t hm[2]={(uint32_t)human,1};put32(image+0xb63c98-0x400000,(uint32_t)hm);put32(image+0xae2364-0x400000,32);put32(image+0xae2350-0x400000,8);put32(image+0xae235c-0x400000,32);
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x3147544e,4096,52};fwrite(header,4,3,out);
 for(uint32_t k=0;k<4096;k++){
  unsigned scenario=k%8;uint32_t club_present=scenario!=2,present=scenario!=0;
  uint32_t mid=(uint32_t[]){16,15,16,16,17,16,0x7fffffff,0x80000000}[scenario];
  uint32_t cid=(uint32_t[]){0,1,23,0xffffffff,0x80000000}[k/8%5];if(scenario>=3&&scenario<=6)cid=(uint32_t[]){0,24,0x7fffffff,0x80000000}[k/8%4];
  uint32_t a=k*0x19731973u,b=(uint32_t[]){0,1,256,0x80000000,0xffffffff}[k/64%5];if(scenario==5){a=0;b=0;}
  unsigned char person[4],before[581];put32(person,mid);memset(club,0x69,sizeof(club));put32(club,cid);put32(club+0xcf,present?(uint32_t)person:0);memcpy(before,club,sizeof(club));club_arg=club_present?(uint32_t)club:0;
  memset(human,0x5a,sizeof(human));put32(human+0x9ace,a);put32(human+0x9a01,b);memcpy(human_before,human,sizeof(human));
  unsigned short cw0,cw1,sw0,sw1;uint32_t seh0,seh1;
  __asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw0),"=m"(sw0),"=r"(seh0));execute();
  __asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw1),"=m"(sw1),"=r"(seh1));
  if(!abi_ok||cw0!=cw1||((sw0^sw1)&0x3800)||seh0!=seh1||memcmp(before,club,sizeof(club))||memcmp(human_before,human,sizeof(human)))die("ABI/x87/SEH/input");
  typedef uint32_t (__attribute__((thiscall)) *ReadFlag)(void *,void *);
  uint32_t read_value=present?((ReadFlag)(image+0x5fd210-0x400000))(hm,person):0;
  uint32_t row[]={k,club_present,cid,present,mid,a,b,32,8,32,1,result,read_value};if(fwrite(row,4,13,out)!=13)die("write");
 }
 if(fclose(out))die("close");
 VirtualFree(image,0,MEM_RELEASE);return 0;
}
