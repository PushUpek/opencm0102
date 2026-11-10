/* Complete original post-risk loop with real event effects and ownership. */
#define ACTION_SEVERITY_NO_MAIN
#include "action_severity.c"
static void put16(void*p,uint16_t v){memcpy(p,&v,2);}
#include "event_registration.inc"
#pragma pack(push,1)
typedef struct {uint32_t site,code,severity,source,other,before[3],after[3];RegSnap registry;} LoopActualEvent;
typedef struct {
 uint32_t id,pc,commands[2],factors[2],kind[2],severity[2],tokens[2],designated,mode,info[2],ids[2];
 uint32_t counter_before,counter_after,flag_before,flag_after,before_rng[3],after_rng[3];
 unsigned char before_players[2][446],after_players[2][446];
 uint32_t count,entered,setters,registrations,steps,new_count,heap_count,free_count,draw_count;
 LoopActualEvent events[2];SeverityDraw draws[16];RegSnap before_registry,after_registry;
 RegAlloc allocs[3];uint32_t heap_sizes[3],frees[19];
} LoopActualRow;
#pragma pack(pop)
__attribute__((used)) static void *le_entry,*le_match,*le_setter_entry,*le_registration_entry,*le_admit_back;
__attribute__((used)) static uint32_t le_factors[2],le_kind[2],le_severity[2],le_entered,le_setters,le_registrations;
static uint32_t le_count,le_draw_count;static LoopActualEvent le_events[2];static SeverityDraw le_draws[16];
__attribute__((naked)) static void le_frame(void){__asm__ volatile(
 "subl $24,%esp\n pushl %ebx\n pushl %ebp\n pushl %esi\n pushl %edi\n"
 "movl _le_factors,%eax\n movl %eax,0x18(%esp)\n movl _le_factors+4,%eax\n movl %eax,0x1c(%esp)\n"
 "movl _le_kind,%eax\n movb %al,0x12(%esp)\n movl _le_kind+4,%eax\n movb %al,0x13(%esp)\n"
 "movl _le_severity,%eax\n movb %al,0x14(%esp)\n movl _le_severity+4,%eax\n movb %al,0x15(%esp)\n"
 "movl 0x2c(%esp),%esi\n movl 0x34(%esp),%ebx\n movl _le_match,%edi\n jmp *_le_entry");}
__attribute__((naked)) static void le_setter(void){__asm__ volatile("pushfl\n incl _le_setters\n popfl\n jmp *_le_setter_entry");}
__attribute__((naked)) static void le_registration(void){__asm__ volatile("pushfl\n incl _le_registrations\n popfl\n jmp *_le_registration_entry");}
__attribute__((naked)) static void le_admit(void){__asm__ volatile("incl _le_entered\n movl 0x1c(%esp),%eax\n testl %eax,%eax\n jmp *_le_admit_back");}
static int __cdecl le_observe(int bound){
 if(le_draw_count>=16)die("trace capacity");SeverityDraw*d=le_draws+le_draw_count++;d->site=(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5;d->bound=bound;state(d->before);d->result=((int (__cdecl*)(int))va(0x90cfc0))(bound);state(d->after);return d->result;
}
static void __attribute__((thiscall)) le_event(void*self,uint32_t code,uint32_t severity,uint32_t source,uint32_t other){
 if(self!=le_match||le_count>=2)die("event ABI/count");LoopActualEvent*d=le_events+le_count++;d->site=(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5;d->code=code;d->severity=(uint32_t)(int32_t)(int8_t)severity;d->source=source;d->other=other;state(d->before);
 ((void (__attribute__((thiscall))*)(void*,uint32_t,uint32_t,uint32_t,uint32_t))va(0x6d0980))(self,code,severity,source,other);state(d->after);reg_snapshot(&d->registry,(void*)get32((unsigned char*)get32(va(0xb63d28))+0x28));
}
/* Event snapshots use the manager's owner, not its pointer slot itself. */
static void registry_fixture(RegSnap*s,unsigned v){
 memset(s,0,sizeof(*s));s->present=1;s->count=v%13==0?65535:4;s->head=100;s->tail=103;s->cursor=100+v%4;s->n=4;
 for(unsigned i=0;i<4;i++){RegNode*n=s->nodes+i;n->token=100+i;n->payload=200+i;n->size=6;n->next=i<3?101+i:0;n->previous=i?99+i:0;put32(n->data,i==1?111:i==2&&v%2?222:i==3&&v%4==3?111:900+i);n->data[4]=(unsigned char[]){1,2,5,6,11,255}[(v+i)%6];n->data[5]=(unsigned char)(int8_t[]){-128,-1,0,50,99,127}[(v+i)%6];}
}
int main(int argc,char**argv){
 if(argc!=3)die("usage");image=map_image(argv[1]);const uint32_t relocs[][2]={
#include "action_loop_events_relocations.inc"
 };for(unsigned i=0;i<sizeof(relocs)/sizeof(*relocs);i++){if(get32(va(relocs[i][0]))!=relocs[i][1])die("relocation");put32(va(relocs[i][0]),(uint32_t)va(relocs[i][1]));}reg_init_image();
 unsigned char*arena=VirtualAlloc((void*)0x20000000,65536,MEM_COMMIT|MEM_RESERVE,PAGE_READWRITE),*snapshot=malloc(65536),*baseline=malloc(65536),*check=malloc(65536);if(arena!=(void*)0x20000000||!snapshot||!baseline||!check)die("arena");le_match=arena;entry=le_frame;le_entry=va(0x6d01fc);le_setter_entry=va(0x7160e0);le_registration_entry=va(0x62be00);le_admit_back=va(0x6d09f8);
 unsigned char admit_bytes[6];memcpy(admit_bytes,va(0x6d09f2),6);if(memcmp(admit_bytes,"\x8b\x44\x24\x1c\x85\xc0",6))die("admit");
 const unsigned calls[]={0x6d04c5,0x6d055f,0x6d0595,0x6d05b9,0x6d05dd,0x6d0601,0x6d0625,0x6d0649,0x6d066d,0x6d0691,0x6d06c1,0x6d06f1,0x6d0721,0x6d0751,0x6d0781,0x6d07b1,0x6d07e1,0x6d0811,0x6d0841};const unsigned rngsites[]={0x6d0394,0x6d03e0,0x6d0474,0x6d04e8,0x6d099d,0x6d09ae,0x6d0a41,0x6d0a6c};
 FILE*out=fopen(argv[2],"wb");if(!out)die("output");uint32_t h[]={0x31454c41,12288,sizeof(LoopActualRow),0};
#ifdef CM_LOOP_EVENT_ACTION_COMMANDS
 h[3]=1;
#endif
 fwrite(h,4,4,out);unsigned short saved,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(saved));
 for(unsigned k=0;k<12288;k++){
  LoopActualRow row;memset(&row,0,sizeof(row));unsigned v=k/3,group=v/256,shape=(v/32+group)%8;row.id=k;row.pc=(unsigned[]){24,53,64}[k%3];
  row.tokens[0]=shape==0||shape==2?0:0x20001000;row.tokens[1]=shape==0||shape==1?0:shape==4?row.tokens[0]:0x20001200;
  row.designated=(unsigned[]){0,row.tokens[0],row.tokens[1],0x20001400}[v/8%4];row.mode=(unsigned[]){0,4,3,255}[group%4];
  for(unsigned i=0;i<2;i++){row.commands[i]=(unsigned[]){1,5,34,44,47,19,0,0xffff}[(v/8+group)%8];if(i)row.commands[i]=(unsigned[]){5,1,44,47,34,42,12,0xdead0005}[(v/16+group)%8];row.factors[i]=le_factors[i]=(unsigned[]){0x461c4000,0x47000000,0xc7000000,0x3fa66666,0x459c3fff,0x461c4000,0x461c4000,0x461c4000}[(group+i)%8];row.kind[i]=le_kind[i]=(v*(i?73:1)+i*11)&255;row.severity[i]=le_severity[i]=(v*(i?17:31)+i*29)&255;row.info[i]=(uint32_t)(int32_t)(int8_t)(v*13+i*37);row.ids[i]=i?222:111;}
  if(group==15){row.tokens[0]=0x20001000;row.tokens[1]=0;row.designated=0;row.mode=0;row.commands[0]=v%2?5:1;row.kind[0]=le_kind[0]=v%2?(unsigned[]){6,9,10}[v/2%3]:v/2%5+1;row.factors[0]=le_factors[0]=0x47000000;}
#ifdef CM_LOOP_EVENT_ACTION_COMMANDS
  if(row.tokens[0]&&!row.tokens[1])row.commands[0]=v%2?0x6c:16;
#endif
  if(row.tokens[0]&&row.tokens[0]==row.tokens[1]){row.info[1]=row.info[0];row.ids[1]=row.ids[0];}
  row.counter_before=(uint32_t)(int32_t)(int16_t[]){-32768,0,3,4,5,6,7,32767}[v/64%8];row.flag_before=(unsigned[]){0,1,255}[v%3];row.before_rng[0]=0x8ab91234+v;row.before_rng[1]=(unsigned[]){0,50999,50998,(v*53)%51000}[v%4];row.before_rng[2]=(v*17)%32768;
  memset(arena,0x5a,65536);for(unsigned i=0;i<2;i++)if(row.tokens[i]){unsigned char*p=arena+row.tokens[i]-0x20000000;put32(p+0x4d,(unsigned[]){0x457a0000,0x459c4000,0x461c4000,0x47000000}[(group+i)%4]);put32(p+0xd5,(unsigned[]){0,0x80000000,0x47000000,0xc7000000}[(v+i)%4]);put32(p+0xd9,(unsigned[]){0x3f800000,0x41800000,0x42800000,0xbf800000}[v/4%4]);put32(p+0x79,(unsigned[]){0x3f800000,0x40000000,0x40000001,0x41000000}[v/16%4]);put16((char*)p+0x31,(uint16_t)(v*37+i));put32(p+0x69,(uint32_t)(arena+0x2000+i*0x100));put32(p+0x6d,(uint32_t)(arena+0x3000+i*0x100));put32(arena+0x2000+i*0x100,row.ids[i]);arena[0x3000+i*0x100+0x2d]=(unsigned char)row.info[i];}
  put32(arena+0xf582,row.designated);arena[0x8ea9]=(unsigned char)row.mode;put16(arena+0xf639,(uint16_t)row.counter_before);arena[0x8eb5]=(unsigned char)row.flag_before;put32(arena+0x4028,0);for(unsigned i=0;i<2;i++)if(row.tokens[i])memcpy(row.before_players[i],arena+row.tokens[i]-0x20000000,446);memcpy(snapshot,arena,65536);registry_fixture(&row.before_registry,v);
  args[0]=row.tokens[0];args[1]=row.commands[0];args[2]=row.tokens[1];args[3]=row.commands[1];args[4]=0;
  RegSnap baseline_registry;uint32_t baseline_rng[3],baseline_heap;
  for(unsigned pass=0;pass<2;pass++){
   memcpy(arena,snapshot,65536);reg_seed(&row.before_registry);reg_hooks(pass);put32(arena+0x4028,(uint32_t)reg_header);put32(va(0xb63d28),(uint32_t)(arena+0x4000));reset_rng(row.before_rng);le_count=le_draw_count=le_entered=le_setters=le_registrations=0;memset(le_events,0,sizeof(le_events));memset(le_draws,0,sizeof(le_draws));
   for(unsigned j=0;j<19;j++)patch_rng(calls[j],pass?(void*)le_event:va(0x6d0980));for(unsigned j=0;j<8;j++)patch_rng(rngsites[j],pass?(void*)le_observe:va(0x90cfc0));patch_rng(0x6d09ed,pass?(void*)le_registration:le_registration_entry);patch_rng(0x6d0ada,pass?(void*)le_setter:le_setter_entry);patch_rng(0x6d0ae5,pass?(void*)le_setter:le_setter_entry);memcpy(va(0x6d09f2),admit_bytes,6);if(pass){*(unsigned char*)va(0x6d09f2)=0xe9;put32(va(0x6d09f3),(uint32_t)le_admit-(uint32_t)va(0x6d09f7));}
   unsigned short cw,sw0,sw1;uint32_t seh0,seh1;__asm__ volatile("fnclex; fldcw %2; fnstsw %0; movl %%fs:0,%1":"=m"(sw0),"=r"(seh0):"m"(modes[k%3]));execute();__asm__ volatile("fnstcw %0; fnstsw %1; movl %%fs:0,%2":"=m"(cw),"=m"(sw1),"=r"(seh1));if(!abi_ok||cw!=modes[k%3]||((sw0^sw1)&0x3800)||seh0!=seh1)die("loop ABI/CW/TOP/SEH");state(row.after_rng);
   RegSnap registry;reg_snapshot(&registry,(void*)get32(arena+0x4028));put32(arena+0x4028,registry.present);
   if(!pass){memcpy(baseline,arena,65536);memcpy(baseline_rng,row.after_rng,12);baseline_registry=registry;baseline_heap=reg_api_count;}else if(memcmp(baseline,arena,65536)||memcmp(baseline_rng,row.after_rng,12)||memcmp(&baseline_registry,&registry,sizeof(registry))||baseline_heap!=reg_api_count)die("observer difference");
   memcpy(check,arena,65536);const unsigned ranges[][2]={{0x1c,2},{0x2b,1},{0x31,2},{0x4d,4},{0x55,8},{0xd5,4}};for(unsigned i=0;i<2;i++)if(row.tokens[i])for(unsigned j=0;j<6;j++){unsigned o=row.tokens[i]-0x20000000+ranges[j][0];memcpy(check+o,snapshot+o,ranges[j][1]);}memcpy(check+0x4028,snapshot+0x4028,4);memcpy(check+0xf639,snapshot+0xf639,2);check[0x8eb5]=snapshot[0x8eb5];if(memcmp(check,snapshot,65536))die("loop write footprint");
   if(pass){row.after_registry=registry;row.steps=reg_steps;row.new_count=reg_new_count;row.heap_count=reg_api_count;memcpy(row.allocs,reg_allocs,sizeof(reg_allocs));memcpy(row.heap_sizes,reg_api_sizes,sizeof(reg_api_sizes));}reg_cleanup();if(pass){row.free_count=reg_free_count;memcpy(row.frees,reg_free_tokens,sizeof(reg_free_tokens));}
  }
  for(unsigned i=0;i<2;i++)if(row.tokens[i])memcpy(row.after_players[i],arena+row.tokens[i]-0x20000000,446);row.counter_after=(uint32_t)(int32_t)(int16_t)get32(arena+0xf639);row.flag_after=arena[0x8eb5];row.count=le_count;row.entered=le_entered;row.setters=le_setters;row.registrations=le_registrations;row.draw_count=le_draw_count;memcpy(row.events,le_events,sizeof(le_events));memcpy(row.draws,le_draws,sizeof(le_draws));if(fwrite(&row,sizeof(row),1,out)!=1)die("write");
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(out))die("close");return 0;
}
