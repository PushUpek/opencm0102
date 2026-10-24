/* Exact original arithmetic/RNG admission block for kind16. Entry inputs are
 * captured factor/distance plus explicitly supplied base3/5/10. Role selection,
 * subsequent candidate action choice and winner loop are outside this oracle. */
#include "action_target_factor_support.inc"
#pragma pack(push,1)
typedef struct {uint32_t id,pc,factor,distance;int32_t base,a,b;uint32_t before[3],after[3],threshold;int32_t bound,result;uint32_t accepted;} GateRow;
#pragma pack(pop)
__attribute__((used)) static uint32_t gate_factor,gate_distance,gate_base,gate_threshold,gate_accepted,gate_sp;
__attribute__((used)) static unsigned char gate_candidate[446];
__attribute__((used)) static void *gate_entry;
__attribute__((naked)) static void gate_accept(void){__asm__ volatile("movl $1,_gate_accepted\n jmp _gate_done");}
__attribute__((naked)) static void gate_reject(void){__asm__ volatile("movl $0,_gate_accepted\n jmp _gate_done");}
__attribute__((naked,used)) static void gate_done(void){__asm__ volatile("movl 0x14(%esp),%eax\n movl %eax,_gate_threshold\n movl _gate_sp,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
__attribute__((naked)) static void gate_run(void){__asm__ volatile("pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_gate_sp\n subl $128,%esp\n movl _gate_factor,%eax\n movl %eax,0x1c(%esp)\n movl _gate_distance,%eax\n movl %eax,0x28(%esp)\n movl _gate_base,%eax\n movl $_gate_candidate,%esi\n jmp *_gate_entry");}
static void patch(uint32_t addr,void*fn){*(unsigned char*)va(addr)=0xe9;put32(va(addr+1),(uint32_t)fn-(uint32_t)va(addr+5));}
int main(int argc,char**argv){if(argc!=4||sizeof(GateRow)!=68)die("gate args/layout");image=map_image(argv[1]);
 const uint32_t rel[][2]={
#include "choice_relocations.inc"
 };for(unsigned j=0;j<sizeof(rel)/sizeof(*rel);j++){uint32_t old=get32(va(rel[j][0]));if(old!=rel[j][1]&&old!=(uint32_t)va(rel[j][1]))die("relocation");put32(va(rel[j][0]),(uint32_t)va(rel[j][1]));}
 if(memcmp(va(0x6c8de5),"\x6a\x04\xc6\x44\x24",5)||memcmp(va(0x6c986b),"\x8b\x7c\x24\x3c\x8b",5))die("gate opcode");
 patch(0x6c8de5,gate_accept);patch(0x6c986b,gate_reject);gate_entry=va(0x6c8d8f);put32(va(0x6c8dc7),(uint32_t)observe_rng-(uint32_t)va(0x6c8dcb));
 FILE*in=fopen(argv[2],"rb"),*out=fopen(argv[3],"wb");if(!in||!out)die("files");uint32_t h[3];if(fread(h,4,3,in)!=3||h[0]!=0x31465441||h[1]!=12288||h[2]!=1284)die("input header");uint32_t header[]={0x31475441,73728,sizeof(GateRow)};fwrite(header,4,3,out);unsigned short old,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(old));
 for(unsigned k=0;k<12288;k++){unsigned char raw[1284];if(fread(raw,1284,1,in)!=1)die("input row");for(unsigned j=0;j<6;j++){GateRow row={0};row.id=k*6+j;row.pc=get32(raw+4);row.factor=get32(raw+944);row.distance=get32(raw+948);row.base=(int[]){3,5,10}[j%3];row.a=(int8_t)(k/3*37+j*13);row.b=(int8_t)(k/3*71+j*29);if(j==0){row.a=0;row.b=0;}if(j==1){row.a=127;row.b=127;}if(j==2){row.a=-128;row.b=-128;}
 memcpy(row.before,raw+932,12);gate_factor=row.factor;gate_distance=row.distance;gate_base=row.base;gate_candidate[0x10a]=row.a;gate_candidate[0x10d]=row.b;reset_rng(row.before);draw_count=draw_depth=0;memset(draws,0,sizeof(draws));unsigned short cw,sw0,sw1;__asm__ volatile("fnclex\n fldcw %1\n fnstsw %0":"=m"(sw0):"m"(modes[k%3]));gate_run();__asm__ volatile("fnstcw %0\n fnstsw %1":"=m"(cw),"=m"(sw1));if(cw!=modes[k%3]||((sw0^sw1)&0x3800)||draw_count!=1||draws[0].site!=0x6c8dc6)die("gate stack/RNG");state(row.after);row.threshold=gate_threshold;row.accepted=gate_accepted;row.bound=draws[0].bound;row.result=draws[0].result;if(fwrite(&row,sizeof(row),1,out)!=1)die("write");}}
 __asm__ volatile("fldcw %0"::"m"(old));fclose(in);return fclose(out);}
