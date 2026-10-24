/* True006D6F70 closure with original filter/weather/replay/recursion.
 * Actor2153 is an explicit bounded exit before717470, never a supplied result. */
#define COMMENTARY_REPLAY_NO_MAIN
#include "commentary_replay.c"
#include <setjmp.h>
static jmp_buf run_jump;static uint32_t run_boundary,run_calls,run_messages[128][6];static void*run_trampoline;
static void __attribute__((thiscall)) run_observe(void*self,uint32_t code,uint32_t match,uint32_t player,uint32_t side,uint32_t other,uint32_t other_side,uint32_t extra){
 if(run_calls>=128)die("run call capacity");uint32_t*v=run_messages[run_calls++];v[0]=(uint32_t)(int32_t)(int16_t)code;v[1]=player&255;v[2]=side&255;v[3]=other&255;v[4]=other_side&255;v[5]=extra;
 typedef void(__attribute__((thiscall))*Fn)(void*,uint32_t,uint32_t,uint32_t,uint32_t,uint32_t,uint32_t,uint32_t);((Fn)run_trampoline)(self,code,match,player,side,other,other_side,extra);
}
static void __attribute__((noreturn)) run_actor_stop(void){run_boundary=0x6d7649;longjmp(run_jump,1);}
static void run_rebase(uint32_t a,uint32_t b){if(get32(va(a))!=b)die("run relocation");put32(va(a),(uint32_t)va(b));}
int main(int argc,char**argv){
 if(argc!=3)die("run usage");image=map_image(argv[1]);entry=va(0x6d6f70);
 const uint32_t relocs[][2]={
#include "choice_relocations.inc"
 };for(unsigned j=0;j<sizeof(relocs)/sizeof(*relocs);j++)run_rebase(relocs[j][0],relocs[j][1]);
 const uint32_t def_sites[]={0x6d7092,0x6d71ab,0x6d71b4,0x6d71c1,0x6d71d9,0x6d72d2,0x6d72dc,0x6d7480,0x6d74e9,0x6d7507,0x6d75cb,0x6d75e1};for(unsigned j=0;j<sizeof(def_sites)/sizeof(*def_sites);j++){uint32_t v=get32(va(def_sites[j]));if(v<0xb68788||v>0xb6879a)die("definition address");run_rebase(def_sites[j],v);}
 run_rebase(0x6d7737,0x6d7874);run_rebase(0x6d773e,0x6d7868);for(unsigned j=0;j<3;j++)run_rebase(0x6d7868+j*4,get32(va(0x6d7868+j*4)));
 unsigned char original_entry[7];memcpy(original_entry,entry,7);if(memcmp(original_entry,"\x8a\x44\x24\x10\x83\xec\x20",7))die("run entry fingerprint");run_trampoline=VirtualAlloc(NULL,32,MEM_COMMIT|MEM_RESERVE,PAGE_EXECUTE_READWRITE);memcpy(run_trampoline,original_entry,7);((unsigned char*)run_trampoline)[7]=0xe9;put32((char*)run_trampoline+8,(uint32_t)va(0x6d6f77)-(uint32_t)run_trampoline-12);
 if(*(unsigned char*)va(0x6d7649)!=0xe8||get32(va(0x6d764a))+0x6d764e!=0x717470)die("actor stop fingerprint");put32(va(0x6d764a),(uint32_t)run_actor_stop-(uint32_t)va(0x6d764e));
 const uint32_t sites[]={0x6d61fd,0x6d628f,0x6d6542,0x6d6653,0x6d66f6,0x6d68b8,0x6d6908,0x6d6958,0x6d69af,0x6d6b62,0x6d6e58,0x6d5d8a,0x6d5fcf,0x6d71b9,0x6d1892,0x6d1989,0x6d1992,0x6d1b6f,0x6d1b78,0x90d06e};
 unsigned char*match=VirtualAlloc((void*)0x20000000,0x10000,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE),*input=malloc(0x10000),*queue=malloc(0x2d6c),*before=malloc(0x2d6c),*expected=malloc(0x2d6c),*variants=calloc(677*8,272);if(match!=(void*)0x20000000||!input||!queue||!before||!expected||!variants)die("run allocation");match_pointer=queue;
 FILE*f=fopen(argv[2],"wb");if(!f)die("run output");uint32_t hdr[]={0x31464d52,1536,0x2d6c,40};fwrite(hdr,4,4,f);unsigned short saved,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(saved));
 for(unsigned k=0;k<1536;k++){
  unsigned v=k/3;uint32_t m[24]={k,(unsigned[]){24,53,64}[k%3],0x1f40+v%677,v%20,v%2,v/2%20,v%3?255:1,0,v%3,v%2,v*17,(uint32_t)(int32_t)(int16_t)(v*73),(unsigned[]){0,1,495,990,77}[v%5],v%2,(unsigned char[]){0,1,2,8,16,32}[v%6],v*7919,0x13579abc+v*7919,(unsigned[]){0,50999,50998,v*113%51000}[v%4],v*17};
  static const uint16_t events[]={0x1f46,0x1f47,0x1f75,0x1f79,0x2130,0x2131,0x213e,0x2147,0x2153,0x2168,0x211d,0x2133,0x1f62,0x2150,0x1f40,0x21de};m[2]=events[v%16];
  memset(match,0,0x10000);match[0]=m[9];match[1]=m[14];match[0x8eb3]=m[8];match[0x8eab]=v%2;match[0x8ea7]=4;match[0x8ea8]=v%2?0:10;put16(match+0x8ed0,m[11]);put16(match+0x8ed4,m[12]);put16(match+0x8d4c,v%3==0?(int16_t)m[11]/11:-1);match[0x8d4e]=v%2;put32(match+0x4756,m[15]);if(m[13])put32(match+0x4792,(uint32_t)match+0xf000);
  for(unsigned side=0;side<2;side++){put32(match+0x8ebc+side*4,(uint32_t)match+0xe000+side*32);for(unsigned j=0;j<11;j++){put16(match+0xe000+side*32+j*2,v*7919+side*37+j);unsigned char*p=match+0x4796+(side*20+j)*446;p[0]=v+j*13;p[0x19]=j;p[0x27]=side;put32(p+0x19e,(uint32_t)match);}}
  unsigned char*cell=match+0x215e;cell[88]=cell[89]=v%3;for(unsigned side=0;side<2;side++)for(unsigned j=0;j<v%3;j++)put32(cell+(side*11+j)*4,(uint32_t)match+0x4796+(side*20+j)*446);
  memcpy(input,match,0x10000);memset(before,0xa5,0x2d6c);before[0]=v%4;before[1]=v%3==0?255:1-v%2;before[2]=v%2;before[3]=v%5==0;before[4]=v%2;before[5]=1;put16(before+6,(unsigned[]){0,1,699,700}[v%4]);put16(before+8,v%12);put16(before+10,v%12);put16(before+12,v%12);put16(before+14,v%12);put32(before+0x2d68,v%3?m[12]:0x12345678);
  for(unsigned j=0;j<12;j++){unsigned at=0x30+j*14;put16(before+at,events[(v/16+j)%16]);before[at+5]=m[3];before[at+6]=m[4];before[at+7]=m[5];before[at+8]=m[6];put32(before+at+9,1);}
  for(unsigned j=0;j<677;j++){unsigned char*d=va(0xb68788+j*18);memset(d,0,18);d[0]=(j+v)%3;d[2]=(j+v)%7==0;d[4]=(j+v)%4;d[7]=(j+v)%11==0;put32(d+8,(uint32_t)variants+j*8*272);put16(d+12,3);put32(d+14,6);for(unsigned z=0;z<3;z++)put16(variants+(j*8+z)*272,z+1);}
  uint32_t baseline_rng[3],marks[1354]={0},baseline_marks[1354];volatile uint32_t baseline_boundary;
  for(unsigned pass=0;pass<2;pass++){
   memcpy(match,input,0x10000);memcpy(queue,before,0x2d6c);for(unsigned j=0;j<7;j++)arguments[j]=m[2+j];arguments[1]=(uint32_t)match;arguments[2]=m[3];arguments[3]=m[4];arguments[4]=m[5];arguments[5]=m[6];arguments[6]=m[7];reset(m+16);replay_count=replay_depth=run_calls=run_boundary=0;memset(replay_logs,0,sizeof(replay_logs));memset(run_messages,0,sizeof(run_messages));
   memcpy(entry,original_entry,7);if(pass){*(unsigned char*)entry=0xe9;put32((char*)entry+1,(uint32_t)run_observe-(uint32_t)entry-5);((unsigned char*)entry)[5]=((unsigned char*)entry)[6]=0x90;}
   for(unsigned j=0;j<sizeof(sites)/sizeof(*sites);j++){if(*(unsigned char*)va(sites[j])!=0xe8)die("run call");put32(va(sites[j]+1),(uint32_t)(pass?(void*)replay_rng:va(0x90cfc0))-(uint32_t)va(sites[j]+5));}
   unsigned short cw,sw0,sw1;__asm__ volatile("fnclex; fldcw %1; fnstsw %0":"=m"(sw0):"m"(modes[k%3]));if(setjmp(run_jump)==0)execute();__asm__ volatile("fnstcw %0; fnstsw %1":"=m"(cw),"=m"(sw1));if((!run_boundary&&!abi_ok)||cw!=modes[k%3]||((sw0^sw1)&0x3800))die("run ABI/CW/TOP");
   state(m+19);for(unsigned side=0;side<2;side++)for(unsigned j=0;j<677;j++){unsigned at=4*(0x1f40+j+1000*side)-0x7ae2;marks[side*677+j]=get32(match+at);if(marks[side*677+j]>1)die("run mark");put32(match+at,get32(input+at));}if(memcmp(match,input,0x10000))die("run match footprint");
   if(!pass){memcpy(expected,queue,0x2d6c);memcpy(baseline_rng,m+19,12);baseline_boundary=run_boundary;memcpy(baseline_marks,marks,sizeof(marks));}else if(memcmp(expected,queue,0x2d6c)||memcmp(baseline_rng,m+19,12)||baseline_boundary!=run_boundary||memcmp(baseline_marks,marks,sizeof(marks)))die("run observer changed state");
  }
  m[22]=replay_count;m[23]=run_boundary;fwrite(m,4,24,f);fwrite(input,1,0x10000,f);fwrite(before,1,0x2d6c,f);fwrite(queue,1,0x2d6c,f);fwrite(marks,4,1354,f);fwrite(&run_calls,4,1,f);fwrite(run_messages,24,run_calls,f);fwrite(replay_logs,40,replay_count,f);
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(f))die("run close");return 0;
}
