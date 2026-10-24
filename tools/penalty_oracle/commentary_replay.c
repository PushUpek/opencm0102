/* Original non-null replay snapshot with full RNG and real geometry traversal. */
#define ACTION_DIRECTION_PREFIX_NO_MAIN
#include "action_direction_prefix.c"
static Draw replay_logs[200000];static unsigned replay_count,replay_depth;
static int __cdecl replay_rng(int bound){if(replay_count>=200000)die("replay trace capacity");Draw*d=replay_logs+replay_count++;d->site=(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5;d->bound=bound;d->padding=replay_depth++;state(d->before);d->result=((int(__cdecl*)(int))va(0x90cfc0))(bound);state(d->after);replay_depth--;return d->result;}
__attribute__((naked))static void replay_execute(void){__asm__ volatile("pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n pushl _arguments\n movl _match_pointer,%ecx\n call *_entry\n movl $0,_abi_ok\n cmpl _saved_sp,%esp\n jne 1f\n cmpl $0x12345678,%ebp\n jne 1f\n cmpl $0x23456789,%ebx\n jne 1f\n cmpl $0x3456789a,%esi\n jne 1f\n cmpl $0x456789ab,%edi\n jne 1f\n movl $1,_abi_ok\n 1: popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
#ifndef COMMENTARY_REPLAY_NO_MAIN
int main(int argc,char**argv){
 if(argc!=3)die("replay usage");image=map_image(argv[1]);entry=va(0x6d1770);
 const uint32_t relocs[][2]={
#include "choice_relocations.inc"
 };for(unsigned j=0;j<sizeof(relocs)/sizeof(*relocs);j++){if(get32(va(relocs[j][0]))!=relocs[j][1])die("relocation");put32(va(relocs[j][0]),(uint32_t)va(relocs[j][1]));}
 const uint32_t sites[]={0x6d1892,0x6d1989,0x6d1992,0x6d1b6f,0x6d1b78,0x90d06e};
 unsigned char*match=VirtualAlloc((void*)0x20000000,0x10000,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE),*input=malloc(0x10000),*baseline=malloc(0x10000);if(match!=(void*)0x20000000||!input||!baseline)die("replay arena");match_pointer=match;
 FILE*f=fopen(argv[2],"wb");if(!f)die("replay output");uint32_t header[]={0x31524d43,384,65860,40};fwrite(header,4,4,f);unsigned short saved,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(saved));
 for(unsigned k=0;k<384;k++){
  unsigned v=k/3;uint32_t m[14]={k,(unsigned[]){24,53,64}[k%3],v%4==0?0xffffffff:(v%22),0x872319ac+v*7919,(unsigned[]){0,50999,50997,v*37%51000}[v%4],v*133};
  memset(match,0,0x10000);match[0x8ea7]=v%9;match[0x8ea8]=v%12;
  for(unsigned side=0;side<2;side++){
   put32(match+0x8ebc+side*4,(uint32_t)match+0xe000+side*32);
   for(unsigned j=0;j<11;j++){put16(match+0xe000+side*32+j*2,(v*7919+side*37+j*13)&65535);unsigned char*p=match+0x4796+(side*20+j)*446;p[0]=v+j*17;p[0x19]=j;p[0x27]=side;put32(p+0x19e,(v+j)%3?(uint32_t)match:0);p[0x102]=v%9;p[0x103]=v%12;}
  }
  if(m[2]!=0xffffffff){unsigned id=m[2]<11?m[2]:m[2]+9;m[2]=id;put32(match+0xf582,(uint32_t)match+0x4796+id*446);}
  unsigned dense=v%8;for(unsigned block=0;block<(v%4)+1;block++){
   unsigned x=(v+block*2)%9,y=(v/9+block*3)%12;unsigned char*cell=match+0x215e +(x*12+y)*90;
   for(unsigned side=0;side<2;side++){unsigned n=(unsigned[]){0,1,2,3,5,7,10,11}[dense];cell[88+side]=n;for(unsigned j=0;j<n;j++){unsigned slot=(v%5==0)?j%3:j;put32(cell+(side*11+j)*4,(uint32_t)match+0x4796+(side*20+slot)*446);}}
   if(block==0&&m[2]!=0xffffffff){unsigned char*p=match+0x4796+m[2]*446;p[0x102]=x;p[0x103]=y;}
  }
  memcpy(input,match,0x10000);unsigned char before[134],after[134],expected[134],output[150];uint32_t baseline_rng[3];for(unsigned j=0;j<134;j++)before[j]=v*13+j*17;
  for(unsigned pass=0;pass<2;pass++){
   memcpy(match,input,0x10000);memset(output,0xa5,sizeof(output));memcpy(output+8,before,134);arguments[0]=(uint32_t)(output+8);reset(m+3);replay_count=replay_depth=0;memset(replay_logs,0,sizeof(replay_logs));
   for(unsigned j=0;j<sizeof(sites)/sizeof(*sites);j++){if(*(unsigned char*)va(sites[j])!=0xe8)die("replay call");put32(va(sites[j]+1),(uint32_t)(pass?(void*)replay_rng:va(0x90cfc0))-(uint32_t)va(sites[j]+5));}
   unsigned short cw,sw0,sw1;__asm__ volatile("fnclex; fldcw %1; fnstsw %0":"=m"(sw0):"m"(modes[k%3]));replay_execute();__asm__ volatile("fnstcw %0; fnstsw %1":"=m"(cw),"=m"(sw1));if(!abi_ok||cw!=modes[k%3]||((sw0^sw1)&0x3800))die("replay ABI/CW/TOP");
   if(memcmp(match,input,0x10000))die("replay match write");for(unsigned j=0;j<8;j++)if(output[j]!=0xa5||output[142+j]!=0xa5)die("replay output canary");state(m+6);m[9]=replay_count;memcpy(after,output+8,134);
   if(!pass){memcpy(baseline_rng,m+6,12);memcpy(expected,after,134);}else if(memcmp(baseline_rng,m+6,12)||memcmp(expected,after,134))die("replay observer difference");
  }
  fwrite(m,4,14,f);fwrite(input,1,0x10000,f);fwrite(before,1,134,f);fwrite(after,1,134,f);fwrite(replay_logs,sizeof(Draw),replay_count,f);
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(f))die("replay close");return 0;
}

#endif
