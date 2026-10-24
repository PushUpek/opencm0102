/* Entire original006CFC60/006E9820; no patched function returns/boundaries. */
#define ACTION_DIRECTION_PREFIX_NO_MAIN
#include "action_direction_prefix.c"
#pragma pack(push,1)
typedef struct {uint32_t v[34];unsigned char before[2][446],after[2][446];Draw draws[16];} CompleteRow;
#pragma pack(pop)
static Draw complete_logs[16];static unsigned complete_count,complete_depth;
static int __cdecl complete_rng(int bound){
 if(complete_count>=16)die("complete RNG capacity");Draw*d=complete_logs+complete_count++;memset(d,0,sizeof(*d));d->site=(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5;d->bound=bound;d->padding=complete_depth++;state(d->before);d->result=((int(__cdecl*)(int))va(0x90cfc0))(bound);state(d->after);complete_depth--;return d->result;
}
__attribute__((used))static uint64_t complete_factor;
__attribute__((used))static uint32_t complete_adjust;
__attribute__((used))static void*factor_resume;
__attribute__((used,noinline))static void factor_capture(const unsigned char*frame,uint32_t adjust){memcpy(&complete_factor,frame+0x1c,8);complete_adjust=(uint32_t)(int32_t)(int8_t)adjust;}
__attribute__((naked))static void factor_observer(void){__asm__ volatile("pushfl\n pushal\n leal 36(%esp),%eax\n pushl %ebx\n pushl %eax\n call _factor_capture\n addl $8,%esp\n popal\n popfl\n jmp *_factor_resume");}
static void complete_rebase(uint32_t a,uint32_t target){uint32_t v=get32(va(a));if(v==target)put32(va(a),(uint32_t)va(target));else if(v!=(uint32_t)va(target))die("complete relocation");}
int main(int argc,char**argv){
 if(argc!=3||sizeof(CompleteRow)!=2560)die("complete usage/layout");image=map_image(argv[1]);
 const uint32_t reloc[][2]={
#include "choice_relocations.inc"
 };for(unsigned j=0;j<sizeof(reloc)/sizeof(*reloc);j++)complete_rebase(reloc[j][0],reloc[j][1]);
#include "action_direction_complete_relocations.inc"
 for(unsigned j=0;j<sizeof(complete_relocations)/sizeof(*complete_relocations);j++)complete_rebase(complete_relocations[j][0],complete_relocations[j][1]);
 unsigned char*match=VirtualAlloc((void*)0x20000000,0x10000,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE),*snapshot=malloc(0x10000),*baseline=malloc(0x10000),*normalized=malloc(0x10000);if(match!=(void*)0x20000000||!snapshot||!baseline||!normalized)die("complete arena");match_pointer=match;entry=va(0x6cfc60);
 const uint32_t sites[]={0x6e9880,0x6e9909,0x6e9956,0x6e99cc,0x6e9a90,0x6e9ac2,0x6e9b5c,0x6e9c36,0x6e9c51,0x6e9c88,0x6e9ca3,0x6e9cdc,0x6e9cfa,0x6e9d60,0x6e9d81,0x6e9d98,0x6e9dd9,0x6e9e04,0x6e9e1f,0x6e9e77,0x6e9e92,0x6e9eed,0x6e9f0b,0x6e9f3e,0x6e9f71,0x6e9f8c,0x6e9fbf,0x6e9fda,0x6ea00e,0x6ea02c,0x6ea05f,0x6ea07a,0x6ea0a8,0x6ea0cd,0x6ea0fc,0x6ea117,0x6ea120,0x6ea188,0x6ea1a1,0x6ea1cd,0x6ea1e8,0x6ea214,0x6ea22f,0x6ea298,0x6ea2c3,0x6ea2de,0x6ea316,0x6ea331,0x6ea362,0x6ea379,0x6ea39c,0x716573,0x90d06e};
 for(unsigned j=0;j<sizeof(sites)/sizeof(*sites);j++)if(*(unsigned char*)va(sites[j])!=0xe8||sites[j]+5+get32(va(sites[j]+1))!=0x90cfc0)die("complete RNG fingerprint");
 unsigned char factor_original[6];memcpy(factor_original,va(0x6e9c03),6);if(memcmp(factor_original,"\x0f\xbe\x44\x24\x30\x48",6))die("factor fingerprint");
 factor_resume=VirtualAlloc(NULL,16,MEM_RESERVE|MEM_COMMIT,PAGE_EXECUTE_READWRITE);if(!factor_resume)die("factor trampoline");memcpy(factor_resume,factor_original,6);((unsigned char*)factor_resume)[6]=0xe9;put32((unsigned char*)factor_resume+7,(uint32_t)va(0x6e9c09)-(uint32_t)((unsigned char*)factor_resume+11));
 unsigned short saved,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(saved));FILE*f=fopen(argv[2],"wb");if(!f)die("complete output");uint32_t header[]={0x31434441,98304,2560};fwrite(header,4,3,f);
 for(unsigned k=0;k<98304;k++){
  unsigned v=k/3;CompleteRow row={0};row.v[0]=k;row.v[1]=(unsigned[]){24,53,64}[k%3];row.v[2]=v%17!=0;row.v[3]=v/11%2;row.v[4]=(uint32_t)(int32_t)(int8_t)v;row.v[5]=(uint32_t)(int32_t)(int16_t)(v*7);row.v[6]=v/256%128;row.v[7]=(uint32_t)(int32_t)(int8_t)(v/23);row.v[8]=(uint32_t)(int32_t)(int8_t)(v/29);row.v[9]=v/31%21;row.v[10]=(uint32_t)(int32_t)(int8_t)(v/37);row.v[11]=(uint32_t)(int32_t)(int8_t)(v/41);row.v[12]=(uint32_t)(int32_t)(int8_t)(v/43);row.v[13]=v;row.v[14]=v/47%256;row.v[15]=v/53%3;row.v[16]=v%97==0;row.v[17]=(v/59)%2;row.v[18]=0xf0001234+v*0x19731;row.v[19]=v%3==0?50999:v*53%51000;row.v[20]=v*17%32768;
  memset(match,0,0x10000);unsigned char*target=match+0x4796,*source=row.v[16]?target:match+0x6a6e,*ref=match+0xf100;uint32_t token0=(uint32_t)target,token1=(uint32_t)source;
  target[0x27]=v%2;source[0x27]=(v/2)%2;target[0x102]=v/3%9;target[0x103]=v/5%12;target[0x24]=v/7%2;target[0x14]=v/13;target[0x19]=v/17;source[0x19]=v/19;
  put32(target+0x19e,(uint32_t)match);put32(source+0x19e,(uint32_t)match);put32(target+0x69,(uint32_t)match+0xe000);put32(source+0x69,(uint32_t)match+0xe100);match[0xe05c]=match[0xe15c]=row.v[6];match[0xe05d]=match[0xe15d]=row.v[7];
  put16(target+0x31,v*149);put16(source+0x31,v*73);put32(source+0x1a2,(unsigned[]){0x42c80000,0,0x80000000,0x459c4000,0xc59c4000,0x3f800000,0x42be79e8,0xc2c80000}[v/61%8]);source[0xff]=v/67;put32(source+0x1a6,row.v[17]?token0:0);
  put32(match+0xf5b2,row.v[2]?(uint32_t)match:0);put32(match+0xf5b6,row.v[3]?(uint32_t)ref:0);put16(match+0xf5ba,v*131);put16(match+0x8ed0,row.v[5]);ref[0x24]=row.v[8];ref[0x25]=row.v[10];ref[0x27]=row.v[9];ref[0x28]=row.v[11];match[0x1ad]=row.v[12];match[0x1ae]=~row.v[12];match[0xf5c9]=row.v[13];match[0xf5ff]=row.v[14];
  for(unsigned side=0;side<2;side++){put32(match+0x8ebc+side*4,(uint32_t)match+0xf000+side*32);for(unsigned slot=0;slot<11;slot++)put16(match+0xf000+side*32+slot*2,v/71%3==0?1:(uint16_t)(v*7919));}
  put32(match+0x4792,(uint32_t)match+0xf200);put32(match+0xf214,(uint32_t)match+0xf300);put32(match+0xf300,v%300);put32(match+0xf404,v/73%2?(uint32_t)match+0xf300:0);put32(va(0xae2c74),row.v[15]?(uint32_t)match+0xf400:0);put32(va(0xae2378),200);put32(va(0xde2f84),row.v[15]%2);
  memcpy(snapshot,match,0x10000);memcpy(row.before[0],target,446);memcpy(row.before[1],source,446);uint32_t original_outputs[3]={0},baseline_rng[3],baseline_value=0;
  for(unsigned pass=0;pass<2;pass++){
   memcpy(match,snapshot,0x10000);uint32_t outputs[]={0xaabbccdd,0x11223344,0x55667788};arguments[0]=token0;arguments[1]=token1;arguments[2]=row.v[4];arguments[3]=v/79%2?108:0xffffffff;for(unsigned j=0;j<3;j++)arguments[4+j]=(uint32_t)(outputs+j);
   reset(row.v+18);complete_count=complete_depth=0;complete_factor=complete_adjust=0;
   memcpy(va(0x6e9c03),factor_original,6);if(pass){*(unsigned char*)va(0x6e9c03)=0xe9;put32(va(0x6e9c04),(uint32_t)factor_observer-(uint32_t)va(0x6e9c08));((unsigned char*)va(0x6e9c03))[5]=0x90;}memset(complete_logs,0,sizeof(complete_logs));for(unsigned j=0;j<sizeof(sites)/sizeof(*sites);j++)put32(va(sites[j]+1),(uint32_t)(pass?(void*)complete_rng:va(0x90cfc0))-(uint32_t)va(sites[j]+5));
   unsigned short cw,sw0,sw1;__asm__ volatile("fnclex; fldcw %1; fnstsw %0":"=m"(sw0):"m"(modes[k%3]));execute();__asm__ volatile("fnstcw %0; fnstsw %1":"=m"(cw),"=m"(sw1));if(!abi_ok||cw!=modes[k%3]||((sw0^sw1)&0x3800))die("complete ABI/CW/TOP");
   state(row.v+21);row.v[24]=returned;row.v[25]=outputs[0];row.v[26]=outputs[1];row.v[27]=outputs[2];row.v[28]=(uint32_t)(int32_t)*(int16_t*)(match+0xf5ba);row.v[29]=complete_count;row.v[30]=arguments[3];row.v[31]=complete_adjust;memcpy(row.v+32,&complete_factor,8);
   if(!pass){memcpy(baseline,match,0x10000);memcpy(original_outputs,outputs,12);memcpy(baseline_rng,row.v+21,12);baseline_value=returned;}else{if(memcmp(baseline,match,0x10000)||memcmp(original_outputs,outputs,12)||memcmp(baseline_rng,row.v+21,12)||baseline_value!=returned)die("complete observer changed state");}
  }
  memcpy(row.after[0],target,446);memcpy(row.after[1],source,446);memcpy(row.draws,complete_logs,sizeof(complete_logs));memcpy(normalized,match,0x10000);memcpy(normalized+0x4796,snapshot+0x4796,446);if(!row.v[16])memcpy(normalized+0x6a6e,snapshot+0x6a6e,446);memcpy(normalized+0xf5ba,snapshot+0xf5ba,2);if(memcmp(normalized,snapshot,0x10000))die("complete write footprint");
  if(fwrite(&row,sizeof(row),1,f)!=1)die("complete row");
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(f))die("complete close");return 0;
}
