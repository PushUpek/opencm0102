/* Original 00540A50 and safe continuous 0053CA90 resolution. */
#define main unused_penalty_main
#include "main.c"
#undef main
__attribute__((used)) static void *entry;
__attribute__((used)) static uint32_t result,saved_sp,abi_ok,required,direction;
__attribute__((used)) static unsigned char club[581];
__attribute__((naked)) static void execute(void){__asm__ volatile(
 "pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n"
 "movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n"
 "pushl _required\n pushl $_direction\n pushl $_club\n call *_entry\n addl $12,%esp\n movl %eax,_result\n movl $0,_abi_ok\n"
 "cmpl _saved_sp,%esp\n jne 1f\n cmpl $0x12345678,%ebp\n jne 1f\n cmpl $0x23456789,%ebx\n jne 1f\n"
 "cmpl $0x3456789a,%esi\n jne 1f\n cmpl $0x456789ab,%edi\n jne 1f\n movl $1,_abi_ok\n"
 "1: movl _saved_sp,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}


static unsigned char *image,clubs[2*581],people[2][4];
static void put32(void *p,uint32_t v){memcpy(p,&v,4);}
static void __cdecl forbidden(void){die("excluded resolver branch");}
static void hook(uint32_t a){unsigned char *p=image+a-0x400000;*p=0xe9;put32(p+1,(uint32_t)forbidden-(uint32_t)(p+5));}
static void relocate(uint32_t a,uint32_t target){uint32_t v;memcpy(&v,image+a-0x400000,4);if(v!=target)die("relocation");put32(image+a-0x400000,(uint32_t)(image+target-0x400000));}
int main(int argc,char **argv){
 if(argc!=3)return 1;
 image=map_image(argv[1]);entry=image+0x540a50-0x400000;
 const uint32_t relocs[][2]={
#include "club_alternate_relocations.inc"
 };for(unsigned j=0;j<sizeof(relocs)/sizeof(*relocs);j++)relocate(relocs[j][0],relocs[j][1]);
 const uint32_t resolver_relocs[][2]={
#include "notify_gate_relocations.inc"
 };for(unsigned j=0;j<sizeof(resolver_relocs)/sizeof(*resolver_relocs);j++)relocate(resolver_relocs[j][0],resolver_relocs[j][1]);
 const uint32_t pairs[][2]={
#include "club_alternate_pairs.inc"
 };if(sizeof(pairs)/sizeof(*pairs)!=82)die("pair count");
 hook(0x944cff);hook(0x90d130);hook(0x944c9f);hook(0x5e8290);hook(0x53b3d0);
 put32(image+0xae23b4-0x400000,(uint32_t)clubs);put32(image+0xae2350-0x400000,8);put32(image+0xae235c-0x400000,32);
 put32(image+0x9cf488-0x400000,100);put32(image+0x9cf314-0x400000,101);put32(image+0x9cf434-0x400000,102);
 for(unsigned j=0;j<2;j++){memset(clubs+j*581,0x69,581);put32(people[j],16+j);put32(clubs+j*581+0xcf,(uint32_t)people[j]);}
 uint32_t baseline[82][2];for(unsigned j=0;j<82;j++){baseline[j][0]=0x100000+j;baseline[j][1]=0x200000+j;}
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x31544143,1312,72,82};fwrite(header,4,4,out);fwrite(baseline,sizeof(baseline),1,out);
 for(uint32_t k=0;k<1312;k++){
  unsigned selected=k/16,profile=k%16;for(unsigned j=0;j<82;j++){put32(image+pairs[j][0]-0x400000,baseline[j][0]);put32(image+pairs[j][1]-0x400000,baseline[j][1]);}
  uint32_t left=0,right=1,id=0,nation_present=1,nation_id=100+selected%3,flag=0x80,need=1;
  if(profile==1)right=0;
  if(profile==2)right=0xffffffff;
  if(profile==3)right=0xfffffffe;
  if(profile==4)right=0x80000000;
  if(profile==5)right=0x7fffffff;
  if(profile==6){id=1;left=0;}
  if(profile==7){id=1;left=0xfffffffe;}
  if(profile==8){id=1;left=0xffffffff;}
  if(profile==9)id=0x70000000;
  if(profile==10)flag=0;
  if(profile==11)nation_id=999;
  if(profile==12)nation_present=0;
  if(profile==13){need=0;flag=0;}
  if(profile==14&&selected>0){put32(image+pairs[selected-1][0]-0x400000,0);put32(image+pairs[selected-1][1]-0x400000,0);}
  put32(image+pairs[selected][0]-0x400000,left);put32(image+pairs[selected][1]-0x400000,right);
  unsigned char nation[4],before[581];put32(nation,nation_id);memset(club,0x69,sizeof(club));put32(club,id);put32(club+0x53,nation_present?(uint32_t)nation:0);put32(club+0xcf,profile==15?(uint32_t)people[1]:0);club[0x244]=flag;memcpy(before,club,581);
  required=need;direction=0xdeadbeef;
  unsigned short cw0,cw1,sw0,sw1;uint32_t seh0,seh1;
  __asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw0),"=m"(sw0),"=r"(seh0));execute();
  __asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw1),"=m"(sw1),"=r"(seh1));
  if(!abi_ok||cw0!=cw1||((sw0^sw1)&0x3800)||seh0!=seh1)die("ABI/x87/SEH");
  uint32_t found=result!=0,offset=found?result-(uint32_t)clubs:0,after=club[0x244],performed=0,token=0,resolver_flag=0;
  before[0x244]=club[0x244];if(memcmp(before,club,581))die("unexpected source write");
  if(profile!=9&&(!found||offset==0||offset==581)){
   performed=1;club[0x244]=flag;typedef void *(__cdecl *Resolve)(void *);uint32_t p=(uint32_t)((Resolve)(image+0x53ca90-0x400000))(club);
   if(p==(uint32_t)people[0])token=1;else if(p==(uint32_t)people[1])token=2;else if(p)die("unexpected manager pointer");resolver_flag=club[0x244];
  }
  uint32_t row[]={k,selected,profile,id,nation_present,nation_id,need,flag,0xdeadbeef,left,right,direction,after,found,offset,performed,token,resolver_flag};
  if(fwrite(row,4,18,out)!=18)die("write");
 }
 if(fclose(out))die("close");
 VirtualFree(image,0,MEM_RELEASE);return 0;
}
