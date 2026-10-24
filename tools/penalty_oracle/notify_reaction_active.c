/* Original notification message preparation; dispatcher is a capture boundary. */
#define main unused_penalty_main
#include "main.c"
#undef main
__attribute__((used)) static void *entry;
__attribute__((used)) static uint32_t manager[4],first,kind,route,extra,result,saved_sp,abi_ok;
__attribute__((used)) static unsigned char *staff;
__attribute__((naked)) static void execute(void){__asm__ volatile(
 "pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n"
 "movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n"
 "pushl _extra\n pushl _route\n pushl _kind\n pushl _first\n pushl _staff\n movl $_manager,%ecx\n call *_entry\n movl %eax,_result\n movl $0,_abi_ok\n"
 "cmpl _saved_sp,%esp\n jne 1f\n cmpl $0x12345678,%ebp\n jne 1f\n cmpl $0x23456789,%ebx\n jne 1f\n"
 "cmpl $0x3456789a,%esi\n jne 1f\n cmpl $0x456789ab,%edi\n jne 1f\n movl $1,_abi_ok\n"
 "1: movl _saved_sp,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}


static unsigned char *image,message[222];static uint32_t captures;static void *expected_club,*expected_nation;static uint32_t expected_nation_id;
static uint32_t __attribute__((thiscall)) capture(void *self,const void *msg,void *club,uint32_t zero,void *nation,uint32_t nation_id,uint32_t route_value){
 (void)self;if(club!=expected_club||zero||nation!=expected_nation||nation_id!=expected_nation_id||route_value!=route)die("handoff arguments");memcpy(message,msg,222);captures++;return 1;
}
static void put32(void *p,uint32_t v){memcpy(p,&v,4);}
static void __cdecl forbidden(void){die("excluded notification branch");}
static void hook(uint32_t a,void *fn){unsigned char *p=image+a-0x400000;*p=0xe9;put32(p+1,(uint32_t)fn-(uint32_t)(p+5));}
static void rebase_rng(uint32_t start,uint32_t end,uint32_t old,unsigned expected){unsigned count=0;for(uint32_t a=start;a+4<=end;a++){uint32_t v;memcpy(&v,image+a-0x400000,4);if(v==old){put32(image+a-0x400000,(uint32_t)(image+old-0x400000));count++;a+=3;}}if(count!=expected)die("RNG relocation count");}
static uint32_t get32(const void*p){uint32_t v;memcpy(&v,p,4);return v;}
static uint32_t rngindex(void){return (get32(image+0x9e1f60)-(uint32_t)(image+0x6a2454))/4;}
#pragma pack(push,1)
typedef struct{uint32_t site;int32_t bound,result;uint32_t before,after;}Draw;
typedef struct{uint32_t in[12],out[6];Draw draws[16];unsigned char message[222],tables[880];uint32_t profile,rel_before[12],rel_after[12],scenario,crt,resolved;int32_t lookup_count,map_index;uint32_t active[10],after[8];}Row;
#pragma pack(pop)
static Draw draws[16];static uint32_t draw_count;
static int __cdecl observe(int bound){if(draw_count>=16)die("trace overflow");Draw*d=draws+draw_count++;d->site=(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5;d->bound=bound;d->before=rngindex();d->result=((int(__cdecl*)(int))(image+0x50cfc0))(bound);d->after=rngindex();return d->result;}
static uint32_t helper_trace;
static void mark(unsigned n){helper_trace=(helper_trace<<4)|n;}
static int __cdecl positive_test(void*a,void*b){mark(1);return ((int(__cdecl*)(void*,void*))(image+0x147840))(a,b);}
static void __cdecl positive_remove(void*a,void*b){mark(2);((void(__cdecl*)(void*,void*))(image+0x147c50))(a,b);}
static void __cdecl positive_insert(void*a,void*b,int c){mark(3);((void(__cdecl*)(void*,void*,int))(image+0x147a10))(a,b,c);}
static int __cdecl negative_test(void*a,void*b){mark(4);return ((int(__cdecl*)(void*,void*))(image+0x147810))(a,b);}
static void __cdecl negative_remove(void*a,void*b){mark(5);((void(__cdecl*)(void*,void*))(image+0x147c10))(a,b);}
static void __cdecl negative_insert(void*a,void*b,int c){mark(6);((void(__cdecl*)(void*,void*,int))(image+0x147af0))(a,b,c);}
static void *lookup_container,*lookup_players;static uint32_t resolved;
static void* __attribute__((thiscall)) lookup_observer(void*self,void*source){
 if(self!=lookup_container||source!=staff)die("lookup arguments");
 typedef void*(__attribute__((thiscall))*Fn)(void*,void*);
 void*p=((Fn)(image+0xcf5a0))(self,source);
 if(p&&(((uint32_t)p-(uint32_t)lookup_players)%80||((uint32_t)p-(uint32_t)lookup_players)>=640))die("resolved player pointer");
 resolved=p?((uint32_t)p-(uint32_t)lookup_players)/80:0xffffffff;
 return p;
}
static void *selected_player;static uint32_t removed_trace;
static void __attribute__((thiscall)) remove_observer(void*self,uint32_t mask){
 if(self!=selected_player)die("remove player argument");
 unsigned code=mask==0x20000?1:mask==0x20?2:mask==0x40?3:0;
 if(!code)die("remove mask");removed_trace=(removed_trace<<4)|code;
 typedef void(__attribute__((thiscall))*Fn)(void*,uint32_t);((Fn)(image+0x4674e0))(self,mask);
}
int main(int argc,char**argv){
 if(argc!=3||sizeof(Row)!=1686)die("usage/layout");image=map_image(argv[1]);entry=image+0x230ee0;
 const uint32_t relocs[][2]={
#include "notify_message_relocations.inc"
#include "notify_active_player_relocations.inc"
 };for(unsigned j=0;j<sizeof(relocs)/sizeof(*relocs);j++){if(get32(image+relocs[j][0]-0x400000)!=relocs[j][1])die("relocation");put32(image+relocs[j][0]-0x400000,(uint32_t)(image+relocs[j][1]-0x400000));}
 rebase_rng(0x4cf5a0,0x4cf5e2,0xae2364,1);rebase_rng(0x4cf5a0,0x4cf5e2,0xae2d0c,1);
 rebase_rng(0x9469fa,0x946a23,0xad6c30,3);
 const uint32_t vars[]={0xde1f60,0xde2798,0xde1f5c,0xaa2454,0xad4130,0x970a70};const unsigned counts[]={7,2,3,4,2,1};for(unsigned j=0;j<6;j++)rebase_rng(0x90cfc0,0x90d126,vars[j],counts[j]);
 hook(0x786090,capture);hook(0x7875e0,forbidden);
 const uint32_t excluded[]={0x419840,0x866f60,0x8c5450,0x4d9460,0x944cff,0x90d130,0x944c9f,0x5e8290};for(unsigned j=0;j<8;j++)hook(excluded[j],forbidden);
 unsigned char staff_arena[880],staff_arena_before[880];
 unsigned char club[581],person[110],source_rel[128],manager_rel[128],names[3][64],tables[880],players[640],aux[80];uint32_t container[1];
 unsigned char cb[581],pb[110],sr[128],mr[128],nb[192],tb[880],plb[640],ab[80],sb[110];
 FILE*out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x3141524e,10240,1686};fwrite(header,4,3,out);fwrite(image+0x6a2454,4,51000,out);
 const uint32_t sites[]={0x63101e,0x631073,0x63107c,0x6310a5,0x6310ae,0x6310d4,0x6310dd,0x631107,0x631178,0x6311fb,0x631204,0x631216,0x547ab2};
 const uint32_t hs[]={0x63114d,0x631161,0x63118f},ht[]={0x547840,0x547c50,0x547a10};void*obs[]={positive_test,positive_remove,positive_insert};
 const uint32_t masks[]={0x20000,0x20,0x40};const uint32_t methods[]={0x63108f,0x6310be,0x6310ed};
 const unsigned char attrs[]={128,255,0,1,2,4,5,10,11,15,16,19,20,21,100,127};
 const unsigned char morale[]={128,129,140,141,155,156,157,255,0,84,85,86,99,100,126,127};
 for(uint32_t k=0;k<10240;k++){
  Row row={0};row.scenario=k/1024;row.profile=k%20;row.crt=0x12345678;row.lookup_count=8;row.map_index=k%8;
  row.in[0]=k;row.in[1]=(k&1)?0:255;row.in[2]=81;row.in[3]=k%8;row.in[4]=attrs[(k/16+k)%16];row.in[5]=attrs[k%16];row.in[6]=attrs[(k/64+k)%16];row.in[7]=k%256;row.in[8]=255;row.in[9]=k%256;row.in[10]=k*37%50980;row.in[11]=k*131%32768;
  row.active[0]=row.scenario<3?masks[row.scenario]:row.scenario==4||row.scenario==6||row.scenario==7?0:0x80020160;
  row.active[1]=attrs[(k/32+k)%16];row.active[2]=morale[k%16];row.active[3]=attrs[(k/16)%16];row.active[4]=(uint16_t[]){0,7250,7251,32767,32768,65535}[k%6];row.active[5]=row.scenario==8;
  row.active[6]=masks[(k/8)%3];row.active[7]=masks[(k/24+1)%3];row.active[8]=k*73;row.active[9]=k*131;
  if(row.scenario==5){row.active[0]=0x80020160;row.active[1]=127;row.in[4]=127;}
  if(row.scenario==7)row.active[1]=0;
  if(row.scenario==9){row.active[0]=0x80020160;row.active[1]=127;row.in[4]=127;row.in[10]=50999-k%12;}
  for(unsigned pass=0;pass<2;pass++){
   memset(tables,0x69,880);tables[row.in[3]*31+0x12]=row.in[7];tables[row.in[3]*31+0x13]=row.in[8];unsigned char *map=tables+248+row.in[3]*79;map[12]=row.in[9];put32(map,(uint32_t)row.map_index);put32(map+0x37,row.active[6]);put32(map+0x4b,row.active[7]);put32(map+0x27,row.active[8]);put32(map+0x3b,row.active[9]);
   memset(club,0x69,581);memset(person,0x69,110);memset(source_rel,0x69,128);memset(manager_rel,0x69,128);memset(names,0x69,192);memset(players,0x39,640);memset(aux,0x77,80);memset(staff_arena,0x69,880);staff=staff_arena+row.in[3]*110;memset(staff,0x5a,110);
   unsigned char*player=players+row.map_index*80;selected_player=player;unsigned char*auxptr=row.active[5]?player:aux;
   for(unsigned j=0;j<8;j++)players[j*80+0x35]=5;put32(player,row.in[3]);put32(player+0x45,row.active[0]);player[0x44]=row.active[2];auxptr[0x44]=row.active[5]?row.active[2]:row.active[3];memcpy(auxptr+0xb,row.active+4,2);
   put32(club+0x53,0);put32(club+0xcf,row.profile?(uint32_t)person:0);put32(person+0x65,row.profile==2?0:(uint32_t)manager_rel);
   const uint32_t patterns[8][6]={{0,0,0,0,0,0},{2,0,0,0,0,0},{0,0,0,2,0,0},{3,0,0,3,0,0},{3,3,0,3,3,0},{3,3,3,3,3,3},{2,2,2,2,2,2},{1,2,3,1,2,3}};
   for(unsigned j=0;j<12;j++){uint32_t token=j<6?patterns[row.profile%8][j]:0;if(j>=6){unsigned off=j-6;if((row.profile%4==1||row.profile%4==3)&&off==3)token=1;}row.rel_before[j]=token;put32((j<6?source_rel:manager_rel)+0x1c+(j%6)*4,token==1?(uint32_t)staff:token==2?(uint32_t)person:token==3?(uint32_t)names:0);}
   put32(staff,row.in[3]);for(unsigned j=0;j<3;j++){put32(staff+4+j*4,(uint32_t)names[j]);put32(names[j]+0x33,100+j);}put32(staff+0x39,(uint32_t)club);put32(staff+0x61,(uint32_t)auxptr);put32(staff+0x65,row.profile==1?0:(uint32_t)source_rel);put32(staff+0x1a,0);staff[0x59]=row.in[4];staff[0x57]=row.in[5];staff[0x5d]=row.in[6];staff[0x5b]=row.active[1];
   container[0]=(uint32_t)players;lookup_container=container;lookup_players=players;
   put32(image+0x6e1050,(uint32_t)container);put32(image+0x6e2364,8);put32(image+0x6e23bc,(uint32_t)staff_arena);put32(image+0x6e23b4,0);put32(image+0x6e1080,0);put32(image+0x6d9c6c,0);
   memcpy(cb,club,581);memcpy(pb,person,110);memcpy(sr,source_rel,128);memcpy(mr,manager_rel,128);memcpy(nb,names,192);memcpy(tb,tables,880);memcpy(plb,players,640);memcpy(ab,aux,80);memcpy(sb,staff,110);memcpy(staff_arena_before,staff_arena,880);
   manager[0]=(uint32_t)tables;put32(image+0x6e2d0c,(uint32_t)(tables+248));memset(image+0x6e2c90,0x37,8);image[0x6e2c88]=0x42;
   put32(image+0x9e1f60,(uint32_t)(image+0x6a2454+row.in[10]*4));put32(image+0x9e2798,(uint32_t)(image+0x6d4130));put32(image+0x9e1f5c,row.in[11]);put32(image+0x6d6c30,row.crt);
   for(unsigned j=0;j<13;j++){if(image[sites[j]-0x400000]!=0xe8)die("RNG call fingerprint");put32(image+sites[j]-0x400000+1,(uint32_t)(pass?(void*)observe:(void*)(image+0x50cfc0))-(uint32_t)(image+sites[j]-0x400000+5));}
   for(unsigned j=0;j<3;j++){put32(image+hs[j]-0x400000+1,(uint32_t)(pass?obs[j]:(void*)(image+ht[j]-0x400000))-(uint32_t)(image+hs[j]-0x400000+5));put32(image+methods[j]-0x400000+1,(uint32_t)(pass?(void*)remove_observer:(void*)(image+0x4674e0))-(uint32_t)(image+methods[j]-0x400000+5));}
   put32(image+0x231040,(uint32_t)(pass?(void*)lookup_observer:(void*)(image+0xcf5a0))-(uint32_t)(image+0x231044));resolved=0xffffffff;
   first=row.in[1];kind=81;route=1;extra=0;expected_club=club;expected_nation=NULL;expected_nation_id=0;captures=draw_count=helper_trace=removed_trace=0;memset(draws,0,sizeof(draws));memset(message,0xa5,222);
   unsigned short cw0,cw1,sw0,sw1;uint32_t seh0,seh1;__asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw0),"=m"(sw0),"=r"(seh0));execute();__asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw1),"=m"(sw1),"=r"(seh1));
   if(!abi_ok||cw0!=cw1||((sw0^sw1)&0x3800)||seh0!=seh1||captures!=1||memcmp(club,cb,581)||memcmp(person,pb,110)||memcmp(manager_rel,mr,128)||memcmp(names,nb,192))die("ABI/source/capture");
   for(unsigned j=0;j<880;j++){unsigned p=row.in[3]*110;if(j!=p+0x57&&j!=p+0x59&&j!=p+0x5d&&staff_arena[j]!=staff_arena_before[j])die("staff arena guard");}
   for(unsigned j=0;j<110;j++)if(j!=0x57&&j!=0x59&&j!=0x5d&&staff[j]!=sb[j])die("source guard");
   for(unsigned j=0;j<640;j++)if((j<(unsigned)row.map_index*80+0x44||j>(unsigned)row.map_index*80+0x48)&&players[j]!=plb[j])die("player guard");
   for(unsigned j=0;j<80;j++)if(j!=0x44&&aux[j]!=ab[j])die("aux guard");
   for(unsigned j=0;j<128;j++)if((j<0x1c||j>=0x34)&&source_rel[j]!=sr[j])die("relation guard");
   for(unsigned j=0;j<880;j++){unsigned p=248+row.in[3]*79;if((j<p+0x27||j>=p+0x2b)&&(j<p+0x37||j>=p+0x3f)&&(j<p+0x4b||j>=p+0x4f)&&tables[j]!=tb[j])die("table guard");}
   uint32_t normalized[12];for(unsigned j=0;j<12;j++){uint32_t v=get32((j<6?source_rel:manager_rel)+0x1c+(j%6)*4);normalized[j]=v==(uint32_t)staff?1:v==(uint32_t)person?2:v==(uint32_t)names?3:v==0?0:99;if(normalized[j]==99)die("relation pointer");}
   uint32_t cached=get32(image+0x6e1080);if(cached&&cached!=(uint32_t)player)die("cached lookup");
   uint32_t values[]={staff[0x57],staff[0x59],staff[0x5d],player[0x44],auxptr[0x44],get32(player+0x45),cached?1:0,removed_trace};uint32_t state[]={captures,rngindex(),get32(image+0x9e1f5c),get32(image+0x6d6c30)};
   if(!pass){memcpy(row.out,state,16);memcpy(row.message,message,222);memcpy(row.tables,tables,880);memcpy(row.rel_after,normalized,48);memcpy(row.after,values,7*4);}else{
    if(memcmp(row.out,state,16)||memcmp(row.message,message,222)||memcmp(row.tables,tables,880)||memcmp(row.rel_after,normalized,48)||memcmp(row.after,values,7*4))die("observer changed state");
    row.resolved=resolved;row.out[4]=draw_count;row.out[5]=helper_trace;row.after[7]=removed_trace;memcpy(row.draws,draws,sizeof(draws));
   }
  }
  if(fwrite(&row,sizeof(row),1,out)!=1)die("write");
 }
 if(fclose(out))die("close");VirtualFree(image,0,MEM_RELEASE);return 0;
}
