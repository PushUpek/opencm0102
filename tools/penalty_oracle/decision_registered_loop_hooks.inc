/* Original registration and complete helper execution on an owned private heap. */
#include "decision_registered_registry.inc"
#pragma pack(push,1)
typedef struct {uint32_t site,code,severity,source,other,before[3],after[3];RegSnap registry;} RegisteredEvent;
typedef struct {uint32_t count,entered,setters,registrations,steps,news,heap,frees;RegisteredEvent events[2];RegSnap registry;RegAlloc allocs[3];uint32_t sizes[3],free_tokens[19];} RegisteredExtra;
#pragma pack(pop)
__attribute__((used))static RegisteredExtra registered_extra;
__attribute__((used))static uint32_t registered_source,registered_partner,registered_effect_field;
static unsigned registered_pass;static uint32_t registered_original_heap;static RegSnap registered_baseline;static unsigned registered_baseline_heap;
__attribute__((used))static void *registered_action_entry,*registered_setter_entry,*registered_registration_entry;
static void registered_scope(void){
 put32(va(0xde4400),(uint32_t)reg_heap);put32(va(0x967154),(uint32_t)reg_heap_alloc);put32(va(0x96715c),(uint32_t)reg_heap_free);reg_hooks(registered_pass!=0);FlushInstructionCache(GetCurrentProcess(),image,0x600000);
}
__attribute__((used,noinline))static void registered_enter(void){registered_scope();registered_effect_field=registered_partner?get32((unsigned char*)registered_partner+0x4d):0;}
__attribute__((naked))static void registered_action(void){__asm__ volatile("pushfl\n pushal\n movl 40(%esp),%eax\n movl %eax,_registered_source\n movl 48(%esp),%eax\n movl %eax,_registered_partner\n call _registered_enter\n popal\n popfl\n jmp *_registered_action_entry");}
__attribute__((naked))static void registered_setter(void){__asm__ volatile("pushfl\n incl _registered_extra+8\n popfl\n jmp *_registered_setter_entry");}
__attribute__((naked))static void registered_registration(void){__asm__ volatile("pushfl\n incl _registered_extra+12\n popfl\n jmp *_registered_registration_entry");}
static void __attribute__((thiscall)) registered_event(void*self,uint32_t code,uint32_t severity,uint32_t source,uint32_t other){
 if(registered_extra.count>=2||self!=arena)die("registered event ABI/count");RegisteredEvent*d=registered_extra.events+registered_extra.count++;d->site=(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5;d->code=code;d->severity=(uint32_t)(int32_t)(int8_t)severity;d->source=source;d->other=other;state(d->before);
 if(registered_extra.count==1){normal_meta[12]=d->site;normal_meta[13]=code;normal_meta[14]=severity;normal_meta[15]=source;normal_meta[16]=other;normal_meta[17]=source==registered_source?0:1;}
 ((void (__attribute__((thiscall))*)(void*,uint32_t,uint32_t,uint32_t,uint32_t))va(0x6d0980))(self,code,severity,source,other);state(d->after);reg_snapshot(&d->registry,(void*)get32(arena+0x1c028));
}
static void registered_setup(void){
 if(sizeof(RegisteredExtra)!=1018)die("registered layout");reg_init_image();registered_action_entry=va(0x6cfe10);registered_setter_entry=va(0x7160e0);registered_registration_entry=va(0x62be00);
 unsigned char*p=va(0x70eda1);if(p[0]!=0xe8||get32(p+1)+0x70eda6!=0x6cfe10)die("registered action CALL");put32(p+1,(uint32_t)registered_action-(uint32_t)(p+5));
 call_hook(0x6d0ada,0x7160e0,registered_setter);call_hook(0x6d0ae5,0x7160e0,registered_setter);call_hook(0x6d09ed,0x62be00,registered_registration);
}
static void registered_begin(unsigned pass){
 registered_pass=pass;registered_effect_field=0;registered_original_heap=get32(va(0xde4400));memset(&registered_extra,0,sizeof(registered_extra));
 reg_seed((RegSnap*)(arena+0x1e000));put32(arena+0x1c028,(uint32_t)reg_header);reg_hooks(0);
 put32(va(0xde4400),registered_original_heap);put32(va(0x967154),(uint32_t)reg_real_alloc);put32(va(0x96715c),(uint32_t)reg_real_free);
}
static void registered_finish(unsigned pass){
 RegSnap snap;reg_snapshot(&snap,(void*)get32(arena+0x1c028));put32(arena+0x1c028,snap.present);
 if(!pass){registered_baseline=snap;registered_baseline_heap=reg_api_count;}else if(memcmp(&registered_baseline,&snap,sizeof(snap))||registered_baseline_heap!=reg_api_count)die("registered observer state difference");
 registered_extra.registry=snap;registered_extra.steps=reg_steps;registered_extra.news=reg_new_count;registered_extra.heap=reg_api_count;memcpy(registered_extra.allocs,reg_allocs,sizeof(reg_allocs));memcpy(registered_extra.sizes,reg_api_sizes,sizeof(reg_api_sizes));
 registered_scope();reg_cleanup();registered_extra.frees=reg_free_count;memcpy(registered_extra.free_tokens,reg_free_tokens,sizeof(reg_free_tokens));
 put32(va(0xde4400),registered_original_heap);put32(va(0x967154),(uint32_t)reg_real_alloc);put32(va(0x96715c),(uint32_t)reg_real_free);reg_hooks(0);
}
