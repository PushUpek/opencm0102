/* Whole policy including manager-bearing ancestor branches, actual helpers. */
#define main unused_penalty_main
#include "main.c"
#undef main
__attribute__((used)) static void *entry;
__attribute__((used)) static uint32_t result,saved_sp,abi_ok;
__attribute__((used)) static unsigned char club[4*581];
__attribute__((naked)) static void execute(void){__asm__ volatile(
 "pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n"
 "movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n"
 "pushl $0\n pushl $0\n pushl $1\n pushl $0\n pushl $_club\n call *_entry\n addl $20,%esp\n movl %eax,_result\n movl $0,_abi_ok\n"
 "cmpl _saved_sp,%esp\n jne 1f\n cmpl $0x12345678,%ebp\n jne 1f\n cmpl $0x23456789,%ebx\n jne 1f\n"
 "cmpl $0x3456789a,%esi\n jne 1f\n cmpl $0x456789ab,%edi\n jne 1f\n movl $1,_abi_ok\n"
 "1: movl _saved_sp,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}

static unsigned char *image,human[2*0xa6ef],human_before[2*0xa6ef];
static void put32(void *p,uint32_t v){memcpy(p,&v,4);}
static void __cdecl forbidden(void){die("excluded policy branch");}
static void hook(uint32_t a){unsigned char *p=image+a-0x400000;*p=0xe9;put32(p+1,(uint32_t)forbidden-(uint32_t)(p+5));}
int main(int argc,char **argv){
 if(argc!=3)return 1;
 image=map_image(argv[1]);entry=image+0x600a50-0x400000;
 const uint32_t relocs[][2]={
#include "club_notify_relocations.inc"
#include "club_notify_manager_relocations.inc"
 };for(unsigned j=0;j<sizeof(relocs)/sizeof(*relocs);j++){uint32_t v;memcpy(&v,image+relocs[j][0]-0x400000,4);if(v!=relocs[j][1])die("relocation");put32(image+relocs[j][0]-0x400000,(uint32_t)(image+relocs[j][1]-0x400000));}
 hook(0x944cff);hook(0x90d130);hook(0x944c9f);hook(0x5e8290);
 uint32_t hm[2]={(uint32_t)human,2};put32(image+0xb63c98-0x400000,(uint32_t)hm);put32(image+0xae2364-0x400000,32);put32(image+0xae2350-0x400000,8);put32(image+0xae235c-0x400000,32);put32(image+0xae23b4-0x400000,(uint32_t)club);put32(image+0xae23a8-0x400000,1);
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x314d4243,8192,112};fwrite(header,4,3,out);
 for(uint32_t k=0;k<8192;k++){
  unsigned byte=k%256,mode=k/256%4,kind=k/1024%2,shape=k/2048;
  uint32_t cid=kind?(shape==3?24:16):15,flagA=shape==1?1:0,flagB=shape==2?256:0;
  uint32_t relation_present=mode!=0;int32_t relation_value=(int32_t[]){0,399,400,-1}[mode];
  unsigned char people[2][110],people_before[sizeof(people)],relation[581],info[140],before[sizeof(club)];int32_t links[4]={-15,-14,-16,-16};
  memset(people,0x69,sizeof(people));memset(relation,0x5a,sizeof(relation));memset(info,0x69,sizeof(info));put32(info+0x88,(uint32_t)relation_value);put32(relation+0x53,(uint32_t)info);
  for(unsigned j=0;j<2;j++){put32(people[j],16+j);put32(people[j]+0x24,j==0&&relation_present?(uint32_t)relation:0);}
  memcpy(people_before,people,sizeof(people));memset(club,0x69,sizeof(club));
  uint32_t node_meta[9]={24,(uint32_t)links[0],0,cid,(uint32_t)links[1],1,0,(uint32_t)links[2],shape==3?2:0};
  for(unsigned j=0;j<4;j++){put32(club+j*581,j<3?node_meta[j*3]:0);put32(club+j*581+0x53,(uint32_t)&links[j]);put32(club+j*581+0xcf,j==1?(uint32_t)people[0]:j==2&&shape==3?(uint32_t)people[1]:0);}
  memcpy(before,club,sizeof(club));memset(human,0x5a,sizeof(human));
  uint32_t actual_byte=shape==3?0:byte;
  put32(human+0x9ace,flagA);put32(human+0x9a01,flagB);human[0x9a05]=human[0x9a06]=(unsigned char)actual_byte;
  put32(human+0xa6ef+0x9ace,0);put32(human+0xa6ef+0x9a01,0);human[0xa6ef+0x9a05]=human[0xa6ef+0x9a06]=255;
  memcpy(human_before,human,sizeof(human));
  unsigned short cw0,cw1,sw0,sw1;uint32_t seh0,seh1;
  __asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw0),"=m"(sw0),"=r"(seh0));execute();
  __asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw1),"=m"(sw1),"=r"(seh1));
  if(!abi_ok||cw0!=cw1||((sw0^sw1)&0x3800)||seh0!=seh1||memcmp(before,club,sizeof(club))||memcmp(human_before,human,sizeof(human)))die("ABI/x87/SEH/input");
  if(memcmp(people_before,people,sizeof(people)))die("manager source mutation");
  uint32_t row[]={k,mode,kind,shape,result};uint32_t manager_meta[]={16,flagA,flagB,actual_byte,actual_byte,relation_present,(uint32_t)relation_value,17,0,0,255,255,0,0};
  if(fwrite(row,4,5,out)!=5||fwrite(node_meta,4,9,out)!=9||fwrite(manager_meta,4,14,out)!=14)die("write");
 }
 if(fclose(out))die("close");
 VirtualFree(image,0,MEM_RELEASE);return 0;
}
