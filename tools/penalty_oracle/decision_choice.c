/* Actual dispatcher 007110BB..00711370, with the previous verified step
 * and the complete original choice, all applicable helpers real. */
#include "decision_choice_shared.h"
__attribute__((used)) static unsigned char bridge_before[768],bridge_after[768],*bridge_subject,*bridge_entry;
__attribute__((used)) static uint32_t bridge_cached,bridge_regs[5];
static unsigned char pressure_payloads[2][446];static unsigned pressure_length;
static uint32_t pipeline_choice_site;
#ifdef WITH_TACTIC_GATE
__attribute__((naked)) static void observe_tactic_rng(void){__asm__ volatile("movl $0,_candidate_pointer\n jmp _observe_rng");}
#endif
static unsigned pressure_seen;static int16_t pressure_sum;static unsigned char pressure_value;
static unsigned char __attribute__((thiscall)) observe_pipeline_pressure(void *match,void *player,int16_t *sum,void *list){typedef unsigned char (__attribute__((thiscall)) *Fn)(void *,void *,int16_t *,void *);unsigned char result=((Fn)va(0x6bcbd0))(match,player,sum,list);pressure_seen=1;pressure_value=result;pressure_sum=*sum;return result;}
static void *__attribute__((thiscall)) observe_pipeline_choice(void *match,int x,int y,void *action,void *moved,void *tx,void *ty,void *score,int selector){
 typedef void *(__attribute__((thiscall)) *Fn)(void *,int,int,void *,void *,void *,void *,void *,int);if(pipeline_choice_site||selector!=-1||(intptr_t)moved-(intptr_t)action!=0x54-0x8c||(intptr_t)tx-(intptr_t)action!=8||(intptr_t)ty-(intptr_t)action!=12||(intptr_t)score-(intptr_t)action!=0x28-0x8c)die("pipeline choice ABI");pipeline_choice_site=(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5;return ((Fn)va(0x6c6a30))(match,x,y,action,moved,tx,ty,score,selector);
}
__attribute__((naked)) static void execute_pipeline(void){
 __asm__ volatile(".intel_syntax noprefix\n push ebp\n push ebx\n push esi\n push edi\n sub esp,0x300\n"
 "mov edi,esp\n mov esi,offset _bridge_before+4\n mov ecx,0x2fc\n rep movsb\n"
 "mov esi,[_bridge_subject]\n movzx ebx,byte ptr [esi+0x27]\n mov eax,[_bridge_cached]\n call dword ptr [_bridge_entry]\n"
 "mov [_bridge_regs],eax\n mov [_bridge_regs+4],ebx\n mov [_bridge_regs+8],ebp\n mov [_bridge_regs+12],esi\n mov [_bridge_regs+16],edi\n"
 "mov esi,esp\n mov edi,offset _bridge_after+4\n mov ecx,0x2fc\n rep movsb\n"
 "add esp,0x300\n pop edi\n pop esi\n pop ebx\n pop ebp\n ret\n .att_syntax prefix":::"memory");
}
static void normalize_pipeline_list(HANDLE heap){
 uint16_t count;memcpy(&count,bridge_after+0x78,2);if(count>2)die("pipeline list count");pressure_length=count;memset(pressure_payloads,0,sizeof(pressure_payloads));uint32_t node=get32(bridge_after+0x7a),last=0;
 for(unsigned i=0;i<count;i++){if(!node)die("pipeline list head");unsigned char *p=(void*)node;uint32_t data=get32(p),next=get32(p+6),prev=get32(p+10);uint16_t size;memcpy(&size,p+4,2);if(size!=446||prev!=last)die("pipeline list node");memcpy(pressure_payloads[i],(void*)data,446);unsigned char *copy=pressure_payloads[i];uint32_t match=get32(copy+0x19e);if(match&&match!=(uint32_t)arena)die("pipeline payload match");put32(copy+0x19e,match!=0);
  for(unsigned j=0;j<4;j++){unsigned char *link=copy+0x1ae + j*4;uint32_t pointer=get32(link);if(pointer){uint32_t delta=pointer-(uint32_t)(arena+0x4796);if(delta%446||delta/446>=40){if((int)j<(signed char)copy[0x101])die("pipeline used payload link");continue;}put32(link,delta/446+1);}}
  last=node;node=next;
 }
 if(node||get32(bridge_after+0x7e)!=last||get32(bridge_after+0x82))die("pipeline list shape");node=get32(bridge_after+0x7a);
 for(unsigned i=0;i<count;i++){unsigned char *p=(void*)node;uint32_t data=get32(p),next=get32(p+6);if(!HeapFree(heap,0,(void*)data)||!HeapFree(heap,0,p))die("pipeline free");node=next;}
 put32(bridge_after+0x7a,count?1:0);put32(bridge_after+0x7e,count);
}
static void apply_extra(uint32_t address,uint32_t expected){uint32_t v=get32(va(address));if(v==expected)put32(va(address),(uint32_t)va(expected));else if(v!=(uint32_t)va(expected))die("pipeline relocation fingerprint");}
#ifndef DECISION_PIPELINE_NO_MAIN
int main(int argc,char **argv){
 SetErrorMode(SEM_FAILCRITICALERRORS|SEM_NOGPFAULTERRORBOX);SetUnhandledExceptionFilter(fault);
 if(argc!=3)die("usage decision_choice original output");image=map_image(argv[1]);arena=VirtualAlloc((void*)0x20000000,1048576,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE);if(arena!=(void*)0x20000000)die("pipeline arena");
 const uint32_t relocs[][2]={
#include "choice_relocations.inc"
 };for(unsigned i=0;i<sizeof(relocs)/sizeof(*relocs);i++)apply_extra(relocs[i][0],relocs[i][1]);
 const uint32_t pressure[][2]={
#include "pressure_relocations.inc"
 };for(unsigned i=0;i<sizeof(pressure)/sizeof(*pressure);i++)apply_extra(0x400000+pressure[i][0],pressure[i][1]);
 const uint32_t extra[][2]={{0x711128,0x968e38},{0x711141,0x96d7b0},{0x711147,0x96d844},{0x71117e,0x969040},{0x7111e0,0x969040},{0x6cc33b,0xa15e44},{0x6cc475,0xa15e44}};
 for(unsigned i=0;i<sizeof(extra)/sizeof(*extra);i++)apply_extra(extra[i][0],extra[i][1]);
 setup_hooks();call_hook(0x711113,0x6bcbd0,observe_pipeline_pressure);call_hook(0x7111a9,0x90cfc0,observe_rng);call_hook(0x711296,0x6c6a30,observe_pipeline_choice);call_hook(0x711309,0x6c6a30,observe_pipeline_choice);
#ifdef WITH_TACTIC_GATE
 call_hook(0x71137e,0x90cfc0,observe_tactic_rng);
#ifndef WITH_ACTION_SCORE
 const unsigned char gate_exit[]={0x8b,0x86,0x9e,1,0,0};if(memcmp(va(0x711442),gate_exit,6))die("tactic pipeline exit fingerprint");*(unsigned char*)va(0x711442)=0xc3;
#else
#ifdef WITH_SCORE_MARGIN
#ifdef WITH_DISTANCE_ADJUST
 const unsigned char distance_exit[]={0x8a,0x44,0x24,0x68};if(memcmp(va(0x7118ea),distance_exit,4))die("distance pipeline exit");*(unsigned char*)va(0x7118ea)=0xc3;
 call_hook(0x711714,0x90cfc0,observe_tactic_rng);for(unsigned i=0;i<3;i++)call_hook((uint32_t[]){0x7117bf,0x711896,0x7118af}[i],0x90cfc0,observe_tactic_rng);
 const uint32_t distance_relocs[][2]={
#include "decision_distance_relocations.inc"
 };for(unsigned i=0;i<sizeof(distance_relocs)/sizeof(*distance_relocs);i++)apply_extra(distance_relocs[i][0],distance_relocs[i][1]);
#else
 const unsigned char margin_exit[]={0x8b,0x8e,0x9e,1,0,0};if(memcmp(va(0x711761),margin_exit,6))die("margin pipeline exit fingerprint");*(unsigned char*)va(0x711761)=0xc3;call_hook(0x711714,0x90cfc0,observe_tactic_rng);
#endif
#else
 const unsigned char action_exit[]={0x0f,0xbe,0x56,0x27};if(memcmp(va(0x7116a7),action_exit,4))die("action pipeline exit fingerprint");*(unsigned char*)va(0x7116a7)=0xc3;
#endif
 const uint32_t action_relocs[][2]={
#include "decision_action_relocations.inc"
#include "shot_selection_relocations.inc"
#include "shot_base_relocations.inc"
#include "shot_score_relocations.inc"
 };for(unsigned i=0;i<sizeof(action_relocs)/sizeof(*action_relocs);i++)apply_extra(action_relocs[i][0],action_relocs[i][1]);
 const uint32_t action_rng[]={0x711527,0x711574,0x7115c2,0x7115f5,0x700d30,0x700dcb,0x700f26,0x700f32,0x700fd6,0x700ff7,0x701023,0x701042,0x701051,0x701059,0x701074,0x701128,0x701145,0x701154,0x70115c,0x701176,0x701190,0x7012d4,0x7012e7,0x7013d4,0x7013ef,0x70141b,0x70145f,0x701468,0x70149f,0x7014e3,0x7014f2,0x701544,0x701579,0x7015ae,0x701618,0x70164d,0x701682,0x7016e9,0x7016fc,0x701707,0x701826,0x7018da,0x7018e3,0x7018f3,0x701913,0x70191c,0x70192c,0x701935,0x701945,0x70194e,0x70197f,0x701a28,0x701bae,0x701f72};for(unsigned i=0;i<sizeof(action_rng)/4;i++)call_hook(action_rng[i],0x90cfc0,observe_tactic_rng);
#endif
#else
 const unsigned char exit_bytes[]={0x0f,0x84,0xcc,0,0,0};if(memcmp(va(0x711370),exit_bytes,6))die("pipeline exit fingerprint");*(unsigned char*)va(0x711370)=0xc3;
#endif
 bridge_entry=va(0x7110bb);
 HANDLE heap=HeapCreate(0,0,0);if(!heap)die("pipeline heap");put32(va(0xde4400),(uint32_t)heap);put32(va(0xde4404),0);put32(va(0x967154),(uint32_t)HeapAlloc);
 FILE *out=fopen(argv[2],"wb");if(!out)die("pipeline output");uint32_t header[]={0x31504344,432,768,44};fwrite(header,4,4,out);unsigned short old,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(old));
 unsigned char *input=malloc(1048576),*after=malloc(1048576),baseline_frame[768],baseline_payloads[2][446];if(!input||!after)die("pipeline snapshots");
 const unsigned groups[]={0,18,36,90,164,196,220,252,300,348,380,444,492,572,668,892,988,1036};
 for(unsigned k=0;k<432;k++){
  unsigned variant=k/3,id=groups[variant/8]+variant%8,pc=k%3;fixture(id);unsigned char *subject=(void*)get32(arena+0xf582),*meta=(void*)get32(arena+0x4792);
  for(unsigned i=0;i<40;i++)arena[0x4796+i*446+0x2b]=128;
  if(variant%8==7){subject[0x102]=4;subject[0x103]=subject[0x27]?0:11;}
  subject[0x101]=0;for(unsigned j=0;j<4;j++)put32(subject+0x1ae + j*4,0);
  if(variant%8==1)for(unsigned i=0;i<40;i++){unsigned char *p=arena+0x4796+i*446;if((signed char)p[0x101]<4)put32(p+0x1ba,(uint32_t[]){0x1e000,0x804e000,0x52aa0000,0xffff}[i%4]);}
  if(variant%8==3){for(unsigned i=0;i<40;i++){unsigned char *p=arena+0x4796+i*446;if(p!=subject){p[0x2b]=0;p[0x10a]=128;}}}
  if(variant%8==5){unsigned side=subject[0x27],id=(1-side)*20+1;unsigned char *p=arena+0x4796+id*446;p[0x19]=1;p[0x27]=1-side;p[0x2b]=0;p[0x10a]=4;subject[0x107]=0;put16(subject+0x19c,0);put16((void*)(get32(arena+0x8ebc+(1-side)*4)+2),0);unsigned char *cell=arena+0x215e + (subject[0x103]+subject[0x102]*12)*90;cell[0x58+1-side]=11;for(unsigned j=0;j<11;j++)put32(cell+(1-side)*44+j*4,(uint32_t)p);}
#ifdef WITH_TACTIC_GATE
  put32(arena+0x9766+(1-subject[0x27])*0x18e3,(variant%3?0x400:0));subject[0x106]=(unsigned char[]){0,1,5,127,128,255,3,20}[variant%8];
#endif
  arena[0x8ea9]=variant%11==0?255:arena[0x8ea9];arena[0xf5bd]=variant%7;arena[0xf5f3]=(variant*3)%7;meta[0x4b]=variant%5?variant%4:255;meta[0x4c]=variant%3;put16(meta+0x30,variant%3?103:1000);put16(meta+0x38,variant%2?0:0x100);put16(arena+0x8ed4,(int16_t)(variant%7-2));
  for(unsigned j=0;j<768;j++)bridge_before[j]=(unsigned char)(j*17+variant*31);memset(bridge_before,0,4);memset(bridge_before+0x78,0,14);bridge_before[0x2bc]=variant%7==0?4:0;put32(bridge_before+0x60,(uint32_t[]){0,0x3f800000,0x3fb504f3,0x40600000,0x40a00000,0x459c4000,0x2f800000,0x405fffff}[variant%8]);
#ifdef WITH_ACTION_SCORE
  for(unsigned side=0;side<2;side++){unsigned char *keeper=arena+0x4796+side*20*446;keeper[0x19]=0;keeper[0x27]=side;unsigned char *t=(void*)get32(arena+0x8ebc+side*4);put16(t,1);put32(arena+0xf59e +side*4,(uint32_t)keeper);}
  subject[0x109]=(unsigned char[]){0,1,7,20,127,128,255,3}[variant%8];put32(bridge_before+0x18,(uint32_t[]){0,0x3f800000,0x3fc00000,0x3fc00001,0x40000000,0x40600000,0x40c00000,0x41400000}[variant%8]);put32(bridge_before+0x1c,(uint32_t[]){0,0x3f800000,0x40000000,0x40c00000}[variant%4]);bridge_before[0x88]=(unsigned char[]){255,0x33,0x35,3,5,0x16,0x39,0x3a}[(variant/8)%8];arena[0x8ea9]=(variant/16)%6;arena[0x4756]=variant%5;arena[1]=(unsigned char[]){0,2,32,255}[variant%4];
#endif
 #ifdef WITH_SCORE_MARGIN
  arena[0x1ab+subject[0x27]]=(unsigned char[]){5,0,4,255}[variant%4];if(variant%4==0 && (signed char)subject[0x19]>=0 && subject[0x19]<11)put16((void*)(get32(arena+0x8ebc+subject[0x27]*4)+subject[0x19]*2),variant%8?0:3);subject[0x100]=(unsigned char[]){0,1,128,255}[(variant/4)%4];((unsigned char*)get32(subject+0x69))[0x5b]=(unsigned char[]){0,1,127,128,255}[(variant/16)%5];
 #endif
#ifdef WITH_DISTANCE_ADJUST
  bridge_before[0x68]=(unsigned char[]){0,2,255}[variant%3];unsigned side=subject[0x27];unsigned char *cell=arena+0x215e +((unsigned)subject[0x102]*12+subject[0x103])*90;if(variant%5){cell[0x58+1-side]=1;put32(cell+(1-side)*44,(uint32_t)(arena+0x4796+(1-side)*20*446));}
#endif
  uint32_t before[]={0x91ea30+variant,variant%2?50999:(variant*53)%51000,17};bridge_subject=subject;bridge_cached=variant%5?(uint32_t)subject:0;
#ifdef WITH_DISTANCE_ADJUST
 bridge_cached=variant%5?(uint32_t)subject:0;if(!bridge_cached)put32(bridge_before+0x18,0);
#endif
 memcpy(input,arena,1048576);uint32_t baseline_regs[5],baseline_rng[3],rng_after[3];
  for(unsigned pass=0;pass<2;pass++){
   memcpy(arena,input,1048576);reset_rng(before);hooks(pass);candidate_pointer=NULL;draw_count=numeric_count=depth=proposal_count=external_count=initial_count=0;pipeline_choice_site=0;pressure_seen=0;pressure_value=0;pressure_sum=0;memset(bridge_after,0,768);
   unsigned short sw_before,sw_after,cw;__asm__ volatile("fnclex\n fldcw %0"::"m"(modes[pc]));__asm__ volatile("fnstsw %0":"=m"(sw_before));execute_pipeline();__asm__ volatile("fnstsw %0\n fnstcw %1":"=m"(sw_after),"=m"(cw));state(rng_after);normalize_pipeline_list(heap);
   if(cw!=modes[pc]||((sw_before^sw_after)&0x3800)||get32(va(0xb67a34))!=0x12345678||depth)die("pipeline control");
   if(!pass){memcpy(after,arena,1048576);memcpy(baseline_frame,bridge_after,768);memcpy(baseline_regs,(const void*)bridge_regs,20);memcpy(baseline_rng,rng_after,12);memcpy(baseline_payloads,pressure_payloads,sizeof(pressure_payloads));}else if(memcmp(after,arena,1048576)||memcmp(baseline_frame,bridge_after,768)||memcmp(baseline_regs,(const void*)bridge_regs,20)||memcmp(baseline_rng,rng_after,12)||memcmp(baseline_payloads,pressure_payloads,sizeof(pressure_payloads)))die("pipeline observer changed result");
  }
  hooks(0);if(pressure_value>11)die("pipeline pressure domain");
  unsigned char original_flag=input[0x8eb2],original_word[2];memcpy(original_word,input+(subject-arena)+0x29,2);memcpy(input+(subject-arena)+0x29,subject+0x29,2);input[0x8eb2]=arena[0x8eb2];
#ifdef WITH_ACTION_SCORE
 unsigned char saved_players[17840],saved_caches[8];memcpy(saved_players,input+0x4796,sizeof(saved_players));memcpy(saved_caches,input+0xf59e,8);memcpy(input+0x4796,arena+0x4796,sizeof(saved_players));memcpy(input+0xf59e,arena+0xf59e,8);
#endif
 if(memcmp(input,arena,1048576))die("pipeline unexpected arena write");
#ifdef WITH_ACTION_SCORE
 memcpy(input+0x4796,saved_players,sizeof(saved_players));memcpy(input+0xf59e,saved_caches,8);
#endif
 memcpy(input+(subject-arena)+0x29,original_word,2);input[0x8eb2]=original_flag;
  uint32_t row[]={k,id,(uint32_t[]){24,53,64}[pc],1048576,bridge_cached?((unsigned char*)bridge_cached-(arena+0x4796))/446+1:0,before[0],before[1],before[2]};fwrite(row,4,8,out);fwrite(input,1048576,1,out);fwrite(bridge_before,768,1,out);
  uint16_t word;memcpy(&word,subject+0x29,2);uint32_t result[]={word,bridge_regs[0],bridge_regs[1]&255,bridge_regs[2],rng_after[0],rng_after[1],rng_after[2],draw_count,pressure_seen,pressure_value,(uint32_t)(int32_t)pressure_sum,arena[0x8eb2],pressure_length,pipeline_choice_site};fwrite(result,4,14,out);fwrite(bridge_after,768,1,out);fwrite(pressure_payloads,sizeof(pressure_payloads),1,out);
#ifdef WITH_ACTION_SCORE
 fwrite(arena+0x4796,17840,1,out);for(unsigned side=0;side<2;side++){uint32_t pointer=get32(arena+0xf59e +side*4);uint32_t token=pointer?(pointer-(uint32_t)arena-0x4796)/446+1:0;fwrite(&token,4,1,out);}
#endif
 fwrite(draws,sizeof(Draw),draw_count,out);
 }
 __asm__ volatile("fldcw %0"::"m"(old));if(ferror(out)||fclose(out)||!HeapDestroy(heap))die("pipeline close");return 0;
}

#endif
