/* First-null entry contract: original fault is caught, never patched away. */
#define ACTION_FIRST_RISK_NO_MAIN
#include "action_first_risk.c"
#pragma pack(push,1)
typedef struct {
 uint32_t id,pc,present,flag,field,info2d,info34,record_id,info_present,limit,club24,club39;
 uint32_t before[3],after[3];unsigned char row_before[31],row_after[31],current[8],scratch_before[8],scratch_after[8],injury[9];
 uint32_t fault,site,operation,address,esi,ebx,frame_delta,cw,top_delta,locals[6],token,lookups,classes,copies,elapsed,count;
 SeverityDraw draws[11];
} NullRow;
#pragma pack(pop)
__attribute__((used)) static uint32_t null_fault,null_site,null_op,null_address,null_esi,null_ebx,null_delta,null_sw,null_cw;
__attribute__((naked)) static void null_unwind(void){__asm__ volatile(
 "fnstsw _null_sw\n fnstcw _null_cw\n fstp %st(0)\n popl %edi\n popl %esi\n popl %ebp\n popl %ebx\n addl $24,%esp\n ret $20");}
static LONG CALLBACK null_exception(EXCEPTION_POINTERS*p){
 if(p->ExceptionRecord->ExceptionCode!=EXCEPTION_ACCESS_VIOLATION)return EXCEPTION_CONTINUE_SEARCH;
 CONTEXT*c=p->ContextRecord;
 if(c->Eip!=(uint32_t)va(0x6d0039)||c->Esi||p->ExceptionRecord->NumberParameters<2||p->ExceptionRecord->ExceptionInformation[0]||p->ExceptionRecord->ExceptionInformation[1]!=0x6d)die("unexpected original exception");
 null_fault++;null_site=c->Eip-(uint32_t)image+0x400000;null_op=p->ExceptionRecord->ExceptionInformation[0];null_address=p->ExceptionRecord->ExceptionInformation[1];null_esi=c->Esi;null_ebx=c->Ebx;null_delta=c->Esp-saved_sp;capture((void*)c->Esp);c->Eip=(uint32_t)null_unwind;return EXCEPTION_CONTINUE_EXECUTION;
}
int main(int argc,char**argv){
 if(argc!=3)die("usage");image=map_image(argv[1]);const uint32_t relocs[][2]={
#include "action_pair_risk_relocations.inc"
 };for(unsigned i=0;i<sizeof(relocs)/sizeof(*relocs);i++){if(get32(va(relocs[i][0]))!=relocs[i][1])die("relocation");put32(va(relocs[i][0]),(uint32_t)va(relocs[i][1]));}
 if(memcmp(va(0x6d0039),"\x8b\x4e\x6d",3))die("fault instruction");if(!AddVectoredExceptionHandler(1,null_exception))die("VEH");entry=va(0x6cfe10);lookup_entry=va(0x62ed70);kind_entry=va(0x62ec00);date_copy_entry=va(0x417c10);risk_tail_back=va(0x62cb3c);
 unsigned char tail[7];memcpy(tail,va(0x62cb35),7);unsigned char*arena=VirtualAlloc((void*)0x20000000,65536,MEM_COMMIT|MEM_RESERVE,PAGE_READWRITE),*snapshot=malloc(65536),*baseline=malloc(65536),*check=malloc(65536);if(arena!=(void*)0x20000000||!snapshot||!baseline||!check)die("arena");unsigned char*player=arena+0x1000,*staff=arena+0x2000,*info=arena+0x3000,*manager=arena+0x4000,*rows=arena+0x4100,*injuries=arena+0x5000;
 FILE*out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x314e4641,12288,sizeof(NullRow),3328};fwrite(header,4,4,out);fwrite(va(0x9e7459),1,3328,out);
 unsigned short saved,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(saved));const unsigned sites[]={0x6cfe35,0x6cfe3b,0x6cfe50,0x6cfe5e,0x6cfe64,0x6cfe74,0x6cfe7a,0x6cfe8c,0x6cfe9a,0x6cfea0,0x6cfff9};
 for(unsigned k=0;k<12288;k++){
  NullRow row;memset(&row,0,sizeof(row));unsigned v=k/3,group=v/256,scenario=(v+group)%8;row.id=k;row.pc=(unsigned[]){24,53,64}[k%3];row.present=v%2;row.flag=(unsigned[]){0,1,255,0xdead0000}[v/2%4];row.field=(unsigned[]){0,0x80000000,0x37800000,0xb7800000,0x457a0000,0x459c4000,0x47000000,0xc7000000}[group%8];row.info2d=(uint32_t)(int32_t)(int8_t)v;row.info34=(uint32_t)(int32_t)(int8_t)(v*73);row.record_id=scenario==4?8:2;row.info_present=scenario!=3;row.limit=8;row.club24=scenario==1||scenario==7;row.club39=scenario==2;
  row.before[0]=0x8ab91234+v;row.before[1]=(unsigned[]){0,50999,50998,(v*53)%51000}[v%4];row.before[2]=v*17%32768;
  memset(row.row_before,0xa5,31);put16(row.current,v%366);put16(row.current+2,(unsigned[]){1900,2000,2001,2100}[group%4]);put32(row.current+4,0x81230000^v);put16(row.row_before,(v*37+99)%366);put16(row.row_before+2,(uint16_t)get32(row.current+2)-v%4);put32(row.row_before+4,0x55667788);if(scenario==1||scenario==2||scenario==7)memcpy(row.row_before,row.current,4);put16(row.row_before+8,(uint16_t[]){0,3999,7000,9001,10000,32767,32768,65535}[v%8]);put16(row.row_before+10,v*31);put16(row.row_before+12,v*17);put32(row.row_before+14,scenario==1||scenario==2||scenario==3?v%9:scenario==5?9:scenario==6?0xfffffffe:0xffffffff);row.row_before[18]=v*13;row.row_before[19]=v*31;row.row_before[30]=v*73+19;put32(row.scratch_before,0x24681357);put32(row.scratch_before+4,0x55aa7711);
  memset(arena,0x5a,65536);put32(player+0x4d,row.field);put32(player+0x69,(uint32_t)staff);put32(player+0x6d,(uint32_t)info);put32(staff,row.record_id);put32(staff+0x24,row.club24);put32(staff+0x39,row.club39);put32(staff+0x61,row.info_present?(uint32_t)info:0);info[0x2d]=(unsigned char)row.info2d;info[0x34]=(unsigned char)row.info34;put32(manager,(uint32_t)rows);put32(manager+4,(uint32_t)injuries);put32(manager+8,8);memcpy(rows+2*31,row.row_before,31);for(unsigned j=0;j<9;j++)injuries[j*48]=row.injury[j]=(unsigned char)(v*37+group*11+j*23);memcpy(snapshot,arena,65536);args[0]=0;args[1]=v*0x1973;args[2]=row.present?(uint32_t)player:0;args[3]=~(v*0x1337);args[4]=row.flag;
  uint32_t baseline_rng[3],baseline_values[6],baseline_fault;unsigned char baseline_scratch[8];
  for(unsigned pass=0;pass<2;pass++){
   memcpy(arena,snapshot,65536);reset_rng(row.before);risk_count=captures=lookups=classes=hints=copies=risk_returned=risk_elapsed=0;null_fault=null_site=null_op=null_address=null_esi=null_ebx=null_delta=null_sw=null_cw=0;memset(values,0,sizeof(values));memset(risk_draws,0,sizeof(risk_draws));memset(va(0xb63d08),0x83,48);*(unsigned char*)va(0xb63d10)=7;put32(va(0xb63d28),(uint32_t)manager);put32(va(0xae2364),8);*(unsigned char*)va(0xae249d)=1;memcpy(va(0xae2428),row.scratch_before,8);memcpy(va(0xae2c90),row.current,8);
   for(unsigned j=0;j<11;j++)patch_rng(sites[j],pass?(void*)risk_observe:va(0x90cfc0));patch_rng(0x6cffd4,pass?(void*)lookup_observer:lookup_entry);patch_rng(0x6cffee,pass?(void*)kind_observer:kind_entry);patch_rng(0x62cddb,pass?(void*)date_observer:date_copy_entry);memcpy(va(0x62cb35),tail,7);if(pass)risk_jump(0x62cb35,risk_tail_observer);
   unsigned short cw,sw0,sw1;uint32_t seh0,seh1;__asm__ volatile("fnclex; fldcw %2; fnstsw %0; movl %%fs:0,%1":"=m"(sw0),"=r"(seh0):"m"(modes[k%3]));execute();__asm__ volatile("fnstcw %0; fnstsw %1; movl %%fs:0,%2":"=m"(cw),"=m"(sw1),"=r"(seh1));if(!abi_ok||cw!=modes[k%3]||((sw0^sw1)&0x3800)||seh0!=seh1||null_fault!=row.present)die("exception/unwind ABI");state(row.after);
   if(row.present&&(null_delta!=(uint32_t)-64||null_cw!=modes[k%3]||((((null_sw>>11)&7)-((sw0>>11)&7))&7)!=7))die("fault frame/f80 depth");
   if(!pass){baseline_fault=null_fault;memcpy(baseline,arena,65536);memcpy(baseline_rng,row.after,12);memcpy(baseline_values,values,24);memcpy(baseline_scratch,va(0xae2428),8);}else if(baseline_fault!=null_fault||memcmp(baseline,arena,65536)||memcmp(baseline_rng,row.after,12)||memcmp(baseline_values,values,24)||memcmp(baseline_scratch,va(0xae2428),8))die("observer changed pre-fault state");
   memcpy(check,arena,65536);memcpy(check+0x4100+2*31,snapshot+0x4100+2*31,12);memcpy(check+0x4100+2*31+14,snapshot+0x4100+2*31+14,4);if(memcmp(check,snapshot,65536))die("pre-fault writes");row.cw=cw;row.top_delta=row.present?((((null_sw>>11)&7)-((sw0>>11)&7))&7):0;
  }
  memcpy(row.row_after,rows+2*31,31);memcpy(row.scratch_after,va(0xae2428),8);row.fault=null_fault;row.site=null_site;row.operation=null_op;row.address=null_address;row.esi=null_esi;row.ebx=null_ebx;row.frame_delta=null_delta;memcpy(row.locals,values,24);row.token=risk_returned?((risk_returned-(uint32_t)injuries)/48+1):0;row.lookups=lookups;row.classes=classes;row.copies=copies;row.elapsed=risk_elapsed;row.count=risk_count;memcpy(row.draws,risk_draws,sizeof(risk_draws));if(fwrite(&row,sizeof(row),1,out)!=1)die("write");
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(out))die("close");return 0;
}
