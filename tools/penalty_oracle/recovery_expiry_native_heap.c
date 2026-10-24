/* Whole original expiry/history/preparation/new partition, real I/O and allocation boundaries. */
#define main unused_penalty_main
#include "main.c"
#undef main
__attribute__((used)) static void *entry;
__attribute__((used)) static uint32_t manager[4],flag,result,saved_sp,abi_ok;
__attribute__((used)) static unsigned char staff[110];
__attribute__((naked)) static void execute(void){__asm__ volatile(
 "pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n"
 "movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n"
 "pushl _flag\n pushl $_staff\n movl $_manager,%ecx\n call *_entry\n movl %eax,_result\n movl $0,_abi_ok\n"
 "cmpl _saved_sp,%esp\n jne 1f\n cmpl $0x12345678,%ebp\n jne 1f\n cmpl $0x23456789,%ebx\n jne 1f\n"
 "cmpl $0x3456789a,%esi\n jne 1f\n cmpl $0x456789ab,%edi\n jne 1f\n movl $1,_abi_ok\n"
 "1: movl _saved_sp,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}

static unsigned char *image,*queue,queue_before[22300],human[2*0xa6ef];static uint32_t queue_state[5],partition[3],notifications;static unsigned char *watched_injury,*watched_row;static unsigned char original_injury[48];static uint32_t original_index,archives;static uint32_t io_counts[6];
static FILE * __cdecl io_open(const char *path,const char *mode){io_counts[0]++;FILE *f=fopen(path,mode);if(!f)die("history fopen");return f;}
static int __cdecl io_seek(FILE *f,long offset,int whence){io_counts[1]++;int r=fseek(f,offset,whence);if(r)die("history fseek");return r;}
static long __cdecl io_tell(FILE *f){io_counts[2]++;long r=ftell(f);if(r<0)die("history ftell");return r;}
static size_t __cdecl io_write(const void *p,size_t size,size_t count,FILE *f){io_counts[3]++;if(p==watched_injury){uint32_t index;memcpy(&index,watched_row+14,4);if(size!=48||count!=1||memcmp(p,original_injury,48)||index!=original_index)die("archive ordering");archives++;}size_t r=fwrite(p,size,count,f);if(r!=count)die("history fwrite");return r;}
static size_t __cdecl io_read(void *p,size_t size,size_t count,FILE *f){io_counts[4]++;size_t r=fread(p,size,count,f);if(r!=count)die("history fread");return r;}
static int __cdecl io_close(FILE *f){io_counts[5]++;int r=fclose(f);if(r)die("history fclose");return r;}
static void __cdecl forbidden(void){die("unexpected diagnostic");}
static void put32(void *p,uint32_t v){memcpy(p,&v,4);}
static void hook(uint32_t a,void *fn){unsigned char *p=image+a-0x400000;*p=0xe9;put32(p+1,(uint32_t)fn-(uint32_t)(p+5));}
static unsigned char prepared_payload[222];
__attribute__((used)) static void *queue_trampoline;
__attribute__((used)) static void validate_queue_order(const unsigned char *message){uint32_t index;memcpy(&index,watched_row+14,4);if(index!=original_index||memcmp(watched_injury,original_injury,48)||archives!=(uint32_t)(original_injury[0]!=0x51))die("notification ordering");memcpy(prepared_payload,message,222);notifications++;}
__attribute__((naked)) static void observe_queue(void){__asm__ volatile("pushfl\n pushal\n movl 40(%esp),%eax\n pushl %eax\n call _validate_queue_order\n addl $4,%esp\n popal\n popfl\n jmp *_queue_trampoline");}
static uint32_t allocation_calls,allocation_bytes,old_total;
static HANDLE expiry_heap;
static void* WINAPI expiry_alloc(HANDLE h,DWORD flags,SIZE_T size){if(h!=expiry_heap||flags||queue||size!=(((old_total+100)*223+15)&~15u))die("OS alloc args");void*p=HeapAlloc(h,flags,size);if(!p)die("OS alloc");memset(p,0xa5,size);queue=p;allocation_calls++;allocation_bytes=(old_total+100)*223;return p;}
static void* WINAPI expiry_realloc(HANDLE h,DWORD flags,void*old,SIZE_T size){if(h!=expiry_heap||flags||old!=queue||size!=(((old_total+100)*223+15)&~15u))die("OS realloc args");unsigned char*p=HeapReAlloc(h,flags,old,size);if(!p)die("OS realloc");memset(p+old_total*223,0xa5,size-old_total*223);queue=p;allocation_calls++;allocation_bytes=(old_total+100)*223;return p;}
static void setup_expiry_crt(void){const uint32_t rel[][2]={{0x944e48,0xde3008},{0x944e85,0xde4404},{0x944eec,0xde4400},{0x944ef2,0x967154},{0x945698,0xde4404},{0x9458de,0xde4400},{0x9458e4,0x967160},{0x9458ee,0xde3008},{0x94895c,0xde300c}};for(unsigned j=0;j<sizeof(rel)/sizeof(*rel);j++){uint32_t v;memcpy(&v,image+rel[j][0]-0x400000,4);if(v!=rel[j][1])die("CRT operand");put32(image+rel[j][0]-0x400000,(uint32_t)(image+rel[j][1]-0x400000));}put32(image+0x9e4404,0);put32(image+0x9e3008,0);put32(image+0x9e300c,0);put32(image+0x567154,(uint32_t)expiry_alloc);put32(image+0x567160,(uint32_t)expiry_realloc);}

static uint32_t block_hash(const unsigned char *p){uint32_t h=2166136261u;for(unsigned j=0;j<22300;j++)h=(h^p[j])*16777619u;return h;}
__attribute__((used)) static void *flag_entry;
__attribute__((used)) static uint32_t observed_manager;
__attribute__((naked)) static void observe_flag(void){__asm__ volatile("pushfl\n pushl %eax\n movl 12(%esp),%eax\n movl %eax,_observed_manager\n popl %eax\n popfl\n jmp *_flag_entry");}
#pragma pack(push,1)
typedef struct{uint32_t k,scenario,id,count,index,flag,club,lb,la,archives;unsigned char rb[31],ra[31],ib[48],ia[48],fb[208],fa[208];uint32_t names[3],word10,word12,global_flag,date[2],pos,unread,counter,prev_id,dest_mark,next,new_unread,new_counter,admitted;unsigned char slot[223];uint32_t allocation_calls,allocation_bytes,total,start,block_hash,nodes[12],manager_meta[14];unsigned char flags[4],prepared[222];uint32_t resolved;}Row;
#pragma pack(pop)
int main(int argc,char **argv){
 if(argc!=4||sizeof(Row)!=1259)return 1;
 image=map_image(argv[1]);entry=image+0x62e700-0x400000;
 uint32_t v;memcpy(&v,image+0x62e780-0x400000,4);if(v!=0xae2364)die("count relocation");put32(image+0x62e780-0x400000,(uint32_t)(image+0xae2364-0x400000));put32(image+0xae2364-0x400000,32);
 const uint32_t relocs[][2]={
#include "injury_history_relocations.inc"
#include "notify_message_relocations.inc"
#include "notify_queue_relocations.inc"
#include "notify_gate_relocations.inc"
#include "club_notify_relocations.inc"
#include "club_notify_manager_relocations.inc"
#include "club_alternate_relocations.inc"
 };for(unsigned j=0;j<sizeof(relocs)/sizeof(*relocs);j++){memcpy(&v,image+relocs[j][0]-0x400000,4);if(v!=relocs[j][1])die("history relocation");put32(image+relocs[j][0]-0x400000,(uint32_t)(image+relocs[j][1]-0x400000));}
 hook(0x945b00,io_open);hook(0x946a22,io_seek);hook(0x946aae,io_tell);hook(0x945ce6,io_write);hook(0x945bfe,io_read);hook(0x945a09,io_close);
 hook(0x944cff,forbidden);hook(0x90d130,forbidden);hook(0x944c9f,forbidden);hook(0x66f4e0,forbidden);hook(0x5e8290,forbidden);setup_expiry_crt();hook(0x784100,forbidden);hook(0x90cfc0,forbidden);
 unsigned char *tramp=VirtualAlloc(NULL,16,MEM_RESERVE|MEM_COMMIT,PAGE_EXECUTE_READWRITE);if(!tramp)die("observer allocation");memcpy(tramp,image+0x786090-0x400000,5);tramp[5]=0xe9;put32(tramp+6,(uint32_t)(image+0x786095-0x400000)-(uint32_t)(tramp+10));queue_trampoline=tramp;hook(0x786090,observe_queue);
 uint32_t hm[2]={(uint32_t)human,2};put32(image+0xb63c98-0x400000,(uint32_t)hm);memset(human,0,sizeof(human));put32(image+0xae2350-0x400000,8);put32(image+0xae235c-0x400000,32);put32(image+0xb7431c-0x400000,(uint32_t)queue_state);image[0xdd6bec-0x400000]=image[0xdd6bed-0x400000]=0;
 const uint32_t types[]={
#include "notify_message_types.inc"
 };
 flag_entry=image+0x5fd210-0x400000;unsigned char *call=image+0x787618-0x400000;int32_t delta;memcpy(&delta,call+1,4);if(*call!=0xe8||call+5+delta!=(unsigned char*)flag_entry)die("flag observer target");put32(call+1,(uint32_t)observe_flag-(uint32_t)(call+5));
 const uint32_t pair_addresses[][2]={
#include "club_alternate_pairs.inc"
 };
 put32(image+0xae23a8-0x400000,1);put32(image+0x9cf488-0x400000,(uint32_t)-15);put32(image+0x9cf314-0x400000,(uint32_t)-14);put32(image+0x9cf434-0x400000,102);
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x37524552,2624,1259};fwrite(header,4,3,out);
 for(uint32_t k=0;k<2624;k++){
  Row row;memset(&row,0,sizeof(row));row.k=k;row.scenario=k/32%4;unsigned kind=k/4%17==16?0x51:types[k/4%17],variant=k%4;
  row.id=variant==2?32:2;row.count=32;row.index=variant==3?0xffffffff:(k/4)%3;row.flag=variant==0&&kind!=0x51?1:variant==1?0xdead0000:0;row.club=variant!=1;
  row.lb=row.scenario==0?0:row.scenario==2?156:104;
  memset(row.fb,0xa5,208);for(unsigned j=0;j<row.lb;j++)row.fb[j]=(unsigned char)(k*73+j*31);
  for(unsigned j=0;j<row.lb/52;j++)put32(row.fb+j*52+48,0xffffffff);
  if(row.scenario==2)put32(row.fb+100,104);
  for(unsigned j=0;j<31;j++)row.rb[j]=(unsigned char)(k*37+j*73);
  put32(row.rb+14,row.index);put32(row.rb+20,row.scenario==0?0xffffffff:row.scenario==3?52:0);put32(row.rb+24,row.scenario==0||row.scenario==3?0xffffffff:52);
  for(unsigned j=0;j<48;j++)row.ib[j]=(unsigned char)(k*19+j*31);row.ib[0]=kind;
  unsigned char rows[32*31+32],rows_before[sizeof(rows)],injuries[3*48+32],injuries_before[sizeof(injuries)],staff_before[110];
  memset(rows,0xa5,sizeof(rows));memcpy(rows+16+2*31,row.rb,31);memcpy(rows_before,rows,sizeof(rows));
  memset(injuries,0x5a,sizeof(injuries));unsigned index=row.index==0xffffffff?0:row.index;memcpy(injuries+16+index*48,row.ib,48);memcpy(injuries_before,injuries,sizeof(injuries));
  unsigned selected=k/32,profile=k/4%8;
  unsigned char fixture[3*64+4*581+4*160+2*110],fixture_before[sizeof(fixture)],relation[581+140];memset(fixture,0,sizeof(fixture));memset(relation,0,sizeof(relation));unsigned char *club=fixture+192,*nation=club+4*581,*person=nation+4*160;
  uint32_t tokens[4]={0,1,2,0},ids[2]={16,17};int32_t cids[4]={24,15,15,15},links[4]={-15,-14,-13,-13};
  unsigned rel=profile==2||profile==3;int32_t value=profile==2?399:400;
  if(profile==2||profile==3)cids[1]=16;
  if(profile==4)tokens[0]=1;
  if(profile==5){tokens[0]=2;ids[1]=15;}
  if(profile==6){ids[0]=15;cids[1]=25;}
  if(profile==7){tokens[1]=0;tokens[2]=1;cids[1]=25;}
  put32(relation+0x53,(uint32_t)(relation+581));put32(relation+581+0x88,(uint32_t)value);
  memset(human,0,sizeof(human));
  for(unsigned j=0;j<2;j++){
   unsigned char *p=person+j*110;put32(p,ids[j]);put32(p+0x24,j==0&&rel?(uint32_t)relation:0);
   human[j*0xa6ef+0x9a05]=human[j*0xa6ef+0x9a06]=1;
   uint32_t m[]={ids[j],0,0,1,1,j==0&&rel,(uint32_t)(j==0&&rel?value:0)};memcpy(row.manager_meta+j*7,m,sizeof(m));
  }
  for(unsigned j=0;j<4;j++){
   put32(club+j*581,(uint32_t)cids[j]);put32(club+j*581+0xcf,tokens[j]?(uint32_t)(person+(tokens[j]-1)*110):0);put32(club+j*581+0x53,(uint32_t)(nation+j*160));put32(nation+j*160,(uint32_t)links[j]);club[j*581+0x244]=(unsigned char)((j+1)*37);
   row.nodes[j*3]=(uint32_t)cids[j];row.nodes[j*3+1]=(uint32_t)links[j];row.nodes[j*3+2]=tokens[j];
  }
  put32(nation+0x71,k*0x12345u);put32(image+0xae23b4-0x400000,(uint32_t)club);
  for(unsigned j=0;j<82;j++){put32(image+pair_addresses[j][0]-0x400000,0x100000+j);put32(image+pair_addresses[j][1]-0x400000,0x200000+j);}
  uint32_t left=profile==3?2:24,right=profile==3?24:profile==1||profile==7?0xffffffff:2;
  put32(image+pair_addresses[selected][0]-0x400000,left);put32(image+pair_addresses[selected][1]-0x400000,right);
  if(profile==7){unsigned next=(selected+1)%82;put32(image+pair_addresses[next][0]-0x400000,25);put32(image+pair_addresses[next][1]-0x400000,0xffffffff);}
  memset(staff,0x69,sizeof(staff));put32(staff,row.id);put32(staff+0x39,row.club?(uint32_t)club:0);put32(staff+0x1a,(uint32_t)nation);
  for(unsigned j=0;j<3;j++){row.names[j]=k*0x1020305+j;put32(staff+4+j*4,(uint32_t)(fixture+j*64));put32(fixture+j*64+0x33,row.names[j]);}
  row.word10=(uint16_t)(k*73);row.word12=(uint16_t)(k*131);memcpy(staff+0x10,&row.word10,2);memcpy(staff+0x12,&row.word12,2);memcpy(staff_before,staff,110);
  row.global_flag=k&255;row.date[0]=k*0x1234567u;row.date[1]=k^0xdead0000u;image[0xae2c88-0x400000]=(unsigned char)row.global_flag;memcpy(image+0xae2c90-0x400000,row.date,8);
  memcpy(fixture_before,fixture,sizeof(fixture));memset(prepared_payload,0xa5,222);observed_manager=0;
  old_total=k/32%2*100;row.pos=old_total;row.unread=0;row.counter=k/512%2?0xffffffff:k*0x19731973u;row.prev_id=0;row.dest_mark=1;
  expiry_heap=HeapCreate(0,0,0);if(!expiry_heap)die("heap");put32(image+0x9e4400,(uint32_t)expiry_heap);queue=old_total?HeapAlloc(expiry_heap,0,22300):NULL;if(old_total&&!queue)die("old queue allocation");
  if(old_total){memset(queue,0xa5,22300);memcpy(queue_before,queue,22300);}
  partition[0]=partition[1]=0xffffffff;partition[2]=0;queue_state[0]=(uint32_t)queue;queue_state[1]=old_total;queue_state[2]=(uint32_t)partition;queue_state[3]=0;queue_state[4]=row.counter;notifications=allocation_calls=allocation_bytes=0;
  FILE *f=fopen(argv[3],"wb");if(!f||fwrite(row.fb,1,row.lb,f)!=row.lb||fclose(f))die("fixture file");
  uint32_t history[2]={(uint32_t)argv[3],48};manager[0]=(uint32_t)(rows+16);manager[1]=(uint32_t)(injuries+16);manager[2]=0;manager[3]=(uint32_t)history;flag=row.flag;
  watched_row=rows+16+2*31;watched_injury=injuries+16+index*48;memcpy(original_injury,row.ib,48);original_index=row.index;archives=0;
  unsigned short cw0,cw1,sw0,sw1;uint32_t seh0,seh1;
  __asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw0),"=m"(sw0),"=r"(seh0));execute();
  __asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw1),"=m"(sw1),"=r"(seh1));
  if(!abi_ok||cw0!=cw1||((sw0^sw1)&0x3800)||seh0!=seh1||memcmp(staff,staff_before,110))die("ABI/x87/SEH/source");
  memcpy(row.ra,watched_row,31);memcpy(row.ia,watched_injury,48);row.archives=archives;
  memcpy(rows_before+16+2*31+14,row.ra+14,4);memcpy(rows_before+16+2*31+20,row.ra+20,8);injuries_before[16+index*48]=row.ia[0];
  if(memcmp(rows_before,rows,sizeof(rows))||memcmp(injuries_before,injuries,sizeof(injuries)))die("unexpected table writes");
  f=fopen(argv[3],"rb");if(!f)die("result file");fseek(f,0,SEEK_END);row.la=ftell(f);rewind(f);if(row.la>208)die("file bound");memset(row.fa,0xa5,208);if(fread(row.fa,1,row.la,f)!=row.la||fclose(f))die("result read");
  row.next=partition[1];row.new_unread=partition[2];row.new_counter=queue_state[4];row.admitted=notifications;
  row.allocation_calls=allocation_calls;row.allocation_bytes=allocation_bytes;row.total=queue_state[1];row.start=partition[0];row.block_hash=0;
  if(allocation_calls!=(profile==4?notifications:0)||allocation_calls>1||queue_state[0]!=(uint32_t)queue||queue_state[2]!=(uint32_t)partition||queue_state[3]!=0)die("queue allocation/state");
  if(old_total&&memcmp(queue_before,queue,22300))die("old partition changed");
  if(partition[0]==0xffffffff){memset(row.slot,0xa5,223);if(queue_state[1]!=old_total)die("unallocated total");}
  else{
   if(partition[0]!=old_total||queue_state[1]!=old_total+100||allocation_bytes!=(old_total+100)*223)die("new partition");
   memcpy(row.slot,queue+old_total*223,223);row.block_hash=block_hash(queue+old_total*223);
   for(unsigned j=1;j<100;j++){unsigned char expected[223];memset(expected,0xa5,223);put32(expected+214,0);put32(expected+218,1);if(memcmp(expected,queue+(old_total+j)*223,223))die("new slot initialization");}
  }
  if(queue&&!HeapFree(expiry_heap,0,queue))die("queue free");queue=NULL;if(!HeapValidate(expiry_heap,0,NULL)||!HeapDestroy(expiry_heap))die("heap cleanup");
  for(unsigned j=0;j<4;j++){row.flags[j]=club[j*581+0x244];fixture_before[192+j*581+0x244]=row.flags[j];}
  if(memcmp(fixture,fixture_before,sizeof(fixture)))die("unexpected club/source writes");
  memcpy(row.prepared,prepared_payload,222);if(observed_manager==(uint32_t)person)row.resolved=1;else if(observed_manager==(uint32_t)(person+110))row.resolved=2;else if(observed_manager)die("unknown resolved manager");
  if(fwrite(&row,sizeof(row),1,out)!=1)die("write");
 }
 if(fclose(out)||remove(argv[3]))die("cleanup");
 printf("open=%u seek=%u tell=%u write=%u read=%u close=%u\n",io_counts[0],io_counts[1],io_counts[2],io_counts[3],io_counts[4],io_counts[5]);
 VirtualFree(image,0,MEM_RELEASE);return 0;
}
