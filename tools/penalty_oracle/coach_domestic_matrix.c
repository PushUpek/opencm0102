/* Actual006E2F20 on a reconstructed port-prefix arena and same-entry raw graph.
 * Not a new live intermediate state and never a supplied production matrix. */
#define main unused_penalty_main
#include "main.c"
#undef main
static unsigned char*image;
static void*va(uint32_t a){return image+a-0x400000;}
static uint32_t rd(const void*p){uint32_t v;memcpy(&v,p,4);return v;}
static void wr(void*p,uint32_t v){memcpy(p,&v,4);}
static void die_rng(void){die("matrix unexpectedly used RNG");}
static LONG CALLBACK fault(EXCEPTION_POINTERS*p){fprintf(stderr,"matrix fault original=%08lx access=%08lx\n",(unsigned long)((unsigned char*)p->ExceptionRecord->ExceptionAddress-image+0x400000),(unsigned long)p->ExceptionRecord->ExceptionInformation[1]);ExitProcess(2);return EXCEPTION_CONTINUE_SEARCH;}
typedef int32_t(__cdecl*Native_Score)(void*,void*,void*,uint32_t,uint32_t,void*,void*,void*,int,uint64_t,uint32_t,uint32_t,uint32_t,void*);
static Native_Score real_score;static uint32_t*trace_arguments;static uint32_t trace_count,trace_rows[200000][6];
static int32_t __cdecl traced_score(void*staff,void*info,void*live,uint32_t role,uint32_t policy,void*club,void*team,void*coach,int minimum,uint64_t options,uint32_t slot,uint32_t team_options,uint32_t other,void*human){
 if(trace_count>=200000)die("assignment trace budget");unsigned id=0xffffffff;
 for(unsigned j=0;j<trace_arguments[1];j++)if(trace_arguments[5+j]==(uint32_t)staff){id=j;break;}
 if(id==0xffffffff)die("assignment trace candidate");uint32_t row[]={id,role&65535,other&65535,(uint32_t)options,(uint32_t)(options>>32),slot&255};memcpy(trace_rows[trace_count++],row,24);
 return real_score(staff,info,live,role,policy,club,team,coach,minimum,options,slot,team_options,other,human);
}
static void*__cdecl allocate(unsigned n,unsigned size){return calloc(n,size);}
static void __cdecl release(void*p){free(p);}
static void jump(uint32_t at,void*target){*(unsigned char*)va(at)=0xe9;wr(va(at+1),(uint32_t)target-(uint32_t)va(at+5));}
int main(int argc,char**argv){
 if(argc!=5&&argc!=6)die("usage: matrix EXE arena arguments output");image=map_image(argv[1]);AddVectoredExceptionHandler(1,fault);
 const uint32_t relocs[][2]={
#include "coach_domestic_relocations.inc"
#include "recovery_relocations.inc"
 };for(unsigned j=0;j<sizeof(relocs)/sizeof(*relocs);j++){uint32_t old=rd(va(relocs[j][0])),value=(uint32_t)va(relocs[j][1]);if(old==relocs[j][1])wr(va(relocs[j][0]),value);else if(old!=value)die("matrix relocation");}
 for(unsigned j=0;j<22;j++){uint32_t old=rd(va(0x7c254c+j*4));if(old<0x7c21ad||old>0x7c253c)die("history value table");wr(va(0x7c254c+j*4),(uint32_t)va(old));}
 for(unsigned j=0;j<6;j++){uint32_t old=rd(va(0x7c3a28+j*4));if(old!=0x7c3987+(j==0?0:j*5-1))die("history kind table");wr(va(0x7c3a28+j*4),(uint32_t)va(old));}
 *(unsigned char*)va(0x90cfc0)=0xe9;wr(va(0x90cfc1),(uint32_t)die_rng-(uint32_t)va(0x90cfc5));
 unsigned char*a=VirtualAlloc((void*)0x20000000,1048576,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE);if(a!=(void*)0x20000000)die("matrix arena");
 FILE*f=fopen(argv[2],"rb");if(!f||fread(a,1,1048576,f)!=1048576)die("matrix arena input");fclose(f);uint32_t args[145];f=fopen(argv[3],"rb");if(!f||fread(args,4,145,f)!=145)die("matrix arguments input");fclose(f);
 unsigned count=args[1],positions=args[2],staff_count=rd(a+0xff174),history_count=rd(a+0xff804),rows_count=rd(a+0xff810);uint32_t*rows=(void*)(uintptr_t)rd(a+0xff80c);
 if(count>20||positions>20||staff_count>100000||history_count>100000||rows_count>40||rd(a+0xff800)!=0x31524343)die("matrix bounds");
 unsigned max_link=0,max_history=0;for(unsigned j=0;j<rows_count;j++){uint32_t*r=rows+j*9;if((int32_t)r[2]>=0&&r[2]>max_link)max_link=r[2];for(unsigned k=5;k<=7;k+=2)if((int32_t)r[k]>=0&&r[k]>max_history)max_history=r[k];}
 if(max_link>1000000||max_history>1000000)die("matrix graph budget");
 unsigned char*db=calloc(staff_count,79),*links=calloc(max_link+1,80),*hist_indices=malloc(history_count*39),*hist_records=calloc(max_history+1,32),*rec=calloc(staff_count,31);if(!db||!links||!hist_indices||!hist_records||!rec)die("matrix graph allocation");memset(hist_indices,0xff,history_count*39);
 for(unsigned j=0;j<rows_count;j++){
  uint32_t*r=rows+j*9;if(r[0]>=staff_count)continue;
  if(r[1])memcpy(db+r[0]*79,(void*)(uintptr_t)r[1],79);else{wr(db+r[0]*79,0xffffffff);wr(db+r[0]*79+4,0xffffffff);}
  if((int32_t)r[2]>=0){if(!r[3])die("matrix missing raw link");memcpy(links+r[2]*80,(void*)(uintptr_t)r[3],80);}
  if(r[4]){
   unsigned char*staff=NULL;for(unsigned p=0;p<40;p++){uint32_t token=rd(a+0x4796+p*446+0x69);if(token&&rd((void*)(uintptr_t)token)==r[0]){staff=(void*)(uintptr_t)token;break;}}
   if(!staff)die("matrix missing staff/info");uint32_t id=rd((void*)(uintptr_t)rd(staff+0x61));if(id>=history_count)die("matrix history player bounds");memcpy(hist_indices+id*39,(void*)(uintptr_t)r[4],39);
  }
  for(unsigned k=5;k<=7;k+=2)if((int32_t)r[k]>=0){if(!r[k+1])die("matrix missing raw history");memcpy(hist_records+r[k]*32,(void*)(uintptr_t)r[k+1],32);}
 }
 unsigned char manager[52];memcpy(manager,(void*)(uintptr_t)rd(a+0xff808),52);wr(manager+4,(uint32_t)hist_records);wr(manager+0x30,(uint32_t)hist_indices);
 for(unsigned j=0;j<40;j++){uint32_t staff=rd(a+0x4796+j*446+0x69);if(staff&&rd((void*)(uintptr_t)staff)<staff_count){uint32_t row=rd(a+0xff040+j*4);if(!row)die("matrix missing recovery");memcpy(rec+rd((void*)(uintptr_t)staff)*31,(void*)(uintptr_t)row,31);}}
 uint32_t link_manager=(uint32_t)links,recovery_manager[3]={(uint32_t)rec,rd(a+0xff028),rd(a+0xff02c)-1};unsigned char*team=(void*)(uintptr_t)args[0],*club=(void*)(uintptr_t)rd(team+0x2f);
 wr(va(0xae1050),rd(a+0xff814)?(uint32_t)&link_manager:0);wr(va(0xae2d0c),(uint32_t)db);wr(va(0xae23b4),(uint32_t)club-rd(club)*581);wr(va(0xae2364),staff_count);wr(va(0xae236c),history_count);wr(va(0xb74350),(uint32_t)manager);wr(va(0xb63d28),(uint32_t)recovery_manager);wr(va(0xdd7120),rd(a+0xff134));memcpy(va(0xae2c90),(void*)(uintptr_t)rd(a+0xff01c),8);*(unsigned char*)va(0xae249d)=1;*(unsigned char*)va(0xb63d10)=7;
 typedef int32_t(__cdecl*Score)(void*,void*,void*,uint32_t,uint32_t,void*,void*,void*,int,uint64_t,uint32_t,uint32_t,uint32_t,void*);
 f=fopen(argv[4],"wb");uint32_t header[]={count,positions,43};if(!f||fwrite(header,4,3,f)!=3)die("matrix header");unsigned short saved,cw=0x27f;__asm__ volatile("fnstcw %0;fldcw %1":"=m"(saved):"m"(cw));
 for(unsigned candidate=0;candidate<count;candidate++)for(unsigned col=0;col<positions;col++){
  unsigned char*staff=(void*)(uintptr_t)args[5+candidate],*live=NULL;unsigned id=rd(staff);if(id>=staff_count)die("matrix unsupported staff bound");
  for(unsigned j=0;j<40;j++)if(rd(a+0x4796+j*446+0x69)==(uint32_t)staff){live=a+0x4796+j*446;break;}
  if(!live)die("matrix missing live player");unsigned char before[31];memcpy(before,rec+id*31,31);memcpy(va(0xae2428),(void*)(uintptr_t)rd(a+0xff020),8);
  unsigned short after,sw0,sw1;__asm__ volatile("fnclex;fnstsw %0":"=m"(sw0));
  int32_t value=((Score)va(0x6e2f20))(staff,(void*)(uintptr_t)rd(staff+0x61),live,args[25+col],args[3],club,team,NULL,-1,(uint64_t)args[105+col]|(uint64_t)args[125+col]<<32,args[85+col],args[4],args[45+col],NULL);
  __asm__ volatile("fnstcw %0;fnstsw %1":"=m"(after),"=m"(sw1));if(after!=cw||((sw0^sw1)&0x3800))die("matrix CW/TOP");
  if(fwrite(&value,4,1,f)!=1||fwrite(rec+id*31,1,31,f)!=31||fwrite(va(0xae2428),1,8,f)!=8)die("matrix output");memcpy(rec+id*31,before,31);
 }
 if(argc==6){
  unsigned char*trampoline=VirtualAlloc(NULL,16,MEM_RESERVE|MEM_COMMIT,PAGE_EXECUTE_READWRITE);if(!trampoline)die("score trampoline");
  if(memcmp(va(0x6e2f20),"\x83\xec\x50\x53\x8b\x5c\x24\x58",8))die("score entry fingerprint");memcpy(trampoline,va(0x6e2f20),8);trampoline[8]=0xe9;wr(trampoline+9,(uint32_t)va(0x6e2f28)-(uint32_t)(trampoline+13));real_score=(Native_Score)trampoline;
  trace_arguments=args;trace_count=0;jump(0x6e2f20,traced_score);jump(0x945501,allocate);jump(0x9452ca,release);
  void*candidates[20],*selected[20]={0};uint16_t roles[20],other[20];uint64_t options[20];unsigned char slots[20];
  for(unsigned j=0;j<20;j++){candidates[j]=(void*)(uintptr_t)args[5+j];roles[j]=(uint16_t)args[25+j];other[j]=(uint16_t)args[45+j];options[j]=(uint64_t)args[105+j]|(uint64_t)args[125+j]<<32;slots[j]=(unsigned char)args[85+j];}
  memcpy(va(0xae2428),(void*)(uintptr_t)rd(a+0xff020),8);unsigned char*arena_before=malloc(1048576),*rec_before=malloc(staff_count*31);if(!arena_before||!rec_before)die("assignment guard allocation");memcpy(arena_before,a,1048576);memcpy(rec_before,rec,staff_count*31);
  typedef unsigned(__cdecl*Assign)(void*,int,void*,int,int,void*,unsigned,void*,void*,void*,void*,void*,void*,unsigned,void*);
  unsigned short sw0,sw1,after;__asm__ volatile("fnclex;fnstsw %0":"=m"(sw0));
  unsigned returned=((Assign)va(0x6e2000))(candidates,(int)count,roles,(int)positions,0,selected,args[3],club,team,NULL,NULL,options,slots,args[4],other)&255;
  __asm__ volatile("fnstcw %0;fnstsw %1":"=m"(after),"=m"(sw1));if(after!=cw||((sw0^sw1)&0x3800)||returned!=1||memcmp(a,arena_before,1048576)||memcmp(rec,rec_before,staff_count*31))die("assignment CW/TOP/arena/recovery");
  FILE*t=fopen(argv[5],"wb");uint32_t header[]={0x31544343,count,positions,trace_count,returned};if(!t||fwrite(header,4,5,t)!=5)die("assignment header");
  for(unsigned j=0;j<positions;j++){uint32_t id=0;for(unsigned k=0;k<count;k++)if(selected[j]==candidates[k]){id=k+1;break;}if(!id||fwrite(&id,4,1,t)!=1)die("assignment selection");}
  uint32_t cache=rd(va(0xae1080)),ordinal=0xffffffff;if(cache){if(cache<(uint32_t)links||(cache-(uint32_t)links)%80||(cache-(uint32_t)links)/80>max_link)die("assignment link cache");ordinal=(cache-(uint32_t)links)/80;}
  if(fwrite(va(0xae2428),1,8,t)!=8||fwrite(&ordinal,4,1,t)!=1||fwrite(trace_rows,24,trace_count,t)!=trace_count||fclose(t))die("assignment trace output");
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(f))die("matrix close");return 0;
}
