/* Whole original manager resolver with real alternate and parent lookup. */
#define main unused_penalty_main
#include "main.c"
#undef main
__attribute__((used)) static void *entry;
__attribute__((used)) static uint32_t result,saved_sp,abi_ok,required,direction;
__attribute__((used)) static unsigned char club[4*581];
__attribute__((naked)) static void execute(void){__asm__ volatile(
 "pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n"
 "movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n"
 "pushl $_club\n call *_entry\n addl $4,%esp\n movl %eax,_result\n movl $0,_abi_ok\n"
 "cmpl _saved_sp,%esp\n jne 1f\n cmpl $0x12345678,%ebp\n jne 1f\n cmpl $0x23456789,%ebx\n jne 1f\n"
 "cmpl $0x3456789a,%esi\n jne 1f\n cmpl $0x456789ab,%edi\n jne 1f\n movl $1,_abi_ok\n"
 "1: movl _saved_sp,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}



static unsigned char *image,people[2][4];
static void put32(void *p,uint32_t v){memcpy(p,&v,4);}
static void __cdecl forbidden(void){die("excluded resolver diagnostics");}
static void hook(uint32_t a){unsigned char *p=image+a-0x400000;*p=0xe9;put32(p+1,(uint32_t)forbidden-(uint32_t)(p+5));}
static void relocate(uint32_t a,uint32_t target){uint32_t v;memcpy(&v,image+a-0x400000,4);if(v!=target)die("relocation");put32(image+a-0x400000,(uint32_t)(image+target-0x400000));}
int main(int argc,char **argv){
 if(argc!=3)return 1;
 image=map_image(argv[1]);entry=image+0x53ca90-0x400000;
 const uint32_t relocs[][2]={
#include "club_alternate_relocations.inc"
#include "notify_gate_relocations.inc"
#include "club_notify_relocations.inc"
 };for(unsigned j=0;j<sizeof(relocs)/sizeof(*relocs);j++)relocate(relocs[j][0],relocs[j][1]);
 const uint32_t pairs[][2]={
#include "club_alternate_pairs.inc"
 };
 hook(0x944cff);hook(0x90d130);hook(0x944c9f);hook(0x5e8290);
 put32(image+0xae23b4-0x400000,(uint32_t)club);put32(image+0xae23a8-0x400000,1);put32(image+0xae2350-0x400000,0);put32(image+0xae235c-0x400000,0);
 uint32_t baseline[82][2];for(unsigned j=0;j<82;j++){baseline[j][0]=0x100000+j;baseline[j][1]=0x200000+j;}
 for(unsigned j=0;j<2;j++)put32(people[j],16+j);
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x31524d43,1312,124,82};fwrite(header,4,4,out);fwrite(baseline,sizeof(baseline),1,out);
 for(uint32_t k=0;k<1312;k++){
  unsigned selected=k/16,profile=k%16;
  for(unsigned j=0;j<82;j++){put32(image+pairs[j][0]-0x400000,baseline[j][0]);put32(image+pairs[j][1]-0x400000,baseline[j][1]);}
  uint32_t left=profile==7?25:profile==8?26:profile==15?0xffffffff:24,right=(profile==6||profile==7||profile==8||profile==15)?0xffffffff:profile==12||profile==13?0:2;
  if(profile<4)left=0x500000;
  if(profile==12)left=25;
  put32(image+pairs[selected][0]-0x400000,left);put32(image+pairs[selected][1]-0x400000,right);
  if(profile==14&&selected>0){put32(image+pairs[selected-1][0]-0x400000,24);put32(image+pairs[selected-1][1]-0x400000,1);}
  uint32_t eligible[3]={profile==11?100:1,profile==11?101:2,profile==11?102:3};put32(image+0x9cf488-0x400000,eligible[0]);put32(image+0x9cf314-0x400000,eligible[1]);put32(image+0x9cf434-0x400000,eligible[2]);
  uint32_t managers[4]={0,0,0,1};
  if(profile==1){managers[2]=1;managers[3]=0;}
  if(profile==2){managers[1]=1;managers[3]=0;}
  if(profile==3)managers[0]=2;
  if(profile==4){managers[2]=2;managers[3]=0;}
  if(profile==9||profile==15)managers[3]=0;
  if(profile==14){managers[1]=2;managers[2]=1;managers[3]=0;}
  uint32_t node_meta[20];int32_t links[4]={1,2,3,3};unsigned char before[sizeof(club)],people_before[sizeof(people)];memcpy(people_before,people,sizeof(people));memset(club,0x69,sizeof(club));
  for(unsigned j=0;j<4;j++){
   uint32_t id=j==3?0xffffffff:24+j,flag=profile==10?0:(j+1)*37;
   node_meta[j*5]=id;node_meta[j*5+1]=links[j];node_meta[j*5+2]=managers[j];node_meta[j*5+3]=1;node_meta[j*5+4]=flag;
   put32(club+j*581,id);put32(club+j*581+0x53,(uint32_t)&links[j]);put32(club+j*581+0xcf,managers[j]?(uint32_t)people[managers[j]-1]:0);club[j*581+0x244]=(unsigned char)flag;
  }
  memcpy(before,club,sizeof(club));
  unsigned short cw0,cw1,sw0,sw1;uint32_t seh0,seh1;
  __asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw0),"=m"(sw0),"=r"(seh0));execute();
  __asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw1),"=m"(sw1),"=r"(seh1));
  if(!abi_ok||cw0!=cw1||((sw0^sw1)&0x3800)||seh0!=seh1||memcmp(people_before,people,sizeof(people)))die("ABI/x87/SEH/manager");
  uint32_t token=0;if(result==(uint32_t)people[0])token=1;else if(result==(uint32_t)people[1])token=2;else if(result)die("unknown manager");
  unsigned char flags[4];for(unsigned j=0;j<4;j++){flags[j]=club[j*581+0x244];before[j*581+0x244]=flags[j];}if(memcmp(before,club,sizeof(club)))die("unexpected club writes");
  uint32_t row[]={k,selected,profile,left,right,eligible[0],eligible[1],eligible[2]};
  if(fwrite(row,4,8,out)!=8||fwrite(node_meta,4,20,out)!=20||fwrite(&token,4,1,out)!=1||fwrite(flags,1,4,out)!=4||fwrite(&abi_ok,4,1,out)!=1)die("write");
 }
 if(fclose(out))die("close");
 VirtualFree(image,0,MEM_RELEASE);return 0;
}
