/* Continuous original severity + first player's real lookup/refresh/risk. */
#define ACTION_SEVERITY_NO_MAIN
#include "action_severity.c"
static SeverityDraw risk_draws[11];static uint32_t risk_count,lookups,classes,hints,copies;
__attribute__((used)) static uint32_t risk_elapsed;
__attribute__((used)) static uint32_t risk_returned,risk_hint;
__attribute__((used)) static void *lookup_entry,*kind_entry,*hint_entry,*date_copy_entry,*risk_tail_back;
static int __cdecl risk_observe(int bound){
 if(risk_count>=11)die("risk RNG capacity");SeverityDraw *d=risk_draws+risk_count++;d->site=(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5;d->bound=bound;state(d->before);
 d->result=((int (__cdecl*)(int))va(0x90cfc0))(bound);state(d->after);return d->result;
}
__attribute__((naked)) static void risk_boundary(void){__asm__ volatile(
 "pushfl\n pushal\n leal 36(%esp),%eax\n pushl %eax\n call _capture\n addl $4,%esp\n popal\n popfl\n"
 "popl %edi\n popl %esi\n popl %ebp\n popl %ebx\n addl $24,%esp\n ret $20");}
__attribute__((naked)) static void lookup_observer(void){__asm__ volatile("pushfl\n incl _lookups\n popfl\n pushl 4(%esp)\n call *_lookup_entry\n movl %eax,_risk_returned\n ret $4");}
__attribute__((naked)) static void kind_observer(void){__asm__ volatile("pushfl\n incl _classes\n popfl\n jmp *_kind_entry");}
__attribute__((naked)) static void hint_observer(void){__asm__ volatile("pushfl\n incl _hints\n popfl\n pushl 4(%esp)\n call *_hint_entry\n movl %eax,_risk_hint\n ret $4");}
__attribute__((naked)) static void date_observer(void){__asm__ volatile("pushfl\n incl _copies\n popfl\n jmp *_date_copy_entry");}
__attribute__((naked)) static void risk_tail_observer(void){__asm__ volatile("movl 0x14(%esp),%edx\n movl %edx,_risk_elapsed\n movl 0x20(%esp),%edx\n movb 0x1e(%ebx),%al\n jmp *_risk_tail_back");}
static void risk_jump(uint32_t a,void *p){*(unsigned char*)va(a)=0xe9;put32(va(a+1),(uint32_t)p-(uint32_t)va(a+5));}
static void put16(void *p,uint16_t v){memcpy(p,&v,2);}
#pragma pack(push,1)
typedef struct {
 uint32_t id,precision,scenario,field4d,info2d,info34,record_id,info_present,index_limit,club24,club39;
 uint32_t before[3],after[3];unsigned char row_before[31],row_after[31],current[8],scratch_before[8],scratch_after[8],injury_bytes[9];
 uint32_t locals[6],token,hint,lookup_calls,class_calls,hint_calls,copy_calls,elapsed,count;SeverityDraw draws[11];
} RiskRow;
#pragma pack(pop)
#ifndef ACTION_FIRST_RISK_NO_MAIN
int main(int argc,char **argv){
 if(argc!=3||sizeof(RiskRow)!=659)die("risk usage/layout");image=map_image(argv[1]);
 const uint32_t relocs[][2]={
#include "action_risk_relocations.inc"
 };for(unsigned i=0;i<sizeof(relocs)/sizeof(*relocs);i++){if(get32(va(relocs[i][0]))!=relocs[i][1])die("risk relocation");put32(va(relocs[i][0]),(uint32_t)va(relocs[i][1]));}
 entry=va(0x6cfe10);lookup_entry=va(0x62ed70);kind_entry=va(0x62ec00);hint_entry=va(0x62ece0);date_copy_entry=va(0x417c10);risk_tail_back=va(0x62cb3c);
 if(memcmp(va(0x6cffbe),"\x8b\x5c\x24\x34\x85\xdb",6))die("risk boundary bytes");risk_jump(0x6cffbe,risk_boundary);
 unsigned char tail_bytes[7];memcpy(tail_bytes,va(0x62cb35),7);if(memcmp(tail_bytes,"\x8b\x54\x24\x20\x8a\x43\x1e",7))die("risk tail bytes");
 unsigned char *arena=VirtualAlloc((void*)0x20000000,65536,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE),*snapshot=malloc(65536),*baseline=malloc(65536),*check=malloc(65536);
 if(arena!=(void*)0x20000000||!snapshot||!baseline||!check)die("risk arena");
 unsigned char *player=arena+0x1000,*staff=arena+0x2000,*info=arena+0x3000,*manager=arena+0x4000,*rows=arena+0x4100,*injuries=arena+0x5000;
 const uint32_t fields[]={0,0x80000000,0x2f800000,0xaf800000,0x3f800000,0xbf800000,0x45fa0000,0xc5fa0000,0xc5f9ffff,0xc5fa0001,0x47000000,0xc7000000,0x461c4000,0xc61c4000,0x459c4000,0xc59c4000,0x3dcccccd,0xbdcccccd,0x461c3fff,0x461c4001,0x46400000,0x46000000,0x43fa0000,0x43f9ffff,0x43fa0001,0x459c3fff,0x459c4001,0x45dddfff,0x45dde000,0x45dde001,0xc5f9fffe,0xc5fa0002};
 const uint32_t rng_sites[]={0x6cfe35,0x6cfe3b,0x6cfe50,0x6cfe5e,0x6cfe64,0x6cfe74,0x6cfe7a,0x6cfe8c,0x6cfe9a,0x6cfea0,0x6cfee7};
 for(unsigned i=0;i<11;i++)if(rng_sites[i]+5+(int32_t)get32(va(rng_sites[i]+1))!=0x90cfc0)die("risk RNG fingerprint");
 FILE *out=fopen(argv[2],"wb");if(!out)die("risk output");uint32_t header[]={0x31524b41,24576,659,3328};fwrite(header,4,4,out);fwrite(va(0x9e7459),1,3328,out);
 unsigned short saved,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(saved));
 for(uint32_t k=0;k<24576;k++){
  uint32_t v=k/3,group=v/256,scenario=(v+group)%8;RiskRow row;memset(&row,0,sizeof(row));row.id=k;row.precision=(uint32_t[]){24,53,64}[k%3];row.scenario=scenario;row.field4d=fields[group];row.info2d=(uint32_t)(int32_t)(int8_t)v;row.info34=(uint32_t)(int32_t)(int8_t)(v*73);row.record_id=scenario==4?8:2;row.info_present=scenario!=3;row.index_limit=8;row.club24=(scenario==1||scenario==7);row.club39=scenario==2;
  row.before[0]=0x8ab91234+v;row.before[1]=(uint32_t[]){0,50999,50998,50995,(v*53)%51000}[v%5];row.before[2]=(v*17)%32768;
  memset(row.row_before,0xa5,31);put16(row.current,(uint16_t)(v%366));put16(row.current+2,(uint16_t[]){1900,2000,2001,2100}[group%4]);put32(row.current+4,0x81230000^v);
  put16(row.row_before,(uint16_t)((v*37+99)%366));put16(row.row_before+2,(uint16_t)(get32(row.current+2)&65535)-(v%4));put32(row.row_before+4,0x55667788);
  if(scenario==1||scenario==2||scenario==7)memcpy(row.row_before,row.current,4);
  put16(row.row_before+8,(uint16_t[]){0,3999,7000,9001,10000,32767,32768,65535}[v%8]);put16(row.row_before+10,(uint16_t)(v*31));put16(row.row_before+12,(uint16_t)(v*17));
  put32(row.row_before+14,scenario==1||scenario==2||scenario==3?v%9:scenario==5?9:scenario==6?0xfffffffe:0xffffffff);
  row.row_before[18]=(unsigned char)(v*13);row.row_before[19]=(unsigned char)(v*31);row.row_before[30]=(unsigned char)(v*73+19);
  put32(row.scratch_before,0x24681357);put32(row.scratch_before+4,0x55aa7711);
  memset(arena,0x5a,65536);put32(player+0x4d,row.field4d);put32(player+0x69,(uint32_t)staff);put32(player+0x6d,(uint32_t)info);
  put32(staff,row.record_id);put32(staff+0x24,row.club24);put32(staff+0x39,row.club39);put32(staff+0x61,row.info_present?(uint32_t)info:0);info[0x2d]=(unsigned char)row.info2d;info[0x34]=(unsigned char)row.info34;
  put32(manager,(uint32_t)rows);put32(manager+4,(uint32_t)injuries);put32(manager+8,row.index_limit);memcpy(rows+2*31,row.row_before,31);
  for(unsigned j=0;j<9;j++)injuries[j*48]=row.injury_bytes[j]=(unsigned char)(v*37+group*11+j*23);
  memcpy(snapshot,arena,65536);args[0]=(uint32_t)player;args[1]=v*0x1973;args[2]=0xdeadbeef;args[3]=~(v*0x1337);args[4]=v*17;
  uint32_t baseline_rng[3],baseline_locals[6];unsigned char baseline_scratch[8];
  for(unsigned pass=0;pass<2;pass++){
   memcpy(arena,snapshot,65536);reset_rng(row.before);memset(risk_draws,0,sizeof(risk_draws));risk_count=captures=lookups=classes=hints=copies=risk_elapsed=risk_returned=risk_hint=0;
   memset(va(0xb63d08),0x83,48);*(unsigned char*)va(0xb63d10)=7;put32(va(0xb63d28),(uint32_t)manager);unsigned char static_before[48];memcpy(static_before,va(0xb63d08),48);
   put32(va(0xae2364),8);*(unsigned char*)va(0xae249d)=1;memcpy(va(0xae2428),row.scratch_before,8);memcpy(va(0xae2c90),row.current,8);
   for(unsigned j=0;j<11;j++)patch_rng(rng_sites[j],pass?(void*)risk_observe:va(0x90cfc0));
   patch_rng(0x6cfec2,pass?(void*)lookup_observer:lookup_entry);patch_rng(0x6cfedc,pass?(void*)kind_observer:kind_entry);patch_rng(0x6cff72,pass?(void*)hint_observer:hint_entry);patch_rng(0x6cff85,pass?(void*)hint_observer:hint_entry);patch_rng(0x62cddb,pass?(void*)date_observer:date_copy_entry);
   memcpy(va(0x62cb35),tail_bytes,7);if(pass)risk_jump(0x62cb35,risk_tail_observer);
   unsigned short cw,sw0,sw1;uint32_t seh0,seh1;__asm__ volatile("fnclex; fldcw %2; fnstsw %0; movl %%fs:0,%1":"=m"(sw0),"=r"(seh0):"m"(modes[k%3]));execute();__asm__ volatile("fnstcw %0; fnstsw %1; movl %%fs:0,%2":"=m"(cw),"=m"(sw1),"=r"(seh1));
   if(!abi_ok||captures!=1||cw!=modes[k%3]||((sw0^sw1)&0x3800)||seh0!=seh1)die("risk ABI/CW/TOP/SEH");state(row.after);
   if(memcmp(static_before,va(0xb63d08),48)||memcmp(row.current,va(0xae2c90),8))die("risk static write");
   if(!pass){memcpy(baseline,arena,65536);memcpy(baseline_rng,row.after,12);memcpy(baseline_locals,values,24);memcpy(baseline_scratch,va(0xae2428),8);}
   else if(memcmp(baseline,arena,65536)||memcmp(baseline_rng,row.after,12)||memcmp(baseline_locals,values,24)||memcmp(baseline_scratch,va(0xae2428),8))die("risk observer difference");
   memcpy(check,arena,65536);memcpy(check+0x4100+2*31,snapshot+0x4100+2*31,12);memcpy(check+0x4100+2*31+14,snapshot+0x4100+2*31+14,4);if(memcmp(check,snapshot,65536))die("risk write footprint");
  }
  memcpy(row.row_after,rows+2*31,31);memcpy(row.scratch_after,va(0xae2428),8);memcpy(row.locals,values,24);
  if(risk_returned){uint32_t off=risk_returned-(uint32_t)injuries;if(off%48||off>=9*48)die("risk returned pointer");row.token=off/48+1;}
  row.lookup_calls=lookups;row.class_calls=classes;row.hint_calls=hints;row.copy_calls=copies;row.elapsed=risk_elapsed;row.count=risk_count;memcpy(row.draws,risk_draws,sizeof(risk_draws));
  row.hint=risk_hint&255;
  if(fwrite(&row,sizeof(row),1,out)!=1)die("risk write");
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(out))die("risk close");return 0;
}
#endif
