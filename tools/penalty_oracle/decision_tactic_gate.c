/* Actual tactic gate with original RNG; hooks observe only. */
#include "choice_caller_shared.h"
__attribute__((used)) static unsigned char bridge_before[768],bridge_after[768],*bridge_subject,*bridge_entry;
__attribute__((used)) static uint32_t bridge_cached,bridge_bl,bridge_regs[5];
__attribute__((naked)) static void execute_pipeline(void){
 __asm__ volatile(".intel_syntax noprefix\n push ebp\n push ebx\n push esi\n push edi\n sub esp,0x300\n"
 "mov edi,esp\n mov esi,offset _bridge_before+4\n mov ecx,0x2fc\n rep movsb\n"
 "mov esi,[_bridge_subject]\n mov ebx,[_bridge_bl]\n mov eax,[_bridge_cached]\n test ah,4\n call dword ptr [_bridge_entry]\n"
 "mov [_bridge_regs],eax\n mov [_bridge_regs+4],ebx\n mov [_bridge_regs+8],ebp\n mov [_bridge_regs+12],esi\n mov [_bridge_regs+16],edi\n"
 "mov esi,esp\n mov edi,offset _bridge_after+4\n mov ecx,0x2fc\n rep movsb\n"
 "add esp,0x300\n pop edi\n pop esi\n pop ebx\n pop ebp\n ret\n .att_syntax prefix":::"memory");
}

int main(int argc,char **argv){
 if(argc!=3)die("usage tactic_gate original output");image=map_image(argv[1]);
 const uint32_t relocs[][2]={
#include "choice_relocations.inc"
 };for(unsigned i=0;i<sizeof(relocs)/sizeof(*relocs);i++){if(get32(va(relocs[i][0]))!=relocs[i][1])die("relocation fingerprint");put32(va(relocs[i][0]),(uint32_t)va(relocs[i][1]));}
 if(memcmp(va(0x711442),"\x8b\x86\x9e\x01\x00\x00",6))die("gate exit fingerprint");*(unsigned char*)va(0x711442)=0xc3;
 bridge_entry=va(0x711370);call_hook(0x71137e,0x90cfc0,observe_rng);
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");
 const unsigned count=27648;uint32_t header[]={0x31475444,count,768,44};fwrite(header,4,4,out);
 unsigned short old,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(old));
 unsigned char subject[446],before_subject[446],baseline[768];
 for(unsigned k=0;k<count;k++){
  unsigned pc=k%3,v=k/3;memset(subject,0,sizeof(subject));
  subject[0x27]=(v/4608)%2;subject[0x102]=(unsigned char)((int)(v%12)-1);subject[0x103]=(unsigned char)((int)((v/12)%16)-2);
  subject[0x106]=(unsigned char[]){0,1,4,5,127,128,255,6}[(v/192)%8];
  bridge_cached=(v/1536)%3==0?0:0x400;bridge_bl=(v*73)&255;bridge_subject=subject;
  for(unsigned j=0;j<768;j++)bridge_before[j]=(unsigned char)(j*17+v*31);memset(bridge_before,0,4);
  uint32_t scores[]={0,1,0xffffffff,3,0xfffffffd,0x7fffffff,0x80000000,4000,0xffffec78};put32(bridge_before+0x30,scores[(v/7)%9]);
  uint32_t before[]={0x91ea30+v,v%2?50999:v*53%51000,17},rng[3],baseline_rng[3],baseline_bl=0;memcpy(before_subject,subject,446);
  for(unsigned pass=0;pass<2;pass++){
   reset_rng(before);hooks(pass);candidate_pointer=NULL;draw_count=depth=0;
   unsigned short sw0,sw1,cw;__asm__ volatile("fnclex\n fldcw %0"::"m"(modes[pc]));__asm__ volatile("fnstsw %0":"=m"(sw0));execute_pipeline();__asm__ volatile("fnstsw %0\n fnstcw %1":"=m"(sw1),"=m"(cw));state(rng);
   if(cw!=modes[pc]||((sw0^sw1)&0x3800)||depth||memcmp(subject,before_subject,446))die("gate state/control");
   if(!pass){memcpy(baseline,bridge_after,768);memcpy(baseline_rng,rng,12);baseline_bl=bridge_regs[1]&255;}else if(memcmp(baseline,bridge_after,768)||memcmp(baseline_rng,rng,12)||baseline_bl!=(bridge_regs[1]&255))die("gate observation changed result");
  }
  hooks(0);uint32_t row[]={k,(uint32_t[]){24,53,64}[pc],bridge_cached,subject[0x27],subject[0x102],subject[0x103],subject[0x106],bridge_bl,before[0],before[1],before[2],bridge_regs[1]&255,rng[0],rng[1],rng[2],draw_count};
  fwrite(row,4,16,out);fwrite(bridge_before,768,1,out);fwrite(bridge_after,768,1,out);fwrite(draws,sizeof(Draw),draw_count,out);
 }
 __asm__ volatile("fldcw %0"::"m"(old));if(ferror(out)||fclose(out))die("close");return 0;
}
