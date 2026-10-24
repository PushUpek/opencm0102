/* Original filter/weather calls, true RET8/RET12, passive scoped RNG observation. */
#define ACTION_DIRECTION_PREFIX_NO_MAIN
#include "action_direction_prefix.c"
typedef struct {uint32_t v[24];unsigned char records[4][14];Draw draws[8];} FilterRow;
static Draw flogs[8];static unsigned fcount,fdepth;
__attribute__((used))static unsigned fargc;__attribute__((used))static uint32_t fresult;
static int __cdecl filter_rng(int bound){if(fcount>=8)die("filter trace capacity");Draw*d=flogs+fcount++;d->site=(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5;d->bound=bound;d->padding=fdepth++;state(d->before);d->result=((int(__cdecl*)(int))va(0x90cfc0))(bound);state(d->after);fdepth--;return d->result;}
__attribute__((naked))static void filter_execute(void){__asm__ volatile(
 "pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n"
 "cmpl $3,_fargc\n jne 1f\n pushl _arguments+8\n 1: pushl _arguments+4\n pushl _arguments\n movl _match_pointer,%ecx\n call *_entry\n movswl %ax,%eax\n movl %eax,_fresult\n movl $0,_abi_ok\n"
 "cmpl _saved_sp,%esp\n jne 2f\n cmpl $0x12345678,%ebp\n jne 2f\n cmpl $0x23456789,%ebx\n jne 2f\n cmpl $0x3456789a,%esi\n jne 2f\n cmpl $0x456789ab,%edi\n jne 2f\n movl $1,_abi_ok\n 2: popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
static const int16_t codes[64]={0x1f40,0x1f41,0x1f42,0x1f43,0x1f44,0x1f45,0x1f46,0x1f47,0x1f48,0x1f49,0x1f4a,0x1f4b,0x1f4c,0x1f4d,0x1f4e,0x1f4f,0x1f50,0x1f51,0x1f52,0x1f53,0x1f55,0x1f5d,0x1f5e,0x1f5f,0x1f60,0x1f62,0x1f63,0x1f69,0x1f6c,0x1f6e,0x1f6f,0x1f70,0x1f71,0x1f72,0x1f73,0x1f75,0x1f76,0x1f7d,0x1f7e,0x1f80,0x1f84,0x1f85,0x1f86,0x1f92,0x1f9d,0x1fbe,0x2021,0x2076,0x20b9,0x20c4,0x20c5,0x20d0,0x20de,0x210f,0x2111,0x2113,0x2130,0x2131,0x213e,0x2148,0x214a,0x214c,0x214f,0x2150};
int main(int argc,char**argv){
 if(argc!=4||sizeof(FilterRow)!=472)die("filter usage/layout");unsigned weather=atoi(argv[3]);if(weather>1)die("kind");image=map_image(argv[1]);fargc=weather?3:2;entry=va(weather?0x6d5d80:0x6d60b0);
 const uint32_t relocs[][2]={
#include "choice_relocations.inc"
 };for(unsigned j=0;j<sizeof(relocs)/sizeof(*relocs);j++){if(get32(va(relocs[j][0]))!=relocs[j][1])die("relocation");put32(va(relocs[j][0]),(uint32_t)va(relocs[j][1]));}
 const uint32_t sites[]={0x6d61fd,0x6d628f,0x6d6542,0x6d6653,0x6d66f6,0x6d68b8,0x6d6908,0x6d6958,0x6d69af,0x6d6b62,0x6d6e58,0x6d5d8a,0x6d5fcf,0x90d06e};
 unsigned char queue[0x2d6c],copyq[0x2d6c],match[0x10000],copym[0x10000],incoming[30],baseline[58];uint32_t baseline_rng[3],baseline_result;match_pointer=queue;
 FILE*f=fopen(argv[2],"wb");if(!f)die("filter output");uint32_t header[]={weather?0x31574d43:0x31464d43,196608,472};fwrite(header,4,3,f);unsigned short saved,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(saved));
 for(unsigned k=0;k<196608;k++){
  FilterRow row={0};uint32_t*v=row.v;unsigned profile=k/3,pattern=profile/4096;v[0]=k;v[1]=(unsigned[]){24,53,64}[k%3];v[2]=1;v[3]=pattern%2;v[4]=(unsigned char[]){4,1,2,6,7,4,255,4}[pattern%8];v[5]=(unsigned char[]){0,1,10,11,12,5,255,8}[pattern%8];v[6]=profile%12;v[7]=pattern==15?v[6]:700;v[8]=profile;v[9]=(unsigned char[]){1,2,8,16,32,64,0,255}[profile%8];v[10]=0x13572468+profile*0x1f7ab;v[11]=(unsigned[]){0,50999,50998,profile*113%51000}[profile%4];v[12]=profile*31%32768;
  for(unsigned j=0;j<14;j++){row.records[0][j]=(unsigned char)(profile*13+j*17);row.records[1][j]=(unsigned char)(profile*7+j*19);}
  put16(row.records[0],weather?0x1f40+profile%677:(unsigned)codes[profile%64]);put16(row.records[1],codes[profile/64%64]);
  row.records[0][5]=3;row.records[0][6]=pattern%2;row.records[0][7]=(pattern&2)?7:255;row.records[0][8]=(pattern&4)?1:0;
  row.records[1][5]=(pattern&1)?4:3;row.records[1][6]=(pattern&2)?1-row.records[0][6]:row.records[0][6];row.records[1][7]=(pattern&4)?row.records[0][5]:255;row.records[1][8]=(pattern&8)?row.records[0][6]:255;
  if(pattern==12){row.records[1][5]=row.records[0][7];row.records[1][7]=row.records[0][5];row.records[1][8]=row.records[0][6];}
  if(pattern==13){memcpy(row.records[1]+5,row.records[0]+5,8);}put32(row.records[0]+9,(unsigned[]){0,1,20,21,0xffffffff,10}[pattern%6]);put32(row.records[1]+9,(unsigned[]){1,20,0,21,10,0xffffffff}[pattern%6]);
  for(unsigned pass=0;pass<2;pass++){
   memset(queue,0xa5,sizeof(queue));put16(queue+8,v[6]);put16(queue+6,v[7]);unsigned off=0x30+14*(v[6]?v[6]-1:11);memcpy(queue+off,row.records[1],14);memcpy(copyq,queue,sizeof(queue));
   memset(match,0xa5,sizeof(match));match[0x8eab]=v[3];match[0x8ea7]=v[4];match[0x8ea8]=v[5];memcpy(copym,match,sizeof(match));memset(incoming,0x5a,sizeof(incoming));memcpy(incoming+8,row.records[0],14);
   arguments[0]=(uint32_t)(incoming+8);arguments[1]=weather?v[8]:(uint32_t)match;arguments[2]=v[9];reset(v+10);fcount=fdepth=0;memset(flogs,0,sizeof(flogs));
   for(unsigned j=0;j<sizeof(sites)/sizeof(*sites);j++){if(*(unsigned char*)va(sites[j])!=0xe8)die("filter call fingerprint");put32(va(sites[j]+1),(uint32_t)(pass?(void*)filter_rng:va(0x90cfc0))-(uint32_t)va(sites[j]+5));}
   unsigned short cw,sw0,sw1;__asm__ volatile("fnclex; fldcw %1; fnstsw %0":"=m"(sw0):"m"(modes[k%3]));filter_execute();__asm__ volatile("fnstcw %0; fnstsw %1":"=m"(cw),"=m"(sw1));if(!abi_ok||cw!=modes[k%3]||((sw0^sw1)&0x3800))die("filter ABI/CW/TOP");
   if(memcmp(match,copym,sizeof(match)))die("filter match write");for(unsigned j=0;j<8;j++)if(incoming[j]!=0x5a||incoming[22+j]!=0x5a)die("record canary");
   memcpy(row.records[2],incoming+8,14);memcpy(row.records[3],queue+off,14);memcpy(queue+off,copyq+off,14);if(memcmp(queue,copyq,sizeof(queue)))die("filter queue write");
   state(v+13);v[16]=fresult;v[17]=fcount;
   if(!pass){memcpy(baseline,row.records[2],28);memcpy(baseline_rng,v+13,12);baseline_result=fresult;}else if(memcmp(baseline,row.records[2],28)||memcmp(baseline_rng,v+13,12)||baseline_result!=fresult)die("filter observer changed result");
  }
  memcpy(row.draws,flogs,sizeof(flogs));if(fwrite(&row,sizeof(row),1,f)!=1)die("filter write");
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(f))die("filter close");return 0;
}
