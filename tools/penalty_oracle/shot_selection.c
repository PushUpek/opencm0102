/* Real shot helper entry through action selection, with a private boundary at
 * 00701311. No helper answers are replaced; this is not full shot scoring. */
#include "choice_caller_shared.h"
__attribute__((used)) static uint32_t selection_hit,selection_adjust,selection_distance,selection_keeper,selection_score;
__attribute__((naked,used)) static void selection_exit(void){__asm__ volatile("movl $1,_selection_hit\n movsbl 19(%esp),%eax\n movl %eax,_selection_adjust\n movl 24(%esp),%eax\n movl %eax,_selection_distance\n movl 28(%esp),%eax\n movl %eax,_selection_keeper\n movl %edi,_selection_score\n xorl %eax,%eax\n popl %edi\n popl %esi\n popl %ebp\n popl %ebx\n addl $532,%esp\n ret $8");}
static void extra(uint32_t address,uint32_t expected){if(get32(va(address))!=expected)die("shot relocation");put32(va(address),(uint32_t)va(expected));}
static void normalize(unsigned char *m){for(unsigned s=0;s<2;s++){uint32_t pointer=get32(m+0xf59e +s*4);if(pointer&&(pointer<(uint32_t)arena+0x4796||(pointer-(uint32_t)arena-0x4796)%446||(pointer-(uint32_t)arena-0x4796)/446>=40))die("shot cache identity");put32(m+0xf59e +s*4,pointer?(pointer-(uint32_t)arena-0x4796)/446+1:0);put32(m+0x8ebc+s*4,s+1);}}
int main(int argc,char **argv){
 SetErrorMode(SEM_FAILCRITICALERRORS|SEM_NOGPFAULTERRORBOX);SetUnhandledExceptionFilter(fault);if(argc!=3)die("usage shot-selection original output");image=map_image(argv[1]);arena=VirtualAlloc((void*)0x20000000,1048576,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE);if(!arena)die("shot arena");
 const uint32_t relocs[][2]={
#include "choice_relocations.inc"
#include "shot_selection_relocations.inc"
 };for(unsigned i=0;i<sizeof(relocs)/sizeof(*relocs);i++)extra(relocs[i][0],relocs[i][1]);
 setup_hooks();const uint32_t sites[]={0x700d30,0x700dcb,0x700f26,0x700f32,0x700fd6,0x700ff7,0x701023,0x701042,0x701051,0x701059,0x701074,0x701128,0x701145,0x701154,0x70115c,0x701176,0x701190,0x7012d4,0x7012e7};for(unsigned i=0;i<sizeof(sites)/4;i++)call_hook(sites[i],0x90cfc0,observe_rng);
#ifdef WITH_SHOT_BASE
 const uint32_t base_rng[]={0x7013d4,0x7013ef,0x70141b,0x70145f,0x701468,0x70149f,0x7014e3,0x7014f2,0x701544,0x701579,0x7015ae,0x701618,0x70164d,0x701682,0x7016e9,0x7016fc,0x701707};for(unsigned i=0;i<sizeof(base_rng)/4;i++)call_hook(base_rng[i],0x90cfc0,observe_rng);
#ifndef WITH_SHOT_FULL
 if(memcmp(va(0x701711),"\x8a\x86\x02\x01\x00\x00",6))die("shot base boundary");*(unsigned char*)va(0x701711)=0xe9;put32(va(0x701712),(uint32_t)selection_exit-(uint32_t)va(0x701716));

#endif
 const uint32_t base_relocs[][2]={
#include "shot_base_relocations.inc"
#ifdef WITH_SHOT_FULL
#include "shot_score_relocations.inc"
#endif
 };for(unsigned i=0;i<sizeof(base_relocs)/sizeof(*base_relocs);i++)extra(base_relocs[i][0],base_relocs[i][1]);
#ifdef WITH_SHOT_FULL
 const uint32_t tail_rng[]={0x701826,0x7018da,0x7018e3,0x7018f3,0x701913,0x70191c,0x70192c,0x701935,0x701945,0x70194e,0x70197f,0x701a28,0x701bae,0x701f72};for(unsigned i=0;i<sizeof(tail_rng)/4;i++)call_hook(tail_rng[i],0x90cfc0,observe_rng);
#endif
#else
 if(memcmp(va(0x701311),"\x8b\xbc\x24\x28\x02\x00\x00",7))die("shot prefix boundary");*(unsigned char*)va(0x701311)=0xe9;put32(va(0x701312),(uint32_t)selection_exit-(uint32_t)va(0x701316));

#endif
 typedef int16_t (__attribute__((thiscall)) *Fn)(void *,unsigned char *,uint16_t *);Fn fn=(Fn)va(0x700bd0);FILE *out=fopen(argv[2],"wb");if(!out)die("shot output");unsigned total=1536;
#ifdef WITH_SHOT_FULL
 total=10608;
#endif
 uint32_t header[]={0x31534843,total,65536,44};fwrite(header,4,4,out);unsigned short old,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(old));unsigned char *before=malloc(1048576),*after=malloc(1048576),*normalized=malloc(65536);if(!before||!after||!normalized)die("shot snapshots");
 for(unsigned k=0;k<total;k++){
  unsigned v=k/3,side=(v/8)%2;fixture(18+side*9);unsigned subject=side*20+1;unsigned char *p=arena+0x4796+subject*446;put32(arena+0xf582,(uint32_t)p);arena[0x8ea9]=v%8==7?255:v%8;
  for(unsigned s=0;s<2;s++){unsigned char *t=(void*)get32(arena+0x8ebc+s*4);memset(t,0,22);put16(t,1);put32(arena+0xf59e +s*4,v%3?(uint32_t)(arena+0x4796+s*20*446):0);for(unsigned j=0;j<20;j++){unsigned char *q=arena+0x4796+(s*20+j)*446;q[0x19]=j<11?j:255;q[0x27]=s;}}
  unsigned char *keeper=arena+0x4796+(1-side)*20*446;keeper[0x102]=4;keeper[0x103]=side?((v/32)%2?3:0):((v/32)%2?8:11);keeper[0x2b]=(v/64)%4;
  p[0x102]=(unsigned char[]){0,3,4,5,8,2,6,4}[(v/16)%8];p[0x103]=(unsigned char[]){0,1,5,10,11,7,3,9}[(v/128+v/32)%8];p[0x10b]=(unsigned char[]){0,1,5,127,128,255,20,3}[(v/16)%8];put16(p+0x198,v%19==0?59:0);
  for(unsigned j=0x146;j<=0x154;j+=2)put16(p+j,(int16_t[]){-32768,-1,0,1,100,1000,16000,32767}[(v+j)%8]);put16(p+0x180,(int16_t[]){0,1,-1,32767,-32768,100,500,1000}[(v/32)%8]);put16(p+0x29,(int16_t[]){-32768,0,1,500,2000,10000,32767,-1}[(v/64)%8]);
#ifdef WITH_SHOT_BASE
  putfloat(p+0x4d,(float[]){0,9000.25f,10000.f,32768.f,12000.5f,-10000.f,9999.99f,8000.f}[(v/8)%8]);putfloat(p+0x79,(float[]){0,14.999999f,15,20,-1,1.5f,10,9.25f}[(v/16)%8]);putfloat(p+0x81,(float[]){0,15,30,10}[(v/32)%4]);p[0x109]=(unsigned char[]){0,1,127,128,255,20,15,3}[(v/16)%8];for(unsigned a=0;a<60;a++)put16(p+0x11a+a*2,(int16_t[]){-32768,-1,0,1,500,1000,16000,32767}[(v+a)%8]);
#endif
#ifdef WITH_SHOT_FULL
  arena[0x4756]=(unsigned char[]){0,1,2,3,4,5,255,4}[(v/8)%8];arena[1]=(unsigned char[]){0,2,32,255}[(v/16)%4];putfloat(p+0xb1,(float[]){0,1,15,20}[(v/32)%4]);putfloat(p+0xa1,(float[]){0,1,10,20}[(v/64)%4]);
#endif
#ifdef WITH_SHOT_FULL
  if(k>=1536){unsigned z=(k-1536)/3,cell=z%108;side=(z/108)%2;subject=side*20+1;p=arena+0x4796+subject*446;put32(arena+0xf582,(uint32_t)p);p[0x102]=cell/12;p[0x103]=cell%12;arena[0x8ea9]=4;put16(p+0x198,0);p[0x10b]=z%3?20:128;
   for(unsigned s=0;s<2;s++){unsigned char *t=(void*)get32(arena+0x8ebc+s*4);memset(t,0,22);put16(t,1);unsigned char *g=arena+0x4796+s*20*446;g[0x19]=0;g[0x102]=4;g[0x103]=s?11:0;put32(g+0x19e,z%5?(uint32_t)arena:0);}
   putfloat(p+0x4d,(float[]){0,9000.25f,10000.f,32768.f,12000.5f,-10000.f,9999.99f,8000.f}[z%8]);putfloat(p+0xe5,(float[]){0,1,15,32768}[(z/4)%4]);arena[0x4756]=z%5;arena[1]=(unsigned char[]){0,2,32,255}[z%4];
  }
#endif
  int index=(side?0:11)-(int)(signed char)p[0x103]+(4-(int)(signed char)p[0x102])*24;int16_t angle;memcpy(&angle,va(0xb67c30+index*2),2);if(index==0){put16(arena+0x8ed8,0);angle=0;}put16(p+0x19a,(uint16_t)(angle+(v%3==0?180:0)));
  unsigned char action=(unsigned char[]){255,128,0x33,0x35,0x16,3,0x39,255}[(v/8)%8];
#ifdef WITH_SHOT_FULL
  if(k>=1536)action=(unsigned char[]){3,5,0x16,0x17,0x18,0x19,0x1a,0x1b,0x1c,0x1d,0x33,0x35,0x39,0x3a}[((k-1536)/3)/(108*2)];
#endif
 uint16_t message=0xa55a;uint32_t rng[]={0x91ea30+v,v%2?50999:(v*53)%51000,17};memcpy(before,arena,1048576);uint32_t result[11],baseline[11];
  for(unsigned pass=0;pass<2;pass++){
   memcpy(arena,before,1048576);reset_rng(rng);hooks(pass);candidate_pointer=NULL;draw_count=numeric_count=depth=proposal_count=initial_count=external_count=0;selection_hit=selection_adjust=selection_distance=selection_keeper=selection_score=0;unsigned char a=action;uint16_t m=message;unsigned short sw0,sw1,cw;__asm__ volatile("fnclex\n fldcw %0"::"m"(modes[k%3]));__asm__ volatile("fnstsw %0":"=m"(sw0));int16_t score=fn(p,&a,&m);
#ifdef WITH_SHOT_BASE
 if(selection_hit)score=(int16_t)selection_score;
#endif
__asm__ volatile("fnstsw %0\n fnstcw %1":"=m"(sw1),"=m"(cw));if(cw!=modes[k%3]||((sw0^sw1)&0x3800)||depth)die("shot control");uint32_t end[3];state(end);
   uint32_t row[]={selection_hit,a,m,(uint32_t)(int32_t)score,selection_adjust,selection_distance,selection_keeper?(selection_keeper-(uint32_t)arena-0x4796)/446+1:0,end[0],end[1],end[2],0};memcpy(result,row,sizeof(row));if(!pass){memcpy(after,arena,1048576);memcpy(baseline,result,sizeof(result));}else if(memcmp(after,arena,1048576)||memcmp(baseline,result,sizeof(result)))die("shot observer");
  }
  result[10]=draw_count;hooks(0);uint32_t row[]={k,(uint32_t[]){24,53,64}[k%3],subject,(uint32_t)(int32_t)(signed char)before[0x8ea9],(uint32_t)(int32_t)angle,action,message,rng[0],rng[1],rng[2]};fwrite(row,4,10,out);fwrite(arena+0x16800,44,1,out);memcpy(normalized,before,65536);normalize(normalized);fwrite(normalized,65536,1,out);fwrite(result,4,11,out);memcpy(normalized,arena,65536);normalize(normalized);fwrite(normalized,65536,1,out);fwrite(draws,sizeof(Draw),draw_count,out);
 }
 __asm__ volatile("fldcw %0"::"m"(old));if(ferror(out)||fclose(out))die("shot close");free(before);free(after);free(normalized);return 0;
}
