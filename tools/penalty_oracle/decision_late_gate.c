/* Actual late dispatcher block and both stop boundaries. No action stub executes. */
#define DECISION_PIPELINE_NO_MAIN
#include "decision_choice.c"
#undef DECISION_PIPELINE_NO_MAIN
__attribute__((used)) static uint32_t late_exit,late_delta,late_argument,late_fixture_calls,late_context_calls;
__attribute__((used)) static void *late_gate_entry,*late_context_entry;
__attribute__((naked)) static void observe_late_fixture(void){__asm__ volatile("pushfl\n incl _late_fixture_calls\n popfl\n jmp *_late_gate_entry");}
__attribute__((naked)) static void observe_late_context(void){__asm__ volatile("pushfl\n incl _late_context_calls\n popfl\n jmp *_late_context_entry");}
__attribute__((naked)) static void late_normal(void){__asm__ volatile("movl $0x711a87,_late_exit\n movl $0,_late_delta\n ret");}
__attribute__((naked)) static void late_early(void){__asm__ volatile("movl $0x7139cb,_late_exit\n movl $-4,_late_delta\n popl _late_argument\n ret");}
static void stop_at(uint32_t at,const unsigned char *expected,void *fn){unsigned char *p=va(at);if(memcmp(p,expected,5))die("late exit fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)fn-(uint32_t)p-5);}
int main(int argc,char **argv){
 SetErrorMode(SEM_FAILCRITICALERRORS|SEM_NOGPFAULTERRORBOX);SetUnhandledExceptionFilter(fault);
 if(argc!=3)die("usage late original output");image=map_image(argv[1]);arena=VirtualAlloc((void*)0x20000000,1048576,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE);if(arena!=(void*)0x20000000)die("late arena");
 const uint32_t relocs[][2]={
#include "choice_relocations.inc"
{0x005fe097,0x00ae2364},
 };for(unsigned i=0;i<sizeof(relocs)/sizeof(*relocs);i++)apply_extra(relocs[i][0],relocs[i][1]);
 for(unsigned i=0;i<4;i++)call_hook((uint32_t[]){0x711921,0x7119b5,0x7119be,0x90d06e}[i],0x90cfc0,observe_rng);
 late_gate_entry=va(0x6d42a0);late_context_entry=va(0x6ce310);call_hook(0x7119d8,0x6d42a0,observe_late_fixture);call_hook(0x711a0a,0x6ce310,observe_late_context);
 stop_at(0x711a87,(unsigned char[]){0xd9,0x44,0x24,0x18,0xdc},late_normal);
 stop_at(0x7139cb,(unsigned char[]){0x8b,0xce,0xe8,0xae,0xb2},late_early);bridge_entry=va(0x7118ea);
 // All reached raw record storage is in the checked arena.
 unsigned char *source=arena+0x4796,*record=arena+0x10000,*fixture_data=arena+0x11000,*club=arena+0x12000,*competition=arena+0x13000,*calendar_header=arena+0x14000,*calendar=arena+0x20000;
 put32(source+0x19e,(uint32_t)arena);put32(source+0x69,(uint32_t)record);put32(arena+0x4792,(uint32_t)fixture_data);put32(fixture_data+0x1c,(uint32_t)club);put32(fixture_data+0x20,(uint32_t)club);put32(club,0);put32(club+0xcf,(uint32_t)competition);put32(competition,2001);put32(calendar_header,(uint32_t)calendar);put32(calendar_header+4,17);
 put32(va(0xae2364),2001);put32(va(0xae235c),128);put32(va(0xae2350),4);put32(va(0xb63c98),(uint32_t)calendar_header);put32(va(0xb67a34),0x12345678);
 FILE *out=fopen(argv[2],"wb");if(!out)die("late output");uint32_t header[]={0x31474c44,24576,768,44};fwrite(header,4,4,out);
 unsigned short old,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(old));unsigned char *snapshot=malloc(1048576),expected_frame[768];if(!snapshot)die("late snapshot");
 for(unsigned k=0;k<24576;k++){
  unsigned v=k/3,pc=k%3,side=v%2;source[0x27]=side;source[0x102]=(unsigned char[]){0,1,2,4,6,7,8}[(v/2)%7];source[0x103]=(unsigned char[]){0,1,2,3,5,6,8,9,10,11}[(v/14)%10];source[0x106]=(unsigned char[]){0,1,128,255}[(v/140)%4];put16(source+0x29,(uint16_t[]){0,0xffed,0xffec,0xffeb,0x8000,0x7fff}[(v/560)%6]);
  arena[0x8ea9]=(unsigned char[]){0,2,3,128,255}[(v/31)%5];put16(arena+0x8ed0,(uint16_t[]){0x8000,0xffff,0,769,770,771,869,880,990,1100,0x7fff}[(v/11)%11]);record[0x5c]=(unsigned char[]){0,1,2,10,127,128,255}[(v/7)%7];
  for(unsigned j=0;j<768;j++)bridge_before[j]=(unsigned char)(j*17+v*31);memset(bridge_before,0,4);bridge_before[0x68]=(v%17==0)?2:0;bridge_before[0x2bc]=(v%19==0)?4:0;put32(bridge_before+0x30,(uint32_t[]){0x80000000,0xffffffff,0,2999,3000}[(v/13)%5]);put32(bridge_before+0x10,(uint32_t[]){0x80000000,0xffffffff,0,0x7fffffff}[(v/5)%4]);put32(bridge_before+0x14,(uint32_t[]){0,0xffffffff,0x7fffffff,0x80000000}[(v/3)%4]);
  fixture_data[0x3a]=(unsigned char[]){0,1,9,2}[(v/23)%4];fixture_data[0x40]=(unsigned char[]){0,1,128,255}[(v/29)%4];put32(calendar+16*0xa6ef+0x9ace,(v%11==0));put32(calendar+16*0xa6ef+0x9a01,(v%13==0));calendar[16*0xa6ef+0x9a05]=(v%7!=0);arena[0x1ab+side]=(unsigned char[]){0,3,4,5}[(v/17)%4];put32(arena+0x9766+side*0x18e3,(v%3)?0x4000:0);
  arena[0xf5bd]=(unsigned char[]){0,1,2,3,127,128,255}[(v/37)%7];arena[0xf5f3]=(unsigned char[]){0,1,2,255}[(v/41)%4];fixture_data[0x4b]=(unsigned char[]){255,0,1,2}[(v/43)%4];fixture_data[0x4c]=(unsigned char[]){0,1,2,255}[(v/47)%4];put16(fixture_data+0x30,(uint16_t[]){0,3,13,1003,0xffff}[(v/53)%5]);put16(fixture_data+0x38,(uint16_t[]){0,4,0x4000,0x4004}[(v/59)%4]);put16(arena+0x8ed4,(uint16_t[]){0,990,991,0xffff}[(v/61)%4]);
  uint32_t before[]={0x91ea30+v,(v*53)%51000,17},after_rng[3],expected_rng[3],expected_regs[5],expected_exit[3];bridge_subject=source;bridge_cached=0;memcpy(snapshot,arena,1048576);
  for(unsigned pass=0;pass<2;pass++){
   reset_rng(before);hooks(pass);candidate_pointer=NULL;draw_count=depth=0;late_exit=late_delta=late_argument=late_fixture_calls=late_context_calls=0;memset(bridge_after,0,768);unsigned short sw0,sw1,cw;__asm__ volatile("fnclex\n fldcw %1\n fnstsw %0":"=m"(sw0):"m"(modes[pc]));execute_pipeline();__asm__ volatile("fnstsw %0\n fnstcw %1":"=m"(sw1),"=m"(cw));state(after_rng);
   if(cw!=modes[pc]||((sw0^sw1)&0x3800)||depth||get32(va(0xb67a34))!=0x12345678)die("late control");if(memcmp(snapshot,arena,1048576))die("late input write");
   if(!pass){memcpy(expected_frame,bridge_after,768);memcpy(expected_rng,after_rng,12);memcpy(expected_regs,bridge_regs,20);expected_exit[0]=late_exit;expected_exit[1]=late_delta;expected_exit[2]=late_argument;}else if(memcmp(expected_frame,bridge_after,768)||memcmp(expected_rng,after_rng,12)||memcmp(expected_regs,bridge_regs,20)||expected_exit[0]!=late_exit||expected_exit[1]!=late_delta||expected_exit[2]!=late_argument)die("late observer changed result");
  }
  hooks(0);uint32_t row[]={k,(uint32_t[]){24,53,64}[pc],side,bridge_regs[1],late_exit,late_delta,late_argument,draw_count,before[0],before[1],before[2],after_rng[0],after_rng[1],after_rng[2]};fwrite(row,4,14,out);fwrite(bridge_before,768,1,out);fwrite(bridge_after,768,1,out);fwrite(source,446,1,out);fwrite(record+0x5c,1,1,out);fwrite(arena+0x8ea9,1,1,out);fwrite(arena+0x8ed0,2,1,out);fwrite(fixture_data,0x50,1,out);fwrite(arena+0xf5bd,1,1,out);fwrite(arena+0xf5f3,1,1,out);fwrite(arena+0x8ed4,2,1,out);fwrite(arena+0x1ab+side,1,1,out);fwrite(arena+0x9766+side*0x18e3,4,1,out);fwrite(calendar+16*0xa6ef+0x9ace,4,1,out);fwrite(calendar+16*0xa6ef+0x9a01,4,1,out);fwrite(calendar+16*0xa6ef+0x9a05,1,1,out);uint32_t calls[]={late_fixture_calls,late_context_calls};fwrite(calls,4,2,out);fwrite(draws,sizeof(Draw),draw_count,out);
 }
 __asm__ volatile("fldcw %0"::"m"(old));if(ferror(out)||fclose(out))die("late close");return 0;
}
