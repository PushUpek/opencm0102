/* Complete006F4920, actual RET16, ordered RNG and whole-match footprint. */
#define ACTION_DIRECTION_PREFIX_NO_MAIN
#include "action_direction_prefix.c"
#pragma pack(push,1)
typedef struct{uint32_t v[24];unsigned char player[2][446],info[2];int16_t angles[407];Draw draws[8];}AngleRow;
#pragma pack(pop)
static Draw angle_logs[8];static unsigned angle_count;
static int __cdecl angle_rng(int bound){if(angle_count>=8)die("angle draw capacity");Draw*d=angle_logs+angle_count++;d->site=(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5;d->bound=bound;state(d->before);d->result=((int(__cdecl*)(int))va(0x90cfc0))(bound);state(d->after);return d->result;}
__attribute__((naked))static void angle_execute(void){__asm__ volatile("pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n pushl _arguments+12\n pushl _arguments+8\n pushl _arguments+4\n pushl _arguments\n movl _match_pointer,%ecx\n call *_entry\n movl %eax,_returned\n movl $0,_abi_ok\n cmpl _saved_sp,%esp\n jne 1f\n cmpl $0x12345678,%ebp\n jne 1f\n cmpl $0x23456789,%ebx\n jne 1f\n cmpl $0x3456789a,%esi\n jne 1f\n cmpl $0x456789ab,%edi\n jne 1f\n movl $1,_abi_ok\n 1: popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
int main(int argc,char**argv){
 if(argc!=3||sizeof(AngleRow)!=2124)die("angle usage/layout");image=map_image(argv[1]);entry=va(0x6f4920);
 const uint32_t relocs[][2]={
#include "choice_relocations.inc"
 };for(unsigned j=0;j<sizeof(relocs)/sizeof(*relocs);j++){if(get32(va(relocs[j][0]))!=relocs[j][1])die("angle relocation");put32(va(relocs[j][0]),(uint32_t)va(relocs[j][1]));}
 if(get32(va(0x6f498a))!=0xb67c30)die("angle table operand");put32(va(0x6f498a),(uint32_t)va(0xb67c30));
 const uint32_t sites[]={0x6f4970,0x6f49a7,0x6f49c1,0x6f49ca};
 unsigned char*arena=VirtualAlloc((void*)0x20000000,65536,MEM_COMMIT|MEM_RESERVE,PAGE_READWRITE);if(arena!=(void*)0x20000000)die("angle arena");unsigned char*input=malloc(65536),*baseline=malloc(65536);if(!input||!baseline)die("angle allocation");match_pointer=arena+0x4796;
 FILE*f=fopen(argv[2],"wb");if(!f)die("angle output");uint32_t header[]={0x314c4741,12288,2124};fwrite(header,4,3,f);unsigned short saved,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(saved));
 for(unsigned k=0;k<12288;k++){
  AngleRow row={0};uint32_t*v=row.v;unsigned profile=k/3;v[0]=k;v[1]=(unsigned[]){24,53,64}[k%3];v[2]=profile%9;v[3]=profile/9%12;v[4]=profile/108%9;v[5]=profile/972%12;
  if(profile%4==0){v[4]=v[2];v[5]=v[3];}if(profile%17==0){v[2]=v[4]=4;v[3]=v[5]=profile%2?0:11;}
  v[10]=0x1248acef+profile*7919;v[11]=(unsigned[]){0,50999,50998,profile*37%51000}[profile%4];v[12]=profile*13%32768;
  memset(arena,(profile*73)&255,65536);unsigned char*p=arena+0x4796,*info=arena+0xe000;put32(p+0x6d,(uint32_t)info);p[0x105]=(unsigned char[]){0,1,2,10,127,128,255}[profile/7%7];p[0x10c]=(unsigned char[]){0,1,2,10,127,128,255}[profile%7];info[0x30]=(unsigned char[]){0,1,127,128,255}[profile/11%5];info[0x3b]=(unsigned char[]){255,128,127,1,0}[profile/23%5];row.info[0]=info[0x30];row.info[1]=info[0x3b];memcpy(row.player[0],p,446);for(unsigned j=0;j<407;j++)put16(va(0xb67c30-406+j*2),(int16_t[]){0,1,90,180,359,360,-1,-32768,32767}[(profile+j)%9]);memcpy(row.angles,va(0xb67c30-203*2),sizeof(row.angles));memcpy(input,arena,65536);memcpy(arguments,v+2,16);
  uint32_t baseline_rng[3];
  for(unsigned pass=0;pass<2;pass++){
   memcpy(arena,input,65536);reset(v+10);angle_count=0;memset(angle_logs,0,sizeof(angle_logs));for(unsigned j=0;j<4;j++){if(*(unsigned char*)va(sites[j])!=0xe8)die("angle RNG fingerprint");put32(va(sites[j]+1),(uint32_t)(pass?(void*)angle_rng:va(0x90cfc0))-(uint32_t)va(sites[j]+5));}
   unsigned short cw,sw0,sw1;__asm__ volatile("fnclex; fldcw %1; fnstsw %0":"=m"(sw0):"m"(modes[k%3]));angle_execute();__asm__ volatile("fnstcw %0; fnstsw %1":"=m"(cw),"=m"(sw1));if(!abi_ok||cw!=modes[k%3]||((sw0^sw1)&0x3800))die("angle ABI/CW/TOP");state(v+13);v[16]=angle_count;
   memcpy(row.player[1],p,446);unsigned char footprint[65536];memcpy(footprint,arena,65536);memcpy(footprint+0x4796+0x19a,input+0x4796+0x19a,2);if(memcmp(footprint,input,65536))die("angle footprint");
   if(!pass){memcpy(baseline,arena,65536);memcpy(baseline_rng,v+13,12);}else if(memcmp(baseline,arena,65536)||memcmp(baseline_rng,v+13,12))die("angle observer difference");
  }
  memcpy(row.draws,angle_logs,sizeof(angle_logs));if(fwrite(&row,sizeof(row),1,f)!=1)die("angle write");
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(f))die("angle close");return 0;
}
