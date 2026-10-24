/* Original wrapper, guard006BAB90 and early RNG paths. Stop before006E996E. */
#define main unused_penalty_main
#include "main.c"
#undef main
static unsigned char *image;
static void*va(uint32_t a){return image+a-0x400000;}
static uint32_t get32(const void*p){uint32_t v;memcpy(&v,p,4);return v;}
static void put32(void*p,uint32_t v){memcpy(p,&v,4);}
static void put16(void*p,uint16_t v){memcpy(p,&v,2);}
typedef struct {uint32_t site;int32_t bound,result;uint32_t before[3],after[3];uint32_t padding;} Draw;
typedef struct {uint32_t v[37];Draw draws[3];} Row;
static Draw logs[3];static unsigned count;
__attribute__((used))static uint32_t stopped,minute,arguments[7],saved_sp,abi_ok,returned;
__attribute__((used))static void*entry,*match_pointer;
static void state(uint32_t*v){v[0]=get32(va(0xad6c30));v[1]=(get32(va(0xde1f60))-(uint32_t)va(0xaa2454))/4;v[2]=get32(va(0xde1f5c));if(v[1]>=51000)die("index");}
static void reset(const uint32_t*v){put32(va(0xad6c30),v[0]);put32(va(0xde1f60),(uint32_t)va(0xaa2454)+4*v[1]);put32(va(0xde1f5c),v[2]);put32(va(0xde2798),(uint32_t)va(0xad4130));}
static int __cdecl observe(int bound){if(count>=3)die("draw capacity");Draw*d=logs+count++;memset(d,0,sizeof(*d));d->site=(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5;d->bound=bound;state(d->before);d->result=((int(__cdecl*)(int))va(0x90cfc0))(bound);state(d->after);return d->result;}
__attribute__((naked))static void boundary(void){__asm__ volatile("movl $0x6e996e,_stopped\n movsbl 0x13(%esp),%eax\n movl %eax,_minute\n popl %edi\n popl %esi\n popl %ebp\n popl %ebx\n addl $20,%esp\n xorl %eax,%eax\n ret $28");}
__attribute__((naked))static void execute(void){__asm__ volatile(
 "pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n"
 "pushl _arguments+24\n pushl _arguments+20\n pushl _arguments+16\n pushl _arguments+12\n pushl _arguments+8\n pushl _arguments+4\n pushl _arguments\n movl _match_pointer,%ecx\n call *_entry\n andl $255,%eax\n movl %eax,_returned\n movl $0,_abi_ok\n"
 "cmpl _saved_sp,%esp\n jne 1f\n cmpl $0x12345678,%ebp\n jne 1f\n cmpl $0x23456789,%ebx\n jne 1f\n cmpl $0x3456789a,%esi\n jne 1f\n cmpl $0x456789ab,%edi\n jne 1f\n movl $1,_abi_ok\n 1: popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
#ifndef ACTION_DIRECTION_PREFIX_NO_MAIN
int main(int argc,char**argv){
 if(argc!=3||sizeof(Row)!=268||sizeof(Draw)!=40)die("usage/layout");image=map_image(argv[1]);
 const uint32_t relocs[][2]={
#include "choice_relocations.inc"
 };for(unsigned j=0;j<sizeof(relocs)/sizeof(*relocs);j++){if(get32(va(relocs[j][0]))!=relocs[j][1])die("relocation");put32(va(relocs[j][0]),(uint32_t)va(relocs[j][1]));}
 if(memcmp(va(0x6e996e),"\x8a\x4f\x27\x8b\x6c",5))die("boundary fingerprint");*(unsigned char*)va(0x6e996e)=0xe9;put32(va(0x6e996f),(uint32_t)boundary-(uint32_t)va(0x6e9973));entry=va(0x6cfc60);
 const uint32_t sites[]={0x6e9880,0x6e9909,0x6e9956};
 unsigned char*match=calloc(1,0x10000),*copy=malloc(0x10000),target[446],source[446],carrier[446],referee[64];if(!match||!copy)die("allocation");match_pointer=match;
 unsigned short saved,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(saved));
 FILE*f=fopen(argv[2],"wb");if(!f)die("output");uint32_t header[]={0x31504441,24576,268};fwrite(header,4,3,f);
 for(unsigned k=0;k<24576;k++){
  Row row={0};unsigned v=k/3;row.v[0]=k;row.v[1]=(unsigned[]){24,53,64}[k%3];row.v[2]=v%8!=0;row.v[3]=v%4!=0;row.v[4]=(uint32_t)(int32_t)(int8_t)(v%256);row.v[5]=(uint32_t)(int32_t)(int16_t)(v*97);row.v[6]=(uint32_t)(int32_t)(int8_t)(v/256%9);row.v[7]=(v/9)%12;row.v[8]=(uint32_t)(int32_t)(int8_t)(v/7);row.v[9]=(uint32_t)(int32_t)(int8_t)(v/11);row.v[10]=(uint32_t)(int32_t)(int16_t)(v*137);
  row.v[11]=v/3%3-1;row.v[12]=v/5%3-1;row.v[13]=v%3!=0;row.v[14]=v%12;row.v[15]=0x72ac1234+v*0x12345;row.v[16]=(unsigned[]){0,50999,50998,50995,v*53%51000}[v%5];row.v[17]=v*17%32768;
  unsigned char*phase=(unsigned char*)(row.v+18);memset(phase,0xa5,16);phase[0]=v/13%2;phase[2]=v/17%12;put32(phase+7,v%5?0x20004796:0);
  uint32_t baseline[15];unsigned char baseline_phase[16];
  for(unsigned pass=0;pass<2;pass++){
   memset(match,0,0x10000);memset(target,0x5a,sizeof(target));memset(source,0x69,sizeof(source));memset(carrier,0x3c,sizeof(carrier));memset(referee,0xa5,sizeof(referee));
   memcpy(match+0x475a,phase,16);put32(match+0x4761,get32(phase+7)?(uint32_t)source:0);put32(match+0xf582,row.v[13]?(uint32_t)carrier:0);source[0x27]=row.v[11];carrier[0x27]=row.v[12];match[0x8ea8]=row.v[14];put16(match+0x8ed0,row.v[5]);
   put32(match+0xf5b2,row.v[2]?(uint32_t)match:0);put32(match+0xf5b6,row.v[3]?(uint32_t)referee:0);put16(match+0xf5ba,row.v[10]);referee[0x24]=row.v[8];referee[0x28]=row.v[9];target[0x102]=row.v[6];target[0x103]=row.v[7];memcpy(copy,match,0x10000);
   uint32_t outputs[]={0xaabbccdd,0x11223344,0x55667788};arguments[0]=(uint32_t)target;arguments[1]=(uint32_t)source;arguments[2]=row.v[4];arguments[3]=0xffffffff;for(unsigned j=0;j<3;j++)arguments[4+j]=(uint32_t)(outputs+j);
   unsigned char objects_before[3*446+64];memcpy(objects_before,target,446);memcpy(objects_before+446,source,446);memcpy(objects_before+892,carrier,446);memcpy(objects_before+1338,referee,64);
   reset(row.v+15);count=stopped=minute=returned=0;memset(logs,0,sizeof(logs));
   for(unsigned j=0;j<3;j++){if(*(unsigned char*)va(sites[j])!=0xe8)die("RNG call");put32(va(sites[j]+1),(uint32_t)(pass?(void*)observe:va(0x90cfc0))-(uint32_t)va(sites[j]+5));}
   unsigned short cw,sw0,sw1;__asm__ volatile("fnclex; fldcw %1; fnstsw %0":"=m"(sw0):"m"(modes[k%3]));execute();__asm__ volatile("fnstcw %0; fnstsw %1":"=m"(cw),"=m"(sw1));if(!abi_ok||cw!=modes[k%3]||((sw0^sw1)&0x3800)||returned)die("ABI/CW/TOP/return");
   if(memcmp(objects_before,target,446)||memcmp(objects_before+446,source,446)||memcmp(objects_before+892,carrier,446)||memcmp(objects_before+1338,referee,64))die("object footprint");
   row.v[22]=stopped;row.v[23]=(uint32_t)(int32_t)*(int16_t*)(match+0xf5ba);row.v[24]=minute;memcpy(row.v+25,match+0x475a,16);if(get32((unsigned char*)(row.v+25)+7))put32((unsigned char*)(row.v+25)+7,0x20004796);memcpy(row.v+29,outputs,12);state(row.v+32);row.v[35]=count;row.v[36]=returned;
   memcpy(match+0x475a,copy+0x475a,16);memcpy(match+0xf5ba,copy+0xf5ba,2);if(memcmp(match,copy,0x10000))die("match footprint");
   if(!pass){memcpy(baseline,row.v+22,15*4);memcpy(baseline_phase,row.v+25,16);}else{if(memcmp(baseline,row.v+22,13*4)||memcmp(baseline_phase,row.v+25,16))die("observer changed state");memcpy(row.draws,logs,sizeof(logs));}
  }
  if(fwrite(&row,sizeof(row),1,f)!=1)die("write");
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(f))die("close");return 0;
}

#endif
