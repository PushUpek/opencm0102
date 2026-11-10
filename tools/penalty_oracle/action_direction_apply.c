/* Original006CFCD0/006EA4E0 and complete006BB9A0, actual RET32/RET36. */
#define ACTION_DIRECTION_PREFIX_NO_MAIN
#include "action_direction_prefix.c"
typedef struct{uint32_t v[24];unsigned char players[4][446],phase[2][16];Draw draws[8];}ApplyRow;
static Draw apply_logs[8];static unsigned apply_count,apply_depth;
__attribute__((used))static uint32_t apply_args[9],apply_argc;
static int __cdecl apply_rng(int bound){if(apply_count>=8)die("apply trace capacity");Draw*d=apply_logs+apply_count++;d->site=(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5;d->bound=bound;d->padding=apply_depth++;state(d->before);d->result=((int(__cdecl*)(int))va(0x90cfc0))(bound);state(d->after);apply_depth--;return d->result;}
__attribute__((naked))static void apply_execute(void){__asm__ volatile("pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n cmpl $9,_apply_argc\n jne 1f\n pushl _apply_args+32\n 1: pushl _apply_args+28\n pushl _apply_args+24\n pushl _apply_args+20\n pushl _apply_args+16\n pushl _apply_args+12\n pushl _apply_args+8\n pushl _apply_args+4\n pushl _apply_args\n movl _match_pointer,%ecx\n call *_entry\n movl $0,_abi_ok\n cmpl _saved_sp,%esp\n jne 2f\n cmpl $0x12345678,%ebp\n jne 2f\n cmpl $0x23456789,%ebx\n jne 2f\n cmpl $0x3456789a,%esi\n jne 2f\n cmpl $0x456789ab,%edi\n jne 2f\n movl $1,_abi_ok\n 2: popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
int main(int argc,char**argv){
 if((argc!=4&&argc!=5)||sizeof(ApplyRow)!=2232)die("apply usage/layout");unsigned phase=atoi(argv[3]);if(phase>1)die("apply mode");int pair=argc==5?atoi(argv[4]):-1;if(argc==5&&(phase||pair<0||pair>1))die("apply pair profile");image=map_image(argv[1]);entry=va(phase?0x6bb9a0:0x6cfcd0);apply_argc=phase?9:8;
 const uint32_t relocs[][2]={
#include "choice_relocations.inc"
 };for(unsigned j=0;j<sizeof(relocs)/sizeof(*relocs);j++){if(get32(va(relocs[j][0]))!=relocs[j][1])die("relocation");put32(va(relocs[j][0]),(uint32_t)va(relocs[j][1]));}
 const uint32_t extra[][2]={{0x6ea5da,0x968e70},{0x6ea60a,0x96d64c},{0x6ea610,0x96d648},{0x6ea6c7,0x968e70},{0x6ea6f2,0x96d64c},{0x6ea6f8,0x96d648}};for(unsigned j=0;j<6;j++){if(get32(va(extra[j][0]))!=extra[j][1])die("apply constant");put32(va(extra[j][0]),(uint32_t)va(extra[j][1]));}
 const uint32_t sites[]={0x6ea582,0x6ea659,0x6ea6ac,0x90d06e};
 unsigned char*match=VirtualAlloc((void*)0x20000000,65536,MEM_COMMIT|MEM_RESERVE,PAGE_READWRITE),*input=malloc(65536),*baseline=malloc(65536);if(match!=(void*)0x20000000||!input||!baseline)die("apply arena");match_pointer=match;
 FILE*f=fopen(argv[2],"wb");if(!f)die("apply output");uint32_t header[]={phase?0x31504841:0x31445044,24576,2232};fwrite(header,4,3,f);unsigned short saved,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(saved));
 for(unsigned k=0;k<24576;k++){
  ApplyRow row={0};uint32_t*v=row.v;unsigned profile=k/3;v[0]=k;v[1]=(unsigned[]){24,53,64}[k%3];v[2]=profile%11==0;v[3]=1;v[4]=profile%256;v[5]=profile*73;v[6]=(uint32_t)(int32_t)(int8_t)(profile/17);v[7]=profile/256%2;v[8]=profile/7%2;v[9]=profile/13%3;v[10]=(uint32_t)(int32_t)(int16_t)(profile*97);v[11]=profile*7919&65535;v[12]=0x1248acef+profile*7919;v[13]=(unsigned[]){0,50999,50998,profile*37%51000}[profile%4];v[14]=profile*13%32768;v[22]=phase;
  if(!phase&&profile>=4096){v[4]=1;v[7]=profile%2;v[6]=(uint32_t)(int32_t)(int8_t[]){-128,-1,0,1,5,6,7,8,10,20,127}[profile%11];v[9]=0;v[10]=(uint32_t)(int32_t)(int16_t[]){0,495,506,990,-32768,32767}[profile%6];}
  if(phase)for(unsigned j=0;j<9;j++)v[4+j]=profile*7919+j*0x98765432;
  if(pair>=0){int8_t score=profile%2?1:(int8_t)((profile/2)%131-128);v[4]=1;v[7]=0;v[9]=0;v[6]=(uint32_t)(int32_t)(int8_t)(score-pair);}
  memset(match,0,65536);unsigned char*t=match+0x4796,*s=v[2]?t:match+0x6a6e;
  for(unsigned j=0;j<446;j++){t[j]=profile*13+j*7;s[j]=profile*17+j*3;}t[0x19]=!phase&&profile>=4096?0:profile/3;if(!phase&&profile>=4096)t[0x24]=(unsigned char[]){0,1,2,255}[profile%4];t[0x27]=profile%2;t[0x102]=profile/9%9;t[0x103]=profile/11%12;put32(t+0x19e,(uint32_t)match);put32(s+0x19e,(uint32_t)match);put32(match+0xf5b2,(uint32_t)match);match[0x8eb3]=v[9];put16(match+0x8ed0,v[10]);match[0xf5c9]=v[11];match[0xf5ff]=v[11]>>8;
  if(pair>=0)t[0x19]=0;
  for(unsigned j=0;j<16;j++)row.phase[0][j]=profile+j*17;if(profile%2==0)put32(row.phase[0]+7,0);memcpy(match+0x475a,row.phase[0],16);memcpy(row.players[0],t,446);memcpy(row.players[1],s,446);memcpy(input,match,65536);
  uint32_t baseline_state[6];for(unsigned pass=0;pass<2;pass++){
   memcpy(match,input,65536);uint32_t flag=0xaabbcc00|v[4],floating=0x88776655;
   if(phase)memcpy(apply_args,v+4,36);else{uint32_t a[]={(uint32_t)t,(uint32_t)s,(uint32_t)&flag,v[5],v[6],v[7],(uint32_t)&floating,v[8]};memcpy(apply_args,a,32);}
   reset(v+12);apply_count=apply_depth=0;memset(apply_logs,0,sizeof(apply_logs));for(unsigned j=0;j<4;j++)put32(va(sites[j]+1),(uint32_t)(pass?(void*)apply_rng:va(0x90cfc0))-(uint32_t)va(sites[j]+5));
   unsigned short cw,sw0,sw1;__asm__ volatile("fnclex; fldcw %1; fnstsw %0":"=m"(sw0):"m"(modes[k%3]));apply_execute();__asm__ volatile("fnstcw %0; fnstsw %1":"=m"(cw),"=m"(sw1));if(!abi_ok||cw!=modes[k%3]||((sw0^sw1)&0x3800))die("apply ABI/CW/TOP");state(v+15);v[18]=flag;v[19]=floating;v[20]=match[0xf5c9]|((uint32_t)match[0xf5ff]<<8);v[21]=apply_count;
   memcpy(row.players[2],t,446);memcpy(row.players[3],s,446);memcpy(row.phase[1],match+0x475a,16);
   unsigned char footprint[65536];memcpy(footprint,match,65536);if(phase)memcpy(footprint+0x475a,input+0x475a,16);else{memcpy(footprint+0x4796,input+0x4796,446);if(!v[2])memcpy(footprint+0x6a6e,input+0x6a6e,446);footprint[0xf5c9]=input[0xf5c9];footprint[0xf5ff]=input[0xf5ff];}if(memcmp(footprint,input,65536))die("apply match footprint");
   if(!pass){memcpy(baseline,match,65536);memcpy(baseline_state,v+15,24);}else if(memcmp(baseline,match,65536)||memcmp(baseline_state,v+15,24))die("apply observer difference");
  }
  memcpy(row.draws,apply_logs,sizeof(apply_logs));if(fwrite(&row,sizeof(row),1,f)!=1)die("apply write");
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(f))die("apply close");return 0;
}
