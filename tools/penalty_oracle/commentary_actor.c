#define COMMENTARY_REPLAY_NO_MAIN
#include "commentary_replay.c"
#pragma pack(push,1)
typedef struct{uint32_t v[24];unsigned char player[446],date[8],staff_date[4],registry[64][23];Draw draws[8];unsigned char dates[16];}ActorRow;
#pragma pack(pop)
static unsigned actor_case;static LONG CALLBACK actor_fault(EXCEPTION_POINTERS*p){fprintf(stderr,"actor fault case=%u code=%lx at=%p native=%lx\n",actor_case,p->ExceptionRecord->ExceptionCode,p->ExceptionRecord->ExceptionAddress,(unsigned long)((uint32_t)p->ExceptionRecord->ExceptionAddress-(uint32_t)image+0x400000));ExitProcess(9);return 0;}
static void*actor_query_original;static unsigned actor_queries;
static uint32_t __attribute__((thiscall)) actor_query_observer(void*self,void*staff,void*parent,int category,int kind,void*date){actor_queries++;typedef uint32_t(__attribute__((thiscall))*Fn)(void*,void*,void*,int,int,void*);return ((Fn)actor_query_original)(self,staff,parent,category,kind,date);}
static void*actor_hook(uint32_t at,void*fn,unsigned n){unsigned char*t=VirtualAlloc(NULL,n+5,MEM_COMMIT|MEM_RESERVE,PAGE_EXECUTE_READWRITE);memcpy(t,va(at),n);t[n]=0xe9;put32(t+n+1,(uint32_t)va(at+n)-(uint32_t)t-n-5);*(unsigned char*)va(at)=0xe9;put32(va(at+1),(uint32_t)fn-(uint32_t)va(at+5));return t;}
__attribute__((naked))static void actor_execute(void){__asm__ volatile("pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n pushl _arguments\n movl _match_pointer,%ecx\n call *_entry\n movl %eax,_returned\n movl $0,_abi_ok\n cmpl _saved_sp,%esp\n jne 1f\n cmpl $0x12345678,%ebp\n jne 1f\n cmpl $0x23456789,%ebx\n jne 1f\n cmpl $0x3456789a,%esi\n jne 1f\n cmpl $0x456789ab,%edi\n jne 1f\n movl $1,_abi_ok\n 1: popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
#ifndef COMMENTARY_ACTOR_NO_MAIN
int main(int argc,char**argv){
 if(argc!=3||sizeof(ActorRow)!=2362)die("actor layout/usage");AddVectoredExceptionHandler(1,actor_fault);image=map_image(argv[1]);entry=va(0x717470);
 const uint32_t rs[][2]={
#include "choice_relocations.inc"
#include "commentary_actor_relocations.inc"
 };for(unsigned j=0;j<sizeof(rs)/sizeof(*rs);j++){uint32_t old=get32(va(rs[j][0]));if(old==rs[j][1])put32(va(rs[j][0]),(uint32_t)va(old));else if(old!=(uint32_t)va(rs[j][1]))die("actor relocation");}
 actor_query_original=actor_hook(0x757da0,actor_query_observer,7);
 unsigned char*match=VirtualAlloc((void*)0x20000000,65536,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE),*before=malloc(65536);if(match!=(void*)0x20000000||!before)die("actor arena");unsigned char registry[64*23],manager[12];put32(manager,(uint32_t)registry);put32(manager+8,64);put32(va(0xb6b7c8),(uint32_t)manager);put32(va(0xae2364),100);*(unsigned char*)va(0xae249e)|=1;*(unsigned char*)va(0xae2418)|=1;
 const uint32_t sites[]={0x7177d8,0x717847,0x7178ab,0x717924,0x717990,0x7179c4,0x717a22,0x717a78,0x717ab8,0x717b4e,0x717b81,0x717ba6,0x717bc9,0x90d06e};
 FILE*f=fopen(argv[2],"wb");if(!f)die("actor output");uint32_t header[]={0x31544341,12288,2362};fwrite(header,4,3,f);unsigned short saved,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(saved));
 for(unsigned k=0;k<12288;k++){
  actor_case=k;unsigned profile=k/3;ActorRow row={0};uint32_t*v=row.v;v[0]=k;v[1]=(unsigned[]){24,53,64}[k%3];v[2]=(uint16_t[]){0x219e,0x219f,0x21a0,0x21a1,0x21a2,0x21b0,0x21b1,0x21b2,0x21b3,0x21b4,0x21b5,0x21b6,0x21b7,0x21b8,0x1f40,0x21e5}[profile%16];v[3]=profile/16%17==0;v[4]=(uint32_t)(int32_t)(int16_t)(profile*37);v[5]=1;v[6]=profile/17%19==0?100:42;v[7]=100;v[8]=84;v[9]=profile/19%3!=0;v[10]=profile/23%3!=0;v[11]=profile/29%3?4:0;v[12]=profile/31%25;v[13]=0x12345678+profile*7919;v[14]=profile%3?profile*53%51000:50999;v[15]=profile*17%32768;
  memset(match,0,65536);unsigned char*p=match+0x4796,*staff=match+0xe000,*parent=match+0xe100,*info=match+0xe200;match_pointer=p;put32(p+0x19e,(uint32_t)match);put32(p+0x69,(uint32_t)staff);put32(p+0xf9,(uint32_t)parent);put32(p+0x6d,(uint32_t)info);put32(staff,v[6]);put32(parent,v[8]);info[0x11]=v[12];p[0x27]=profile%2;p[3]=profile/7%4;p[0xc]=profile/11%3;p[0x10]=profile/13%3;p[0x17]=(unsigned char)(int8_t)(profile/5%17-5);p[0x1f]=(unsigned char)(int8_t)(profile/3);p[0x30]=profile/2%2;p[10]=(unsigned char[]){0,1,2,3,5,10,255}[profile/37%7];p[0x14]=profile/41%8;p[0x19]=0;put16(p+0x35,(uint16_t[]){0,4000,6500,7000,7500,8000,9000,32767}[(profile/16)%8]);put16(p+0x39,profile/43%2?251:250);put16(match+0x8ed0,v[4]);put32(match+0xf5aa,v[9]?(uint32_t)p:0);put32(match+0xf5a6,v[10]?(uint32_t)(p+446):0);put32(match+0x8ebc+p[0x27]*4,(uint32_t)match+0xe300);put16(match+0xe300,v[11]);if(v[2]>=0x1f40&&v[2]<=0x21e4)put32(match+4*(v[2]+1000*p[0x27])-0x7ae2,v[3]);
  unsigned year=(unsigned[]){1900,1999,2000,2001,2004,2100,2400}[profile/47%7],day=(unsigned[]){0,1,6,7,29,30,31,59,60,90,180,365}[profile/53%12];put16(row.date,day);put16(row.date+2,year);put32(row.date+4,0x13579bdf);put16(row.staff_date,profile/59%2?day:0);put16(row.staff_date+2,profile/59%2?year:year-1);memcpy(staff+0x3e,row.staff_date,4);memcpy(row.player,p,446);
  for(unsigned j=0;j<64;j++){unsigned char*r=row.registry[j];put16(r,(uint16_t)(day-(profile/61%3)));put16(r+2,year);put32(r+8,42);put32(r+12,84);r[16]=profile/67%3;put16(r+17,j);put32(r+19,0xffffffff);}
  v[23]=get32(match+0xbf2+p[0x27]*4000);memcpy(before,match,65536);uint32_t baseline[7],base_queries=0;unsigned char base_dates[16];
  for(unsigned pass=0;pass<2;pass++){
   memcpy(match,before,65536);memcpy(registry,row.registry,sizeof(registry));memcpy(va(0xae2c90),row.date,8);reset(v+13);actor_queries=replay_count=replay_depth=0;memset(replay_logs,0,sizeof(replay_logs));arguments[0]=v[2];
   for(unsigned j=0;j<sizeof(sites)/sizeof(*sites);j++)put32(va(sites[j]+1),(uint32_t)(pass?(void*)replay_rng:va(0x90cfc0))-(uint32_t)va(sites[j]+5));
   uint32_t seh0,seh1;unsigned short cw,sw0,sw1;__asm__ volatile("movl %%fs:0,%0;fnclex;fldcw %2;fnstsw %1":"=r"(seh0),"=m"(sw0):"m"(modes[k%3]));actor_execute();__asm__ volatile("movl %%fs:0,%0;fnstcw %1;fnstsw %2":"=r"(seh1),"=m"(cw),"=m"(sw1));if(!abi_ok||seh0!=seh1||cw!=modes[k%3]||((sw0^sw1)&0x3800))die("actor ABI/SEH/CW/TOP");
   state(v+16);v[19]=returned;v[20]=get32(match+0xbf2+p[0x27]*4000);v[21]=replay_count;v[22]=actor_queries;memcpy(row.dates,va(0xae24c0),8);memcpy(row.dates+8,va(0xae2428),8);
   put32(match+0xbf2+p[0x27]*4000,v[23]);if(memcmp(match,before,65536)||memcmp(registry,row.registry,sizeof(registry)))die("actor footprint");
   uint32_t now[]={v[16],v[17],v[18],v[19],v[20],v[22],0};if(!pass){memcpy(baseline,now,sizeof(now));base_queries=actor_queries;memcpy(base_dates,row.dates,16);}else if(memcmp(baseline,now,sizeof(now))||base_queries!=actor_queries||memcmp(base_dates,row.dates,16))die("actor observer");
  }
  if(replay_count>8)die("actor trace");memcpy(row.draws,replay_logs,replay_count*40);fwrite(&row,sizeof(row),1,f);
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(f))die("actor close");return 0;
}
#endif
