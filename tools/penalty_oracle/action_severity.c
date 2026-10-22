/* Original severity prefix plus the complete no-player RET20 path. */
#define main unused_penalty_main
#include "main.c"
#undef main
static unsigned char *image;
static void *va(uint32_t a){return image+a-0x400000;}
static uint32_t get32(const void *p){uint32_t v;memcpy(&v,p,4);return v;}
static void put32(void *p,uint32_t v){memcpy(p,&v,4);}
#pragma pack(push,1)
typedef struct {uint32_t site,depth;int32_t bound,result;uint32_t before[3],after[3];} SeverityDraw;
typedef struct {uint32_t id,precision,full,args[5],before[3],after[3],values[6],count;SeverityDraw draws[10];} SeverityRow;
#pragma pack(pop)
static SeverityDraw log_draws[10];static uint32_t log_count,values[6],captures;
__attribute__((used)) static void *entry,*back,*class_entry;
__attribute__((used)) static uint32_t args[5],full,saved_sp,abi_ok,class_argument,class_result;
static void state(uint32_t *v){v[0]=get32(va(0xad6c30));v[1]=(get32(va(0xde1f60))-(uint32_t)va(0xaa2454))/4;v[2]=get32(va(0xde1f5c));if(v[1]>=51000)die("index");}
static void reset_rng(const uint32_t *v){put32(va(0xad6c30),v[0]);put32(va(0xde1f60),(uint32_t)va(0xaa2454)+4*v[1]);put32(va(0xde1f5c),v[2]);put32(va(0xde2798),(uint32_t)va(0xad4130));}
static int __cdecl observe(int bound){
 if(log_count>=10)die("RNG capacity");SeverityDraw *d=log_draws+log_count++;d->site=(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5;d->bound=bound;state(d->before);
 d->result=((int (__cdecl*)(int))va(0x90cfc0))(bound);state(d->after);return d->result;
}
__attribute__((used,noinline)) static void capture(const unsigned char *frame){
 captures++;values[0]=(uint32_t)(int32_t)(int8_t)frame[0x14];values[1]=(uint32_t)(int32_t)(int8_t)frame[0x15];
 values[2]=(uint32_t)(int32_t)(int8_t)frame[0x12];values[3]=(uint32_t)(int32_t)(int8_t)frame[0x13];values[4]=get32(frame+0x18);values[5]=get32(frame+0x1c);
}
__attribute__((naked)) static void boundary(void){__asm__ volatile(
 "pushfl\n pushal\n leal 36(%esp),%eax\n pushl %eax\n call _capture\n addl $4,%esp\n popal\n popfl\n"
 "cmpl $0,_full\n jne 1f\n popl %edi\n popl %esi\n popl %ebp\n popl %ebx\n addl $24,%esp\n ret $20\n"
 "1: movl 0x2c(%esp),%esi\n testl %esi,%esi\n jmp *_back");}
__attribute__((naked)) static void execute(void){__asm__ volatile(
 "pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n"
 "movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n"
 "pushl _args+16\n pushl _args+12\n pushl _args+8\n pushl _args+4\n pushl _args\n movl $1,%ecx\n call *_entry\n"
 "movl $0,_abi_ok\n cmpl _saved_sp,%esp\n jne 1f\n cmpl $0x12345678,%ebp\n jne 1f\n cmpl $0x23456789,%ebx\n jne 1f\n"
 "cmpl $0x3456789a,%esi\n jne 1f\n cmpl $0x456789ab,%edi\n jne 1f\n movl $1,_abi_ok\n"
 "1: popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
__attribute__((naked)) static void classify(void){__asm__ volatile(
 "pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n"
 "movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n"
 "pushl _class_argument\n movl $1,%ecx\n call *_class_entry\n movl %eax,_class_result\n"
 "movl $0,_abi_ok\n cmpl _saved_sp,%esp\n jne 1f\n cmpl $0x12345678,%ebp\n jne 1f\n cmpl $0x23456789,%ebx\n jne 1f\n"
 "cmpl $0x3456789a,%esi\n jne 1f\n cmpl $0x456789ab,%edi\n jne 1f\n movl $1,_abi_ok\n"
 "1: popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
static void patch_rng(uint32_t site,void *fn){if(*(unsigned char*)va(site)!=0xe8)die("RNG call");put32(va(site+1),(uint32_t)fn-(uint32_t)va(site+5));}
#ifndef ACTION_SEVERITY_NO_MAIN
int main(int argc,char **argv){
 if(argc!=3||sizeof(SeverityRow)!=484)die("usage/layout");image=map_image(argv[1]);
 const uint32_t relocs[][2]={
#include "choice_relocations.inc"
 };for(unsigned i=0;i<sizeof(relocs)/sizeof(*relocs);i++){if(get32(va(relocs[i][0]))!=relocs[i][1])die("relocation");put32(va(relocs[i][0]),(uint32_t)va(relocs[i][1]));}
 if(get32(va(0x62ec0b))!=0x9e7ad9)die("class relocation");put32(va(0x62ec0b),(uint32_t)va(0x9e7ad9));class_entry=va(0x62ec00);
 const uint32_t sites[]={0x6cfe35,0x6cfe3b,0x6cfe50,0x6cfe5e,0x6cfe64,0x6cfe74,0x6cfe7a,0x6cfe8c,0x6cfe9a,0x6cfea0};
 for(unsigned i=0;i<10;i++)if(sites[i]+5+(int32_t)get32(va(sites[i]+1))!=0x90cfc0)die("RNG target");
 unsigned char original[6];memcpy(original,va(0x6cfeac),6);if(memcmp(original,"\x8b\x74\x24\x2c\x85\xf6",6))die("boundary bytes");back=va(0x6cfeb2);entry=va(0x6cfe10);
 unsigned char table_before[3328];memcpy(table_before,va(0x9e7459),3328);
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x31565341,24576,484,1024};fwrite(header,4,4,out);fwrite(table_before,1,3328,out);
 for(uint32_t k=0;k<1024;k++){
  class_argument=(uint32_t[]){0,0x12345600,0xffffff00,0x80000000}[k/256]|(k%256);classify();if(!abi_ok)die("classifier ABI");
  uint32_t row[]={class_argument,class_result&255};fwrite(row,4,2,out);
 }
 unsigned short saved,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(saved));
 for(uint32_t k=0;k<24576;k++){
  SeverityRow row;memset(&row,0,sizeof(row));row.id=k;row.precision=(uint32_t[]){24,53,64}[k%3];row.full=full=(k/3)%2;
  row.args[0]=full?0:(uint32_t[]){0,1,0xffffffff,0xdeadbeef}[(k/6)%4];row.args[2]=full?0:(uint32_t[]){1,0,0xffffffff,0xdeadbeef}[(k/24)%4];
  row.args[1]=k*0x1973;row.args[3]=~(k*0x1337);row.args[4]=(uint32_t[]){0,1,255,0xdead0000,0xffffffff}[k/3%5];memcpy(args,row.args,20);
  row.before[0]=0x8ab91234+k/3;row.before[1]=(uint32_t[]){0,50999,50998,50995,(k/3*53)%51000}[k/3%5];row.before[2]=(k/3*17)%32768;
  uint32_t baseline[3],baseline_values[6];
  for(unsigned pass=0;pass<2;pass++){
   reset_rng(row.before);log_count=captures=0;memset(log_draws,0,sizeof(log_draws));memset(values,0,sizeof(values));
   memcpy(va(0x6cfeac),original,6);
   if(!full||pass){*(unsigned char*)va(0x6cfeac)=0xe9;put32(va(0x6cfead),(uint32_t)boundary-(uint32_t)va(0x6cfeb1));}
   for(unsigned j=0;j<10;j++)patch_rng(sites[j],pass?(void*)observe:va(0x90cfc0));
   unsigned short cw,sw0,sw1;__asm__ volatile("fnclex; fldcw %1; fnstsw %0":"=m"(sw0):"m"(modes[k%3]));execute();__asm__ volatile("fnstcw %0; fnstsw %1":"=m"(cw),"=m"(sw1));
   if(!abi_ok||cw!=modes[k%3]||((sw0^sw1)&0x3800))die("ABI/CW/TOP");state(row.after);
   if(!pass){memcpy(baseline,row.after,12);memcpy(baseline_values,values,24);}else if(memcmp(baseline,row.after,12)||captures!=1||(!full&&memcmp(baseline_values,values,24)))die("observer changed RNG/capture");
  }
  memcpy(row.values,values,sizeof(values));row.count=log_count;memcpy(row.draws,log_draws,sizeof(log_draws));if(row.count<4||row.count>10)die("draw count");
  if(fwrite(&row,sizeof(row),1,out)!=1)die("write row");
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(memcmp(table_before,va(0x9e7459),3328))die("class table write");if(fclose(out))die("close");return 0;
}
#endif
