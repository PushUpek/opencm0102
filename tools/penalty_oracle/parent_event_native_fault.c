/* Full419840: first targeted route loses the queue; second route faults
 * on an existing recipient. VEH escapes only the private experiment. Private original CRT and real diagnostic formatter. */
#define main unused_penalty_main
#include "main.c"
#undef main
static unsigned char*image;
static uint32_t get32(const void*p){uint32_t v;memcpy(&v,p,4);return v;}
static void put32(void*p,uint32_t v){memcpy(p,&v,4);}
static void rebase_rng(uint32_t start,uint32_t end,uint32_t old,unsigned expected){unsigned count=0;for(uint32_t a=start;a+4<=end;a++){if(get32(image+a-0x400000)==old){put32(image+a-0x400000,(uint32_t)(image+old-0x400000));count++;a+=3;}}if(count!=expected)die("RNG relocations");}

__attribute__((used)) static void *entry,*context_arg,*source_arg,*ftol_entry,*club_arg;
__attribute__((used)) static uint32_t mode_arg;
__attribute__((used)) static uint32_t saved_sp,abi_ok,conversions,lo[3],hi[3];
__attribute__((used)) static unsigned char extended[3][10];
__attribute__((naked)) static void execute(void){__asm__ volatile(
"pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n pushl _mode_arg\n pushl _club_arg\n pushl _source_arg\n movl _context_arg,%ecx\n call *_entry\n movl $0,_abi_ok\n cmpl _saved_sp,%esp\n jne 1f\n cmpl $0x12345678,%ebp\n jne 1f\n cmpl $0x23456789,%ebx\n jne 1f\n cmpl $0x3456789a,%esi\n jne 1f\n cmpl $0x456789ab,%edi\n jne 1f\n movl $1,_abi_ok\n 1: movl _saved_sp,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
__attribute__((naked)) static void ftol_observer(void){__asm__ volatile(
"pushfl\n pushal\n movl _conversions,%eax\n imull $10,%eax,%eax\n fld %st(0)\n fstpt _extended(%eax)\n incl _conversions\n popal\n popfl\n call *_ftol_entry\n pushfl\n pushal\n movl _conversions,%ecx\n decl %ecx\n movl 28(%esp),%eax\n movl %eax,_lo(,%ecx,4)\n movl 20(%esp),%eax\n movl %eax,_hi(,%ecx,4)\n popal\n popfl\n ret");}
#pragma pack(push,1)
typedef struct{uint32_t site;int32_t bound,result;uint32_t before,after;}Draw;
typedef struct{uint32_t site,first,second;}Call;
typedef struct{uint32_t in[12],roster[50];int8_t attrs[8][2];uint32_t map[8],before[8][6],after[8][6];Draw draws[160];Call calls[53];uint32_t out[6],prefix[8];int16_t words_before[3],words_after[3];unsigned char extended[3][10];uint32_t lo[3],hi[3],flag,extra_in[12];unsigned char payloads[4][12];uint32_t links[4][2],list_meta[4],alloc_sizes[2],alloc_count,follow[5],date_after[2],date_flag,registrations,dispatch_in[6];unsigned char message[222];uint32_t attempted[2][3],attempt_count,queue_in[4];unsigned char active[16],primary[16],secondary[16],final_message[223];uint32_t selected[2][16],selected_count[2],delivery_result[2],writes[2],diagnostics[2],counter,partitions[16][3];unsigned char slots[16][2][223];uint32_t growth_in[2],growth_count,growth_sizes[16],block_hashes[16],total;}Row;
#pragma pack(pop)
static Row*current;static unsigned char people[8][110];static uint32_t dc,nc,pc,pr;
static uint32_t token(void*p){if(!p)return 0;for(unsigned j=0;j<8;j++)if(p==people[j])return j+1;die("identity");return 0;}
static uint32_t rngindex(void){return(get32(image+0x9e1f60)-(uint32_t)(image+0x6a2454))/4;}
static int __cdecl observe(int bound){if(dc>=160)die("draw capacity");Draw*d=current->draws+dc++;d->site=(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5;d->bound=bound;d->before=rngindex();d->result=((int(__cdecl*)(int))(image+0x50cfc0))(bound);d->after=rngindex();return d->result;}
static void __cdecl relation(void*a,void*b,int c){if(nc>=53||c!=1)die("relation arguments");current->calls[nc++]=(Call){(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5,token(a),token(b)};((void(__cdecl*)(void*,void*,int))(image+0x147af0))(a,b,c);}
static int __cdecl policy(void*a,int b,int c,void*d,int e){if(b!=1||c!=1||d||e)die("policy args");pc++;pr=((int(__cdecl*)(void*,int,int,void*,int))(image+0x200a50))(a,b,c,d,e);return pr;}
static void patch_call(uint32_t site,void*p){if(image[site-0x400000]!=0xe8)die("call fingerprint");put32(image+site-0x400000+1,(uint32_t)p-(uint32_t)(image+site-0x400000+5));}
static void forbidden(void){die("excluded policy branch");}
static void hook(uint32_t site){unsigned char*p=image+site-0x400000;*p=0xe9;put32(p+1,(uint32_t)forbidden-(uint32_t)(p+5));}
static unsigned char old_nodes[4][46],old_payloads[4][44],list_header[46];
static void*allocations[2];static void*allocation_bases[2];static unsigned alloc_count,registration_count,follow_count;static uint32_t sizes[2],follow[5];
static unsigned char native_prefix[3200*223];
static unsigned native_fail_at,native_allocated;
static uint32_t fault_code,fault_site,fault_address;
__attribute__((used))static uint32_t before_seh;static void*fault_message;
static void* leaked_ring;static unsigned leaked_bytes;static uint32_t leaked_hash;
static uint32_t recovery_hash(const void*ptr,unsigned n){const unsigned char*p=ptr;uint32_t h=2166136261u;for(unsigned j=0;j<n;j++)h=(h^p[j])*16777619u;return h;}
static HANDLE native_heap;static uint32_t native_list_size;
static void* __cdecl allocate(unsigned size){if(alloc_count>=2||size!=(alloc_count?12:14))die("allocation contract");unsigned j=alloc_count++;sizes[j]=size;native_list_size=size;void*p=((void*(__cdecl*)(unsigned))(image+0x544cf1))(size);native_list_size=0;allocation_bases[j]=allocations[j]=p;return p;}

static int __cdecl registration(void*fn){if(fn!=image+0x14c760)die("atexit callback");registration_count++;return 0;}
static void __attribute__((thiscall)) capture_follow(void*self,void*source,void*club,int route,int extra){if(self!=context_arg||source!=people||follow_count++)die("followup arguments");uint32_t club_token=club==club_arg&&club_arg?current->extra_in[3]:club==(void*)get32(people[0]+0x39)&&club?1:club==NULL?0:99;if(club_token==99)die("followup club");follow[0]=1;follow[1]=club_token;follow[2]=route;follow[3]=extra;follow[4]=token(source);((void(__attribute__((thiscall))*)(void*,void*,void*,int,int))(image+0x19ad0))(self,source,club,route,extra);}
static uint32_t node_token(void*p){if(!p)return 0;for(unsigned j=0;j<current->extra_in[4];j++)if(p==old_nodes[j]+16)return j+1;if(p==allocations[0]&&p)return current->extra_in[4]+1;die("list node pointer");return 0;}
static unsigned char nations[2][160];static uint32_t dispatch_manager[5];
static Row attempt;
static uint32_t nation_token(void*p){if(!p)return 0;for(unsigned j=0;j<2;j++)if(p==nations[j])return j+1;die("nation identity");return 0;}
static unsigned char recipients[32*110],recipient_clubs[16][2][581],human[16*0xa6ef],ring_before[3200*223],baseline_ring[3200*223];static uint32_t partitions[16][3],baseline_partitions[16][3],baseline_counter;static int edge_mode;
static unsigned char recipients_before[32*110],recipient_clubs_before[16][2][581];
static unsigned char *ring,*ring_base;static uint32_t growth_count,growth_sizes[16],initial_total,baseline_total;
static void* WINAPI native_alloc(HANDLE h,DWORD flags,SIZE_T size){
 if(h!=native_heap||flags)die("heap args");
 if(native_list_size){if(native_list_size==14&&current->extra_in[6])return NULL;void*p=HeapAlloc(h,flags,size);if(!p)die("list OS allocation");memset(p,0x69,size);return p;}
 if(ring||growth_count>=16||size!=((dispatch_manager[1]*223+15)&~15u))die("new queue args");growth_sizes[growth_count++]=dispatch_manager[1]*223;if(growth_count==native_fail_at)return NULL;void*p=HeapAlloc(h,flags,size);if(!p)die("queue OS allocation");memset(p,0xa5,size);native_allocated=dispatch_manager[1];ring_base=ring=p;return p;
}
static void* WINAPI native_realloc(HANDLE h,DWORD flags,void*old,SIZE_T size){if(h!=native_heap||flags||old!=ring||growth_count>=16||size!=((dispatch_manager[1]*223+15)&~15u))die("resize args");growth_sizes[growth_count++]=dispatch_manager[1]*223;if(growth_count==native_fail_at)return NULL;unsigned oldsize=(dispatch_manager[1]-100)*223;memcpy(native_prefix,old,oldsize);void*p=HeapReAlloc(h,flags,old,size);if(!p)die("queue OS realloc");if(memcmp(native_prefix,p,oldsize))die("prefix preservation");memset((unsigned char*)p+oldsize,0xa5,size-oldsize);native_allocated=dispatch_manager[1];ring_base=ring=p;return p;}
static void native_crt_setup(void){
 const uint32_t rel[][2]={{0x944e48,0xde3008},{0x944e85,0xde4404},{0x944eec,0xde4400},{0x944ef2,0x967154},{0x945698,0xde4404},{0x9458de,0xde4400},{0x9458e4,0x967160},{0x9458ee,0xde3008},{0x94895c,0xde300c}};
 for(unsigned j=0;j<sizeof(rel)/sizeof(*rel);j++){if(get32(image+rel[j][0]-0x400000)!=rel[j][1])die("CRT operand");put32(image+rel[j][0]-0x400000,(uint32_t)(image+rel[j][1]-0x400000));}
 put32(image+0x9e4404,0);put32(image+0x9e3008,0);put32(image+0x9e300c,0);put32(image+0x567154,(uint32_t)native_alloc);put32(image+0x567160,(uint32_t)native_realloc);
 patch_call(0x68d0f1,allocate);patch_call(0x68d137,allocate);patch_call(0x68cfd6,allocate);
}

static uint32_t hash_bytes(const unsigned char*p,unsigned count){uint32_t h=2166136261u;for(unsigned j=0;j<count;j++)h=(h^p[j])*16777619u;return h;}
static int __cdecl diagnostic(void){if(!attempt.attempt_count)die("diagnostic without route");attempt.diagnostics[attempt.attempt_count-1]++;return 0;}
static int __attribute__((thiscall)) enqueue_observer(void*self,void*msg,void*person,int zero){fault_message=msg;unsigned a=attempt.attempt_count-1;uint32_t j=((uint32_t)person-(uint32_t)recipients)/110-16;if(self!=dispatch_manager||a>=2||j>=16||person!=recipients+(j+16)*110||zero||attempt.selected_count[a]>=16)die("queue call args");attempt.selected[a][attempt.selected_count[a]++]=j;uint32_t before=partitions[j][1];int result=((int(__attribute__((thiscall))*)(void*,void*,void*,int))(image+0x385d40))(self,msg,person,zero);attempt.writes[a]+=before==0xffffffff?partitions[j][1]!=partitions[j][0]:before!=partitions[j][1];return result;}
static unsigned record_attempt(void*self,uint32_t site,uint32_t kind,void*target){if(self!=dispatch_manager||attempt.attempt_count>=2)die("recipient call");unsigned j=attempt.attempt_count++;attempt.attempted[j][0]=site;attempt.attempted[j][1]=kind;attempt.attempted[j][2]=nation_token(target);return j;}
static int __attribute__((thiscall)) broadcast(void*self,void*msg){unsigned j=record_attempt(self,0x419c05,1,NULL);int result=((int(__attribute__((thiscall))*)(void*,void*))(image+0x386780))(self,msg);attempt.delivery_result[j]=result;memcpy(attempt.final_message,msg,223);return result;}
static int __attribute__((thiscall)) targeted(void*self,void*msg,void*target){uint32_t site=(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5;unsigned j=record_attempt(self,site,2,target);int result=((int(__attribute__((thiscall))*)(void*,void*,void*))(image+0x3863f0))(self,msg,target);attempt.delivery_result[j]=result;memcpy(attempt.final_message,msg,223);
 if(!dispatch_manager[0]&&ring){if(leaked_ring)die("second lost owner");leaked_ring=ring;leaked_bytes=native_allocated*223;leaked_hash=recovery_hash(leaked_ring,leaked_bytes);ring=ring_base=NULL;native_allocated=0;}return result;}
static int __attribute__((thiscall)) final_slot(void*self,int slot,int value){if(slot!=8)die("final slot");int result=((int(__attribute__((thiscall))*)(void*,int,int))(image+0x385790))(self,slot,value);memcpy(attempt.message,self,222);return result;}
static void hook_to(uint32_t site,void*fn){unsigned char*p=image+site-0x400000;*p=0xe9;put32(p+1,(uint32_t)fn-(uint32_t)(p+5));}
static unsigned char actual_diagnostic[64];
static void __cdecl show_error(const char*title,const char*text,int zero){if(zero||strcmp(title,"Error")||strcmp(text,"v3.9.68 news..cpp 8045")||strlen(text)>=64||!attempt.attempt_count)die("diagnostic text");attempt.diagnostics[attempt.attempt_count-1]+=4;memset(actual_diagnostic,0,64);memcpy(actual_diagnostic,text,strlen(text));}
static void setup_diagnostics(void){const uint32_t rel[][2]={
#include "diagnostic_text_relocations.inc"
#include "crt_memcpy_relocations.inc"
 };for(unsigned j=0;j<sizeof(rel)/sizeof(*rel);j++){uint32_t v=get32(image+rel[j][0]-0x400000);if(v!=rel[j][1]&&v!=(uint32_t)(image+rel[j][1]-0x400000))die("diagnostic operand");put32(image+rel[j][0]-0x400000,(uint32_t)(image+rel[j][1]-0x400000));}uint32_t pointer=get32(image+0x6d8fd0);put32(image+0x6d8fd0,(uint32_t)(image+pointer-0x400000));hook_to(0x5e8290,show_error);}
__attribute__((naked))static void fault_escape(void){__asm__ volatile("movl _before_seh,%eax\n movl %eax,%fs:0\n movl _saved_sp,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
static LONG WINAPI catch_queue_fault(EXCEPTION_POINTERS*e){if(e->ExceptionRecord->ExceptionCode!=EXCEPTION_ACCESS_VIOLATION||e->ContextRecord->Eip!=(DWORD)(image+0x385f43)||attempt.attempt_count!=2)return EXCEPTION_CONTINUE_SEARCH;fault_code=e->ExceptionRecord->ExceptionCode;fault_site=0x785f43;fault_address=e->ExceptionRecord->ExceptionInformation[1];if(!fault_message)die("fault message");memcpy(attempt.final_message,fault_message,223);e->ContextRecord->Eip=(DWORD)fault_escape;return EXCEPTION_CONTINUE_EXECUTION;}
int main(int argc,char**argv){
 if(argc!=4||sizeof(Row)!=13031)die("usage/layout");edge_mode=!strcmp(argv[3],"edges");if(!edge_mode&&strcmp(argv[3],"base"))die("mode");image=map_image(argv[1]);if(!AddVectoredExceptionHandler(1,catch_queue_fault))die("VEH");entry=image+0x19840;ftol_entry=image+0x545640;
 const uint32_t rel[][2]={
#include "club_notify_relocations.inc"
 };for(unsigned j=0;j<sizeof(rel)/sizeof(*rel);j++){if(get32(image+rel[j][0]-0x400000)!=rel[j][1])die("relocation");put32(image+rel[j][0]-0x400000,(uint32_t)(image+rel[j][1]-0x400000));}
 rebase_rng(0x9469fa,0x946a23,0xad6c30,3);const uint32_t vars[]={0xde1f60,0xde2798,0xde1f5c,0xaa2454,0xad4130,0x970a70};const unsigned counts[]={7,2,3,4,2,1};for(unsigned j=0;j<6;j++)rebase_rng(0x90cfc0,0x90d126,vars[j],counts[j]);
 const uint32_t prefix_rel[][2]={
#include "parent_event_prefix_relocations.inc"
 };for(unsigned j=0;j<sizeof(prefix_rel)/sizeof(*prefix_rel);j++){if(get32(image+prefix_rel[j][0]-0x400000)!=prefix_rel[j][1])die("prefix relocation");put32(image+prefix_rel[j][0]-0x400000,(uint32_t)(image+prefix_rel[j][1]-0x400000));}
 const uint32_t tail_rel[][2]={
#include "parent_event_date_relocations.inc"
#include "parent_event_list_relocations.inc"
 };for(unsigned j=0;j<sizeof(tail_rel)/sizeof(*tail_rel);j++){if(get32(image+tail_rel[j][0]-0x400000)!=tail_rel[j][1])die("tail relocation");put32(image+tail_rel[j][0]-0x400000,(uint32_t)(image+tail_rel[j][1]-0x400000));}
 native_crt_setup();hook_to(0x94627a,registration);patch_call(0x419ab4,capture_follow);
 const uint32_t follow_rel[][2]={
#include "parent_event_followup_relocations.inc"
 };for(unsigned j=0;j<sizeof(follow_rel)/sizeof(*follow_rel);j++){if(get32(image+follow_rel[j][0]-0x400000)!=follow_rel[j][1])die("followup relocation");put32(image+follow_rel[j][0]-0x400000,(uint32_t)(image+follow_rel[j][1]-0x400000));}
 const uint32_t delivery_rel[][2]={
#include "parent_event_distribution_relocations.inc"
 };for(unsigned j=0;j<sizeof(delivery_rel)/sizeof(*delivery_rel);j++){uint32_t old=get32(image+delivery_rel[j][0]-0x400000);if(old!=delivery_rel[j][1]&&old!=(uint32_t)(image+delivery_rel[j][1]-0x400000))die("delivery relocation");put32(image+delivery_rel[j][0]-0x400000,(uint32_t)(image+delivery_rel[j][1]-0x400000));}
 patch_call(0x419c05,broadcast);patch_call(0x419c26,targeted);patch_call(0x419c42,targeted);patch_call(0x786500,enqueue_observer);patch_call(0x786831,enqueue_observer);hook_to(0x784100,forbidden);put32(image+0x6e23bc,(uint32_t)recipients);put32(image+0x9d6bec,0);static uint32_t hm[2];memset(human,0,sizeof(human));hm[0]=(uint32_t)human;hm[1]=16;put32(image+0x763c98,(uint32_t)hm);patch_call(0x419bea,final_slot);put32(image+0x77431c,(uint32_t)dispatch_manager);
 setup_diagnostics();hook(0x5fd480);hook(0x5fd6b0);hook(0x53b3d0);
 FILE*f=fopen(argv[2],"wb");if(!f)die("output");uint32_t header[]={0x31415850,960,sizeof(Row)+12+64+12};fwrite(header,4,3,f);fwrite(image+0x6a2454,4,51000,f);
 unsigned char context[32],flags[64],aux[80],context_before[32],flags_before[64],aux_before[80],baseline_people[8][110],baseline_aux[80],baseline_flags[64];unsigned char club[581],relations[8][80],pb[8][110],cb[581],rb[8][80],baseline[8][80];uint32_t base_state[3];
 for(unsigned k=0;k<960;k++){
  Row row={0};current=&row;unsigned group=k/192,top=group/5,pattern=group%5,i=(k/3)%64;
  row.in[0]=k;row.in[1]=group;row.in[2]=top!=0;row.in[3]=i%4==0?0:i%4==1?1:2;row.in[4]=i%9;row.in[5]=(i&4)?16:15;row.in[6]=top>=8?50999-i%8:(k/3)*37%50900;row.in[7]=i*131%32768;row.in[8]=0x12345678;row.in[9]=top;row.in[10]=pattern;
  for(unsigned j=0;j<50;j++){uint32_t t=0;if(top==2)t=1;if(top==3&&j==i%50)t=3;if(top==4)t=j%8+1;if(top==5)t=3;if(top==6)t=(j&1)?3:4;if(top>=7)t=(j*13+i)%9;row.roster[j]=t;}
  const int8_t vals[]={0,1,2,3,5,12,127,-1,-2,-128,64,-64};
  for(unsigned j=0;j<8;j++){row.attrs[j][0]=vals[(i+j)%12];row.attrs[j][1]=vals[(i/4+j*3)%12];row.map[j]=top==9?1:j+1;if(i%16==0&&j==i/16%8)row.map[j]=0;for(unsigned q=0;q<6;q++){uint32_t t=0;if(pattern==1&&q==i%3)t=1;if(pattern==2&&q==3+i%3)t=1;if(pattern==3)t=8;if(pattern==4)t=(q+i+j)%9;row.before[j][q]=t;}}
  if(top==0&&i%8<=1)row.in[6]=50996;
  unsigned guard=i%16;row.prefix[0]=k%3;row.prefix[1]=guard!=0;row.prefix[2]=guard!=1;row.prefix[3]=guard==2?0:guard==3?0xffffffff:32;row.prefix[4]=guard==4?1:guard==5?255:guard==6?254:0x28;row.prefix[5]=0;row.prefix[6]=guard>=14?2:1;
  const int16_t words[]={-32768,32767,1,-1,5750,7250,10000,-10000};for(unsigned j=0;j<3;j++)row.words_before[j]=words[(i+j*3)%8];
  const uint16_t years[]={0,1,4,100,400,1900,1999,2000,2100,65535},days[]={0,58,59,364,365};row.extra_in[0]=days[group%5]|(uint32_t)years[group/5]<<16;row.extra_in[1]=0xabcdef00+i;row.extra_in[2]=(uint8_t[]){4,1,0,255,2,127,128,4}[i%8];row.extra_in[3]=i%3;row.extra_in[4]=(i/2)%4;row.extra_in[5]=i%(row.extra_in[4]+1);row.extra_in[6]=i%8==7||i%16==8;row.extra_in[7]=(i&1)?255:254;row.extra_in[8]=100|1996u<<16;row.extra_in[9]=0x1234;
  for(unsigned j=0;j<3;j++)row.dispatch_in[j]=k/3*0x9e3779b9u+j*0x1020305u;row.dispatch_in[3]=i%3;row.dispatch_in[4]=(i/3)%3;row.dispatch_in[5]=i*17;
  row.queue_in[0]=i%8==0?0xffffffffu:i%8==1?0:(k/3)*19731973u;row.queue_in[1]=i%3;row.queue_in[2]=i%2;row.queue_in[3]=edge_mode;
  row.growth_in[0]=(uint32_t[]){0,100,200,800,1600}[i%5];for(unsigned j=0;j<16;j++)if((i+j)%3==0)row.growth_in[1]|=1u<<j;
  native_fail_at=(k/3)%8+1;row.words_before[2]=0;
  unsigned recipient_pattern=1;
  for(unsigned j=0;j<16;j++){row.active[j]=recipient_pattern==0?0:recipient_pattern==1?1:recipient_pattern>=2&&recipient_pattern<=17?(j==recipient_pattern-2):recipient_pattern==18?2:recipient_pattern==19?255:recipient_pattern==20?(j%2==0):recipient_pattern==21?(j%2):recipient_pattern==22?(unsigned char[]){0,1,2,255}[(i+j)%4]:recipient_pattern==23?1:(unsigned char)(i+j);row.primary[j]=(i+j)%4;row.secondary[j]=(i/4+j*3)%4;}
  if(edge_mode&&i%8==0){row.dispatch_in[3]=1;row.dispatch_in[4]=2;row.queue_in[1]=2;for(unsigned j=0;j<16;j++){row.primary[j]=1;row.secondary[j]=2;}}
  if(edge_mode){row.in[2]=1;row.prefix[1]=row.prefix[2]=1;row.prefix[3]=32;row.prefix[4]=0x28;row.words_before[2]=0;}
  row.dispatch_in[3]=1;row.dispatch_in[4]=2;row.growth_in[0]=i%2?100:0;row.growth_in[1]=0xffff;row.prefix[6]=1;
  for(unsigned j=0;j<16;j++){row.primary[j]=j<8?1:0;row.secondary[j]=j<8?2:0;}
  unsigned char names[3][64],names_before[3][64],nations_before[2][160];memset(names,0x69,sizeof(names));memset(nations,0x69,sizeof(nations));for(unsigned j=0;j<3;j++)put32(names[j]+0x33,row.dispatch_in[j]);for(unsigned j=0;j<2;j++)put32(nations[j],901+j);memcpy(names_before,names,sizeof(names));memcpy(nations_before,nations,sizeof(nations));
  unsigned char explicit_club[581];memset(explicit_club,0x69,sizeof(explicit_club));
  for(unsigned pass=0;pass<2;pass++){
   fault_code=fault_site=fault_address=0;fault_message=NULL;leaked_ring=NULL;leaked_bytes=leaked_hash=0;memset(actual_diagnostic,0,64);native_heap=HeapCreate(0,0,0);if(!native_heap)die("private heap");put32(image+0x9e4400,(uint32_t)native_heap);
   memset(people,0x69,sizeof(people));memset(club,0x69,sizeof(club));memset(relations,0x69,sizeof(relations));
   for(unsigned j=0;j<8;j++){put32(people[j],j==0?0:j==1?row.in[5]:j);put32(people[j]+0x65,row.map[j]?(uint32_t)relations[row.map[j]-1]:0);people[j][0x59]=row.attrs[j][0];people[j][0x5b]=row.attrs[j][1];for(unsigned q=0;q<6;q++)put32(relations[j]+0x1c+q*4,row.before[j][q]?(uint32_t)people[row.before[j][q]-1]:0);}
   put32(people[0]+0x39,row.in[2]?(uint32_t)club:0);put32(club,0);put32(club+0xcf,row.in[3]?(uint32_t)people[row.in[3]-1]:0);put32(club+0xbf,row.in[4]?(uint32_t)people[row.in[4]-1]:0);for(unsigned j=0;j<50;j++)put32(club+0xd7+j*4,row.roster[j]?(uint32_t)people[row.roster[j]-1]:0);
   memset(context,0x69,sizeof(context));memset(flags,0x69,sizeof(flags));memset(aux,0x69,sizeof(aux));unsigned char*auxptr=row.prefix[5]?people[0]:aux;
   memset(old_nodes,0x69,sizeof(old_nodes));memset(old_payloads,0x69,sizeof(old_payloads));memset(list_header,0x69,sizeof(list_header));unsigned count=row.extra_in[4];uint16_t count16=count;memcpy(list_header+16,&count16,2);put32(list_header+18,count?(uint32_t)(old_nodes[0]+16):0);put32(list_header+22,count?(uint32_t)(old_nodes[count-1]+16):0);put32(list_header+26,row.extra_in[5]?(uint32_t)(old_nodes[row.extra_in[5]-1]+16):0);
   for(unsigned j=0;j<count;j++){unsigned char*n=old_nodes[j]+16;put32(n,(uint32_t)(old_payloads[j]+16));uint16_t size=12;memcpy(n+4,&size,2);put32(n+6,j+1<count?(uint32_t)(old_nodes[j+1]+16):0);put32(n+10,j?(uint32_t)(old_nodes[j-1]+16):0);for(unsigned q=0;q<12;q++)old_payloads[j][16+q]=(unsigned char)(j*31+q+i);}
   put32(context,(uint32_t)(list_header+16));memset(allocations,0,sizeof(allocations));memset(allocation_bases,0,sizeof(allocation_bases));memset(sizes,0,sizeof(sizes));memset(follow,0,sizeof(follow));alloc_count=registration_count=follow_count=0;
   put32(image+0x6e2c90,row.extra_in[0]);put32(image+0x6e2c94,row.extra_in[1]);put32(image+0x6e2420,row.extra_in[8]);put32(image+0x6e2424,row.extra_in[9]);image[0x6e2469]=row.extra_in[7];mode_arg=row.extra_in[2];club_arg=row.extra_in[3]==2?(void*)explicit_club:row.extra_in[3]==1?(void*)club:NULL;
   put32(people[0]+0x61,row.prefix[2]?(uint32_t)auxptr:0);for(unsigned j=0;j<3;j++)memcpy(auxptr+(unsigned[]){0xb,9,0xd}[j],row.words_before+j,2);flags[0]=row.prefix[4];put32(context+0xc,(uint32_t)flags);memcpy(context_before,context,32);memcpy(flags_before,flags,64);memcpy(aux_before,aux,80);
   for(unsigned j=0;j<3;j++)put32(people[0]+4+j*4,(uint32_t)names[j]);put32(people[0]+0x1a,row.dispatch_in[4]?(uint32_t)nations[row.dispatch_in[4]-1]:0);put32(club+0x53,row.dispatch_in[3]?(uint32_t)nations[row.dispatch_in[3]-1]:0);put32(explicit_club,701);image[0x6e2c88]=row.dispatch_in[5];memset(&attempt,0,sizeof(attempt));
   memset(recipients,0x69,sizeof(recipients));memset(recipient_clubs,0x69,sizeof(recipient_clubs));initial_total=row.growth_in[0];native_allocated=initial_total;ring=ring_base=NULL;if(initial_total){ring_base=HeapAlloc(native_heap,0,initial_total*223);if(!ring_base)die("old queue allocation");memset(ring_base,0xa5,initial_total*223);ring=ring_base;}growth_count=0;memset(growth_sizes,0,sizeof(growth_sizes));
   for(unsigned j=0;j<16;j++){unsigned char*p=recipients+(16+j)*110;put32(p,16+j);p[0x5f]=row.active[j];put32(p+0x39,row.primary[j]?(uint32_t)recipient_clubs[j][0]:0);put32(p+0x24,row.secondary[j]?(uint32_t)recipient_clubs[j][1]:0);for(unsigned q=0;q<2;q++){unsigned t=q?row.secondary[j]:row.primary[j];put32(recipient_clubs[j][q]+0x53,t==1||t==2?(uint32_t)nations[t-1]:0);}unsigned pos=(i*13+j*7)%100,prev=pos?pos-1:99;int existing=j*100<initial_total&&!(row.growth_in[1]&(1u<<j));partitions[j][0]=existing?j*100:0xffffffff;partitions[j][1]=existing?j*100+pos:0xffffffff;partitions[j][2]=existing?(i%8==0?0xffffffffu:i%8==1?0:i*3+j):0;if(existing){uint32_t id=row.queue_in[1]==0?row.queue_in[0]+1:row.queue_in[1]==1?0:row.queue_in[0]^0x1234;put32(ring+(j*100+prev)*223+214,id);for(unsigned q=0;q<2;q++)put32(ring+(j*100+(pos+q)%100)*223+218,(row.queue_in[2]+q)%2);}}
   if(initial_total)memcpy(ring_before,ring,initial_total*223);memcpy(recipients_before,recipients,sizeof(recipients));memcpy(recipient_clubs_before,recipient_clubs,sizeof(recipient_clubs));dispatch_manager[0]=(uint32_t)ring;dispatch_manager[1]=initial_total;dispatch_manager[2]=(uint32_t)partitions;dispatch_manager[3]=0;dispatch_manager[4]=row.queue_in[0];
   memcpy(pb,people,sizeof(pb));memcpy(cb,club,sizeof(cb));memcpy(rb,relations,sizeof(rb));put32(image+0x6e2364,row.prefix[3]);put32(image+0x6e2350,8);put32(image+0x6e235c,32);
   put32(image+0x9e1f60,(uint32_t)(image+0x6a2454+row.in[6]*4));put32(image+0x9e2798,(uint32_t)(image+0x6d4130));put32(image+0x9e1f5c,row.in[7]);put32(image+0x6d6c30,row.in[8]);
   const uint32_t rs[]={0x4199ae,0x4199bf,0x547b9a,0x4198b1,0x4198e6,0x41991b,0x419a20,0x419a34},cs[]={0x419963,0x41998d,0x4199cf,0x4199ef};for(unsigned j=0;j<8;j++)patch_call(rs[j],pass?(void*)observe:(void*)(image+0x50cfc0));for(unsigned j=0;j<4;j++)patch_call(cs[j],pass?(void*)relation:(void*)(image+0x147af0));patch_call(0x419974,pass?(void*)policy:(void*)(image+0x200a50));
   const uint32_t ftolsites[]={0x4198d8,0x41990d,0x419945};for(unsigned j=0;j<3;j++)patch_call(ftolsites[j],pass?(void*)ftol_observer:ftol_entry);
   conversions=0;memset(extended,0,sizeof(extended));memset(lo,0,sizeof(lo));memset(hi,0,sizeof(hi));
   dc=nc=pc=pr=0;source_arg=row.prefix[1]?(void*)people:NULL;context_arg=context;unsigned short modes[]={0x007f,0x027f,0x037f},saved_cw;__asm__ volatile("fnstcw %0":"=m"(saved_cw));__asm__ volatile("fldcw %0"::"m"(modes[row.prefix[0]]));unsigned short cw0,cw1,sw0,sw1;uint32_t seh0,seh1;__asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw0),"=m"(sw0),"=r"(seh0));before_seh=seh0;for(unsigned repeat=0;repeat<row.prefix[6];repeat++){execute();if(!abi_ok&&!fault_code)die("ABI");}if(fault_code!=0xc0000005||fault_site!=0x785f43){fprintf(stderr,"case=%u pass=%u calls=%u selected=%u,%u growth=%u fail=%u total=%u ptr=%08x\n",k,pass,attempt.attempt_count,attempt.selected_count[0],attempt.selected_count[1],growth_count,native_fail_at,dispatch_manager[1],dispatch_manager[0]);die("expected private fault");}__asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw1),"=m"(sw1),"=r"(seh1));
   __asm__ volatile("fldcw %0"::"m"(saved_cw));
   for(unsigned j=0;j<3;j++){unsigned off=(unsigned[]){0xb,9,0xd}[j];if(row.prefix[5])memcpy(pb[0]+off,people[0]+off,2);else memcpy(aux_before+off,aux+off,2);}flags_before[0]=flags[0];
   if(memcmp(context,context_before,32)||memcmp(flags,flags_before,64)||memcmp(aux,aux_before,80))die("context/flags/aux guards");
   if(cw0!=cw1||((sw0^sw1)&0x3800)||seh0!=seh1||memcmp(pb,people,sizeof(pb))||memcmp(cb,club,sizeof(cb)))die("stack/x87/SEH/inputs");for(unsigned j=0;j<8;j++)for(unsigned q=0;q<80;q++)if((q<0x1c||q>=0x34)&&rb[j][q]!=relations[j][q])die("relation guard");
   uint32_t state[]={rngindex(),get32(image+0x9e1f5c),get32(image+0x6d6c30)};if(!pass){memcpy(baseline_people,people,sizeof(people));memcpy(baseline_aux,aux,80);memcpy(baseline_flags,flags,64);memcpy(baseline,relations,sizeof(baseline));memcpy(base_state,state,12);}else{if(memcmp(baseline_people,people,sizeof(people))||memcmp(baseline_aux,aux,80)||memcmp(baseline_flags,flags,64))die("prefix observer changed state");if(memcmp(baseline,relations,sizeof(baseline))||memcmp(base_state,state,12))die("observer changed state");for(unsigned j=0;j<8;j++)for(unsigned q=0;q<6;q++)row.after[j][q]=token((void*)get32(relations[j]+0x1c+q*4));row.out[0]=dc;row.out[1]=nc;row.out[2]=pc;row.out[3]=pr;row.out[4]=state[0];row.out[5]=state[1];row.in[11]=state[2];for(unsigned j=0;j<3;j++)memcpy(row.words_after+j,auxptr+(unsigned[]){0xb,9,0xd}[j],2);memcpy(row.extended,extended,30);memcpy(row.lo,lo,12);memcpy(row.hi,hi,12);row.flag=flags[0];row.prefix[7]=conversions;}
   unsigned char payloads[4][12]={{0}};uint32_t links[4][2]={{0}},meta[4],date_after[2];uint16_t final_count;memcpy(&final_count,list_header+16,2);meta[0]=final_count;meta[1]=node_token((void*)get32(list_header+18));meta[2]=node_token((void*)get32(list_header+22));meta[3]=node_token((void*)get32(list_header+26));
   for(unsigned j=0;j<final_count;j++){unsigned char*n=j<count?old_nodes[j]+16:allocations[0];uint16_t size;memcpy(&size,n+4,2);if(size!=12)die("payload size");memcpy(payloads[j],(void*)get32(n),12);links[j][0]=node_token((void*)get32(n+6));links[j][1]=node_token((void*)get32(n+10));}
   memcpy(date_after,image+0x6e2420,8);if(!pass){memcpy(row.payloads,payloads,48);memcpy(row.links,links,32);memcpy(row.list_meta,meta,16);memcpy(row.alloc_sizes,sizes,8);row.alloc_count=alloc_count;memcpy(row.follow,follow,20);memcpy(row.date_after,date_after,8);row.date_flag=image[0x6e2469];row.registrations=registration_count;}else if(memcmp(row.payloads,payloads,48)||memcmp(row.links,links,32)||memcmp(row.list_meta,meta,16)||memcmp(row.alloc_sizes,sizes,8)||row.alloc_count!=alloc_count||memcmp(row.follow,follow,20)||memcmp(row.date_after,date_after,8)||row.date_flag!=image[0x6e2469]||row.registrations!=registration_count)die("tail observer changed state");
   if(memcmp(names_before,names,sizeof(names))||memcmp(nations_before,nations,sizeof(nations)))die("names/nations guard");
   if(!pass){memcpy(row.message,attempt.message,222);memcpy(row.attempted,attempt.attempted,24);row.attempt_count=attempt.attempt_count;}else if(memcmp(row.message,attempt.message,222)||memcmp(row.attempted,attempt.attempted,24)||row.attempt_count!=attempt.attempt_count)die("followup observer changed state");
   if(memcmp(recipients_before,recipients,sizeof(recipients))||memcmp(recipient_clubs_before,recipient_clubs,sizeof(recipient_clubs)))die("recipient buffers changed");
   for(unsigned j=0;j<16;j++){
    int existing=j*100<initial_total&&!(row.growth_in[1]&(1u<<j));if(existing){unsigned pos=(i*13+j*7)%100;for(unsigned q=0;q<2;q++)memcpy(ring_before+(j*100+(pos+q)%100)*223,ring+(j*100+(pos+q)%100)*223,223);}
    else if(j>=8&&partitions[j][0]!=0xffffffff&&partitions[j][0]+100<=native_allocated){for(unsigned n=2;n<100;n++){unsigned char expected[223];memset(expected,0xa5,223);put32(expected+214,0);put32(expected+218,1);if(memcmp(expected,ring+(partitions[j][0]+n)*223,223))die("fresh slots outside first two changed");}}
   }
   if(initial_total&&!leaked_ring&&memcmp(ring_before,ring,initial_total*223))die("old bytes changed outside destinations");
   if(!pass){baseline_total=dispatch_manager[1];if(native_allocated)memcpy(baseline_ring,ring,native_allocated*223);memcpy(baseline_partitions,partitions,sizeof(partitions));baseline_counter=dispatch_manager[4];memcpy(row.final_message,attempt.final_message,223);memcpy(row.selected,attempt.selected,128);memcpy(row.selected_count,attempt.selected_count,8);memcpy(row.delivery_result,attempt.delivery_result,8);memcpy(row.writes,attempt.writes,8);memcpy(row.diagnostics,attempt.diagnostics,8);row.growth_count=growth_count;memcpy(row.growth_sizes,growth_sizes,64);}
   else{if(baseline_total!=dispatch_manager[1]||(native_allocated&&memcmp(baseline_ring,ring,native_allocated*223))||memcmp(baseline_partitions,partitions,sizeof(partitions))||baseline_counter!=dispatch_manager[4]||row.growth_count!=growth_count||memcmp(row.growth_sizes,growth_sizes,64)||memcmp(row.final_message,attempt.final_message,223)||memcmp(row.selected,attempt.selected,128)||memcmp(row.selected_count,attempt.selected_count,8)||memcmp(row.delivery_result,attempt.delivery_result,8)||memcmp(row.writes,attempt.writes,8)||memcmp(row.diagnostics,attempt.diagnostics,8))die("delivery observer changed state");row.counter=dispatch_manager[4];row.total=dispatch_manager[1];memcpy(row.partitions,partitions,192);
    for(unsigned j=0;j<16;j++){memset(row.slots[j],0,446);row.block_hashes[j]=0;if(partitions[j][0]!=0xffffffff&&partitions[j][0]+100<=native_allocated){unsigned base=partitions[j][0];int existing=j*100<initial_total&&!(row.growth_in[1]&(1u<<j));unsigned pos=existing?(i*13+j*7)%100:0;for(unsigned q=0;q<2;q++)memcpy(row.slots[j][q],ring+(base+(pos+q)%100)*223,223);row.block_hashes[j]=hash_bytes(ring+base*223,22300);}}
   }
   if(dispatch_manager[1]!=initial_total+growth_count*100)die("total capacity");if(ring_base){if(!HeapValidate(native_heap,0,ring_base))die("queue heap validation");if(!HeapFree(native_heap,0,ring_base))die("queue free");}ring=ring_base=NULL;
   if(leaked_ring){if(!HeapValidate(native_heap,0,leaked_ring)||recovery_hash(leaked_ring,leaked_bytes)!=leaked_hash)die("leaked queue owner damaged");if(!HeapFree(native_heap,0,leaked_ring))die("leaked queue free");}
   for(unsigned j=0;j<4;j++){for(unsigned q=0;q<16;q++)if(old_nodes[j][q]!=0x69||old_nodes[j][30+q]!=0x69||old_payloads[j][q]!=0x69||old_payloads[j][28+q]!=0x69)die("old allocation guards");}
   for(unsigned q=0;q<16;q++)if(list_header[q]!=0x69||list_header[30+q]!=0x69)die("list header guards");
   for(unsigned j=0;j<alloc_count;j++)if(allocation_bases[j]){unsigned char*p=allocation_bases[j];for(unsigned q=sizes[j];q<16;q++)if(p[q]!=0x69)die("list padding changed");if(!HeapFree(native_heap,0,p))die("list free");}
   if(!HeapValidate(native_heap,0,NULL)||!HeapDestroy(native_heap))die("heap cleanup");

  }
  if(fwrite(&row,sizeof(row),1,f)!=1)die("write");uint32_t failure[]={native_fail_at,dispatch_manager[0]==0&&growth_count==native_fail_at,native_allocated};if(fwrite(failure,sizeof(failure),1,f)!=1||fwrite(actual_diagnostic,64,1,f)!=1)die("write failure");uint32_t fault[]={fault_code,fault_site,fault_address};if(fwrite(fault,sizeof(fault),1,f)!=1)die("write fault");
 }
 if(fclose(f))die("close");VirtualFree(image,0,MEM_RELEASE);return 0;
}
