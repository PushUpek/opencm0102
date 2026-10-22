/* Original flagged selector only. Outgoing event calls end at a recording boundary. */
#define ACTION_SEVERITY_NO_MAIN
#include "action_severity.c"
#pragma pack(push,1)
typedef struct {uint32_t id,pc,factor,kind,severity,before[3],after[3];int32_t threshold;uint32_t selected,code,argseverity,source,other,count;SeverityDraw draws[2];} SelectionRow;
#pragma pack(pop)
__attribute__((used)) static uint32_t factor_input,kind_input,severity_input;
static uint32_t selected,selected_code,selected_severity,selected_source,selected_other;
__attribute__((used)) static int32_t native_threshold;
__attribute__((used)) static void *threshold_back,*selector_target;
static void __attribute__((stdcall)) event_boundary(uint32_t code,uint32_t severity,uint32_t source,uint32_t other){
 selected++;selected_code=code;selected_severity=severity;selected_source=source;selected_other=other;
}
__attribute__((naked)) static void threshold_observer(void){__asm__ volatile(
 "movl %eax,_native_threshold\n cmpl %eax,%ebx\n jmp *_threshold_back");}
__attribute__((naked)) static void selector_frame(void){__asm__ volatile(
 "subl $24,%esp\n pushl %ebx\n pushl %ebp\n pushl %esi\n pushl %edi\n"
 "movl _factor_input,%eax\n movl %eax,0x18(%esp)\n movl _kind_input,%eax\n movb %al,0x12(%esp)\n"
 "movl _severity_input,%eax\n movl %eax,0x14(%esp)\n movl $0x12340000,%esi\n movl $1,%edi\n jmp *_selector_target");}
static uint32_t factor_at(unsigned i){
 const uint32_t v[]={0,0x80000000,0x00800000,0x80800000,0x3fa66666,0xbfa66666,0x457a0000,0x459c3fff,0x459c4000,0x459c4001,0x461c4000,0xc61c4000,0x5c800000,0xdc800000,0x4dcccccd,0xcdcccccd,0x3dcccccd,0xbdcccccd,0x46ffffff,0x47000000,0x47000001,0xc7000001,0x3f7fffff,0x3f800001,0x4d000000,0xcd000000,0x4effffff,0xceffffff,0x4f000001,0xcf000001,0x43fa0000,0xc3fa0000};
 return i<32?v[i]:0x45000000+(i-32)*0x21000;
}
int main(int argc,char **argv){
 if(argc!=3||sizeof(SelectionRow)!=152)die("usage/layout");image=map_image(argv[1]);
 const uint32_t relocs[][2]={
#include "choice_relocations.inc"
 {0x6d012b,0x968a78},{0x6d014f,0x6d0850},{0x6d016a,0x6d0878},{0x6d0171,0x6d0864},
 {0x6d0850,0x6d0175},{0x6d0854,0x6d01c6},{0x6d0858,0x6d0190},{0x6d085c,0x6d01ab},{0x6d0860,0x6d01e1},
 {0x6d0864,0x6d0175},{0x6d0868,0x6d0190},{0x6d086c,0x6d01ab},{0x6d0870,0x6d01c6},{0x6d0874,0x6d01e1}};
 for(unsigned i=0;i<sizeof(relocs)/sizeof(*relocs);i++){if(get32(va(relocs[i][0]))!=relocs[i][1])die("relocation");put32(va(relocs[i][0]),(uint32_t)va(relocs[i][1]));}
 if(get32(va(0x968a78))!=0x41200000)die("factor constant");
 entry=va(0x6d011b);threshold_back=va(0x6d0141);selector_target=entry;entry=selector_frame;
 const unsigned calls[]={0x6d0181,0x6d019c,0x6d01b7,0x6d01d2,0x6d01ed};
 for(unsigned j=0;j<5;j++){if(calls[j]+5+(int32_t)get32(va(calls[j]+1))!=0x6d0980)die("event edge");patch_rng(calls[j],event_boundary);}
 unsigned char cmp_branch[8];memcpy(cmp_branch,va(0x6d0139),8);
 /* Observer replays CMP and original JGE through a private copy. */
 unsigned char *branch=VirtualAlloc(NULL,16,MEM_COMMIT|MEM_RESERVE,PAGE_EXECUTE_READWRITE);if(!branch)die("branch allocation");
 memcpy(branch,cmp_branch,8);put32(branch+4,(uint32_t)va(0x6d0846)-(uint32_t)(branch+8));branch[8]=0xe9;put32(branch+9,(uint32_t)va(0x6d0141)-(uint32_t)(branch+13));threshold_back=branch+2;
 unsigned char table_before[204000];memcpy(table_before,va(0xaa2454),sizeof(table_before));
 FILE*out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x31535341,49152,152,0};fwrite(header,4,4,out);
 unsigned short saved,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(saved));
 for(unsigned k=0;k<49152;k++){
  SelectionRow row;memset(&row,0,sizeof(row));row.id=k;row.pc=(unsigned[]){24,53,64}[k%3];row.factor=factor_input=factor_at(k/768);row.kind=kind_input=k/3%256;row.severity=severity_input=0xdead0000|((k/3*73)&255);
  row.before[0]=0x8ab91234+k/3;row.before[1]=(unsigned[]){0,50999,50998,(k/3*53)%51000}[k/3%4];row.before[2]=(k/3*17)%32768;
  uint32_t baseline[8];
  for(unsigned pass=0;pass<2;pass++){
   reset_rng(row.before);selected=selected_code=selected_severity=selected_source=selected_other=0;log_count=0;memset(log_draws,0,sizeof(log_draws));native_threshold=0;
   memcpy(va(0x6d0139),cmp_branch,8);if(pass){*(unsigned char*)va(0x6d0139)=0xe9;put32(va(0x6d013a),(uint32_t)threshold_observer-(uint32_t)va(0x6d013e));}
   patch_rng(0x6d0120,pass?(void*)observe:va(0x90cfc0));patch_rng(0x6d0155,pass?(void*)observe:va(0x90cfc0));
   unsigned short cw,sw0,sw1;__asm__ volatile("fnclex; fldcw %1; fnstsw %0":"=m"(sw0):"m"(modes[k%3]));
   execute();
   __asm__ volatile("fnstcw %0; fnstsw %1":"=m"(cw),"=m"(sw1));
   if(!abi_ok||cw!=modes[k%3]||((sw0^sw1)&0x3800))die("ABI/CW/TOP");state(row.after);
   uint32_t observed[]={row.after[0],row.after[1],row.after[2],selected,selected_code,selected_severity,selected_source,selected_other};
   if(!pass)memcpy(baseline,observed,sizeof(observed));else if(memcmp(baseline,observed,sizeof(observed)))die("observer changed selector");
  }
  row.threshold=native_threshold;row.selected=selected;row.code=selected_code;row.argseverity=selected_severity;row.source=selected_source;row.other=selected_other;row.count=log_count;if(log_count<1||log_count>2||selected>1)die("draws/selection");memcpy(row.draws,log_draws,80);
  if(fwrite(&row,sizeof(row),1,out)!=1)die("write");
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(memcmp(table_before,va(0xaa2454),sizeof(table_before)))die("RNG table changed");if(fclose(out))die("close");return 0;
}
