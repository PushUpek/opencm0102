/* Full867240/8674E0 across fifty bounded guard/event/method domains. */
#define main unused_penalty_main
#include "main.c"
#undef main
static unsigned char *image;
static uint32_t get32(const void*p){uint32_t v;memcpy(&v,p,4);return v;}
static void put32(void*p,uint32_t v){memcpy(p,&v,4);}
static void hook(uint32_t a,void*fn){unsigned char*p=image+a-0x400000;*p=0xe9;put32(p+1,(uint32_t)fn-(uint32_t)(p+5));}
static void __cdecl forbidden(void){die("outside event domain");}
__attribute__((used)) static void *entry,*subject,*player_arg;
__attribute__((used)) static uint32_t prior,mode,saved_sp,abi_ok;
__attribute__((naked)) static void execute(void){__asm__ volatile(
"pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n movl _subject,%ecx\n pushl _prior\n cmpl $0,_mode\n jne 1f\n pushl _player_arg\n 1: call *_entry\n movl $0,_abi_ok\n cmpl _saved_sp,%esp\n jne 2f\n cmpl $0x12345678,%ebp\n jne 2f\n cmpl $0x23456789,%ebx\n jne 2f\n cmpl $0x3456789a,%esi\n jne 2f\n cmpl $0x456789ab,%edi\n jne 2f\n movl $1,_abi_ok\n 2: movl _saved_sp,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
static void*expected_club;static unsigned char*expected_source;
static void *lookup_root,*lookup_players,*lookup_context;static uint32_t baseline_cache;
static uint32_t lookup_calls,veto_calls,veto_value,gate_calls,gate_value;
static void*__attribute__((thiscall)) full_lookup_observer(void*self,void*source){
 if(self!=lookup_root||source!=expected_source)die("prefix lookup args");lookup_calls++;
 typedef void*(__attribute__((thiscall))*Fn)(void*,void*);return ((Fn)(image+0xcf5a0))(self,source);
}
static uint32_t __attribute__((thiscall)) full_veto_observer(void*self){
 if(self!=player_arg)die("veto args");veto_calls++;typedef uint32_t(__attribute__((thiscall))*Fn)(void*);veto_value=((Fn)(image+0x466f60))(self);return veto_value;
}
static uint32_t __attribute__((thiscall)) full_gate_observer(void*self,void*source,void*output){
 if(self!=lookup_context||source!=expected_source||output)die("gate args");gate_calls++;typedef uint32_t(__attribute__((thiscall))*Fn)(void*,void*,void*);gate_value=((Fn)(image+0x4c5450))(self,source,output);return gate_value;
}
static unsigned char captured[224];
static unsigned char queue[300*223],queue_before[300*223],baseline_queue[300*223],human[8*0xa6ef],human_before[8*0xa6ef];static uint32_t hm[2],qstate[5],partitions[16][3],partition_before[16][3],baseline_partitions[16][3],baseline_counter;static uint32_t event_calls,set_calls,update_calls,cleanup_calls,cleanup_order[8];

static uint32_t post_calls,render_calls,policy_calls,post_clubs[2],policy_values[2],render_results[2],baseline_text;
static unsigned char*post_expected_event;static void*secondary_club;
static void __attribute__((thiscall)) post_observer(void*self,void*person,void*club){
 if(self!=post_expected_event||person!=expected_source)die("post event/person arguments");
 if(post_calls>=2)die("post count");post_clubs[post_calls++]=club==expected_club?1:club==secondary_club?2:0;if(!post_clubs[post_calls-1])die("post club argument");
 typedef void(__attribute__((thiscall))*Fn)(void*,void*,void*);((Fn)(image+0x384100))(self,person,club);
}
static uint32_t __cdecl policy_observer(void*person){
 if(person!=(post_calls==1?expected_club:secondary_club)||policy_calls>=2)die("policy argument/count");typedef uint32_t(__cdecl*Fn)(void*);uint32_t r=((Fn)(image+0x13b900))(person);policy_values[policy_calls++]=r;return r;
}
static uint32_t __attribute__((thiscall)) render_observer(void*self,void*person,void*text,uint32_t size,void*callback){
 if(self!=post_expected_event||person!=expected_source||text!=image+0x9e1f64||size!=2000||render_calls>=2)die("render args");
 typedef uint32_t(__attribute__((thiscall))*Fn)(void*,void*,void*,uint32_t,void*);uint32_t r=((Fn)(image+0x382b70))(self,person,text,size,callback);
 if(get32(callback)!=0)die("unexpected callback");render_results[render_calls++]=r&255;return r;
}

static uint32_t __attribute__((thiscall)) dispatch_observer(void*self,void*event,void*club){
 if(self!=qstate||club!=expected_club)die("dispatch args");event_calls++;
 typedef uint32_t(__attribute__((thiscall))*Fn)(void*,void*,void*);uint32_t r=((Fn)(image+0x3861e0))(self,event,club);
 memcpy(captured,event,223);captured[223]=0;return r;
}
static uint32_t __attribute__((thiscall)) set_observer(void*self,uint32_t index,uint32_t value){
 if(index!=(uint32_t[]){0,2,3,4,5,6,7}[set_calls%7])die("event parameter order");set_calls++;
 typedef uint32_t(__attribute__((thiscall))*Fn)(void*,uint32_t,uint32_t);return ((Fn)(image+0x385790))(self,index,value);
}
static void __attribute__((thiscall)) update_observer(void*self,uint32_t flags){
 if(self!=player_arg)die("recursive player");update_calls++;
 typedef void(__attribute__((thiscall))*Fn)(void*,uint32_t);((Fn)(image+0x467240))(self,flags);
}
static void __cdecl cleanup_observer(void*source,uint32_t mask){
 if(source!=expected_source||cleanup_calls>=8)die("cleanup args");cleanup_order[cleanup_calls++]=mask;
 typedef void(__cdecl*Fn)(void*,uint32_t);((Fn)(image+0x149d60))(source,mask);
}
#pragma pack(push,1)
typedef struct{uint32_t in[32];unsigned char event[224],player[80],mapping[80];uint32_t out[14];unsigned char previous[223],destination[223],slot[223];uint32_t queue_out[8],config[4],post_out[12],ctrl[16];unsigned char initial_player[80],initial_resolved[80];uint32_t prefix_out[6];}Row;
#pragma pack(pop)
int main(int argc,char**argv){
 if(argc!=3||sizeof(Row)!=1581)die("usage/layout");image=map_image(argv[1]);
 const uint32_t rel[][2]={
#include "player_update_event_relocations.inc"
#include "notify_queue_relocations.inc"
#include "notify_gate_relocations.inc"
#include "club_notify_relocations.inc"
#include "notify_queue_post_relocations.inc"
#include "player_record_gate_relocations.inc"
#include "player_veto_relocations.inc"
#include "notify_active_player_relocations.inc"
 {0x004cf5af,0x00ae2364},{0x004cf5c5,0x00ae2d0c},
 };for(unsigned j=0;j<sizeof(rel)/sizeof(*rel);j++){uint32_t old=get32(image+rel[j][0]-0x400000);if(old!=rel[j][1]&&old!=(uint32_t)(image+rel[j][1]-0x400000))die("relocation");put32(image+rel[j][0]-0x400000,(uint32_t)(image+rel[j][1]-0x400000));}
 const uint32_t forbidden_targets[]={0x945667,0x944cff,0x90d130,0x944c9f,0x5e8290,0x90cfc0,0x419840,0x66f4e0,0x786d30};for(unsigned j=0;j<sizeof(forbidden_targets)/sizeof(*forbidden_targets);j++)hook(forbidden_targets[j],forbidden);
 unsigned char staff[880],players[640],clubs[4*581],names[3][64],aux[80],mapping[632],root[64],context[0x880],flags[64],list[16],node[14],record[96];
 unsigned char sb[880],pb[640],cb[4*581],nb[192],ab[80],mb[632],rb[64],ctb[0x880],fb[64],lb[16],ndb[14],recb[96],baseline[640+632+64+16];

 FILE*out=fopen(argv[2],"wb");if(!out)die("output");uint32_t h[]={0x31554650,12800,1581};fwrite(h,4,3,out);
 for(uint32_t k=0;k<12800;k++){
  Row row={0};uint32_t*v=row.in;v[0]=k;v[1]=k/256;v[2]=k%8;v[3]=(k/8)%4;
  v[4]=0x11110000+k;v[5]=0x22220000+k;v[6]=0x33330000+k;v[7]=k*2654435761u;v[8]=k%256;
  v[9]=k*15731;v[10]=k*1321;v[11]=(k*17)&255;v[12]=v[1]==6||v[1]==9;v[13]=v[1]>=7;
  v[14]=v[1]==9?0x1019d:0;v[15]=(k*13)&255;v[16]=(k*19)&255;v[17]=(k*23)&255;v[18]=(k*29)&255;v[19]=(k*31)&255;
  v[20]=(k*37)&255;v[21]=0x12340000+k;v[22]=k%3?0x10:0x10000;v[23]=0x56780000+k;v[24]=k%2?1:4;
  v[25]=10000;v[26]=v[1]==8;v[27]=k%3;v[28]=0x5a;v[29]=k%2;
  uint32_t*c=row.ctrl,*cfg=row.config,g=v[1];
  c[0]=0x20;c[1]=g>=36;c[2]=16;c[3]=v[2];c[4]=0;c[5]=1;c[6]=1;c[7]=0;c[8]=0x48;c[9]=0;c[10]=0;c[11]=0x29;c[12]=0;c[13]=0;c[14]=0;
  v[12]=1;v[13]=1;v[14]=0;v[20]=k%100;v[25]=16;v[26]=0;v[27]=2;v[28]=k%3==0?0xffffffff:k*19731973u;v[29]=k%101;v[30]=(k/8)%3*100;v[31]=(k/100)%4;
  cfg[0]=g>=48?1:0;cfg[1]=g>=48?0x100:0;cfg[2]=g>=48?2:0;cfg[3]=k%16;
  if(g==0)c[2]=v[2];if(g==1)c[2]=v[2]?v[2]-1:0;
  if(g==2)c[3]=0xffffffff;if(g==3)c[3]=0xfffffffe;if(g==4)c[3]=0x80000000;
  if(g>=5&&g<=8)c[4]=5+(g-5)*0x40;
  if(g==9){c[3]=(v[2]+1)%8;c[4]=5;}
  if(g==10)c[5]=0;if(g==11)c[13]=1;if(g==12)c[8]=0x40;
  if(g==13)c[9]=1;if(g==14)c[9]=0x80;
  if(g>=15&&g<=18){c[6]=0;v[14]=(uint32_t[]){1,0x10,0x100,0x20}[g-15];v[18]=1;v[19]=1;v[17]=0;}
  if(g==19||g==20){v[14]=1;c[10]=0x70;if(g==20){c[6]=0;c[7]=1;}}
  if(g==21)c[10]=0x70;if(g==22)c[10]=0x7f;
  if(g==24){c[11]=0x69;c[12]=0;}
  if(g==25){c[11]=0x69;c[12]=1;}
  if(g==26){c[11]=0x69;c[12]=k%2?2:3;}
  if(g>=27&&g<=29){c[11]=0x69;c[12]=4;if(g==28)v[14]=1;if(g==29){c[14]=1;v[14]=0x10;c[6]=0;c[7]=1;}}
  if(g==30){v[18]=255;v[19]=255;}if(g==31)v[15]=0x80+(k%128);if(g==32)v[15]=15+k%113;if(g==33)v[16]=1+k%255;
  if(g==34||g==49)v[14]=0x1019d;
  if(g==35){uint32_t masks[]={0x10,1,4,8,0x100,0x80,0x10000};for(unsigned j=0;j<7;j++)if(k&(1u<<j))v[14]|=masks[j];}
  if(g>=36&&g<=39){c[0]=(uint32_t[]){0x20,0x20000,0x40,0x80000000}[g-36];v[14]=c[0];}
  if(g>=41&&g<=48)v[14]=0x20;
  if(g==41){v[22]=0x20;v[24]=0x999;}if(g==42){v[22]=0x999;v[24]=0x20;}if(g==43){v[22]=v[24]=0x20;}
  if(g==44)c[4]=5;if(g==45)c[8]=0x40;
  if(g==46){v[14]|=1;c[6]=0;}
  if(g==47){c[11]=0x69;c[12]=4;}
  if(g==49)v[14]|=0x20;
  unsigned char*p=players+v[2]*80,*s=staff+v[2]*110,*club=clubs+v[3]*581,*m=mapping+v[2]*79;
  for(unsigned pass=0;pass<2;pass++){
   memset(staff,0x69,sizeof(staff));memset(players,0,sizeof(players));memset(clubs,0,sizeof(clubs));memset(names,0x69,sizeof(names));memset(aux,0x69,80);memset(mapping,0x69,632);memset(root,0x69,64);memset(context,0x69,sizeof(context));memset(flags,0x69,64);memset(list,0x69,16);memset(node,0x69,14);memset(record,0x69,96);
   for(unsigned j=0;j<8;j++){put32(staff+j*110,j);put32(players+j*80,j);put32(mapping+j*79,j);}for(unsigned j=0;j<4;j++)put32(clubs+j*581,j);
   for(unsigned j=0;j<3;j++)put32(names[j]+0x33,v[4+j]);
   put32(s+4,(uint32_t)names[0]);put32(s+8,(uint32_t)names[v[27]==0?0:1]);put32(s+12,(uint32_t)names[v[27]<2?0:2]);put32(s+0x24,cfg[2]?(uint32_t)(cfg[2]==1?club:clubs+((v[3]+1)%4)*581):0);put32(s+0x61,c[5]?(uint32_t)aux:0);put32(s+0x39,(uint32_t)club);s[0x59]=v[18];s[0x5b]=v[19];s[0x57]=20;s[0x5a]=20;s[0x5d]=20;
   put32(p+4,v[3]);put32(p+0x45,v[14]);p[0x4e]=c[8];p[0x3d]=v[15];p[0x3e]=v[16];p[0x44]=v[17];p[0x3f]=v[8];p[0x35]=0;p[0x49]=c[9];p[0x4f]=c[10];
   put32(m+0x27,v[21]);put32(m+0x37,v[22]);put32(m+0x3b,v[23]);put32(m+0x4b,v[24]);
   put32(club+0xcf,c[6]?(uint32_t)s:0);put32(club+0xd3,c[7]?(uint32_t)s:0);
   put32(m,c[3]);if((int32_t)c[3]>=0){players[c[3]*80+0x35]=c[4];if(c[3]!=v[2])put32(players+c[3]*80+4,v[3]);}
   if(c[13])put32(club,v[3]+100);
   flags[v[2]*8]=c[11];put32(root+0x34,c[12]?(uint32_t)list:0);
   put32(root,(uint32_t)players);put32(root+0x34,v[26]?(uint32_t)list:0);put32(context+0x86e,(uint32_t)flags);flags[v[2]*8]=v[26]?0x69:0x29;put32(list+2,(uint32_t)node);put32(list+10,0);put32(node,(uint32_t)record);put32(node+6,0);put32(record,v[2]);record[0x50]=c[12]==4?2:3;if(c[12]==3){put32(record,v[2]+100);record[0x50]=2;}
   flags[v[2]*8]=c[11];put32(root+0x34,c[12]?(uint32_t)list:0);put32(list+2,c[12]>=2?(uint32_t)node:0);put32(list+10,c[14]?(uint32_t)node:0);
   memcpy(row.initial_player,p,80);if((int32_t)c[3]>=0)memcpy(row.initial_resolved,players+c[3]*80,80);
   put32(image+0x6e1050,(uint32_t)root);put32(image+0x6e2364,c[2]);put32(image+0x6e23bc,(uint32_t)staff);put32(image+0x6e23b4,(uint32_t)clubs);put32(image+0x6e2d0c,(uint32_t)mapping);put32(image+0x9e1f54,(uint32_t)context);put32(image+0x6e1080,0);put32(image+0x77431c,(uint32_t)qstate);put32(image+0x6e2c90,v[9]);put32(image+0x6e2c94,v[10]);image[0x6e2c88]=v[11];
   memset(queue,0xa5,sizeof(queue));memset(human,0,sizeof(human));hm[0]=(uint32_t)human;hm[1]=8;for(unsigned j=0;j<8;j++)put32(human+j*0xa6ef+0x9a01,j==v[2]?cfg[0]:0x19731973);memcpy(human_before,human,sizeof(human));
   put32(image+0x763c98,(uint32_t)hm);image[0x9d6bec]=cfg[1]&255;image[0x9d6bed]=(cfg[1]>>8)&255;
   put32(image+0x6e2350,8);put32(image+0x6e235c,16+cfg[3]);memset(image+0x9e1f64,0xa5,2000);
   for(unsigned j=0;j<16;j++){partitions[j][0]=0x19731973;partitions[j][1]=0x2468;partitions[j][2]=0xaaaa;}
   unsigned idx=v[2],pos=v[20],start=v[30],prev=start+(pos?pos-1:99);partitions[idx][0]=start;partitions[idx][1]=start+pos;partitions[idx][2]=v[29];
   put32(queue+prev*223+214,(v[31]&1)?v[28]+1:(v[28]+1)^0x1234);put32(queue+(start+pos)*223+218,(v[31]&2)?1:0);
   qstate[0]=(uint32_t)queue;qstate[1]=300;qstate[2]=(uint32_t)partitions;qstate[3]=0x19731973;qstate[4]=v[28];
   memcpy(row.previous,queue+prev*223,223);memcpy(row.destination,queue+(start+pos)*223,223);memcpy(queue_before,queue,sizeof(queue));memcpy(partition_before,partitions,sizeof(partitions));
   memcpy(sb,staff,880);memcpy(pb,players,640);memcpy(cb,clubs,4*581);memcpy(nb,names,192);memcpy(ab,aux,80);memcpy(mb,mapping,632);memcpy(rb,root,64);memcpy(ctb,context,sizeof(context));memcpy(fb,flags,64);memcpy(lb,list,16);memcpy(ndb,node,14);memcpy(recb,record,96);
   const uint32_t sites[]={0x4d95bb,0x4d953d,0x4d954b,0x4d955d,0x4d956f,0x4d9581,0x4d9594,0x4d95aa,0x86735a,0x867390,0x8673c6,0x8673fc,0x867433,0x86746c,0x8674ab,0x867376,0x8673ac,0x8673e2,0x867418,0x867452,0x86748b,0x8674ca};
   for(unsigned j=0;j<sizeof(sites)/sizeof(*sites);j++){void*target=j==0?(void*)(image+0x3861e0):j<8?(void*)(image+0x385790):j<15?(void*)(image+0x467240):(void*)(image+0x149d60);void*observer=j==0?(void*)dispatch_observer:j<8?(void*)set_observer:j<15?(void*)update_observer:(void*)cleanup_observer;put32(image+sites[j]-0x400000+1,(uint32_t)(pass?observer:target)-(uint32_t)(image+sites[j]-0x400000+5));}
   const uint32_t post_sites[]={0x785fd4,0x785fe8,0x78412d,0x7841bd},post_targets[]={0x784100,0x784100,0x53b900,0x782b70};void*post_obs[]={post_observer,post_observer,policy_observer,render_observer};
   for(unsigned j=0;j<4;j++)put32(image+post_sites[j]-0x400000+1,(uint32_t)(pass?post_obs[j]:(void*)(image+post_targets[j]-0x400000))-(uint32_t)(image+post_sites[j]-0x400000+5));
   const uint32_t full_sites[]={0x86725e,0x8672dc,0x867300,0x8674f7,0x867512},full_targets[]={0x4cf5a0,0x866f60,0x8c5450,0x867240,0x549d60};void*full_obs[]={full_lookup_observer,full_veto_observer,full_gate_observer,update_observer,cleanup_observer};
   for(unsigned j=0;j<5;j++)put32(image+full_sites[j]-0x400000+1,(uint32_t)(pass?full_obs[j]:(void*)(image+full_targets[j]-0x400000))-(uint32_t)(image+full_sites[j]-0x400000+5));
   lookup_root=root;lookup_players=players;lookup_context=context;lookup_calls=veto_calls=veto_value=gate_calls=gate_value=0;
   post_calls=render_calls=policy_calls=0;memset(post_clubs,0,sizeof(post_clubs));memset(policy_values,0,sizeof(policy_values));memset(render_results,0,sizeof(render_results));post_expected_event=queue+(v[30]+v[20])*223;secondary_club=cfg[2]==1?(void*)club:cfg[2]==2?(void*)(clubs+((v[3]+1)%4)*581):NULL;
   memset(captured,0,224);event_calls=set_calls=update_calls=cleanup_calls=0;memset(cleanup_order,0,sizeof(cleanup_order));expected_club=club;expected_source=s;player_arg=p;mode=1;prior=c[1]?c[0]:v[7];subject=p;entry=image+(c[1]?0x4674e0:0x467240);
   unsigned short cw0,cw1,sw0,sw1;uint32_t seh0,seh1;__asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw0),"=m"(sw0),"=r"(seh0));execute();__asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw1),"=m"(sw1),"=r"(seh1));
   uint32_t cache=get32(image+0x6e1080),cache_token=0;if(cache){uint32_t diff=cache-(uint32_t)players;if(diff>=640||diff%80)die("cache pointer outside rows");cache_token=diff/80+1;}
   if(!abi_ok||cw0!=cw1||((sw0^sw1)&0x3800)||seh0!=seh1)die("ABI/x87/SEH");
   memcpy(pb+v[2]*80,p,80);fb[v[2]*8]=flags[v[2]*8];memcpy(lb+10,list+10,4);memcpy(mb+v[2]*79,m,79);
   if(memcmp(staff,sb,880)||memcmp(players,pb,640)||memcmp(clubs,cb,4*581)||memcmp(names,nb,192)||memcmp(aux,ab,80)||memcmp(mapping,mb,632)||memcmp(root,rb,64)||memcmp(context,ctb,sizeof(context))||memcmp(flags,fb,64)||memcmp(list,lb,16)||memcmp(node,ndb,14)||memcmp(record,recb,96))die("buffer guard");
   unsigned idx_after=v[2],dest=v[30]+v[20];memcpy(queue_before+dest*223,queue+dest*223,223);
   if(memcmp(queue_before,queue,sizeof(queue)))die("other queue slots changed");
   partition_before[idx_after][1]=partitions[idx_after][1];partition_before[idx_after][2]=partitions[idx_after][2];
   if(memcmp(partition_before,partitions,sizeof(partitions))||qstate[0]!=(uint32_t)queue||qstate[1]!=300||qstate[2]!=(uint32_t)partitions||qstate[3]!=0x19731973)die("queue metadata guard");
   for(unsigned j=1;j<2000;j++)if(image[0x9e1f64+j]!=0xa5)die("text tail changed");if(memcmp(human,human_before,sizeof(human)))die("human manager table changed");
   if(!pass){baseline_cache=cache;baseline_text=image[0x9e1f64];memcpy(baseline_partitions,partitions,sizeof(partitions));baseline_counter=qstate[4];memcpy(baseline_queue,queue,sizeof(queue));memcpy(baseline,players,640);memcpy(baseline+640,mapping,632);memcpy(baseline+1272,flags,64);memcpy(baseline+1336,list,16);}else{
    if(baseline_cache!=cache)die("observed cache differs");
    if(baseline_text!=image[0x9e1f64])die("observed text differs");
    if(memcmp(baseline_partitions,partitions,sizeof(partitions))||baseline_counter!=qstate[4])die("observed queue metadata differs");
    if(memcmp(baseline_queue,queue,sizeof(queue)))die("observed ring differs");
    if(memcmp(baseline,players,640)||memcmp(baseline+640,mapping,632)||memcmp(baseline+1272,flags,64)||memcmp(baseline+1336,list,16))die("observer changes state");
    memcpy(row.slot,queue+(v[30]+v[20])*223,223);row.queue_out[0]=partitions[v[2]][1];row.queue_out[1]=partitions[v[2]][2];row.queue_out[2]=qstate[4];row.queue_out[3]=partitions[v[2]][0];row.queue_out[4]=qstate[1];row.queue_out[5]=v[2];row.queue_out[6]=get32(captured+214);row.queue_out[7]=get32(captured+218);
    row.post_out[0]=post_calls;row.post_out[1]=render_calls;row.post_out[2]=policy_calls;row.post_out[3]=image[0x9e1f64];row.post_out[4]=post_clubs[0];row.post_out[5]=post_clubs[1];row.post_out[6]=policy_values[0];row.post_out[7]=policy_values[1];row.post_out[8]=render_results[0];row.post_out[9]=render_results[1];row.post_out[10]=get32(human+v[2]*0xa6ef+0x9a01);row.post_out[11]=image[0x9d6bec]|image[0x9d6bed]<<8;
    memcpy(row.event,captured,224);memcpy(row.player,p,80);memcpy(row.mapping,m,79);row.mapping[79]=0;
    row.out[0]=event_calls;row.out[1]=set_calls;row.out[2]=update_calls;row.out[3]=cleanup_calls;row.out[4]=flags[v[2]*8];row.out[5]=cache_token;for(unsigned j=0;j<cleanup_calls;j++)row.out[6+j]=cleanup_order[j];
    if(get32(list+10)&&get32(list+10)!=(uint32_t)node)die("noncanonical cursor pointer");row.prefix_out[0]=lookup_calls;row.prefix_out[1]=veto_calls;row.prefix_out[2]=veto_value;row.prefix_out[3]=gate_calls;row.prefix_out[4]=gate_value;row.prefix_out[5]=get32(list+10)?1:0;
   }
  }
  if(fwrite(&row,sizeof(row),1,out)!=1)die("write");
 }
 if(fclose(out))die("close");VirtualFree(image,0,MEM_RELEASE);return 0;
}
