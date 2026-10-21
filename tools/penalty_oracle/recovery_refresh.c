/* Whole 0062C680, initialized statics, cold clubless/no-injury domain.
 * Baseline and passive observer passes execute the original date and ftol code. */
#define main unused_penalty_main
#include "main.c"
#undef main
static unsigned char *image;
static void *va(uint32_t a){return image+a-0x400000;}
static uint32_t get32(const void *p){uint32_t v;memcpy(&v,p,4);return v;}
static void put32(void *p,uint32_t v){memcpy(p,&v,4);}
static void put16(void *p,uint16_t v){memcpy(p,&v,2);}
static void jump(uint32_t a,void *p){*(unsigned char*)va(a)=0xe9;put32(va(a+1),(uint32_t)p-(uint32_t)va(a+5));}
__attribute__((used)) static uint32_t elapsed,updated,saved_sp,abi_ok,returned;
__attribute__((used)) static void *entry,*record,*tail_back,*copy_entry;
__attribute__((naked)) static void tail_observer(void){__asm__ volatile(
 "movl 0x14(%esp),%edx\n movl %edx,_elapsed\n movl 0x20(%esp),%edx\n movb 0x1e(%ebx),%al\n jmp *_tail_back");}
__attribute__((naked)) static void copy_observer(void){__asm__ volatile("pushfl\n incl _updated\n popfl\n jmp *_copy_entry");}
__attribute__((used,naked)) static void execute(void){__asm__ volatile(
 "pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n"
 "movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n"
 "pushl _record\n movl _entry,%eax\n call *%eax\n movl %eax,_returned\n movl $0,_abi_ok\n cmpl _saved_sp,%esp\n jne 1f\n"
 "cmpl $0x12345678,%ebp\n jne 1f\n cmpl $0x23456789,%ebx\n jne 1f\n"
 "cmpl $0x3456789a,%esi\n jne 1f\n cmpl $0x456789ab,%edi\n jne 1f\n movl $1,_abi_ok\n"
 "1: popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
__attribute__((used)) static void *manager_ptr;
__attribute__((naked)) static void invoke(void){__asm__ volatile("movl _manager_ptr,%ecx\n jmp _execute");}
static void __cdecl unexpected_rng(void){die("RNG reached outside closed domain");}
#pragma pack(push,1)
typedef struct {uint32_t id,pc,scenario,ability;unsigned char record[110],before[31],after[31],current[8],scratch_before[8],scratch_after[8];uint32_t elapsed,updated,index_limit,query_token,hint;} Row;
#pragma pack(pop)
int main(int argc,char **argv){
 if(argc!=4||sizeof(Row)!=232)return 1;int lookup=strcmp(argv[3],"lookup")==0;if(!lookup&&strcmp(argv[3],"refresh"))return 1;image=map_image(argv[1]);entry=va(lookup?0x62ed70:0x62c680);tail_back=va(0x62cb3c);copy_entry=va(0x417c10);
 const uint32_t relocs[][2]={
#include "recovery_relocations.inc"
 };for(unsigned i=0;i<sizeof(relocs)/sizeof(*relocs);i++){if(get32(va(relocs[i][0]))!=relocs[i][1])die("relocation fingerprint");put32(va(relocs[i][0]),(uint32_t)va(relocs[i][1]));}
 jump(0x90cfc0,unexpected_rng);
 unsigned char tail_bytes[7],copy_bytes[5];memcpy(tail_bytes,va(0x62cb35),7);memcpy(copy_bytes,va(0x62cddb),5);
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={lookup?0x31564c52:0x31564652,24576,232};fwrite(header,4,3,out);
 const int16_t words[]={-32768,-1,0,1000,3999,4000,6999,7000,7001,8999,9000,9001,9850,9851,10000,32767};
 unsigned short saved,modes[]={0x007f,0x027f,0x037f};__asm__ volatile("fnstcw %0":"=m"(saved));
 for(uint32_t k=0;k<24576;k++){
  Row row;memset(&row,0,sizeof(row));row.id=k;row.pc=k%3;row.scenario=k/768%8;row.ability=k/3%256;row.index_limit=k/7%9;
  memset(row.record,0x5a,110);put32(row.record,(row.scenario==3||(lookup&&row.scenario==4))?8:2);put32(row.record+0x24,0);put32(row.record+0x39,0);put32(row.record+0x61,row.scenario==2?0:1);
  memset(row.before,0xa5,31);uint16_t year=(uint16_t[]){1900,2000,2001,2100}[k/6144];
  put16(row.current,(uint16_t)(k%367%366));put16(row.current+2,year);put32(row.current+4,0x81230000^k);
  put16(row.before,(uint16_t)((k*37+99)%366));put16(row.before+2,year-(k/24%5));put32(row.before+4,0x55667788);
  if(row.scenario==1)memcpy(row.before,row.current,4);
  if(row.scenario==7){put16(row.before+2,year+1);}
  put16(row.before+8,(uint16_t)words[(k/3+k/6144)%16]);put16(row.before+10,(uint16_t)words[(k/11)%16]);put16(row.before+12,(uint16_t)words[(k/17)%16]);
  put32(row.before+14,row.scenario==5?row.index_limit+1:row.scenario==6?0xfffffffe:0xffffffff);row.before[30]=(unsigned char)(k*73+19);row.before[18]=(unsigned char)(k/3);row.before[19]=(unsigned char)(k*31);
  if(row.scenario==1||row.scenario==2)put32(row.before+14,k/3%9);
  put32(row.scratch_before,0x24681357);put32(row.scratch_before+4,0x55aa7711);
  unsigned char baseline_row[31],baseline_scratch[8];uint32_t baseline_token=0,baseline_hint=0;
  for(int pass=0;pass<2;pass++){
   unsigned char arena[8*31+32],arena_before[8*31+32],staff[110],staff_before[110],info[64],info_before[64],static_before[48],injuries[9*48],injuries_before[9*48];uint32_t manager[3];
   memset(arena,0xa5,sizeof(arena));memcpy(arena+16+2*31,row.before,31);memcpy(arena_before,arena,sizeof(arena));
   memset(info,0x69,sizeof(info));info[0x34]=(unsigned char)row.ability;memcpy(info_before,info,sizeof(info));
   memcpy(staff,row.record,110);put32(staff+0x61,row.scenario==2?0:(uint32_t)info);memcpy(staff_before,staff,110);
   memset(injuries,0x4b,sizeof(injuries));memcpy(injuries_before,injuries,sizeof(injuries));manager[0]=(uint32_t)(arena+16);manager[1]=(uint32_t)injuries;manager[2]=row.index_limit;manager_ptr=manager;record=(row.scenario==4&&!lookup)?NULL:staff;
   memset(va(0xb63d08),0x83,48);*(unsigned char*)va(0xb63d10)=7;memcpy(static_before,va(0xb63d08),48);
   put32(va(0xae2364),8);*(unsigned char*)va(0xae249d)=1;memcpy(va(0xae2428),row.scratch_before,8);memcpy(va(0xae2c90),row.current,8);
   memcpy(va(0x62cb35),tail_bytes,7);memcpy(va(0x62cddb),copy_bytes,5);
   elapsed=updated=0;if(pass){jump(0x62cb35,tail_observer);put32(va(0x62cddc),(uint32_t)copy_observer-(uint32_t)va(0x62cde0));}
   unsigned short cw=modes[row.pc],after,sw0,sw1;uint32_t seh0,seh1;
   __asm__ volatile("fldcw %0"::"m"(cw));
   __asm__ volatile("fnstsw %0; movl %%fs:0,%1":"=m"(sw0),"=r"(seh0));invoke();
   __asm__ volatile("fnstcw %0; fnstsw %1; movl %%fs:0,%2":"=m"(after),"=m"(sw1),"=r"(seh1));
   if(!abi_ok||cw!=after||((sw0^sw1)&0x3800)||seh0!=seh1)die("ABI/x87/SEH");
   if(memcmp(injuries,injuries_before,sizeof(injuries))||memcmp(staff,staff_before,110)||memcmp(info,info_before,64)||memcmp(static_before,va(0xb63d08),48)||memcmp(row.current,va(0xae2c90),8))die("unexpected record/global writes");
   unsigned char *result=arena+16+2*31;
   uint32_t token=0;if(lookup&&returned){uint32_t off=returned-(uint32_t)injuries;if(off%48||off>=sizeof(injuries))die("returned pointer outside injury table");token=off/48+1;}
   typedef unsigned char (__attribute__((thiscall)) *Hint)(void*,void*);
   uint32_t hint=((Hint)va(0x62ece0))(manager,record);
   if(!pass){baseline_token=token;baseline_hint=hint;memcpy(baseline_row,result,31);memcpy(baseline_scratch,va(0xae2428),8);}
   else{
    if(token!=baseline_token||hint!=baseline_hint||memcmp(baseline_row,result,31)||memcmp(baseline_scratch,va(0xae2428),8))die("observer changed result");
    memcpy(row.after,result,31);memcpy(row.scratch_after,va(0xae2428),8);row.elapsed=elapsed;row.updated=updated;row.query_token=token;row.hint=hint;
   }
   memcpy(arena_before+16+2*31,result,12);memcpy(arena_before+16+2*31+14,result+14,4);
   if(memcmp(arena_before,arena,sizeof(arena)))die("unauthorized table/guard writes");
  }
  if(fwrite(&row,sizeof(row),1,out)!=1)die("write");
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(out))die("close");VirtualFree(image,0,MEM_RELEASE);return 0;
}
