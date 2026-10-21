/* Original 007116A7..00711761, independently exercised at signed boundaries.
 * Shared fixture/mapping/debug wrappers, never substitutes helper answers. */
#define DECISION_PIPELINE_NO_MAIN
#include "decision_choice.c"
#undef DECISION_PIPELINE_NO_MAIN
int main(int argc,char **argv){
 SetErrorMode(SEM_FAILCRITICALERRORS|SEM_NOGPFAULTERRORBOX);SetUnhandledExceptionFilter(fault);
 if(argc!=3)die("usage margin original output");image=map_image(argv[1]);arena=VirtualAlloc((void*)0x20000000,1048576,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE);if(arena!=(void*)0x20000000)die("margin arena");
 const uint32_t relocs[][2]={
#include "choice_relocations.inc"
 };for(unsigned i=0;i<sizeof(relocs)/sizeof(*relocs);i++)apply_extra(relocs[i][0],relocs[i][1]);
 call_hook(0x711714,0x90cfc0,observe_rng);call_hook(0x90d06e,0x90cfc0,observe_rng);
 const unsigned char exit_bytes[]={0x8b,0x8e,0x9e,1,0,0};if(memcmp(va(0x711761),exit_bytes,6))die("margin exit fingerprint");*(unsigned char*)va(0x711761)=0xc3;bridge_entry=va(0x7116a7);fixture(0);
 FILE *out=fopen(argv[2],"wb");if(!out)die("margin output");uint32_t header[]={0x314d5344,27648,768,44};fwrite(header,4,4,out);
 const unsigned char pairs[][2]={{0,0},{3,0},{2,0},{1,0},{0,1},{127,128},{128,127},{255,0},{0,255},{128,255},{255,128},{127,255}};
 const signed char slots[]={-128,-1,0,0,0,10,11,127};const uint16_t words[]={0,1,0,1,3,1,3,1};const unsigned char attrs[]={0,1,127,128,255,6},bytes[]={0,1,128,255};
 unsigned short old,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(old));unsigned char *snapshot=malloc(1048576),expected_frame[768];if(!snapshot)die("margin snapshot");unsigned k=0;
 for(unsigned side=0;side<2;side++)for(unsigned pair=0;pair<12;pair++)for(unsigned role=0;role<8;role++)for(unsigned a=0;a<6;a++)for(unsigned b=0;b<4;b++)for(unsigned flag=0;flag<2;flag++)for(unsigned pc=0;pc<3;pc++,k++){
  unsigned char *source=arena+0x4796+side*20*446;source[0x27]=side;source[0x19]=(unsigned char)slots[role];source[0x100]=bytes[b];put32(source+0x19e,(uint32_t)arena);unsigned char *record=(void*)get32(source+0x69);record[0x5b]=attrs[a];arena[0x1ab+side]=flag?5:(unsigned char[]){0,4,255}[pair%3];
  for(unsigned t=0;t<2;t++){unsigned char *table=(void*)get32(arena+0x8ebc+t*4);for(unsigned slot=0;slot<11;slot++)put16(table+slot*2,words[role]);}
  for(unsigned j=0;j<768;j++)bridge_before[j]=(unsigned char)(j*17+k*31);memset(bridge_before,0,4);bridge_before[0x4a]=pairs[pair][0];bridge_before[0x4b]=pairs[pair][1];put32(bridge_before+0x10,(uint32_t[]){0x7fffffff,0x80000000,0xffffffff,0}[b]);put32(bridge_before+0x30,(uint32_t[]){0x7fffffff,0x80000000,0xffffffff,0x40000000}[b]);
  uint32_t before[]={0x91ea30+k,(k*53)%51000,17},expected_rng[3],after_rng[3],expected_regs[5];unsigned char expected_byte=0;bridge_subject=source;bridge_cached=0;memcpy(snapshot,arena,1048576);
  for(unsigned pass=0;pass<2;pass++){
   source[0x100]=bytes[b];reset_rng(before);hooks(pass);candidate_pointer=NULL;draw_count=depth=0;memset(bridge_after,0,768);unsigned short sw_before,sw_after,cw;
   __asm__ volatile("fnclex\n fldcw %1\n fnstsw %0":"=m"(sw_before):"m"(modes[pc]));execute_pipeline();__asm__ volatile("fnstsw %0\n fnstcw %1":"=m"(sw_after),"=m"(cw));state(after_rng);
   if(cw!=modes[pc]||((sw_before^sw_after)&0x3800)||depth)die("margin control");
   if(!pass){memcpy(expected_frame,bridge_after,768);memcpy(expected_rng,after_rng,12);memcpy(expected_regs,bridge_regs,20);expected_byte=source[0x100];}else if(memcmp(expected_frame,bridge_after,768)||memcmp(expected_rng,after_rng,12)||memcmp(expected_regs,bridge_regs,20)||expected_byte!=source[0x100])die("margin observer difference");
   unsigned char saved=source[0x100];source[0x100]=bytes[b];if(memcmp(snapshot,arena,1048576))die("margin unexpected write");source[0x100]=saved;
  }
  hooks(0);uint32_t row[]={k,(uint32_t[]){24,53,64}[pc],side,arena[0x1ab+side],(uint32_t)(int32_t)slots[role],words[role],attrs[a],bytes[b],before[0],before[1],before[2],source[0x100],after_rng[0],after_rng[1],after_rng[2],draw_count};
  fwrite(row,4,16,out);fwrite(bridge_before,768,1,out);fwrite(bridge_after,768,1,out);fwrite(draws,sizeof(Draw),draw_count,out);
 }
 __asm__ volatile("fldcw %0"::"m"(old));if(k!=27648||ferror(out)||fclose(out))die("margin close");return 0;
}
