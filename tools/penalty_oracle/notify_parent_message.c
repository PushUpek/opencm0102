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


static unsigned char *image,message[222],human[0xa6ef],human_before[0xa6ef];static uint32_t captures;static void *expected_club,*expected_nation;static uint32_t expected_nation_id;
static uint32_t __attribute__((thiscall)) capture(void *self,const void *msg,void *club,uint32_t zero,void *nation,uint32_t nation_id,uint32_t route_value){
 (void)self;if(club!=expected_club||zero||nation!=expected_nation||nation_id!=expected_nation_id||route_value!=route)die("handoff arguments");memcpy(message,msg,222);captures++;return 1;
}
static void put32(void *p,uint32_t v){memcpy(p,&v,4);}
static void __cdecl forbidden(void){die("excluded notification branch");}
static void hook(uint32_t a,void *fn){unsigned char *p=image+a-0x400000;*p=0xe9;put32(p+1,(uint32_t)fn-(uint32_t)(p+5));}
#pragma pack(push,1)
typedef struct{uint32_t k,first,kind,route,extra,id,names[3],word10,word12,flag,date[2],club,nation,nation_id,captures,club_id,manager_present,manager_id,status_a,status_b,count;uint32_t nodes[8];unsigned char message[222];}Row;
#pragma pack(pop)
int main(int argc,char **argv){
 if(argc!=3||sizeof(Row)!=350)return 1;
 image=map_image(argv[1]);entry=image+0x630ee0-0x400000;
 const uint32_t relocs[][2]={
#include "notify_message_relocations.inc"
#include "notify_gate_relocations.inc"
#include "club_notify_relocations.inc"
 };for(unsigned j=0;j<sizeof(relocs)/sizeof(*relocs);j++){uint32_t v;memcpy(&v,image+relocs[j][0]-0x400000,4);if(v!=relocs[j][1])die("relocation");put32(image+relocs[j][0]-0x400000,(uint32_t)(image+relocs[j][1]-0x400000));}
 hook(0x786090,capture);hook(0x90cfc0,forbidden);hook(0x944cff,forbidden);hook(0x90d130,forbidden);hook(0x944c9f,forbidden);hook(0x5e8290,forbidden);
 uint32_t hm[2]={(uint32_t)human,1};put32(image+0xb63c98-0x400000,(uint32_t)hm);put32(image+0xae2364-0x400000,32);put32(image+0xae2350-0x400000,8);put32(image+0xae235c-0x400000,32);put32(image+0xae23a8-0x400000,1);
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x3250544e,4096,350};fwrite(header,4,3,out);
 const uint32_t types[]={
#include "notify_message_types.inc"
 };
 for(uint32_t k=0;k<4096;k++){
  Row row;memset(&row,0,sizeof(row));row.k=k;row.first=(k*0x19731900u)|(k&255);row.kind=types[k/256];row.route=k*0x12345600u;row.extra=k*0x19731973u;row.id=k*0x1020305u;
  for(unsigned j=0;j<3;j++)row.names[j]=k*0x9e3779b9u+j*0x1020305u;
  row.word10=(uint16_t)(k*73);row.word12=(uint16_t)(k*131);row.flag=k&255;row.date[0]=k*0x1234567u;row.date[1]=0xdead0000u^k;unsigned scenario=k%8;row.club=scenario!=0;row.club_id=(scenario>=3&&scenario<=6)?24:23;row.manager_present=scenario!=1;row.manager_id=(uint32_t[]){16,16,15,16,17,16,0x7fffffff,0x80000000}[scenario];row.status_a=scenario==5?0:k*0x19731973u;row.status_b=scenario==5?0:0x80000000;row.count=32;if(scenario<=1&&k/64%2)row.kind=77;row.nation=1;row.nation_id=row.nation?k*0x12345u:0;
  unsigned char arena[3*64+4*581+4*160],before[sizeof(arena)],staff_before[110];memset(arena,0x69,sizeof(arena));unsigned char *club=arena+192,*nation=club+4*581;
  memset(staff,0x5a,sizeof(staff));put32(staff,row.id);for(unsigned j=0;j<3;j++){put32(staff+4+j*4,(uint32_t)(arena+j*64));put32(arena+j*64+0x33,row.names[j]);}
  memcpy(staff+0x10,&row.word10,2);memcpy(staff+0x12,&row.word12,2);put32(staff+0x39,row.club?(uint32_t)club:0);put32(staff+0x1a,row.nation?(uint32_t)nation:0);put32(nation+0x71,row.nation_id);
  unsigned char person[4];put32(person,row.manager_id);put32(club,row.club_id);put32(club+0xcf,row.manager_present?(uint32_t)person:0);memset(human,0x5a,sizeof(human));put32(human+0x9ace,row.status_a);put32(human+0x9a01,row.status_b);memcpy(human_before,human,sizeof(human));
  unsigned length=k/8%4+1,step=k/32%2?3:1;
  for(unsigned j=0;j<4;j++){put32(club+j*581,23);put32(club+j*581+0xcf,j?0:(row.manager_present?(uint32_t)person:0));put32(club+j*581+0x53,(uint32_t)(nation+j*160));put32(nation+j*160,(uint32_t)-16);}
  for(unsigned j=0;j<length;j++){unsigned slot=j*step%4,next=(j+1)*step%4;put32(club+slot*581,j+1==length?23:24+j);put32(nation+slot*160,next-16);}
  row.club_id=*(uint32_t*)club;
  for(unsigned j=0;j<4;j++){memcpy(&row.nodes[j*2],club+j*581,4);memcpy(&row.nodes[j*2+1],nation+j*160,4);}
  put32(image+0xae23b4-0x400000,(uint32_t)club);
  memcpy(before,arena,sizeof(arena));memcpy(staff_before,staff,110);memcpy(image+0xae2c90-0x400000,row.date,8);image[0xae2c88-0x400000]=(unsigned char)row.flag;
  expected_club=row.club?club:NULL;expected_nation=row.nation?nation:NULL;expected_nation_id=row.nation_id;first=row.first;kind=row.kind;route=row.route;extra=row.extra;captures=0;memset(message,0xa5,222);
  unsigned short cw0,cw1,sw0,sw1;uint32_t seh0,seh1;
  __asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw0),"=m"(sw0),"=r"(seh0));execute();
  __asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw1),"=m"(sw1),"=r"(seh1));
  if(!abi_ok||cw0!=cw1||((sw0^sw1)&0x3800)||seh0!=seh1||memcmp(staff,staff_before,110)||memcmp(arena,before,sizeof(arena))||captures>1||memcmp(human,human_before,sizeof(human)))die("ABI/x87/SEH/input/capture");
  row.captures=captures;memcpy(row.message,message,222);if(fwrite(&row,sizeof(row),1,out)!=1)die("write");
 }
 if(fclose(out))die("close");
 VirtualFree(image,0,MEM_RELEASE);return 0;
}
