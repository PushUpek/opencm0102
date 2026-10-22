/* Original post-correction selector, outgoing helper calls are recording boundaries. */
#define ACTION_SEVERITY_NO_MAIN
#include "action_severity.c"
#pragma pack(push,1)
typedef struct {uint32_t site,code,severity,source,other;} LoopEvent;
typedef struct {uint32_t id,pc,side,factor,command,kind,severity,tokens[2],mode,before[3],after[3];int32_t threshold;uint32_t early,count,draw_count;LoopEvent events[2];SeverityDraw draws[2];} LoopSelectionRow;
#pragma pack(pop)
__attribute__((used)) static uint32_t ls_side,ls_factor,ls_command,ls_kind,ls_severity,ls_tokens[2],ls_early;
__attribute__((used)) static int32_t ls_threshold;
__attribute__((used)) static void *ls_entry,*ls_match,*ls_threshold_back;
static LoopEvent ls_events[2];static uint32_t ls_count;
static void __attribute__((stdcall)) ls_event(uint32_t code,uint32_t severity,uint32_t source,uint32_t other){
 if(ls_count>=2)die("event capacity");LoopEvent*d=ls_events+ls_count++;d->site=(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5;d->code=code;d->severity=(uint32_t)(int32_t)(int8_t)severity;d->source=source;d->other=other;
}
__attribute__((naked)) static void ls_threshold_observer(void){__asm__ volatile("movl %eax,_ls_threshold\n cmpl %eax,%ebx\n jmp *_ls_threshold_back");}
__attribute__((naked)) static void ls_continue_stop(void){__asm__ volatile("movl $0,_ls_early\n popl %edi\n popl %esi\n popl %ebp\n popl %ebx\n addl $24,%esp\n ret $20");}
__attribute__((naked)) static void ls_frame(void){__asm__ volatile(
 "subl $24,%esp\n pushl %ebx\n pushl %ebp\n pushl %esi\n pushl %edi\n"
 "movl _ls_tokens,%eax\n movl %eax,0x20(%esp)\n movl _ls_tokens+4,%eax\n movl %eax,0x24(%esp)\n"
 "movl _ls_side,%esi\n movl %esi,%eax\n movb %al,0x3c(%esp)\n movl 0x20(%esp,%esi,4),%ebp\n"
 "movl _ls_command,%eax\n movw %ax,0x30(%esp,%esi,2)\n movl _ls_factor,%eax\n movl %eax,0x18(%esp,%esi,4)\n"
 "movl _ls_kind,%eax\n movb %al,0x12(%esp,%esi,1)\n movl _ls_severity,%eax\n movb %al,0x14(%esp,%esi,1)\n"
 "movl _ls_match,%edi\n jmp *_ls_entry");}
int main(int argc,char**argv){
 if(argc!=3||sizeof(LoopSelectionRow)!=200)die("usage/layout");image=map_image(argv[1]);
 const uint32_t relocs[][2]={
#include "choice_relocations.inc"
#include "action_loop_selection_relocations.inc"
 };for(unsigned i=0;i<sizeof(relocs)/sizeof(*relocs);i++){if(get32(va(relocs[i][0]))!=relocs[i][1])die("relocation");put32(va(relocs[i][0]),(uint32_t)va(relocs[i][1]));}
 const unsigned sites[]={0x6d04c5,0x6d055f,0x6d0595,0x6d05b9,0x6d05dd,0x6d0601,0x6d0625,0x6d0649,0x6d066d,0x6d0691,0x6d06c1,0x6d06f1,0x6d0721,0x6d0751,0x6d0781,0x6d07b1,0x6d07e1,0x6d0811,0x6d0841};
 for(unsigned i=0;i<19;i++){if(sites[i]+5+(int32_t)get32(va(sites[i]+1))!=0x6d0980)die("event call");patch_rng(sites[i],ls_event);}
 if(memcmp(va(0x6d0564),"\x8a\x44\x24\x3c\xfe\xc0",6))die("continue bytes");*(unsigned char*)va(0x6d0564)=0xe9;put32(va(0x6d0565),(uint32_t)ls_continue_stop-(uint32_t)va(0x6d0569));
 unsigned char branch_bytes[8];memcpy(branch_bytes,va(0x6d03ad),8);if(memcmp(branch_bytes,"\x3b\xd8\x0f\x8d\xaf\x01\x00\x00",8))die("branch bytes");
 unsigned char*branch=VirtualAlloc(NULL,16,MEM_COMMIT|MEM_RESERVE,PAGE_EXECUTE_READWRITE);if(!branch)die("branch");memcpy(branch,branch_bytes,8);put32(branch+4,(uint32_t)va(0x6d0564)-(uint32_t)(branch+8));branch[8]=0xe9;put32(branch+9,(uint32_t)va(0x6d03b5)-(uint32_t)(branch+13));ls_threshold_back=branch+2;
 unsigned char*arena=VirtualAlloc((void*)0x20000000,65536,MEM_COMMIT|MEM_RESERVE,PAGE_READWRITE),*snapshot=malloc(65536);if(arena!=(void*)0x20000000||!snapshot)die("arena");ls_match=arena;entry=ls_frame;ls_entry=va(0x6d038f);
 FILE*out=fopen(argv[2],"wb");if(!out)die("output");uint32_t h[]={0x31534c41,49152,200,0};fwrite(h,4,4,out);
 unsigned short saved,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(saved));const unsigned rngsites[]={0x6d0394,0x6d03e0,0x6d0474,0x6d04e8};
 for(unsigned k=0;k<49152;k++){
  LoopSelectionRow row;memset(&row,0,sizeof(row));unsigned v=k/3,group=v/256;row.id=k;row.pc=(unsigned[]){24,53,64}[k%3];row.side=ls_side=v%2;row.factor=ls_factor=(unsigned[]){0,0x80000000,0x3fa66666,0x459c3fff,0x459c4000,0x461c4000,0x47000000,0xc7000000}[group%8];if(group>=32)row.factor=ls_factor=0x461c4000;
  row.command=ls_command=group/8%2?5:0xdead0001;row.kind=ls_kind=v%256;row.severity=ls_severity=0xcafe0000|((v*73)&255);row.tokens[row.side]=0x12340000;row.tokens[1-row.side]=ls_tokens[1-row.side]=(unsigned[]){0,0x12340000,0x56780000,0x56780000}[group/16%4];ls_tokens[row.side]=row.tokens[row.side];row.mode=(unsigned[]){0,4,3,255}[group/4%4];
  row.before[0]=0x8ab91234+v;row.before[1]=(unsigned[]){0,50999,50998,(v*53)%51000}[v%4];row.before[2]=(v*17)%32768;
  memset(arena,0x5a,65536);arena[0x8ea9]=(unsigned char)row.mode;memcpy(snapshot,arena,65536);uint32_t baseline_rng[3],baseline_early,baseline_count;LoopEvent baseline_events[2];
  for(unsigned pass=0;pass<2;pass++){
   reset_rng(row.before);ls_early=1;ls_count=log_count=0;memset(ls_events,0,sizeof(ls_events));memset(log_draws,0,sizeof(log_draws));ls_threshold=0;
   memcpy(va(0x6d03ad),branch_bytes,8);if(pass){*(unsigned char*)va(0x6d03ad)=0xe9;put32(va(0x6d03ae),(uint32_t)ls_threshold_observer-(uint32_t)va(0x6d03b2));}
   for(unsigned i=0;i<4;i++)patch_rng(rngsites[i],pass?(void*)observe:va(0x90cfc0));
   unsigned short cw,sw0,sw1;uint32_t seh0,seh1;__asm__ volatile("fnclex; fldcw %2; fnstsw %0; movl %%fs:0,%1":"=m"(sw0),"=r"(seh0):"m"(modes[k%3]));execute();__asm__ volatile("fnstcw %0; fnstsw %1; movl %%fs:0,%2":"=m"(cw),"=m"(sw1),"=r"(seh1));
   if(!abi_ok||cw!=modes[k%3]||((sw0^sw1)&0x3800)||seh0!=seh1||memcmp(snapshot,arena,65536))die("ABI/CW/TOP/SEH/arena");state(row.after);
   if(!pass){memcpy(baseline_rng,row.after,12);baseline_early=ls_early;baseline_count=ls_count;memcpy(baseline_events,ls_events,sizeof(ls_events));}else if(memcmp(baseline_rng,row.after,12)||baseline_early!=ls_early||baseline_count!=ls_count||memcmp(baseline_events,ls_events,sizeof(ls_events)))die("observer difference");
  }
  row.threshold=ls_threshold;row.early=ls_early;row.count=ls_count;row.draw_count=log_count;memcpy(row.events,ls_events,40);memcpy(row.draws,log_draws,80);if(log_count<1||log_count>2)die("draws");if(fwrite(&row,sizeof(row),1,out)!=1)die("write");
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(out))die("close");return 0;
}
