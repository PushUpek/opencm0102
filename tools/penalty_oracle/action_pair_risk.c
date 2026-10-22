/* Continuous original both-player risk, with pointer aliases and shared scratch. */
#define ACTION_FIRST_RISK_NO_MAIN
#include "action_first_risk.c"
#pragma pack(push,1)
typedef struct {uint32_t field,info2d,info34,id,info_present,limit,club24,club39;unsigned char before[31],after[31];} PairPlayer;
typedef struct {
 uint32_t locals[6],rng[3];unsigned char scratch[8],row[31];
 uint32_t returned,hint,lookup_calls,class_calls,hint_calls,copy_calls,elapsed;
} PairSeam;
typedef struct {
 uint32_t id,precision,link;PairPlayer players[2];uint32_t before[3],after[3];
 unsigned char current[8],scratch_before[8],scratch_after[8],injury_bytes[9];
 uint32_t first_locals[6],first_rng[3];unsigned char first_scratch[8],first_row[31];
 uint32_t locals[6],tokens[2],hints[2],lookup_calls[2],class_calls[2],hint_calls[2],copy_calls[2],elapsed[2],count;
 SeverityDraw draws[12];
} PairRow;
#pragma pack(pop)
static PairSeam seam;static SeverityDraw pair_draws[12];static uint32_t pair_count;
__attribute__((used)) static void *pair_back;
static unsigned char *pair_first_row,*pair_injuries;
static int __cdecl pair_observe(int bound){
 if(pair_count>=12)die("pair RNG capacity");SeverityDraw *d=pair_draws+pair_count++;d->site=(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5;d->bound=bound;state(d->before);
 d->result=((int (__cdecl*)(int))va(0x90cfc0))(bound);state(d->after);return d->result;
}
__attribute__((used,noinline)) static void pair_capture_first(const unsigned char *frame){
 capture(frame);memcpy(seam.locals,values,24);state(seam.rng);memcpy(seam.scratch,va(0xae2428),8);memcpy(seam.row,pair_first_row,31);
 seam.returned=risk_returned;seam.hint=risk_hint&255;seam.lookup_calls=lookups;seam.class_calls=classes;seam.hint_calls=hints;seam.copy_calls=copies;seam.elapsed=risk_elapsed;
 risk_returned=risk_hint=risk_elapsed=0;
}
__attribute__((naked)) static void pair_first_boundary(void){__asm__ volatile(
 "pushfl\n pushal\n leal 36(%esp),%eax\n pushl %eax\n call _pair_capture_first\n addl $4,%esp\n popal\n popfl\n"
 "movl 0x34(%esp),%ebx\n testl %ebx,%ebx\n jmp *_pair_back");}
static uint32_t pair_token(uint32_t p){if(!p)return 0;uint32_t off=p-(uint32_t)pair_injuries;if(off%48||off>=9*48)die("pair returned pointer");return off/48+1;}
static const uint32_t pair_fields[]={0,0x80000000,0x2f800000,0xaf800000,0x3f800000,0xbf800000,0x45fa0000,0xc5fa0000,0xc5f9ffff,0xc5fa0001,0x47000000,0xc7000000,0x461c4000,0xc61c4000,0x459c4000,0xc59c4000,0x3dcccccd,0xbdcccccd,0x461c3fff,0x461c4001,0x46400000,0x46000000,0x43fa0000,0x43f9ffff,0x43fa0001,0x459c3fff,0x459c4001,0x45dddfff,0x45dde000,0x45dde001,0xc5f9fffe,0xc5fa0002};
static void pair_fixture(PairPlayer *p,const unsigned char *current,uint32_t v,uint32_t group,unsigned side){
 uint32_t scenario=side?(v/7+group*3)%8:(v+group)%8;
 p->field=pair_fields[side?(group*7+v%4)%32:group];p->info2d=(uint32_t)(int32_t)(int8_t)(side?v*73+113:v);p->info34=(uint32_t)(int32_t)(int8_t)(v*73+side*11);p->id=scenario==4?8+side:2+side;p->info_present=scenario!=3;p->limit=8;p->club24=scenario==1||scenario==7;p->club39=scenario==2;
 memset(p->before,0xa5,31);put16(p->before,(uint16_t)((v*37+99+side*7)%366));put16(p->before+2,(uint16_t)(get32(current+2)&65535)-(v%4));put32(p->before+4,0x55667788+side);
 if(scenario==1||scenario==2||scenario==7)memcpy(p->before,current,4);
 put16(p->before+8,(uint16_t[]){0,3999,7000,9001,10000,32767,32768,65535}[(v+side)%8]);put16(p->before+10,(uint16_t)(v*31+side));put16(p->before+12,(uint16_t)(v*17+side));
 put32(p->before+14,scenario==1||scenario==2||scenario==3?(v+side)%9:scenario==5?9:scenario==6?0xfffffffe:0xffffffff);
 p->before[18]=(unsigned char)(v*13+side*29);p->before[19]=(unsigned char)(v*31+side*17);p->before[30]=(unsigned char)(v*73+19+side);
}
static void pair_graph(unsigned char *player,unsigned char *staff,unsigned char *info,const PairPlayer *p){
 put32(player+0x4d,p->field);put32(player+0x69,(uint32_t)staff);put32(player+0x6d,(uint32_t)info);
 put32(staff,p->id);put32(staff+0x24,p->club24);put32(staff+0x39,p->club39);put32(staff+0x61,p->info_present?(uint32_t)info:0);info[0x2d]=(unsigned char)p->info2d;info[0x34]=(unsigned char)p->info34;
}
int main(int argc,char **argv){
 if(argc!=3||sizeof(PairRow)!=896||sizeof(PairPlayer)!=94)die("pair usage/layout");image=map_image(argv[1]);
 const uint32_t relocs[][2]={
#include "action_pair_risk_relocations.inc"
 };for(unsigned i=0;i<sizeof(relocs)/sizeof(*relocs);i++){if(get32(va(relocs[i][0]))!=relocs[i][1])die("pair relocation");put32(va(relocs[i][0]),(uint32_t)va(relocs[i][1]));}
 entry=va(0x6cfe10);lookup_entry=va(0x62ed70);kind_entry=va(0x62ec00);hint_entry=va(0x62ece0);date_copy_entry=va(0x417c10);risk_tail_back=va(0x62cb3c);pair_back=va(0x6cffc4);
 if(memcmp(va(0x6cffbe),"\x8b\x5c\x24\x34\x85\xdb",6)||memcmp(va(0x6d00db),"\x85\xf6\x74\x28\xd9\x46\x4d",7))die("pair boundaries");risk_jump(0x6cffbe,pair_first_boundary);risk_jump(0x6d00db,risk_boundary);
 unsigned char tail_bytes[7];memcpy(tail_bytes,va(0x62cb35),7);if(memcmp(tail_bytes,"\x8b\x54\x24\x20\x8a\x43\x1e",7))die("pair recovery tail");
 unsigned char *arena=VirtualAlloc((void*)0x20000000,65536,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE),*snapshot=malloc(65536),*baseline=malloc(65536),*check=malloc(65536);
 if(arena!=(void*)0x20000000||!snapshot||!baseline||!check)die("pair arena");
 unsigned char *p0=arena+0x1000,*p1=arena+0x1200,*m0=arena+0x2000,*m1=arena+0x2100,*i0=arena+0x3000,*i1=arena+0x3100,*manager=arena+0x4000,*rows=arena+0x4100;pair_injuries=arena+0x5000;pair_first_row=rows+2*31;
 const uint32_t rng_sites[]={0x6cfe35,0x6cfe3b,0x6cfe50,0x6cfe5e,0x6cfe64,0x6cfe74,0x6cfe7a,0x6cfe8c,0x6cfe9a,0x6cfea0,0x6cfee7,0x6cfff9};
 for(unsigned j=0;j<12;j++)if(rng_sites[j]+5+(int32_t)get32(va(rng_sites[j]+1))!=0x90cfc0)die("pair RNG target");
 FILE *out=fopen(argv[2],"wb");if(!out)die("pair output");uint32_t header[]={0x31524b50,24576,896,3328};fwrite(header,4,4,out);fwrite(va(0x9e7459),1,3328,out);
 unsigned short saved,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(saved));
 for(uint32_t k=0;k<24576;k++){
  uint32_t v=k/3,group=v/256;PairRow row;memset(&row,0,sizeof(row));row.id=k;row.precision=(uint32_t[]){24,53,64}[k%3];row.link=v/8%4;
  put16(row.current,(uint16_t)(v%366));put16(row.current+2,(uint16_t[]){1900,2000,2001,2100}[group%4]);put32(row.current+4,0x81230000^v);put32(row.scratch_before,0x24681357);put32(row.scratch_before+4,0x55aa7711);
  pair_fixture(row.players,row.current,v,group,0);pair_fixture(row.players+1,row.current,v,group,1);
  if(row.link==2)row.players[1]=row.players[0];
  if(row.link==3){uint32_t field=row.players[1].field,info=row.players[1].info2d;row.players[1]=row.players[0];row.players[1].field=field;row.players[1].info2d=info;}
  row.before[0]=0x8ab91234+v;row.before[1]=(uint32_t[]){0,50999,50998,50995,(v*53)%51000}[v%5];row.before[2]=(v*17)%32768;
  memset(arena,0x5a,65536);pair_graph(p0,m0,i0,row.players);pair_graph(p1,m1,i1,row.players+1);if(row.link==3)put32(p1+0x69,(uint32_t)m0);
  put32(manager,(uint32_t)rows);put32(manager+4,(uint32_t)pair_injuries);put32(manager+8,8);memcpy(rows+2*31,row.players[0].before,31);memcpy(rows+3*31,row.players[1].before,31);
  for(unsigned j=0;j<9;j++)pair_injuries[j*48]=row.injury_bytes[j]=(unsigned char)(v*37+group*11+j*23);
  memcpy(snapshot,arena,65536);args[0]=(uint32_t)p0;args[1]=v*0x1973;args[2]=row.link==0?0:(uint32_t)(row.link==2?p0:p1);args[3]=~(v*0x1337);args[4]=v*17;
  uint32_t baseline_rng[3],baseline_locals[6];unsigned char baseline_scratch[8],baseline_seam[75];
  for(unsigned pass=0;pass<2;pass++){
   memcpy(arena,snapshot,65536);reset_rng(row.before);memset(pair_draws,0,sizeof(pair_draws));memset(&seam,0,sizeof(seam));pair_count=captures=lookups=classes=hints=copies=risk_elapsed=risk_returned=risk_hint=0;
   memset(va(0xb63d08),0x83,48);*(unsigned char*)va(0xb63d10)=7;put32(va(0xb63d28),(uint32_t)manager);unsigned char static_before[48];memcpy(static_before,va(0xb63d08),48);put32(va(0xae2364),8);*(unsigned char*)va(0xae249d)=1;memcpy(va(0xae2428),row.scratch_before,8);memcpy(va(0xae2c90),row.current,8);
   for(unsigned j=0;j<12;j++)patch_rng(rng_sites[j],pass?(void*)pair_observe:va(0x90cfc0));
   const uint32_t lookup_sites[]={0x6cfec2,0x6cffd4},kind_sites[]={0x6cfedc,0x6cffee},hint_sites[]={0x6cff72,0x6cff85,0x6d008f,0x6d00a2};
   for(unsigned j=0;j<2;j++){patch_rng(lookup_sites[j],pass?(void*)lookup_observer:lookup_entry);patch_rng(kind_sites[j],pass?(void*)kind_observer:kind_entry);}for(unsigned j=0;j<4;j++)patch_rng(hint_sites[j],pass?(void*)hint_observer:hint_entry);
   patch_rng(0x62cddb,pass?(void*)date_observer:date_copy_entry);memcpy(va(0x62cb35),tail_bytes,7);if(pass)risk_jump(0x62cb35,risk_tail_observer);
   unsigned short cw,sw0,sw1;uint32_t seh0,seh1;__asm__ volatile("fnclex; fldcw %2; fnstsw %0; movl %%fs:0,%1":"=m"(sw0),"=r"(seh0):"m"(modes[k%3]));execute();__asm__ volatile("fnstcw %0; fnstsw %1; movl %%fs:0,%2":"=m"(cw),"=m"(sw1),"=r"(seh1));
   if(!abi_ok||captures!=2||cw!=modes[k%3]||((sw0^sw1)&0x3800)||seh0!=seh1)die("pair ABI/CW/TOP/SEH");state(row.after);if(memcmp(static_before,va(0xb63d08),48)||memcmp(row.current,va(0xae2c90),8))die("pair static write");
   if(!pass){memcpy(baseline,arena,65536);memcpy(baseline_rng,row.after,12);memcpy(baseline_locals,values,24);memcpy(baseline_scratch,va(0xae2428),8);memcpy(baseline_seam,&seam,75);}else if(memcmp(baseline,arena,65536)||memcmp(baseline_rng,row.after,12)||memcmp(baseline_locals,values,24)||memcmp(baseline_scratch,va(0xae2428),8)||memcmp(baseline_seam,&seam,75))die("pair observer difference");
   memcpy(check,arena,65536);for(unsigned j=2;j<4;j++){memcpy(check+0x4100+j*31,snapshot+0x4100+j*31,12);memcpy(check+0x4100+j*31+14,snapshot+0x4100+j*31+14,4);}if(memcmp(check,snapshot,65536))die("pair write footprint");
  }
  memcpy(row.players[0].after,rows+2*31,31);memcpy(row.players[1].after,rows+(row.link>=2?2:3)*31,31);memcpy(row.first_locals,seam.locals,24);memcpy(row.first_rng,seam.rng,12);memcpy(row.first_scratch,seam.scratch,8);memcpy(row.first_row,seam.row,31);memcpy(row.scratch_after,va(0xae2428),8);memcpy(row.locals,values,24);
  row.tokens[0]=pair_token(seam.returned);row.tokens[1]=pair_token(risk_returned);row.hints[0]=seam.hint;row.hints[1]=risk_hint&255;row.lookup_calls[0]=seam.lookup_calls;row.lookup_calls[1]=lookups-seam.lookup_calls;row.class_calls[0]=seam.class_calls;row.class_calls[1]=classes-seam.class_calls;row.hint_calls[0]=seam.hint_calls;row.hint_calls[1]=hints-seam.hint_calls;row.copy_calls[0]=seam.copy_calls;row.copy_calls[1]=copies-seam.copy_calls;row.elapsed[0]=seam.elapsed;row.elapsed[1]=risk_elapsed;row.count=pair_count;memcpy(row.draws,pair_draws,sizeof(pair_draws));
  if(fwrite(&row,sizeof(row),1,out)!=1)die("pair row write");
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(out))die("pair close");return 0;
}
