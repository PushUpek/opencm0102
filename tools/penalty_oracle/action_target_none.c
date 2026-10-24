/* Actual action entry, first RNG, complete side adjustment and both exits. */
#define main unused_penalty_main
#include "main.c"
#undef main
static unsigned char *image;
static void *va(uint32_t a){return image+a-0x400000;}
static void put32(void *p,uint32_t v){memcpy(p,&v,4);}static uint32_t get32(const void *p){uint32_t v;memcpy(&v,p,4);return v;}
#pragma pack(push,1)
typedef struct {uint32_t site,depth;int32_t bound,result;uint32_t before[3],after[3];} Draw;
typedef struct {
 uint32_t id,precision,active,argument,side,field4d,mask[2],before_rng[3],after_rng[3];
 unsigned char counters_before[2],counters_after[2];
 uint32_t before[40];int8_t staff[40];uint32_t after[40],calls,continuation;
 int32_t delta;uint32_t ebx,ebp,edi;unsigned char frame[56];Draw draws[8];uint32_t draw_count;int16_t field13a,field19c;int8_t match8ea9;unsigned char pad[3];int8_t target_x,target_y,target_count;uint8_t target_gate;uint32_t target_visits;
} Row;
#pragma pack(pop)
__attribute__((used)) static void *entry,*epilogue,*side_entry,*source;
__attribute__((used)) static uint32_t argument,entry_sp,stop_sp,normal,calls,regs[4],net_delta;
__attribute__((used)) static unsigned char frame[56];
__attribute__((used)) static uint32_t target_visits;__attribute__((used)) static void*target_resume;
__attribute__((naked)) static void visit_target(void){__asm__ volatile("pushfl\n incl _target_visits\n popfl\n movl 0x48(%esp),%eax\n movl 0x44(%esp),%ecx\n jmp *_target_resume");}
static Draw draws[8];static unsigned draw_count,draw_depth;
static void state(uint32_t *v){uint32_t p=get32(va(0xde1f60));v[0]=get32(va(0xad6c30));v[1]=(p-(uint32_t)va(0xaa2454))/4;v[2]=get32(va(0xde1f5c));if(v[1]>=51000)die("RNG index");}
static void reset_rng(uint32_t *v){put32(va(0xad6c30),v[0]);put32(va(0xde1f60),(uint32_t)va(0xaa2454)+v[1]*4);put32(va(0xde1f5c),v[2]);put32(va(0xde2798),(uint32_t)va(0xad4130));}
static int __cdecl observe_rng(int bound){if(draw_count>=8)die("draw capacity");Draw*d=&draws[draw_count++];d->site=(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5;d->depth=draw_depth++;d->bound=bound;state(d->before);typedef int (__cdecl *Fn)(int);d->result=((Fn)va(0x90cfc0))(bound);state(d->after);draw_depth--;return d->result;}
__attribute__((naked)) static void observe_side(void){__asm__ volatile("pushfl\n incl _calls\n popfl\n jmp *_side_entry");}
__attribute__((naked)) static void stop_normal(void){__asm__ volatile(
 "movl $1,_normal\n movl %esp,_stop_sp\n movl %ebx,_regs\n movl %ebp,_regs+4\n movl %edi,_regs+8\n movl %esi,_regs+12\n"
 "pushal\n leal 32(%esp),%esi\n movl $_frame,%edi\n movl $56,%ecx\n rep movsb\n popal\n jmp *_epilogue");}
__attribute__((naked)) static void execute(void){__asm__ volatile(
 "pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n subl $128,%esp\n movl %esp,%edi\n movl $128,%ecx\n movb $0xa5,%al\n rep stosb\n addl $128,%esp\n"
 "movl $0xa1b2c3d4,%ebx\n movl $0x55443322,%ebp\n movl $0x77665544,%esi\n movl $0x8899aabb,%edi\n"
 "pushl _argument\n leal -4(%esp),%eax\n movl %eax,_entry_sp\n movl _source,%ecx\n call *_entry\n"
 "movl %esp,%eax\n subl _entry_sp,%eax\n movl %eax,_net_delta\n"
 "cmpl $0xa1b2c3d4,%ebx\n jne 1f\n cmpl $0x55443322,%ebp\n jne 1f\n cmpl $0x77665544,%esi\n jne 1f\n cmpl $0x8899aabb,%edi\n jne 1f\n jmp 2f\n"
 "1: movl $0xffffffff,_net_delta\n 2: popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
static void patch_call(uint32_t site,uint32_t expected,void *fn){if(*(unsigned char*)va(site)!=0xe8||site+5+get32(va(site+1))!=expected)die("call fingerprint");put32(va(site+1),(uint32_t)fn-(uint32_t)va(site+5));}
int main(int argc,char **argv){
 if(argc!=3||sizeof(Row)!=840)die("usage/layout");image=map_image(argv[1]);
 const uint32_t relocs[][2]={
#include "choice_relocations.inc"
#include "action_target_none_relocations.inc"
 {0x716495,0x9688a8}
 };for(unsigned i=0;i<sizeof(relocs)/sizeof(*relocs);i++){if(get32(va(relocs[i][0]))!=relocs[i][1])die("relocation fingerprint");put32(va(relocs[i][0]),(uint32_t)va(relocs[i][1]));}
 if(memcmp(va(0x70ed8e),"\x8b\x8e\x9e\x01\x00",5))die("prefix exit fingerprint");*(unsigned char*)va(0x70ed8e)=0xe9;put32(va(0x70ed8f),(uint32_t)stop_normal-(uint32_t)va(0x70ed93));
 target_resume=va(0x6c8942);if(memcmp(va(0x6c893a),"\x8b\x44\x24\x48\x8b\x4c\x24\x44",8))die("visit fingerprint");
 entry=va(0x70ec80);epilogue=va(0x710260);side_entry=va(0x6bb950);
 unsigned char *arena=VirtualAlloc((void*)0x20000000,65536,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE),*snapshot=malloc(65536),*baseline=malloc(65536);if(arena!=(void*)0x20000000||!snapshot||!baseline)die("arena");source=arena+0x4796;
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x33525041,12288,sizeof(Row)};fwrite(header,4,3,out);
 unsigned short old,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(old));
 const uint32_t f4d[]={0,0x80000000,0x3f7fffff,0xbf7fffff,0x461c4000,0x461c3fff,0x461c4001,0x47000000,0xc7000000,0x47800000,0xc7800000,0x4f000000,0xcf000000,0x46fffe00,0xc6ffff00};
 for(unsigned k=0;k<12288;k++){
  unsigned v=k/3,pc=k%3;Row row={0};row.id=k;row.precision=(uint32_t[]){24,53,64}[pc];row.active=v%3!=0;row.argument=(uint32_t[]){0,1,2,128,255,0x12340000,0x12340001}[(v/3)%7];row.side=(v/21)%2;row.field4d=f4d[(v/42)%15];
  memset(arena,0x5a,65536);
  for(unsigned i=0;i<40;i++){
   unsigned t=v*1664525u+i*1013904223u;uint32_t bits=v<128?(uint32_t[]){0,0x80000000,0x37800000,0xb7800000,0x3e00d1b6,0xbe00d1b6,0x4231c71c,0x4231c71d,0x459c4000,0xc59c4000}[(v+i)%10]:0x37800000+t%(0x459c4000-0x37800000+1);if(v>=128&&t&1)bits|=0x80000000;
   row.before[i]=bits;row.staff[i]=(int8_t)(v+i*17);unsigned char *p=arena+0x4796+i*446,*record=arena+0xa000+i*110;int present=v%17!=0&&(v+i)%3!=0;
   if(present)row.mask[i/20]|=1u<<(i%20);put32(p+0x69,present?(uint32_t)record:0);put32(p+0x1a2,bits);record[0x5d]=(unsigned char)row.staff[i];
  }
  put32((unsigned char*)source+0x4d,row.field4d);((unsigned char*)source)[0x27]=row.side;put32((unsigned char*)source+0x19e,(uint32_t)arena);put32(arena+0xf582,row.active?(uint32_t)source:0);
  row.field13a=v%32==0?-32768:v%32==1?32767:(int16_t)(v*1973);row.field19c=v%32==0?-32768:v%32==1?32767:(int16_t)(v*379);row.match8ea9=(int8_t)(v*17);memcpy((unsigned char*)source+0x13a,&row.field13a,2);memcpy((unsigned char*)source+0x19c,&row.field19c,2);arena[0x8ea9]=(unsigned char)row.match8ea9;
  row.target_x=(int8_t)(v%9);row.target_y=(int8_t)((v/9)%12);row.target_count=(int8_t)(v%14-2);row.target_gate=(v/126)%3;
  if(row.target_gate){row.match8ea9=-1;arena[0x8ea9]=255;put32(arena+(row.target_gate==1?0xf59e:0xf5a2),(uint32_t)source);}
  arena[0x8ea7]=(unsigned char)row.target_x;arena[0x8ea8]=(unsigned char)row.target_y;
  unsigned bucket=0x215e +(row.target_y+row.target_x*12)*90;unsigned target_side=row.side==0;
  for(unsigned j=0;j<11;j++){unsigned char*p=arena+0xc000+j*446;put32(arena+bucket+(target_side*11+j)*4,(uint32_t)p);p[0x19]=(j%2)?0:255;p[0x2b]=(j%2)?2:0;}
  arena[bucket+0x58+target_side]=(unsigned char)row.target_count;
  arena[0x8d46]=(unsigned char)v;arena[0x8d47]=(unsigned char)(v*7);memcpy(row.counters_before,arena+0x8d46,2);memcpy(snapshot,arena,65536);
  row.before_rng[0]=0x91ea30+v;row.before_rng[1]=(uint32_t[]){0,50999,50998,(v*53)%51000}[(v/7)%4];row.before_rng[2]=(v*17)%32768;
  unsigned char expected_frame[56];uint32_t expected_rng[3],expected_regs[4],expected_normal=0,expected_sp=0;
  for(unsigned pass=0;pass<2;pass++){
   target_visits=0;memcpy(va(0x6c893a),"\x8b\x44\x24\x48\x8b\x4c\x24\x44",8);if(pass){*(unsigned char*)va(0x6c893a)=0xe9;put32(va(0x6c893b),(uint32_t)visit_target-(uint32_t)va(0x6c893f));memset(va(0x6c893f),0x90,3);}
   memcpy(arena,snapshot,65536);reset_rng(row.before_rng);normal=calls=draw_count=draw_depth=0;stop_sp=0;memset(regs,0,sizeof(regs));memset(frame,0,56);memset(draws,0,sizeof(draws));argument=row.argument;
   put32(va(0x70ecb9),(uint32_t)(pass?(void*)observe_rng:va(0x90cfc0))-(uint32_t)va(0x70ecbd));
   const uint32_t extra_rng[]={0x70ed3c,0x70ed55,0x90d06e};for(unsigned j=0;j<3;j++)put32(va(extra_rng[j]+1),(uint32_t)(pass?(void*)observe_rng:va(0x90cfc0))-(uint32_t)va(extra_rng[j]+5));
   put32(va(0x70ed05),(uint32_t)(pass?(void*)observe_side:side_entry)-(uint32_t)va(0x70ed09));
   unsigned short sw0,sw1,cw;__asm__ volatile("fnclex\n fldcw %1\n fnstsw %0":"=m"(sw0):"m"(modes[pc]));execute();__asm__ volatile("fnstsw %0\n fnstcw %1":"=m"(sw1),"=m"(cw));state(row.after_rng);
   if(cw!=modes[pc]||((sw0^sw1)&0x3800)||net_delta!=8)die("prefix control/stack");
   if(normal&&regs[3]!=(uint32_t)source)die("prefix ESI");uint32_t delta=normal?stop_sp-entry_sp:8;
   if(!pass){memcpy(baseline,arena,65536);memcpy(expected_frame,frame,56);memcpy(expected_rng,row.after_rng,12);memcpy(expected_regs,regs,16);expected_normal=normal;expected_sp=delta;}
   else if(memcmp(baseline,arena,65536)||memcmp(expected_frame,frame,56)||memcmp(expected_rng,row.after_rng,12)||memcmp(expected_regs,regs,16)||expected_normal!=normal||expected_sp!=delta||draw_count<(normal?3u:1u))die("prefix observer changed result");
   // Check the net arena write footprint, then restore comparison buffer.
   unsigned char *check=malloc(65536);if(!check)die("check");memcpy(check,arena,65536);for(unsigned i=0;i<40;i++)put32(check+0x4796+i*446+0x1a2,row.before[i]);memcpy(check+0x8d46,row.counters_before,2);if(memcmp(check,snapshot,65536))die("unexpected prefix write");free(check);
   row.continuation=normal;row.delta=delta;row.ebx=regs[0];row.ebp=regs[1];row.edi=regs[2];memcpy(row.frame,frame,56);
  }
  row.target_visits=target_visits;row.calls=calls;memcpy(row.draws,draws,sizeof(draws));row.draw_count=draw_count;memcpy(row.counters_after,arena+0x8d46,2);for(unsigned i=0;i<40;i++)row.after[i]=get32(arena+0x4796+i*446+0x1a2);fwrite(&row,sizeof(row),1,out);
 }
 __asm__ volatile("fldcw %0"::"m"(old));if(ferror(out)||fclose(out))die("close");return 0;
}
