/* Full original candidate choice in a rebased private PE mapping.
 * Baseline calls run before observation hooks are installed. */
#define main unused_penalty_main
#include "main.c"
#undef main
static unsigned char *image;
static void *va(uint32_t address){return image+address-0x400000;}
#pragma pack(push,1)
typedef struct {uint32_t site,depth,candidate;int32_t bound,result;uint32_t before[3],after[3];} Draw;
typedef struct {uint32_t site,candidate;unsigned char raw[10];uint32_t low,high;} Numeric;
typedef struct {uint32_t candidate,outputs;int32_t old_score,new_score;} Proposal;
typedef struct {uint32_t site,candidate,club;int32_t selector,mode;uint32_t result,parent_calls,available05_calls,available06_calls;} External;
typedef struct {uint32_t candidate,distance,tactic;int32_t bound,quality;} Initial;
#pragma pack(pop)
static Initial initial_events[40];static unsigned initial_count;void *initial_trampoline;
static External external_events[256];static unsigned external_count;volatile uint32_t parent_calls,available05_calls,available06_calls;void *parent_trampoline,*available05_trampoline,*available06_trampoline;
static Proposal proposals[64];static unsigned proposal_count;void *proposal_trampoline;
static Draw draws[65536];static Numeric numerics[65536];static unsigned draw_count,numeric_count,depth;static unsigned char *arena;void *candidate_pointer,*candidate_trampoline;
static void put32(void *p,uint32_t v){memcpy(p,&v,4);}static uint32_t get32(const void *p){uint32_t v;memcpy(&v,p,4);return v;}
static void put16(void *p,uint16_t v){memcpy(p,&v,2);}static void putfloat(void *p,float v){memcpy(p,&v,4);}
static uint32_t candidate(void){if(!candidate_pointer)return UINT32_MAX;uintptr_t d=(uintptr_t)candidate_pointer-(uintptr_t)(arena+0x4796);if(d%446||d/446>=40)die("candidate identity");return d/446;}
static void state(uint32_t *v){uint32_t cursor=get32(va(0xde1f60));v[0]=get32(va(0xad6c30));v[1]=(cursor-(uint32_t)va(0xaa2454))/4;v[2]=get32(va(0xde1f5c));if(cursor<(uint32_t)va(0xaa2454)||v[1]>=51000||(cursor-(uint32_t)va(0xaa2454))%4)die("RNG cursor");}
static void reset_rng(const uint32_t *v){put32(va(0xad6c30),v[0]);put32(va(0xde1f60),(uint32_t)va(0xaa2454)+v[1]*4);put32(va(0xde1f5c),v[2]);put32(va(0xde2798),(uint32_t)va(0xad4130));}
static int __cdecl observe_rng(int bound){if(draw_count>=65536||depth>=64)die("RNG trace capacity");Draw *d=draws+draw_count++;d->site=(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5;d->depth=depth++;d->candidate=candidate();d->bound=bound;state(d->before);typedef int (__cdecl *Fn)(int);d->result=((Fn)va(0x90cfc0))(bound);state(d->after);depth--;return d->result;}
static uint64_t __cdecl observe_numeric(void){if(numeric_count>=65536)die("numeric trace capacity");Numeric *n=numerics+numeric_count++;n->site=(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5;n->candidate=candidate();__asm__ volatile("fstpt %0\n fldt %0":"=m"(n->raw));typedef uint64_t (__cdecl *Fn)(void);uint64_t result=((Fn)va(0x945640))();n->low=result;n->high=result>>32;return result;}
__attribute__((naked)) static void observe_candidate(void){__asm__ volatile("movl 40(%esp),%ecx\n movl %ecx,_candidate_pointer\n jmp *_candidate_trampoline");}
__attribute__((used,noinline)) static void capture_proposal(int old_score,int new_score,unsigned action,unsigned char *frame){if(proposal_count>=64)die("proposal capacity");Proposal *p=proposals+proposal_count++;p->candidate=candidate();p->outputs=(action&255)|((unsigned)frame[0x13]<<8)|((unsigned)frame[0x40]<<16)|((unsigned)frame[0x2c]<<24);p->old_score=old_score;p->new_score=new_score;}
__attribute__((naked)) static void observe_proposal(void){__asm__ volatile("pushfl\n pushal\n leal 36(%esp),%ebx\n pushl %ebx\n pushl %edx\n pushl %ecx\n pushl (%eax)\n call _capture_proposal\n addl $16,%esp\n popal\n popfl\n jmp *_proposal_trampoline");}
static void *__attribute__((thiscall)) observe_external(void *object,void *club,int selector,int mode){
 if(external_count>=256)die("external trace capacity");External *e=external_events+external_count++;e->site=(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5;e->candidate=candidate();uintptr_t delta=(uintptr_t)club-(uintptr_t)(arena+0x16000);if(delta%581||delta/581>=2)die("club identity");e->club=delta/581;e->selector=selector;e->mode=mode;uint32_t a=parent_calls,b=available05_calls,c=available06_calls;
 typedef void *(__attribute__((thiscall)) *Fn)(void *,void *,int,int);void *result=((Fn)va(0x897dc0))(object,club,selector,mode);e->result=0;if(result){uintptr_t d=(uintptr_t)result-(uintptr_t)(arena+0x14000);if(d%110||d/110>=40)die("external record identity");e->result=d/110+1;}e->parent_calls=parent_calls-a;e->available05_calls=available05_calls-b;e->available06_calls=available06_calls-c;return result;
}
__attribute__((naked)) static void observe_parent(void){__asm__ volatile("pushfl\n incl _parent_calls\n popfl\n jmp *_parent_trampoline");}
__attribute__((naked)) static void observe_available05(void){__asm__ volatile("pushfl\n incl _available05_calls\n popfl\n jmp *_available05_trampoline");}
__attribute__((naked)) static void observe_available06(void){__asm__ volatile("pushfl\n incl _available06_calls\n popfl\n jmp *_available06_trampoline");}
__attribute__((used,noinline)) static void capture_initial(unsigned char *frame){if(initial_count>=40)die("initial checkpoint capacity");Initial *e=initial_events+initial_count++;e->candidate=candidate();e->distance=get32(frame+0x20);e->tactic=get32(frame+0x54)&65535;e->bound=(int32_t)get32(frame+0x34);e->quality=(int32_t)get32(frame+0x1c);}
__attribute__((naked)) static void observe_initial(void){__asm__ volatile("pushfl\n pushal\n leal 36(%esp),%eax\n pushl %eax\n call _capture_initial\n addl $4,%esp\n popal\n popfl\n jmp *_initial_trampoline");}
typedef struct {unsigned char *site;unsigned length;unsigned char before[16],after[16];} Patch;
static Patch patches[64];static unsigned patch_count;
static void call_hook(uint32_t site,uint32_t target,void *observer){Patch *p=patches+patch_count++;if(patch_count>64)die("patch capacity");p->site=va(site);p->length=5;memcpy(p->before,p->site,5);if(p->before[0]!=0xe8||get32(p->before+1)+site+5!=target)die("call fingerprint");memcpy(p->after,p->before,5);put32(p->after+1,(uint32_t)observer-(uint32_t)p->site-5);}
static void hooks(int enabled){for(unsigned i=0;i<patch_count;i++)memcpy(patches[i].site,enabled?patches[i].after:patches[i].before,patches[i].length);FlushInstructionCache(GetCurrentProcess(),va(0x400000),0x600000);}
static void *entry_hook(uint32_t address,const unsigned char *expected,unsigned length,void *observer){
 Patch *p=patches+patch_count++;p->site=va(address);p->length=length;if(length>16||memcmp(p->site,expected,length))die("external entry fingerprint");memcpy(p->before,p->site,length);unsigned char *t=VirtualAlloc(NULL,32,MEM_RESERVE|MEM_COMMIT,PAGE_EXECUTE_READWRITE);if(!t)die("entry trampoline");memcpy(t,p->before,length);t[length]=0xe9;put32(t+length+1,(uint32_t)va(address+length)-(uint32_t)(t+length+5));memset(p->after,0x90,length);p->after[0]=0xe9;put32(p->after+1,(uint32_t)observer-(uint32_t)(p->site+5));return t;
}
static void setup_hooks(void){
 Patch *z=patches+patch_count++;z->site=va(0x6c6ef0);z->length=7;memcpy(z->before,z->site,7);if(memcmp(z->before,"\x8b\xcd\xe8",3)||get32(z->before+3)+0x6c6ef7!=0x70dfa0)die("initial fingerprint");unsigned char *v=VirtualAlloc(NULL,32,MEM_RESERVE|MEM_COMMIT,PAGE_EXECUTE_READWRITE);if(!v)die("initial trampoline");memcpy(v,z->before,3);put32(v+3,(uint32_t)va(0x70dfa0)-(uint32_t)(v+7));v[7]=0xe9;put32(v+8,(uint32_t)va(0x6c6ef7)-(uint32_t)(v+12));initial_trampoline=v;memset(z->after,0x90,7);z->after[0]=0xe9;put32(z->after+1,(uint32_t)observe_initial-(uint32_t)va(0x6c6ef5));

 call_hook(0x6c7032,0x897dc0,observe_external);call_hook(0x6c707e,0x897dc0,observe_external);call_hook(0x6c70bd,0x897dc0,observe_external);
 const unsigned char p10[]={0x8b,0x44,0x24,4,0x81,0xec,0,2,0,0},p6[]={0x81,0xec,0,2,0,0};parent_trampoline=entry_hook(0x53b3d0,p10,10,observe_parent);available05_trampoline=entry_hook(0x5fd480,p10,10,observe_available05);available06_trampoline=entry_hook(0x5fd6b0,p6,6,observe_available06);
 const uint32_t rng[]={0x6c6ac1,0x6c6ae3,0x6c7293,0x6c7474,0x6c74b8,0x6c770c,0x6c7909,0x6c825d,0x6c82c2,0x6bceec,0x6bcef5,0x6fa116,0x90d06e};for(unsigned i=0;i<sizeof(rng)/4;i++)call_hook(rng[i],0x90cfc0,observe_rng);
 const uint32_t numeric[]={
#include "choice_numeric_sites.inc"
 };for(unsigned i=0;i<sizeof(numeric)/4;i++)call_hook(numeric[i],0x945640,observe_numeric);
 Patch *p=patches+patch_count++;p->site=va(0x6c6c7e);p->length=7;memcpy(p->before,p->site,7);if(memcmp(p->before,"\x8b\x4c\x24\x28\x8a\x41\x19",7))die("candidate fingerprint");unsigned char *t=VirtualAlloc(NULL,32,MEM_RESERVE|MEM_COMMIT,PAGE_EXECUTE_READWRITE);if(!t)die("trampoline");memcpy(t,p->before,7);t[7]=0xe9;put32(t+8,(uint32_t)va(0x6c6c85)-(uint32_t)(t+12));candidate_trampoline=t;memset(p->after,0x90,7);p->after[0]=0xe9;put32(p->after+1,(uint32_t)observe_candidate-(uint32_t)va(0x6c6c83));
 Patch *q=patches+patch_count++;q->site=va(0x6c86f0);q->length=6;memcpy(q->before,q->site,6);if(memcmp(q->before,"\x3b\x08\x7e\x3a\x89\x08",6))die("proposal fingerprint");unsigned char *u=VirtualAlloc(NULL,32,MEM_RESERVE|MEM_COMMIT,PAGE_EXECUTE_READWRITE);if(!u)die("proposal trampoline");memcpy(u,q->before,2);u[2]=0x0f;u[3]=0x8e;put32(u+4,(uint32_t)va(0x6c872e)-(uint32_t)(u+8));memcpy(u+8,q->before+4,2);u[10]=0xe9;put32(u+11,(uint32_t)va(0x6c86f6)-(uint32_t)(u+15));proposal_trampoline=u;memset(q->after,0x90,6);q->after[0]=0xe9;put32(q->after+1,(uint32_t)observe_proposal-(uint32_t)va(0x6c86f5));

}
static LONG WINAPI fault(EXCEPTION_POINTERS *p){fprintf(stderr,"oracle exception %08lx at %p\n",p->ExceptionRecord->ExceptionCode,p->ExceptionRecord->ExceptionAddress);ExitProcess(9);return EXCEPTION_EXECUTE_HANDLER;}
static void fixture(unsigned k){
 memset(arena,0,1048576);unsigned char *meta=arena+0x10000,*manager=arena+0x10200,*entries=arena+0x10900,*records=arena+0x14000,*clubs=arena+0x16000,*tactics=arena+0x16800;unsigned side=k>=162?(k-162)%2:(k/9)%2;
 put32(arena+0x4792,(uint32_t)meta);put32(arena+0xf582,(uint32_t)(arena+0x4796+side*20*446));arena[0x8eae]=side;arena[0x8eaf]=3;arena[0x8eb0]=8;arena[0x8eb2]=0xa5;arena[0x8ea9]=(k/18)%5;
 put32(va(0xde1d08),(uint32_t)manager);put32(manager+0x601,(uint32_t)entries);put32(va(0xae23bc),(uint32_t)records);put32(va(0xae235c),64);put32(va(0xae2350),8);put32(va(0xae2364),2026);
 for(unsigned i=0;i<96;i++){put32(entries+i*145+0x56,i%40);put32(entries+i*145+0x5a,(i+1)%40);}
 for(unsigned i=0;i<2;i++){put32(clubs+i*581,i);put32(meta+0x1c+i*4,(uint32_t)(clubs+i*581));meta[0x40+i]=(k+i)%2;put32(arena+0x8ebc+i*4,(uint32_t)(tactics+i*22));put32(arena+0x9032+i*208+0x23,(uint32_t)(arena+0x4796+i*20*446));put32(arena+0x9766+i*0x18e3,((k%4)*2)|0x400);}
 for(unsigned i=0;i<40;i++){
  unsigned char *p=arena+0x4796+i*446,*r=records+i*110;unsigned active=(i/20==side)?(i%20<((k/9)%4==0?1:(k/9)%4==1?2:(k/9)%4==2?6:20)):1;
  p[0x19]=active?i%11:255;p[0x27]=i/20;p[0x102]=(i*3+k)%9;p[0x103]=(i*5+k/3)%12;p[0x2b]=(i+k)%4;p[0x2c]=(i+k)%3;p[0x2d]=2+i%3;
  put16(p+0x29,900+i*13);put16(p+0x35,500+i*11);put16(p+0x19a,(i*23+k*7)%360);put32(p+0x19e,(uint32_t)arena);put32(p+0x69,(uint32_t)r);put32(p+0x6d,(uint32_t)(arena+0x17000+i*64));arena[0x17000+i*64+0x30]=10+i%11;arena[0x17000+i*64+0x3b]=5+i%16;r[0x5b]=k%4;
  for(unsigned j=0x104;j<=0x10b;j++)p[j]=1+(i+j+k)%15;p[0x107]=k%3?1:0;
  const unsigned floats[]={0x4d,0x8d,0x99,0x9d,0xad,0xc1,0xd9,0xe1,0xe5,0xe9,0xf1};for(unsigned j=0;j<sizeof(floats)/sizeof(*floats);j++)putfloat(p+floats[j],(float)(1+(i+j+k)%20));
  put16(tactics+(i/20)*22+(i%11)*2,(k+i)%7==0?1:0);uint64_t flags=(uint64_t[]){0,1,4,8,0x10,0x80,0x100,0x100000000ULL,0x400000000ULL}[(i+k)%9];memcpy(arena+0xaa6d+(i/20)*0x18e3+(i%11)*8,&flags,8);
 }
 // Ensure the subject is active and its half predicate permits the main scan.
 unsigned char *subject=arena+0x4796+side*20*446;subject[0x19]=0;put16(subject+0x29,k%2?((uint16_t)-32768):1000);subject[0x102]=4;subject[0x103]=side?7:4;
 for(unsigned s=0;s<2;s++)for(unsigned c=0;c<108;c++){unsigned char *cell=arena+0x215e + c*90;unsigned count=k%3==0?0:k%3==1?1:3;cell[0x58+s]=count;for(unsigned n=0;n<11;n++)put32(cell+s*44+n*4,(uint32_t)(arena+0x4796+(s*20+(c+n)%20)*446));}
 for(int i=-203;i<=203;i++)put16(va(0xb67c30+i*2),((i+406)*17)%360);
 if(k==0){subject[0x103]=10;put16(subject+0x19a,((1+406)*17)%360);put16(tactics,1);for(unsigned i=20;i<40;i++)arena[0x4796+i*446+0x19]=255;}
 if(k>=54){
  unsigned group=(k-54)/36;subject[0x102]=side?8:0;subject[0x103]=group==0?(side?2:9):(side?7:4);put16(tactics+side*22,0);
  uint64_t subject_flags=0x400000000ULL;memcpy(arena+0xaa6d+side*0x18e3,&subject_flags,8);
  for(unsigned i=0;i<20;i++){
   unsigned char *p=arena+0x4796+(side*20+i)*446,*op=arena+0x4796+((1-side)*20+i)*446;
   if(i){p[0x19]=i%11;p[0x102]=i%2?3:5;p[0x103]=group==1?(side?10:1):(side?1:10);p[0x104]=group==2?127:0;p[0x105]=group==2?127:1;p[0x107]=group==2?0:1;put16(tactics+side*22+(i%11)*2,(group==0&&i%3==0)?1:0);}
   op[0x102]=side?0:8;op[0x103]=side?8:3;op[0x19]=i%11;
  }
  if(group==2)subject[0x10b]=127;
 }
 if(k>=162&&k<164){
  subject[0x102]=0;subject[0x103]=side?2:9;subject[0x106]=0;subject[0x10b]=1;subject[0x2c]=0;put16(subject+0x19a,(((side?-1:1)+406)*17)%360);put16(subject+0x29,(uint16_t)-32768);put16(tactics+side*22,0);records[side*20*110+0x5b]=255;put32(arena+0x9766+(1-side)*0x18e3,0);
  unsigned char prototype[446];memcpy(prototype,arena+0x4796+(side*20+1)*446,446);prototype[0x19]=1;prototype[0x27]=side;prototype[0x102]=4;prototype[0x103]=side?1:10;prototype[0x104]=255;prototype[0x105]=1;prototype[0x107]=127;prototype[0x2b]=0;put32(prototype+0x69,(uint32_t)(records+10*110));put16(tactics+side*22+2,0);uint64_t zero=0;memcpy(arena+0xaa6d+side*0x18e3+8,&zero,8);
  for(unsigned i=1;i<20;i++)memcpy(arena+0x4796+(side*20+i)*446,prototype,446);
  for(unsigned c=0;c<108;c++){arena[0x215e + c*90+0x58]=0;arena[0x215e + c*90+0x59]=0;}
 }
 if(k>=164){
  unsigned variant=(k-164)%8,chain=(k-164)/8;meta[0x40]=(k/2+chain)%2;meta[0x41]=1-meta[0x40];unsigned char *generated=arena+0x20000,*calendar=arena+0x30000,*competition=arena+0x18100,*owner=arena+0x18200,*score=arena+0x18300,*parents=arena+0x18400;
  put32(va(0xae23b4),(uint32_t)generated);put32(va(0xae23a8),1);put32(va(0xb63c98),(uint32_t)(arena+0x18000));put32(arena+0x18000,(uint32_t)calendar);put32(arena+0x18004,17);
  put32(competition,2010);put32(competition+0x30,2009);put32(competition+0x24,variant>=3?(uint32_t)owner:0);put32(owner+0x53,(uint32_t)score);put32(score+0x88,(variant&2)?400:399);
  for(unsigned i=0;i<4;i++)put32(parents+i*4,i+1);
  for(unsigned i=0;i<17;i++){calendar[i*0xa6ef+0x9a05]=(unsigned char[]){0,1,128,255}[variant%4];calendar[i*0xa6ef+0x9a06]=(unsigned char[]){0,1,128,255}[(variant+1)%4];}
  for(unsigned i=0;i<96;i++)put32(generated+i*581,0);
  for(unsigned i=0;i<chain;i++){
   unsigned char *node=generated+(49+i)*581;put32(node,i+1<chain?56+i:(variant&1?48:0));put32(node+0x53,(uint32_t)(parents+(i+1)*4));put32(node+0xcf,i+1<chain?0:(uint32_t)competition);
  }
  for(unsigned i=0;i<2;i++){unsigned char *root=clubs+i*581;put32(root,chain?56+i:(variant&1?48:0));put32(root+0x53,(uint32_t)parents);put32(root+0xcf,chain?(variant==0?(uint32_t)competition:variant==6?(uint32_t)(competition+0x30):0):(uint32_t)competition);}
 }
 put16(arena+0x8ed8,(k*19)%360);put32(va(0xb67a34),0x12345678);
}
int main(int argc,char **argv){
 SetErrorMode(SEM_FAILCRITICALERRORS|SEM_NOGPFAULTERRORBOX);SetUnhandledExceptionFilter(fault);
 if(argc!=3||sizeof(Draw)!=44||sizeof(Numeric)!=26||sizeof(External)!=36)die("usage/layout");image=map_image(argv[1]);arena=VirtualAlloc((void*)0x20000000,1048576,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE);if(arena!=(void*)0x20000000)die("fixed fixture arena");const uint32_t relocs[][2]={
#include "choice_relocations.inc"
 };for(unsigned i=0;i<sizeof(relocs)/sizeof(*relocs);i++){void *p=va(relocs[i][0]);if(get32(p)!=relocs[i][1])die("absolute operand fingerprint");put32(p,(uint32_t)va(relocs[i][1]));}setup_hooks();
 typedef void *(__attribute__((thiscall)) *Fn)(void *,int,int,void *,void *,void *,void *,void *,int);Fn fn=(Fn)va(0x6c6a30);FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x34484343,588,1048576,44,26,16,36,20};fwrite(header,4,8,out);unsigned short old,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(old));
 unsigned char *input=malloc(1048576),*after=malloc(1048576);if(!input||!after)die("snapshots");
 for(unsigned k=0;k<588;k++){
  unsigned pc=k%3,arena_size=k/3>=164?1048576:131072;fixture(k/3);memcpy(input,arena,arena_size);uint32_t before[]={0x713e90+k/3,((k/3)%2)?50999:(k/3)*53,17};unsigned fixture_id=k/3,side=fixture_id>=162?(fixture_id-162)%2:(fixture_id/9)%2;int source_y=fixture_id>=90&&fixture_id<126?(side?10:1):(side?2:9);int selector=(int[]){-1,54,55,11,30,60,61,0,52}[(k/3)%9];if(fixture_id>=162)selector=54;uint32_t baseline_rng[3],result[2],score[2],output[2];
  for(unsigned pass=0;pass<2;pass++){
   memcpy(arena,input,arena_size);reset_rng(before);candidate_pointer=NULL;draw_count=numeric_count=depth=proposal_count=external_count=initial_count=0;parent_calls=available05_calls=available06_calls=0;memset(draws,0,sizeof(draws));memset(numerics,0,sizeof(numerics));hooks(pass);output[pass]=0x7f80a5ff;score[pass]=0x12345678;unsigned short sw_before,sw_after,cw;__asm__ volatile("fnclex\n fldcw %0"::"m"(modes[pc]));__asm__ volatile("fnstsw %0":"=m"(sw_before));
   unsigned char *o=(void*)(output+pass);void *selected=fn(arena,4,source_y,o,o+1,o+2,o+3,score+pass,selector);result[pass]=selected?(uint32_t)((unsigned char*)selected-(arena+0x4796))/446+1:0;
   __asm__ volatile("fnstsw %0\n fnstcw %1":"=m"(sw_after),"=m"(cw));if(cw!=modes[pc]||((sw_before^sw_after)&0x3800)||get32(va(0xb67a34))!=0x12345678)die("control/diagnostics");
   if(!pass){memcpy(after,arena,arena_size);state(baseline_rng);}else{uint32_t now[3];state(now);if(memcmp(after,arena,arena_size)||memcmp(now,baseline_rng,12)||score[0]!=score[1]||output[0]!=output[1]||result[0]!=result[1])die("observer changed result");}
  }
  hooks(0);uint32_t row[]={k,(uint32_t[]){24,53,64}[pc],4,source_y,(uint32_t)selector,0x7f80a5ff,0x12345678,before[0],before[1],before[2],baseline_rng[0],baseline_rng[1],baseline_rng[2],result[1],output[1],score[1],input[0x8eb2],arena[0x8eb2],draw_count,numeric_count,arena_size,proposal_count,external_count,initial_count};
  unsigned char flag=input[0x8eb2];input[0x8eb2]=0;if(memcmp(input,arena,arena_size))die("unexpected fixture write");input[0x8eb2]=flag;
  fwrite(row,4,24,out);fwrite(input,arena_size,1,out);fwrite(draws,sizeof(Draw),draw_count,out);fwrite(numerics,sizeof(Numeric),numeric_count,out);fwrite(proposals,sizeof(Proposal),proposal_count,out);fwrite(external_events,sizeof(External),external_count,out);fwrite(initial_events,sizeof(Initial),initial_count,out);
 }
 __asm__ volatile("fldcw %0"::"m"(old));if(ferror(out)||fclose(out))die("close");return 0;
}
