/* Original complete 006D0980 with reached negative code; never game entrypoint. */
#define main unused_penalty_main
#include "main.c"
#undef main
static unsigned char *image;
static void *va(uint32_t a){return image+a-0x400000;}
static uint32_t get32(const void *p){uint32_t v;memcpy(&v,p,4);return v;}
static int16_t get16(const void *p){int16_t v;memcpy(&v,p,2);return v;}
static void put32(void *p,uint32_t v){memcpy(p,&v,4);}
static void put16(void *p,uint16_t v){memcpy(p,&v,2);}
#pragma pack(push,1)
typedef struct {uint32_t site,depth;int32_t bound,result;uint32_t before[3],after[3];} Draw;
typedef struct {
 uint32_t id,precision,code,severity,source_token,other_token;
 int32_t info2d,counter_before,counter_after;
 uint32_t flag_before,flag_after;
 int32_t other_before,other_after;
 uint32_t rng_before[3],rng_after[3],entered,setters,draw_count;
 unsigned char before[446],after[446];Draw draws[4];
} Row;
#pragma pack(pop)
static Draw draws[4];static uint32_t draw_count;
static void state(uint32_t *v){v[0]=get32(va(0xad6c30));v[1]=(get32(va(0xde1f60))-(uint32_t)va(0xaa2454))/4;v[2]=get32(va(0xde1f5c));if(v[1]>=51000)die("RNG index");}
static void reset_rng(const uint32_t *v){put32(va(0xad6c30),v[0]);put32(va(0xde1f60),(uint32_t)va(0xaa2454)+4*v[1]);put32(va(0xde1f5c),v[2]);put32(va(0xde2798),(uint32_t)va(0xad4130));}
static int __cdecl observe_rng(int bound){
 if(draw_count>=4)die("too many RNG calls");Draw *d=draws+draw_count++;
 d->site=(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5;d->bound=bound;state(d->before);
 d->result=((int (__cdecl*)(int))va(0x90cfc0))(bound);state(d->after);return d->result;
}
__attribute__((used)) static void *entry,*match,*source,*other,*admit_back,*setter_entry;
__attribute__((used)) static uint32_t code,severity,entered,setters,saved_sp,abi_ok;
__attribute__((naked)) static void observe_admit(void){__asm__ volatile("incl _entered\n movl 0x1c(%esp),%eax\n testl %eax,%eax\n jmp *_admit_back");}
__attribute__((naked)) static void observe_setter(void){__asm__ volatile("pushfl\n incl _setters\n popfl\n jmp *_setter_entry");}
__attribute__((naked)) static void execute(void){__asm__ volatile(
 "pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n"
 "movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n"
 "pushl _other\n pushl _source\n pushl _severity\n pushl _code\n movl _match,%ecx\n call *_entry\n"
 "movl $0,_abi_ok\n cmpl _saved_sp,%esp\n jne 1f\n cmpl $0x12345678,%ebp\n jne 1f\n"
 "cmpl $0x23456789,%ebx\n jne 1f\n cmpl $0x3456789a,%esi\n jne 1f\n cmpl $0x456789ab,%edi\n jne 1f\n movl $1,_abi_ok\n"
 "1: popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
static void patch_call(uint32_t site,uint32_t target,void *fn){if(*(unsigned char*)va(site)!=0xe8)die("CALL opcode");put32(va(site+1),(uint32_t)fn-(uint32_t)va(site+5));(void)target;}
static void registration_trap(void){die("unsupported positive-code registration reached");}
#ifndef ACTION_EVENT_NO_MAIN
int main(int argc,char **argv){
 if(argc!=3||sizeof(Row)!=1140)die("usage/layout");image=map_image(argv[1]);
 const uint32_t relocs[][2]={
#include "choice_relocations.inc"
#include "action_event_relocations.inc"
 };for(unsigned i=0;i<sizeof(relocs)/sizeof(*relocs);i++){if(get32(va(relocs[i][0]))!=relocs[i][1])die("relocation fingerprint");put32(va(relocs[i][0]),(uint32_t)va(relocs[i][1]));}
 const uint32_t rng_sites[]={0x6d099d,0x6d09ae,0x6d0a41,0x6d0a6c},setter_sites[]={0x6d0ada,0x6d0ae5};
 for(unsigned i=0;i<4;i++)if(rng_sites[i]+5+(int32_t)get32(va(rng_sites[i]+1))!=0x90cfc0)die("RNG target fingerprint");
 for(unsigned i=0;i<2;i++)if(setter_sites[i]+5+(int32_t)get32(va(setter_sites[i]+1))!=0x7160e0)die("setter target fingerprint");
 patch_call(0x6d09ed,0x62be00,registration_trap);
 unsigned char admit_bytes[6];memcpy(admit_bytes,va(0x6d09f2),6);admit_back=va(0x6d09f8);setter_entry=va(0x7160e0);entry=va(0x6d0980);
 unsigned char *arena=VirtualAlloc((void*)0x20000000,65536,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE),*snapshot=malloc(65536),*baseline=malloc(65536),*check=malloc(65536);
 if(arena!=(void*)0x20000000||!snapshot||!baseline||!check)die("arena");match=arena;source=arena+0x4796;
 const uint32_t fields[]={0,0x80000000,0x37800000,0xb7800000,0x459c3fff,0x459c4000,0x459c4001,0x461c3fff,0x461c4000,0x461c4001,0x47000000,0xc7000000,0x45dddfff,0x45dde000,0x45dde001,0x3f800000,0x3f7fffff,0x3f800001,0xbf800000,0x43fa0000,0x43f9ffff,0x43fa0001,0x45fa0000,0x45fa0001,0x461c3c00,0x45dac000,0x3dcccccd,0xbdcccccd,0x44800000,0x46000000,0x46400000,0x45c00000};
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x31564541,24576,1140};fwrite(header,4,3,out);
 unsigned short saved,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(saved));
 for(uint32_t k=0;k<24576;k++){
  uint32_t v=k/768,sv=k/3%256,mode=v/8;int count=(int16_t[]){-32768,0,3,4,5,6,7,32767}[v%8];Row row;memset(&row,0,sizeof(row));
  row.id=k;row.precision=(uint32_t[]){24,53,64}[k%3];row.code=0x12340000|((v%3)==0?255:(v%3)==1?128:254);if(v%8==7)row.code=0xabcd0000;
  row.severity=0xcafe0000|sv;row.source_token=(uint32_t)source;row.other_token=v%3==0?0:v%3==1?(uint32_t)source:(uint32_t)(arena+0x6000);row.info2d=(int8_t)(k/11+v*17);
  row.counter_before=count;row.flag_before=(uint32_t[]){0,1,255}[v/3%3];row.rng_before[0]=0x8ab91234+k/3;
  row.rng_before[1]=(uint32_t[]){0,50999,50998,(k*53)%51000}[v%4];row.rng_before[2]=(k*17)%32768;
  if(count>3&&(mode==1||mode==2)){
   uint32_t idx=(k*13)%50000;
   if(mode==1){row.rng_before[1]=idx;row.rng_before[2]=(count-(get32(va(0xaa2454+4*(idx+1)))%(uint32_t)count))%count;}
   else{
    for(;;idx++){uint32_t bias=(500-get32(va(0xaa2454+4*(idx+2)))%500)%500;if((bias+get32(va(0xaa2454+4*(idx+1))))%count){row.rng_before[1]=idx;row.rng_before[2]=bias;break;}if(idx>=50996)die("forcing second guard search");}
   }
  }
  memset(arena,0x5a,65536);other=(void*)row.other_token;unsigned char *s=source;
  s[0x1c]=(unsigned char)(k/3%3?1:0);s[0x1d]=(unsigned char)k;s[0x2b]=0x79;
  uint32_t f=fields[(sv+v*7)%32];if(v%8==7)f=0x7fc12345;put32(s+0x4d,f);
  uint32_t d5=fields[(sv*7+v)%32];if((int8_t)sv>50)d5=0x7fc98765;put32(s+0xd5,d5);put32(s+0x59,0xffc56789);put32(s+0x55,0x11223344);
  put16(s+0x31,(uint16_t)(int16_t[]){-32768,-32760,0,9,32767}[v%5]);
  put32(s+0x6d,(f&0x7fffffff)<0x459c4000?0:(uint32_t)(arena+0x7000));arena[0x702d]=(unsigned char)row.info2d;
  if(other&&other!=source)put16((unsigned char*)other+0x31,(uint16_t)(k*37));
  row.other_before=other?get16((unsigned char*)other+0x31):0;put16(arena+0xf639,(uint16_t)count);arena[0x8eb5]=(unsigned char)row.flag_before;
  memcpy(row.before,source,446);memcpy(snapshot,arena,65536);uint32_t baseline_rng[3];
  for(int pass=0;pass<2;pass++){
   memcpy(arena,snapshot,65536);reset_rng(row.rng_before);code=row.code;severity=row.severity;entered=setters=draw_count=0;memset(draws,0,sizeof(draws));
   memcpy(va(0x6d09f2),admit_bytes,6);if(pass){*(unsigned char*)va(0x6d09f2)=0xe9;put32(va(0x6d09f3),(uint32_t)observe_admit-(uint32_t)va(0x6d09f7));}
   for(unsigned i=0;i<4;i++)patch_call(rng_sites[i],0x90cfc0,pass?(void*)observe_rng:va(0x90cfc0));
   for(unsigned i=0;i<2;i++)patch_call(setter_sites[i],0x7160e0,pass?(void*)observe_setter:va(0x7160e0));
   unsigned short sw0,sw1,cw;__asm__ volatile("fnclex; fldcw %1; fnstsw %0":"=m"(sw0):"m"(modes[k%3]));execute();__asm__ volatile("fnstsw %0; fnstcw %1":"=m"(sw1),"=m"(cw));
   if(!abi_ok||cw!=modes[k%3]||((sw0^sw1)&0x3800))die("ABI/CW/TOP");state(row.rng_after);
   if(!pass){memcpy(baseline,arena,65536);memcpy(baseline_rng,row.rng_after,12);}
   else if(memcmp(baseline,arena,65536)||memcmp(baseline_rng,row.rng_after,12))die("observer changed result");
   memcpy(check,arena,65536);const unsigned ranges[][2]={{0x1c,2},{0x2b,1},{0x31,2},{0x4d,4},{0x55,8},{0xd5,4}};
   for(unsigned i=0;i<sizeof(ranges)/sizeof(*ranges);i++)memcpy(check+0x4796+ranges[i][0],snapshot+0x4796+ranges[i][0],ranges[i][1]);
   if(other&&other!=source)memcpy(check+((unsigned char*)other-arena)+0x31,snapshot+((unsigned char*)other-arena)+0x31,2);
   memcpy(check+0xf639,snapshot+0xf639,2);check[0x8eb5]=snapshot[0x8eb5];if(memcmp(check,snapshot,65536))die("unexpected arena write");
  }
  memcpy(row.after,source,446);row.counter_after=get16(arena+0xf639);row.flag_after=arena[0x8eb5];row.other_after=other?get16((unsigned char*)other+0x31):0;row.entered=entered;row.setters=setters;row.draw_count=draw_count;memcpy(row.draws,draws,sizeof(draws));
  if(fwrite(&row,sizeof(row),1,out)!=1)die("write");
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(out))die("close");return 0;
}

#endif
