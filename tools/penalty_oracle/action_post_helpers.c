/* Controlled caller suffix inputs. Every helper answer/RNG is original x86. */
#define ACTION_DIRECTION_PREFIX_NO_MAIN
#include "action_direction_prefix.c"
typedef struct {uint32_t v[44];unsigned char before[2][446],after[2][446];Draw draws[8];} PostRow;
static PostRow row;
static unsigned char*arena;
static Draw post_logs[8];static unsigned post_count;
__attribute__((used))static unsigned char initial_frame[56];
__attribute__((used))static void*post_entry,*post_return;
__attribute__((used))static uint32_t post_source,post_target,post_bp,post_arg,post_frame_pointer;
static void rebase(uint32_t a,uint32_t b){if(get32(va(a))!=b)die("post relocation");put32(va(a),(uint32_t)va(b));}
static int __cdecl post_rng(int bound){if(post_count>=8)die("post RNG capacity");Draw*d=post_logs+post_count++;memset(d,0,sizeof(*d));d->site=(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5;d->bound=bound;state(d->before);d->result=((int(__cdecl*)(int))va(0x90cfc0))(bound);state(d->after);return d->result;}
static unsigned char __attribute__((thiscall)) post_direction(void*self,uint32_t a,uint32_t b,uint32_t c,uint32_t d,uint32_t e,uint32_t f,uint32_t g){typedef unsigned char(__attribute__((thiscall))*Fn)(void*,uint32_t,uint32_t,uint32_t,uint32_t,uint32_t,uint32_t,uint32_t);row.v[24]++;return ((Fn)va(0x6cfc60))(self,a,b,c,d,e,f,g);}
static uint16_t __attribute__((thiscall)) post_role(void*self,void*p){typedef uint16_t(__attribute__((thiscall))*Fn)(void*,void*);uint16_t v=((Fn)va(0x6c38c0))(self,p);row.v[25]++;row.v[26]=v;return v;}
__attribute__((used,noinline))static void post_stop_capture(const unsigned char*frame,uint32_t site,unsigned argc,uint32_t ctx){row.v[23]=site;row.v[28]=argc;row.v[29]=argc?ctx:0;for(unsigned j=0;j<argc;j++)row.v[37+j]=get32(frame-argc*4+j*4);}
__attribute__((used,noinline))static void post_final_capture(const unsigned char*frame,uint32_t bp){row.v[27]=row.v[23]==0;row.v[30]=frame[0x14];row.v[31]=get32(frame+0x30);row.v[32]=bp;row.v[33]=arena[0x8d46]|((uint32_t)arena[0x8d47]<<8);row.v[34]=arena[0x8eab];row.v[35]=get32(frame+0x24);if(row.v[23]==0x6e996e)row.v[29]=(uint32_t)(int32_t)*(int16_t*)(arena+0xf5ba);}
__attribute__((naked))static void post_end(void){__asm__ volatile("pushfl\n pushal\n leal 36(%esp),%eax\n pushl %ebp\n pushl %eax\n call _post_final_capture\n addl $8,%esp\n popal\n popfl\n popl %edi\n popl %esi\n popl %ebp\n popl %ebx\n addl $40,%esp\n jmp *_post_return");}
// A bounded inner stop discards the private wrapper/observer frames. It
// never fabricates a direction return or resumes its caller.
__attribute__((naked))static void post_inner(void){__asm__ volatile("pushfl\n pushal\n pushl $0\n pushl $0\n pushl $0x6e996e\n pushl _post_frame_pointer\n call _post_stop_capture\n addl $16,%esp\n popal\n popfl\n movl _post_frame_pointer,%esp\n movl _post_bp,%ebp\n movl _post_source,%esi\n movl _post_target,%edi\n movl _post_arg,%ebx\n jmp _post_end");}
#define STOP(NAME,SITE,N) \
__attribute__((naked))static void NAME(void){__asm__ volatile("pushfl\n pushal\n leal " #N "*4+36(%esp),%eax\n pushl %ecx\n pushl $" #N "\n pushl $" #SITE "\n pushl %eax\n call _post_stop_capture\n addl $16,%esp\n popal\n popfl\n addl $" #N "*4,%esp\n jmp _post_end");}
STOP(post_switch,0x70f85b,0)
STOP(post_box_switch,0x70f8b8,0)
STOP(post_comment,0x70eee4,7)
STOP(post_energy,0x7100ce,7)
STOP(post_tail,0x71024e,7)
STOP(post_zero,0x71019a,0)
__attribute__((naked,used))static void post_fragment(void){__asm__ volatile("subl $40,%esp\n pushl %ebx\n pushl %ebp\n pushl %esi\n pushl %edi\n leal 16(%esp),%edi\n movl $_initial_frame+16,%esi\n movl $40,%ecx\n rep movsb\n movl %esp,_post_frame_pointer\n movl _post_source,%esi\n movl _post_target,%edi\n movl _post_bp,%ebp\n movl _post_arg,%ebx\n jmp *_post_entry");}
__attribute__((naked))static void post_execute(void){__asm__ volatile("pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n pushl _post_arg\n call _post_fragment\n movl $0,_abi_ok\n cmpl _saved_sp,%esp\n jne 1f\n cmpl $0x12345678,%ebp\n jne 1f\n cmpl $0x23456789,%ebx\n jne 1f\n cmpl $0x3456789a,%esi\n jne 1f\n cmpl $0x456789ab,%edi\n jne 1f\n movl $1,_abi_ok\n 1: popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
static void patch(uint32_t site,void*fn){*(unsigned char*)va(site)=0xe9;put32(va(site+1),(uint32_t)fn-(uint32_t)va(site+5));}
static void call(uint32_t site,void*fn){if(*(unsigned char*)va(site)!=0xe8)die("post call");put32(va(site+1),(uint32_t)fn-(uint32_t)va(site+5));}
int main(int argc,char**argv){
 if(argc!=3||sizeof(PostRow)!=2280)die("post usage/layout");image=map_image(argv[1]);
 const uint32_t reloc[][2]={
#include "choice_relocations.inc"
 };for(unsigned j=0;j<sizeof(reloc)/sizeof(*reloc);j++)rebase(reloc[j][0],reloc[j][1]);
 rebase(0x710057,0x96d3b8);rebase(0x710096,0x9688a8);rebase(0x6cb661,0x6cb680);rebase(0x6cb668,0x6cb678);rebase(0x6cb678,0x6cb66c);rebase(0x6cb67c,0x6cb671);
 patch(0x6e996e,post_inner);patch(0x70f85b,post_switch);patch(0x70f8b8,post_box_switch);patch(0x70eee4,post_comment);patch(0x7100ce,post_energy);patch(0x71024e,post_tail);patch(0x71019a,post_zero);patch(0x710260,post_end);post_return=va(0x710267);post_entry=va(0x70eda6);
 arena=VirtualAlloc((void*)0x20000000,0x10000,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE);if(arena!=(void*)0x20000000)die("post arena");unsigned char*baseline=malloc(0x10000),*fixture=malloc(0x10000);if(!baseline||!fixture)die("post snapshots");
 const uint32_t sites[]={0x70edb7,0x70eea9,0x70eeb8,0x70f82b,0x70f8ac,0x71003e,0x6e9880,0x6e9909,0x6e9956};
 unsigned short saved,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(saved));
 FILE*f=fopen(argv[2],"wb");if(!f)die("post output");uint32_t header[]={0x31485041,24576,2280};fwrite(header,4,3,f);
 for(unsigned k=0;k<24576;k++){
  unsigned v=k/3;memset(&row,0,sizeof(row));row.v[0]=k;row.v[1]=(unsigned[]){24,53,64}[k%3];row.v[2]=v/53%2;row.v[3]=v%11==0&&v%5!=0;row.v[4]=v%5!=0;row.v[5]=(uint32_t)(int32_t)(int16_t)(v%3==0?-32768:v%3==1?10:32767);row.v[6]=(uint32_t)(int32_t)(int8_t)v;row.v[7]=(uint32_t[]){0x7fff,0x8000,0xffffffff,0x1000a}[v%4];row.v[8]=v/5%2?255:0;row.v[9]=v/7%2;row.v[10]=v/13%2;row.v[11]=(unsigned[]){0x7fff,0x8001,0x090a,0x0100}[v/3%4];row.v[12]=v;row.v[13]=v/17%3==0?255:0;row.v[14]=v/19%2;row.v[15]=v;row.v[16]=(uint16_t)(v*7919);row.v[17]=0x1876abcd+v*0x17321;row.v[18]=v%3==0?50999:v*53%51000;row.v[19]=v*17%32768;
  memset(arena,0,0x10000);post_source=(uint32_t)arena+0x4796;uint32_t target=row.v[3]?post_source:(uint32_t)arena+0x6a6e;post_target=row.v[4]?target:0;post_bp=row.v[7];post_arg=row.v[10];unsigned char*s=(void*)post_source,*t=(void*)target;
  memset(s,0,446);memset(t,0,446);s[0x27]=v%2;t[0x27]=row.v[3]?s[0x27]:(v/2)%2;s[0x102]=v/23%9;s[0x103]=v/29%12;t[0x102]=v/31%9;t[0x103]=v/37%12;s[0x19]=v/3;t[0x19]=v/7;
  put32(s+0x19e,(uint32_t)arena);put32(t+0x19e,(uint32_t)arena);put32(s+0x69,(uint32_t)arena+0xe000);put32(t+0x69,(uint32_t)arena+0xe100);arena[0xe05d]=v;arena[0xe15d]=v;put32(s+0x1a2,(unsigned[]){0x42be79e8,0,0x459c4000,0xc59c4000}[v%4]);put16(s+0x31,v/41%2?0x8000:100);put16(t+0x31,v/43%2?0x8000:100);put16(t+0x35,v*89);put16(s+0x198,v/47%2?16:0);put16(s+0x19c,v*193);
  for(unsigned side=0;side<2;side++){put32(arena+0x8ebc+side*4,(uint32_t)arena+0xe200+side*32);for(unsigned j=0;j<11;j++)put16(arena+0xe200+side*32+j*2,row.v[16]);}
  put32(arena+0xf5b2,row.v[2]?(uint32_t)arena:0);arena[0x8d46]=row.v[11];arena[0x8d47]=row.v[11]>>8;arena[0x8eab]=row.v[12];arena[0x8ea9]=row.v[13];arena[0x8ebb]=row.v[14];put32(arena+0x8f7a,0x1234);memcpy(fixture,arena,0x10000);memcpy(row.before[0],s,446);memcpy(row.before[1],t,446);
  uint32_t baseline_values[24];
  for(unsigned pass=0;pass<2;pass++){
   memcpy(arena,fixture,0x10000);memset(row.v+20,0,24*4);post_count=0;memset(post_logs,0,sizeof(post_logs));reset(row.v+17);memset(initial_frame,0xa5,56);initial_frame[0x13]=row.v[15];initial_frame[0x1c]=row.v[8];initial_frame[0x2c]=row.v[9];put32(initial_frame+0x18,0x88776600|(unsigned char)row.v[6]);put32(initial_frame+0x20,(uint16_t)row.v[5]);put32(initial_frame+0x24,0x11223344);put32(initial_frame+0x30,0);
   for(unsigned j=0;j<9;j++)call(sites[j],pass?(void*)post_rng:va(0x90cfc0));call(0x70ee2e,pass?(void*)post_direction:va(0x6cfc60));call(0x70f7d4,pass?(void*)post_role:va(0x6c38c0));call(0x70f7e4,pass?(void*)post_role:va(0x6c38c0));
   unsigned short cw,sw0,sw1;__asm__ volatile("fnclex; fldcw %1; fnstsw %0":"=m"(sw0):"m"(modes[k%3]));post_execute();__asm__ volatile("fnstcw %0; fnstsw %1":"=m"(cw),"=m"(sw1));if(!abi_ok||cw!=modes[k%3]||((sw0^sw1)&0x3800))die("post ABI/CW/TOP");state(row.v+20);row.v[36]=post_count;
   if(!pass){memcpy(baseline,arena,0x10000);memcpy(baseline_values,row.v+20,24*4);}else{
    if(memcmp(baseline,arena,0x10000))die("post observer arena");for(unsigned j=20;j<44;j++){
     if(j==24||j==25||j==26||j==36)continue;
     uint32_t mask=0xffffffff;
     if((row.v[23]==0x70eee4||row.v[23]==0x71024e)&&(j==39||j==40))mask=255;
     if(row.v[23]==0x7100ce&&j==40)mask=255;
     if((baseline_values[j-20]&mask)!=(row.v[j]&mask)){fprintf(stderr,"case=%u field=%u baseline=%08x observed=%08x site=%08x\n",k,j,baseline_values[j-20],row.v[j],row.v[23]);die("post observer state");}
    }
    memcpy(row.after[0],s,446);memcpy(row.after[1],t,446);memcpy(row.draws,post_logs,sizeof(post_logs));
    memcpy(s,fixture+0x4796,446);memcpy(t,fixture+target-(uint32_t)arena,446);arena[0x8d46]=fixture[0x8d46];arena[0x8d47]=fixture[0x8d47];arena[0x8eab]=fixture[0x8eab];memcpy(arena+0xf5ba,fixture+0xf5ba,2);if(memcmp(arena,fixture,0x10000))die("post write footprint");
   }
  }
  // Upper bytes of byte-valued commentary operands are outside the ABI.
  if(row.v[23]==0x70eee4||row.v[23]==0x71024e){row.v[39]&=255;row.v[40]&=255;}
  if(row.v[23]==0x7100ce)row.v[40]&=255;
  if(fwrite(&row,sizeof(row),1,f)!=1)die("post row");
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(f))die("post close");return 0;
}
