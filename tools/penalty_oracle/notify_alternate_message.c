/* Original route-0 gate and notification preparation; dispatcher capture boundary. */
#define main unused_penalty_main
#include "main.c"
#undef main
__attribute__((used)) static void *entry;
__attribute__((used)) static uint32_t manager[4],first,kind,route,extra,result,saved_sp,abi_ok;
__attribute__((used)) static unsigned char staff[110];
__attribute__((naked)) static void execute(void){__asm__ volatile(
 "pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n"
 "movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n"
 "pushl _extra\n pushl _route\n pushl _kind\n pushl _first\n pushl $_staff\n movl $_manager,%ecx\n call *_entry\n movl %eax,_result\n movl $0,_abi_ok\n"
 "cmpl _saved_sp,%esp\n jne 1f\n cmpl $0x12345678,%ebp\n jne 1f\n cmpl $0x23456789,%ebx\n jne 1f\n"
 "cmpl $0x3456789a,%esi\n jne 1f\n cmpl $0x456789ab,%edi\n jne 1f\n movl $1,_abi_ok\n"
 "1: movl _saved_sp,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}


static unsigned char *image,message[222],human[2*0xa6ef],human_before[2*0xa6ef];static uint32_t captures;static void *expected_club,*expected_nation;static uint32_t expected_nation_id;
static uint32_t __attribute__((thiscall)) capture(void *self,const void *msg,void *club,uint32_t zero,void *nation,uint32_t nation_id,uint32_t route_value){
 (void)self;if(club!=expected_club||zero||nation!=expected_nation||nation_id!=expected_nation_id||route_value!=route)die("handoff arguments");memcpy(message,msg,222);captures++;return 1;
}
static void put32(void *p,uint32_t v){memcpy(p,&v,4);}
static void __cdecl forbidden(void){die("excluded notification branch");}
static void hook(uint32_t a,void *fn){unsigned char *p=image+a-0x400000;*p=0xe9;put32(p+1,(uint32_t)fn-(uint32_t)(p+5));}
__attribute__((used)) static void *flag_entry;
__attribute__((used)) static uint32_t observed_manager,flag_calls;
// Observe the real flag-read argument, then tail-enter its unchanged body.
__attribute__((naked)) static void observe_flag(void){__asm__ volatile(
 "pushfl\n pushl %eax\n movl 12(%esp),%eax\n movl %eax,_observed_manager\n incl _flag_calls\n popl %eax\n popfl\n jmp *_flag_entry");}
#pragma pack(push,1)
typedef struct{uint32_t k,first,kind,route,extra,id,names[3],word10,word12,flag,date[2],club,nation,nation_id,captures,club_id,manager_present,manager_id,status_a,status_b,count;uint32_t nodes[12],manager_meta[14],token,flag_calls,selected,profile,left,right,eligible[3];unsigned char initial_flags[4],flags[4],message[222];}Row;
#pragma pack(pop)
int main(int argc,char **argv){
 if(argc!=3||sizeof(Row)!=466)return 1;
 image=map_image(argv[1]);entry=image+0x630ee0-0x400000;
 const uint32_t relocs[][2]={
#include "notify_message_relocations.inc"
#include "notify_gate_relocations.inc"
#include "club_notify_relocations.inc"
#include "club_notify_manager_relocations.inc"
#include "club_alternate_relocations.inc"
 };for(unsigned j=0;j<sizeof(relocs)/sizeof(*relocs);j++){uint32_t v;memcpy(&v,image+relocs[j][0]-0x400000,4);if(v!=relocs[j][1])die("relocation");put32(image+relocs[j][0]-0x400000,(uint32_t)(image+relocs[j][1]-0x400000));}
 hook(0x786090,capture);hook(0x90cfc0,forbidden);hook(0x944cff,forbidden);hook(0x90d130,forbidden);hook(0x944c9f,forbidden);hook(0x5e8290,forbidden);
 flag_entry=image+0x5fd210-0x400000;
 unsigned char *call=image+0x787618-0x400000;int32_t displacement;memcpy(&displacement,call+1,4);
 if(*call!=0xe8||call+5+displacement!=(unsigned char*)flag_entry)die("flag call target");
 put32(call+1,(uint32_t)observe_flag-(uint32_t)(call+5));
 const uint32_t pair_addresses[][2]={
#include "club_alternate_pairs.inc"
 };
 for(unsigned j=0;j<82;j++){put32(image+pair_addresses[j][0]-0x400000,0x100000+j);put32(image+pair_addresses[j][1]-0x400000,0x200000+j);}
 put32(image+0x9cf488-0x400000,100);put32(image+0x9cf314-0x400000,101);put32(image+0x9cf434-0x400000,102);
 uint32_t hm[2]={(uint32_t)human,2};put32(image+0xb63c98-0x400000,(uint32_t)hm);put32(image+0xae2364-0x400000,32);put32(image+0xae2350-0x400000,8);put32(image+0xae235c-0x400000,32);put32(image+0xae23a8-0x400000,1);
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x3441544e,1312,466};fwrite(header,4,3,out);
 const uint32_t types[]={
#include "notify_message_types.inc"
 };
 for(uint32_t k=0;k<1312;k++){
  Row row;memset(&row,0,sizeof(row));row.k=k;row.selected=k/16;row.profile=k%16;
  unsigned profile=row.profile,selected=row.selected;
  row.first=(k*0x19731900u)|(k&255);row.kind=types[profile];row.route=k*0x12345600u;row.extra=k*0x19731973u;row.id=k*0x1020305u;
  for(unsigned j=0;j<3;j++)row.names[j]=k*0x9e3779b9u+j*0x1020305u;
  row.word10=(uint16_t)(k*73);row.word12=(uint16_t)(k*131);row.flag=k&255;row.date[0]=k*0x1234567u;row.date[1]=0xdead0000u^k;row.club=1;row.count=32;row.nation=1;row.nation_id=k*0x12345u;
  for(unsigned j=0;j<82;j++){put32(image+pair_addresses[j][0]-0x400000,0x100000+j);put32(image+pair_addresses[j][1]-0x400000,0x200000+j);}
  row.left=24;row.right=2;
  if(profile==1)row.right=1;
  if(profile==2||profile==13)row.right=0xffffffff;
  if(profile==3){row.left=2;row.right=24;}
  if(profile==4){row.left=0xffffffff;row.right=24;}
  if(profile==7){row.left=0x300000;row.right=0x400000;}
  if(profile==14)row.right=0;
  if(profile==15){row.left=0;row.right=24;}
  put32(image+pair_addresses[selected][0]-0x400000,row.left);put32(image+pair_addresses[selected][1]-0x400000,row.right);
  if(profile==8&&selected>0){put32(image+pair_addresses[selected-1][0]-0x400000,24);put32(image+pair_addresses[selected-1][1]-0x400000,3);}
  if(profile==13){unsigned next=(selected+1)%82;put32(image+pair_addresses[next][0]-0x400000,25);put32(image+pair_addresses[next][1]-0x400000,0xffffffff);}
  row.eligible[0]=profile==6?100:(uint32_t)-15;row.eligible[1]=profile==6?101:(uint32_t)-14;row.eligible[2]=102;
  put32(image+0x9cf488-0x400000,row.eligible[0]);put32(image+0x9cf314-0x400000,row.eligible[1]);put32(image+0x9cf434-0x400000,row.eligible[2]);
  unsigned char arena[3*64+4*581+4*160],before[sizeof(arena)],staff_before[110];memset(arena,0x69,sizeof(arena));unsigned char *club=arena+192,*nation=club+4*581;
  memset(staff,0x5a,sizeof(staff));put32(staff,row.id);for(unsigned j=0;j<3;j++){put32(staff+4+j*4,(uint32_t)(arena+j*64));put32(arena+j*64+0x33,row.names[j]);}
  memcpy(staff+0x10,&row.word10,2);memcpy(staff+0x12,&row.word12,2);put32(staff+0x39,(uint32_t)club);put32(staff+0x1a,(uint32_t)nation);put32(nation+0x71,row.nation_id);
  unsigned char people[2][110],people_before[sizeof(people)];memset(people,0x69,sizeof(people));
  uint32_t tokens[4]={0,1,2,2};int32_t cids[4]={24,15,15,15},links[4]={-15,-14,-13,-13};
  if(profile==8)tokens[3]=1;
  if(profile==9)tokens[2]=0;
  if(profile==10)tokens[2]=1;
  if(profile==11)tokens[0]=1;
  if(profile==13){tokens[1]=0;tokens[2]=1;cids[1]=25;}
  memset(human,0x5a,sizeof(human));
  for(unsigned j=0;j<2;j++){
   put32(people[j],16+j);put32(people[j]+0x24,0);
   uint32_t byte=profile==12?0:1,a=0x80000000u,b=0x19731973u;unsigned char *h=human+j*0xa6ef;
   put32(h+0x9ace,a);put32(h+0x9a01,b);h[0x9a05]=h[0x9a06]=(unsigned char)byte;
   uint32_t m[]={16+j,a,b,byte,byte,0,0};memcpy(row.manager_meta+j*7,m,sizeof(m));
  }
  memcpy(human_before,human,sizeof(human));memcpy(people_before,people,sizeof(people));
  for(unsigned j=0;j<4;j++){
   put32(club+j*581,(uint32_t)cids[j]);put32(club+j*581+0xcf,tokens[j]?(uint32_t)people[tokens[j]-1]:0);
   put32(club+j*581+0x53,(uint32_t)(nation+j*160));put32(nation+j*160,(uint32_t)links[j]);
   row.initial_flags[j]=profile==5&&j==0?0:(unsigned char)((j+1)*37);club[j*581+0x244]=row.initial_flags[j];
   row.nodes[j*3]=(uint32_t)cids[j];row.nodes[j*3+1]=(uint32_t)links[j];row.nodes[j*3+2]=tokens[j];
  }
  row.club_id=(uint32_t)cids[0];row.manager_present=tokens[0]!=0;row.manager_id=tokens[0]?16+tokens[0]-1:0;
  put32(image+0xae23b4-0x400000,(uint32_t)club);
  memcpy(before,arena,sizeof(arena));memcpy(staff_before,staff,110);memcpy(image+0xae2c90-0x400000,row.date,8);image[0xae2c88-0x400000]=(unsigned char)row.flag;
  expected_club=club;expected_nation=nation;expected_nation_id=row.nation_id;first=row.first;kind=row.kind;route=row.route;extra=row.extra;captures=0;observed_manager=flag_calls=0;memset(message,0xa5,222);
  unsigned short cw0,cw1,sw0,sw1;uint32_t seh0,seh1;
  __asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw0),"=m"(sw0),"=r"(seh0));execute();
  __asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw1),"=m"(sw1),"=r"(seh1));
  for(unsigned j=0;j<4;j++){row.flags[j]=club[j*581+0x244];before[192+j*581+0x244]=row.flags[j];}
  if(!abi_ok||cw0!=cw1||((sw0^sw1)&0x3800)||seh0!=seh1||memcmp(staff,staff_before,110)||memcmp(arena,before,sizeof(arena))||captures>1||memcmp(human,human_before,sizeof(human)))die("ABI/x87/SEH/input/capture");
  if(memcmp(people,people_before,sizeof(people)))die("manager source mutation");
  if(flag_calls!=captures)die("flag read count");
  row.flag_calls=flag_calls;
  if(observed_manager==(uint32_t)people[0])row.token=1;else if(observed_manager==(uint32_t)people[1])row.token=2;else if(observed_manager)die("unknown resolved manager");
  row.captures=captures;memcpy(row.message,message,222);if(fwrite(&row,sizeof(row),1,out)!=1)die("write");
 }
 if(fclose(out))die("close");
 VirtualFree(image,0,MEM_RELEASE);return 0;
}
