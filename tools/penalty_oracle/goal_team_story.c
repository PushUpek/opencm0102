/* Full original006D4B70 in a private PE; early, qualification-excluded domain. */
#define ACTION_DIRECTION_PREFIX_NO_MAIN
#include "action_direction_prefix.c"
#pragma pack(push,1)
typedef struct{uint32_t v[32];Draw draw[3]; unsigned char flags[20];int16_t ratings[20];unsigned char current[8],stories[9][23];}TeamRow;
#pragma pack(pop)
static unsigned team_case;
static unsigned qual_count;
static void *qual_original;
static uint32_t __attribute__((thiscall)) qual_observer(void*self,void*club){
 qual_count++;typedef uint32_t(__attribute__((thiscall))*Fn)(void*,void*);return ((Fn)qual_original)(self,club);
}
static LONG CALLBACK team_fault(EXCEPTION_POINTERS*p){fprintf(stderr,"team fault case=%u code=%lx native=%lx\n",team_case,p->ExceptionRecord->ExceptionCode,(unsigned long)((uint32_t)p->ExceptionRecord->ExceptionAddress-(uint32_t)image+0x400000));ExitProcess(9);return 0;}
__attribute__((naked))static void team_execute(void){__asm__ volatile(
 "pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n"
 "movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n"
 "pushl $0\n pushl _arguments+4\n pushl _arguments\n movl _match_pointer,%ecx\n call *_entry\n movl %eax,_returned\n"
 "movl $0,_abi_ok\n cmpl _saved_sp,%esp\n jne 1f\n cmpl $0x12345678,%ebp\n jne 1f\n cmpl $0x23456789,%ebx\n jne 1f\n cmpl $0x3456789a,%esi\n jne 1f\n cmpl $0x456789ab,%edi\n jne 1f\n movl $1,_abi_ok\n"
 "1: popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
static uint32_t input_seed=0x6d4b70;
static uint32_t next_team(void){input_seed=input_seed*1664525u+1013904223u;return input_seed>>8;}
int main(int argc,char**argv){
 if(argc!=3||sizeof(TeamRow)!=523)die("team layout/usage");AddVectoredExceptionHandler(1,team_fault);image=map_image(argv[1]);entry=va(0x6d4b70);
 const uint32_t relocs[][2]={
#include "goal_team_early_relocations.inc"
#include "domestic_lookup_relocations.inc"
 };for(unsigned j=0;j<sizeof(relocs)/sizeof(*relocs);j++){uint32_t old=get32(va(relocs[j][0]));if(old!=relocs[j][1])die("team operand");put32(va(relocs[j][0]),(uint32_t)va(old));}
 unsigned char qual_entry[7];memcpy(qual_entry,va(0x48f150),7);if(memcmp(qual_entry,"\x51\x53\x55\x56\x57\x8b\xf9",7))die("qual observer fingerprint");
 unsigned char*t=VirtualAlloc(NULL,12,MEM_RESERVE|MEM_COMMIT,PAGE_EXECUTE_READWRITE);if(!t)die("qual trampoline");memcpy(t,qual_entry,7);t[7]=0xe9;put32(t+8,(uint32_t)va(0x48f157)-(uint32_t)(t+12));qual_original=t;
 unsigned char*match=calloc(1,65536),*before=malloc(65536),fixture[80],club[581],competition[4],other[4],league[181],secondary[8],special[12]={0};
 uint32_t league_table[1]={(uint32_t)league};if(!match||!before)die("team allocation");match_pointer=match;
 put32(va(0xadadfc),(uint32_t)league_table);put32(competition,7);put32(other,8);put32(va(0xae2378),1000);
 *(unsigned char*)va(0xae249e)|=1;*(unsigned char*)va(0xae2418)|=1;
 const uint32_t ids[]={0x9cf794,0x9cf684,0x9cf798,0x9cf6b0,0x9cf5d8,0x9cf548};for(unsigned j=0;j<6;j++)put32(va(ids[j]),20+j);
 const uint32_t sites[]={0x6d4ca2,0x6d4e92,0x6d4f6d,0x6d5063,0x6d515f,0x6d530b,0x6d53e6,0x6d552f,0x6d5678,0x6d56d3,0x6d5759,0x6d57b1,0x6d5854,0x6d5717,0x6d5882,0x6d5897};
 FILE*f=fopen(argv[2],"wb");uint32_t header[]={0x33544547,19968,523};if(!f||fwrite(header,4,3,f)!=3)die("team header");
 unsigned short saved,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(saved));
 for(unsigned k=0;k<19968;k++){
  team_case=k;unsigned profile=k/3;TeamRow row={0};uint32_t*v=row.v;
  v[0]=(unsigned[]){24,53,64}[k%3];v[1]=0x21a3+profile%13;v[2]=next_team()%2;v[3]=profile%17==0;v[4]=profile%29!=0;v[5]=profile%31!=0;v[6]=profile%3==0;
  v[7]=profile%3!=0;v[8]=profile%3!=1;v[9]=0;v[7]=v[8]=1;
  v[10]=next_team()%5;v[11]=next_team()%5;v[12]=profile%5?255:next_team()%4;v[13]=next_team()%4;
  v[14]=(uint32_t[]){3,7,72,1000}[profile%4];v[15]=(unsigned[]){0,4,0x4000}[profile%3];v[16]=(unsigned[]){495,990,1016}[profile%3];v[17]=profile*37%1101;
  v[18]=0x12345678+profile*7919;v[19]=(unsigned[]){0,50999,50998,profile*53%51000}[profile%4];v[20]=profile*17%32768;
  memset(fixture,0,sizeof(fixture));memset(club,0,sizeof(club));memset(league,0,sizeof(league));
  put32(fixture+0x14,v[4]?(uint32_t)competition:0);put32(fixture+0x1c,(uint32_t)club);put32(fixture+0x20,(uint32_t)club);
  put16(fixture+0x30,v[14]);put16(fixture+0x38,v[15]);fixture[0x4b]=v[12];fixture[0x4c]=v[13];
  put32(club+0x57,v[5]?(uint32_t)competition:(uint32_t)other);put32(club+0x1db,v[6]?0:1);
  put32(league+4,(uint32_t)competition);league[0x30]=255;league[0x44]=255;
  put32(secondary+4,v[9]?(uint32_t)competition:(uint32_t)other);put32(va(0xb74434),v[7]?(uint32_t)special:0);put32(va(0xae2c74),v[8]?(uint32_t)secondary:0);
  memset(match,0,65536);put32(match+0x4792,(uint32_t)fixture);put16(match+0x8ed0,v[17]);put16(match+0x8ed4,v[16]);match[0xf5bd]=v[10];match[0xf5f3]=v[11];put32(match+4*(v[1]+v[2]*1000)-0x7ae2,v[3]);memcpy(before,match,65536);
  unsigned char stats[0x56a]={0},standing[0x76]={0};
  v[27]=profile%5!=0;v[28]=profile%8;v[29]=profile%16;v[30]=profile/8%8;v[31]=profile/16%16;
  put32(club,537);put32(standing,537);put32(standing+0x19,v[28]);put32(standing+0x41,v[29]);put32(standing+0x2d,v[30]);put32(standing+0x55,v[31]);
  put32(stats+0xc,(uint32_t)standing);put32(stats+0x14,1);stats[0x18]=255;put32(league+8,v[27]?(uint32_t)stats:0);
  unsigned char date[8]={0};put16(date,profile%365);put16(date+2,2001);memcpy(va(0xae2c90),date,8);memcpy(row.current,date,8);
  for(unsigned j=0;j<20;j++){row.flags[j]=j<profile%21?255:0;row.ratings[j]=(int16_t)(6000+(profile*31+j*19)%3001);unsigned char*p=match+0x4796+(v[2]*20+j)*446;p[0x19]=row.flags[j];put16(p+0x35,(uint16_t)row.ratings[j]);}
  const uint16_t kinds[]={0x3f,0x40,0x41,0x5c,0x5f,0x60,0x61,0x62,0x63};
  for(unsigned j=0;j<9;j++){unsigned char*r=row.stories[j];put16(r,(uint16_t)(int16_t)((int)(profile%365)-40+(int)j*5));put16(r+2,(uint16_t)(2000+(profile/101)%3));put32(r+8,0xffffffff);put32(r+12,537);put16(r+17,kinds[j]);put32(r+19,0xffffffff);}
  uint32_t registry[]={ (uint32_t)row.stories,9,9 };put32(va(0xb6b7c8),(uint32_t)registry);memcpy(before,match,65536);
  uint32_t baseline[4];
  for(unsigned pass=0;pass<2;pass++){
   reset(v+18);count=qual_count=0;memset(logs,0,sizeof(logs));arguments[0]=v[2];arguments[1]=v[1];
   memcpy(va(0x48f150),qual_entry,7);if(pass){*(unsigned char*)va(0x48f150)=0xe9;put32(va(0x48f151),(uint32_t)qual_observer-(uint32_t)va(0x48f155));memset(va(0x48f155),0x90,2);}
   for(unsigned j=0;j<sizeof(sites)/sizeof(*sites);j++)put32(va(sites[j]+1),(uint32_t)(pass?(void*)observe:va(0x90cfc0))-(uint32_t)va(sites[j]+5));
   uint32_t seh0,seh1;unsigned short cw,sw0,sw1;__asm__ volatile("movl %%fs:0,%0;fnclex;fldcw %2;fnstsw %1":"=r"(seh0),"=m"(sw0):"m"(modes[k%3]));team_execute();__asm__ volatile("movl %%fs:0,%0;fnstcw %1;fnstsw %2":"=r"(seh1),"=m"(cw),"=m"(sw1));
   if(!abi_ok||seh0!=seh1||cw!=modes[k%3]||((sw0^sw1)&0x3800)||memcmp(match,before,65536))die("team ABI/SEH/CW/TOP/footprint/return");
   state(v+21);v[24]=returned;v[25]=count;v[26]=qual_count;
   uint32_t now[]={v[21],v[22],v[23],v[24]};if(!pass)memcpy(baseline,now,sizeof(now));else if(memcmp(baseline,now,sizeof(now)))die("team observer");
  }
  if(count>3)die("team draw count");memcpy(row.draw,logs,sizeof(row.draw));if(fwrite(&row,sizeof(row),1,f)!=1)die("team row");
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(f))die("team close");return 0;
}
