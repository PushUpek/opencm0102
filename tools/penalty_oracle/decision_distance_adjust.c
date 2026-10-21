/* Original closed distance correction, full frames/arena and real RNG/CRT. */
#define DECISION_PIPELINE_NO_MAIN
#include "decision_choice.c"
#undef DECISION_PIPELINE_NO_MAIN
#include "decision_distance_bridge.inc"
int main(int argc,char **argv){
 SetErrorMode(SEM_FAILCRITICALERRORS|SEM_NOGPFAULTERRORBOX);SetUnhandledExceptionFilter(fault);
 if(argc!=3)die("usage distance original output");image=map_image(argv[1]);arena=VirtualAlloc((void*)0x20000000,1048576,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE);if(arena!=(void*)0x20000000)die("distance arena");
 const uint32_t relocs[][2]={
#include "choice_relocations.inc"
#include "decision_distance_relocations.inc"
 };for(unsigned i=0;i<sizeof(relocs)/sizeof(*relocs);i++)apply_extra(relocs[i][0],relocs[i][1]);
 for(unsigned i=0;i<4;i++)call_hook((uint32_t[]){0x7117bf,0x711896,0x7118af,0x90d06e}[i],0x90cfc0,observe_rng);
 const unsigned char exit_bytes[]={0x8a,0x44,0x24,0x68};if(memcmp(va(0x7118ea),exit_bytes,4))die("distance exit");*(unsigned char*)va(0x7118ea)=0xc3;bridge_entry=va(0x711761);fixture(0);
 FILE *out=fopen(argv[2],"wb");if(!out)die("distance output");uint32_t header[]={0x31414444,12288,768,44};fwrite(header,4,4,out);
 unsigned short old,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(old));unsigned char *snapshot=malloc(1048576),expected_frame[768];if(!snapshot)die("snapshot");
 const uint32_t attributes[]={0,0x3f800000,0xbf800000,0x40400000,0x41a00000,0x42fe0000,0x43000000,0x437f0000,0x43800000,0x43800001,0x47000000,0xc7000000,0x3f000000,0xbf000000,0x2f800000,0xaf800000};
 for(unsigned k=0;k<12288;k++){
  unsigned v=k/3,pc=k%3,side=v%2;unsigned char *source=arena+0x4796+side*20*446,*cached=arena+0x4796+(1-side)*20*446;source[0x27]=side;source[0x102]=v%9;source[0x103]=(v/9)%12;cached[0x102]=v%3?source[0x102]:(source[0x102]+1)%9;cached[0x103]=source[0x103];arena[0x8ea9]=(unsigned char[]){128,0,3,4,127,255}[(v/64)%6];int count=(v/3)%3;
  put32(source+0x95,attributes[(v/64)%16]);put32(source+0x99,attributes[(v/1024+v/7)%16]);
  for(unsigned j=0;j<768;j++)bridge_before[j]=(unsigned char)(j*17+v*31);memset(bridge_before,0,4);bridge_before[0x68]=(unsigned char[]){0,2,255}[v%3];
  unsigned d=v%64;uint32_t distance;if(d<=32){float f=(float)d;memcpy(&distance,&f,4);}else distance=(uint32_t[]){0x80000000,0xbf800000,0x2f800000,0x3f7fffff,0x3f800001,0x3fffffff,0x40000001,0x403fffff,0x40400001,0x41ffffff,0x41800001}[(d-33)%11];put32(bridge_before+0x18,distance);put32(bridge_before+0x14,(uint32_t[]){0x7fffffff,0x80000000,0xffffffff,0}[v%4]);
  unsigned cell=(unsigned)source[0x102]*12+source[0x103];arena[0x215e +cell*90+0x58+1-side]=(unsigned char)count;
  uint32_t before[]={0x91ea30+v,(v*53)%51000,17},expected_rng[3],after_rng[3],expected_regs[5];bridge_subject=source;bridge_cached=(uint32_t)cached;memcpy(snapshot,arena,1048576);
  for(unsigned pass=0;pass<2;pass++){
   reset_rng(before);hooks(pass);candidate_pointer=NULL;draw_count=depth=0;memset(bridge_after,0,768);unsigned short sw_before,sw_after,cw;
   __asm__ volatile("fnclex\n fldcw %1\n fnstsw %0":"=m"(sw_before):"m"(modes[pc]));execute_distance();__asm__ volatile("fnstsw %0\n fnstcw %1":"=m"(sw_after),"=m"(cw));state(after_rng);
   if(cw!=modes[pc]||((sw_before^sw_after)&0x3800)||depth)die("distance control");if(memcmp(snapshot,arena,1048576))die("distance arena write");
   if(!pass){memcpy(expected_frame,bridge_after,768);memcpy(expected_rng,after_rng,12);memcpy(expected_regs,bridge_regs,20);}else if(memcmp(expected_frame,bridge_after,768)||memcmp(expected_rng,after_rng,12)||memcmp(expected_regs,bridge_regs,20))die("distance observer changed result");
  }
  hooks(0);uint32_t row[]={k,(uint32_t[]){24,53,64}[pc],(uint32_t)(int32_t)(signed char)arena[0x8ea9],count,1-side,side,bridge_regs[1]&255,draw_count,before[0],before[1],before[2],after_rng[0],after_rng[1],after_rng[2],side,0};
  fwrite(row,4,16,out);fwrite(bridge_before,768,1,out);fwrite(bridge_after,768,1,out);fwrite(source,446,1,out);fwrite(cached,446,1,out);fwrite(draws,sizeof(Draw),draw_count,out);
 }
 __asm__ volatile("fldcw %0"::"m"(old));if(ferror(out)||fclose(out))die("distance close");return 0;
}
