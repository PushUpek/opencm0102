#define ACTION_EVENT_NO_MAIN
#include "action_event.c"
#include "event_registration.inc"
#pragma pack(push,1)
typedef struct {Row event;uint32_t record_id,registration_calls,steps,new_count,heap_count,free_count;RegSnap before,after;RegAlloc allocs[3];uint32_t heap_sizes[3],frees[19];} RegisteredRow;
#pragma pack(pop)
__attribute__((used)) static uint32_t registered_calls;
__attribute__((used)) static void *registration_entry;
__attribute__((naked)) static void observe_registration(void){__asm__ volatile("pushfl\n incl _registered_calls\n popfl\n jmp *_registration_entry");}
int main(int argc,char **argv){
 if(argc!=3||sizeof(RegisteredRow)!=1804)die("usage/layout");image=map_image(argv[1]);
 const uint32_t relocs[][2]={
#include "choice_relocations.inc"
#include "action_event_relocations.inc"
 };for(unsigned i=0;i<sizeof(relocs)/sizeof(*relocs);i++){if(get32(va(relocs[i][0]))!=relocs[i][1])die("event relocation");put32(va(relocs[i][0]),(uint32_t)va(relocs[i][1]));}
 reg_init_image();registration_entry=va(0x62be00);entry=va(0x6d0980);admit_back=va(0x6d09f8);setter_entry=va(0x7160e0);
 unsigned char admit_bytes[6];memcpy(admit_bytes,va(0x6d09f2),6);
 const uint32_t rng_sites[]={0x6d099d,0x6d09ae,0x6d0a41,0x6d0a6c},setter_sites[]={0x6d0ada,0x6d0ae5};
 unsigned char *arena=VirtualAlloc((void*)0x20000000,65536,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE),*snapshot=malloc(65536),*baseline=malloc(65536),*check=malloc(65536);
 if(arena!=(void*)0x20000000||!snapshot||!baseline||!check)die("arena");match=arena;source=arena+0x4796;
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x31524541,12288,1804};fwrite(header,4,3,out);
 unsigned short saved,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(saved));
 const uint32_t fields[]={0x461c4000,0x45dddfff,0x459c4000,0x459c3fff,0x47000000,0xc7000000,0,0x80000000,0x37800000,0xb7800000,0x45fa0000,0x45c00000,0x461c3fff,0x461c4001,0x46400000,0x45dde001};
 for(uint32_t k=0;k<12288;k++){
  RegisteredRow rr;memset(&rr,0,sizeof(rr));Row *row=&rr.event;uint32_t v=k/768,sv=k/3%256,key=(k/3+(v%4)*9*256)%16384;if(v==9)key=9*256+sv;
  reg_fixture(&rr.before,key);unsigned n=rr.before.n,mode=key/256/9%4;
  rr.record_id=mode==0||!n?0x80000000:mode==1?get32(rr.before.nodes[0].data):mode==2?get32(rr.before.nodes[n-1].data):777;
  unsigned old_code=n?rr.before.nodes[mode==2?n-1:0].data[4]:1;
  unsigned incoming=mode&&n&&old_code<128?old_code:(unsigned[]){1,2,3,4,5,6,9,10}[v%8];
  row->id=k;row->precision=(uint32_t[]){24,53,64}[k%3];row->code=0x12340000|incoming;row->severity=0xcafe0000|sv;row->source_token=(uint32_t)source;row->other_token=v%3==0?0:v%3==1?(uint32_t)source:(uint32_t)(arena+0x6000);row->info2d=(int8_t)(k/13+v*31);
  int count=(int[]){-1,3,4,5,6,7,32767,0}[v%8];row->counter_before=count;row->flag_before=(unsigned[]){0,1,255}[v%3];row->rng_before[0]=0x12345678+k/3;row->rng_before[1]=(unsigned[]){0,50999,50998,k*53%51000}[v%4];row->rng_before[2]=k*17%32768;
  if(count>3&&count<=6){unsigned idx=k*13%50000;row->rng_before[1]=idx;if(v<8)row->rng_before[2]=(count-get32(va(0xaa2454+4*(idx+1)))%count)%count;else{for(;;idx++){unsigned bias=(500-get32(va(0xaa2454+4*(idx+2)))%500)%500;if((bias+get32(va(0xaa2454+4*(idx+1))))%count){row->rng_before[1]=idx;row->rng_before[2]=bias;break;}if(idx>=50996)die("guard search");}}}
  memset(arena,0x5a,65536);other=(void*)row->other_token;unsigned char *s=source;s[0x1c]=k/3%3?1:0;s[0x1d]=(unsigned char)k;s[0x2b]=0x79;
  put32(s+0x4d,count>6?0x7fc12345:fields[(sv+v)%16]);put32(s+0xd5,count>6?0x7fc98765:fields[(sv*7+v)%16]);put32(s+0x59,0xffc56789);put32(s+0x55,0x11223344);put16(s+0x31,(uint16_t)(k*37));
  put32(s+0x69,(uint32_t)(arena+0x7100));put32(s+0x6d,(uint32_t)(arena+0x7000));put32(arena+0x7100,rr.record_id);arena[0x702d]=(unsigned char)row->info2d;
  if(other&&other!=source)put16((unsigned char*)other+0x31,(uint16_t)(k*17));row->other_before=other?get16((unsigned char*)other+0x31):0;
  put16(arena+0xf639,(uint16_t)count);arena[0x8eb5]=(unsigned char)row->flag_before;memcpy(row->before,source,446);memcpy(snapshot,arena,65536);
  RegSnap baseline_list;uint32_t baseline_rng[3],baseline_heap=0;
  for(int pass=0;pass<2;pass++){
   memcpy(arena,snapshot,65536);reg_seed(&rr.before);reg_hooks(pass);unsigned char manager[64],manager_before[64];memset(manager,0xa5,64);put32(manager+0x28,(uint32_t)reg_header);memcpy(manager_before,manager,64);put32(va(0xb63d28),(uint32_t)manager);
   reset_rng(row->rng_before);code=row->code;severity=row->severity;entered=setters=draw_count=registered_calls=0;memset(draws,0,sizeof(draws));
   memcpy(va(0x6d09f2),admit_bytes,6);if(pass){*(unsigned char*)va(0x6d09f2)=0xe9;put32(va(0x6d09f3),(uint32_t)observe_admit-(uint32_t)va(0x6d09f7));}
   for(unsigned i=0;i<4;i++)patch_call(rng_sites[i],0x90cfc0,pass?(void*)observe_rng:va(0x90cfc0));for(unsigned i=0;i<2;i++)patch_call(setter_sites[i],0x7160e0,pass?(void*)observe_setter:va(0x7160e0));patch_call(0x6d09ed,0x62be00,pass?(void*)observe_registration:va(0x62be00));
   unsigned short sw0,sw1,cw;uint32_t seh0,seh1;__asm__ volatile("fnclex; fldcw %1; fnstsw %0":"=m"(sw0):"m"(modes[k%3]));
   __asm__ volatile("movl %%fs:0,%0":"=r"(seh0));execute();__asm__ volatile("fnstsw %0; fnstcw %1; movl %%fs:0,%2":"=m"(sw1),"=m"(cw),"=r"(seh1));
   if(!abi_ok||cw!=modes[k%3]||((sw0^sw1)&0x3800)||seh0!=seh1)die("registered event ABI/CW/TOP/SEH");state(row->rng_after);
   RegSnap snap;reg_snapshot(&snap,(void*)get32(manager+0x28));memcpy(manager_before+0x28,manager+0x28,4);if(memcmp(manager_before,manager,64))die("manager writes");
   if(!pass){memcpy(baseline,arena,65536);memcpy(baseline_rng,row->rng_after,12);baseline_list=snap;baseline_heap=reg_api_count;}
   else{
    if(memcmp(baseline,arena,65536)||memcmp(baseline_rng,row->rng_after,12)||memcmp(&baseline_list,&snap,sizeof(snap))||baseline_heap!=reg_api_count)die("registered observer changed result");
    rr.after=snap;rr.registration_calls=registered_calls;rr.steps=reg_steps;rr.new_count=reg_new_count;rr.heap_count=reg_api_count;memcpy(rr.allocs,reg_allocs,sizeof(rr.allocs));memcpy(rr.heap_sizes,reg_api_sizes,sizeof(rr.heap_sizes));
   }
   memcpy(check,arena,65536);const unsigned ranges[][2]={{0x1c,2},{0x2b,1},{0x31,2},{0x4d,4},{0x55,8},{0xd5,4}};
   for(unsigned i=0;i<6;i++)memcpy(check+0x4796+ranges[i][0],snapshot+0x4796+ranges[i][0],ranges[i][1]);if(other&&other!=source)memcpy(check+((unsigned char*)other-arena)+0x31,snapshot+((unsigned char*)other-arena)+0x31,2);memcpy(check+0xf639,snapshot+0xf639,2);check[0x8eb5]=snapshot[0x8eb5];if(memcmp(check,snapshot,65536))die("event writes");
   reg_cleanup();if(pass){rr.free_count=reg_free_count;memcpy(rr.frees,reg_free_tokens,sizeof(rr.frees));}
  }
  memcpy(row->after,source,446);row->counter_after=get16(arena+0xf639);row->flag_after=arena[0x8eb5];row->other_after=other?get16((unsigned char*)other+0x31):0;row->entered=entered;row->setters=setters;row->draw_count=draw_count;memcpy(row->draws,draws,sizeof(draws));if(fwrite(&rr,sizeof(rr),1,out)!=1)die("write");
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(out))die("close");return 0;
}
