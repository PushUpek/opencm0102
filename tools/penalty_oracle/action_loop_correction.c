/* Original loop correction, private entry/stop before any RNG/event call. */
#define ACTION_SEVERITY_NO_MAIN
#include "action_severity.c"
#pragma pack(push,1)
typedef struct {uint32_t id,pc,side,shape,commands[2],factors[2],severity[2],tokens[2],designated,fields79[2],fieldsd9[2],after_factors[2],after_severity[2],visits;} LoopRow;
#pragma pack(pop)
__attribute__((used)) static void *loop_entry,*loop_match;
__attribute__((used)) static uint32_t loop_side,loop_players[2],loop_commands[2],loop_factors[2],loop_severity[2],loop_captures;
static uint32_t loop_after_factors[2],loop_after_severity[2];
__attribute__((used,noinline)) static void loop_capture(const unsigned char *frame){
 loop_captures++;for(unsigned i=0;i<2;i++){loop_after_factors[i]=get32(frame+0x18+i*4);loop_after_severity[i]=(uint32_t)(int32_t)(int8_t)frame[0x14+i];}
}
__attribute__((naked)) static void loop_stop(void){__asm__ volatile(
 "pushfl\n pushal\n leal 36(%esp),%eax\n pushl %eax\n call _loop_capture\n addl $4,%esp\n popal\n popfl\n"
 "popl %edi\n popl %esi\n popl %ebp\n popl %ebx\n addl $24,%esp\n ret $20");}
__attribute__((naked)) static void loop_frame(void){__asm__ volatile(
 "subl $24,%esp\n pushl %ebx\n pushl %ebp\n pushl %esi\n pushl %edi\n"
 "movl _loop_players,%eax\n movl %eax,0x20(%esp)\n movl _loop_players+4,%eax\n movl %eax,0x24(%esp)\n"
 "movl _loop_commands,%eax\n movw %ax,0x30(%esp)\n movl _loop_commands+4,%eax\n movw %ax,0x32(%esp)\n"
 "movl _loop_factors,%eax\n movl %eax,0x18(%esp)\n movl _loop_factors+4,%eax\n movl %eax,0x1c(%esp)\n"
 "movl _loop_severity,%eax\n movb %al,0x14(%esp)\n movl _loop_severity+4,%eax\n movb %al,0x15(%esp)\n"
 "movl _loop_side,%esi\n movl %esi,%eax\n movl _loop_match,%edi\n jmp *_loop_entry");}
static uint32_t pattern(unsigned i){const uint32_t p[]={0,0x80000000,0x2f800000,0xaf800000,0x37800000,0xb7800000,0x3dcccccd,0xbdcccccd,0x3fa66666,0xbfa66666,0x3fffffff,0x40000000,0x40000001,0x41000000,0x47000000,0xc7000000};return p[i%16];}
static uint32_t command(unsigned i){if(i<47)return i+1;return (uint32_t[]){0,48,49,255,256,32767,32768,65535,0x12340005,0xffff0001,0xdead0022,0xbeef002c,0xfeed002f,0x80000000,0x7fffffff,65534,100}[i-47];}
int main(int argc,char**argv){
 if(argc!=3||sizeof(LoopRow)!=88)die("usage/layout");image=map_image(argv[1]);
 const uint32_t relocs[][2]={
#include "action_loop_correction_relocations.inc"
 };for(unsigned i=0;i<sizeof(relocs)/sizeof(*relocs);i++){if(get32(va(relocs[i][0]))!=relocs[i][1])die("loop relocation");put32(va(relocs[i][0]),(uint32_t)va(relocs[i][1]));}
 if(memcmp(va(0x6d038f),"\x68\x50\xc3\x00\x00",5))die("loop boundary");*(unsigned char*)va(0x6d038f)=0xe9;put32(va(0x6d0390),(uint32_t)loop_stop-(uint32_t)va(0x6d0394));loop_entry=va(0x6d0221);entry=loop_frame;
 unsigned char *arena=VirtualAlloc((void*)0x20000000,65536,MEM_COMMIT|MEM_RESERVE,PAGE_READWRITE),*before=malloc(65536);if(arena!=(void*)0x20000000||!before)die("arena");loop_match=arena;
 FILE*out=fopen(argv[2],"wb");if(!out)die("output");uint32_t h[]={0x31434c41,49152,88,0};fwrite(h,4,4,out);
 unsigned short saved,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(saved));
 for(unsigned k=0;k<49152;k++){
  LoopRow row;memset(&row,0,sizeof(row));unsigned v=k/3,group=v/256,sv=v%256,side=v%2,other=1-side,shape=sv/2%8;row.id=k;row.pc=(unsigned[]){24,53,64}[k%3];row.side=loop_side=side;row.shape=shape;
  row.commands[other]=command(group);row.commands[side]=sv%3==0?5:command((group+13)%64);row.factors[side]=pattern(sv/4);row.factors[other]=pattern(sv/4+9);row.severity[side]=sv;row.severity[other]=(sv*73)&255;
  row.tokens[side]=0x20001000;row.tokens[other]=shape==0||shape==6?0:shape==4?0x20001000:0x20001200;
  row.designated=shape==0||shape==3||shape==4||shape==7?row.tokens[side]:shape==2?row.tokens[other]:shape==5?0x20001400:0;
  row.fields79[side]=sv/32%4==3?0x7fc12345:pattern((sv/8+group)%16);row.fields79[other]=pattern(sv/8+3);row.fieldsd9[other]=pattern(sv/16+group);row.fieldsd9[side]=pattern(sv/16+7);
  if(row.tokens[side]!=row.designated||!row.tokens[other])row.fieldsd9[other]=0x7fc54321;
  if((int16_t)row.commands[side]!=5)row.fields79[side]=0x7fc11111;
  if(shape==4){row.fields79[other]=row.fields79[side];row.fieldsd9[side]=row.fieldsd9[other];}
  memset(arena,0x5a,65536);for(unsigned i=0;i<2;i++){loop_players[i]=row.tokens[i];loop_commands[i]=row.commands[i];loop_factors[i]=row.factors[i];loop_severity[i]=row.severity[i];if(row.tokens[i]){unsigned char*p=arena+row.tokens[i]-0x20000000;put32(p+0x79,row.fields79[i]);put32(p+0xd9,row.fieldsd9[i]);}}
  put32(arena+0xf582,row.designated);memcpy(before,arena,65536);loop_captures=0;
  unsigned short cw,sw0,sw1;uint32_t seh0,seh1;__asm__ volatile("fnclex; fldcw %2; fnstsw %0; movl %%fs:0,%1":"=m"(sw0),"=r"(seh0):"m"(modes[k%3]));execute();__asm__ volatile("fnstcw %0; fnstsw %1; movl %%fs:0,%2":"=m"(cw),"=m"(sw1),"=r"(seh1));
  if(!abi_ok||cw!=modes[k%3]||((sw0^sw1)&0x3800)||seh0!=seh1||loop_captures!=1||memcmp(before,arena,65536))die("loop ABI/CW/TOP/SEH/footprint");memcpy(row.after_factors,loop_after_factors,8);memcpy(row.after_severity,loop_after_severity,8);row.visits=loop_captures;if(fwrite(&row,sizeof(row),1,out)!=1)die("write");
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(out))die("close");return 0;
}
