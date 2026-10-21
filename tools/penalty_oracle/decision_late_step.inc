/* Continuous boundary instrumentation; all helper bodies remain original. */
__attribute__((used)) static uint32_t late_exit,late_delta,late_argument,late_fixture_calls,late_context_calls,late_entry_sp,late_exit_sp;
__attribute__((used)) static void *late_gate_entry,*late_context_entry,*late_poison_trampoline;
static unsigned late_poison_patch;
__attribute__((naked)) static void observe_late_fixture(void){__asm__ volatile("pushfl\n incl _late_fixture_calls\n popfl\n jmp *_late_gate_entry");}
__attribute__((naked)) static void observe_late_context(void){__asm__ volatile("pushfl\n incl _late_context_calls\n popfl\n jmp *_late_context_entry");}
__attribute__((naked)) static void late_normal(void){__asm__ volatile("movl %esp,_late_exit_sp\n movl $0x711a87,_late_exit\n movl $0,_late_delta\n ret");}
__attribute__((naked)) static void late_early(void){__asm__ volatile("movl %esp,_late_exit_sp\n movl $0x7139cb,_late_exit\n movl $-4,_late_delta\n popl _late_argument\n ret");}
__attribute__((naked)) static void late_poison(void){__asm__ volatile("movl %esp,_late_entry_sp\n movl $0xc1e2a3b4,%eax\n movl $0xd2e3b4c5,%ecx\n movl $0xe3f4c5d6,%edx\n movl $0xf405d6e7,%edi\n xorl $0xa5c30000,%ebx\n jmp *_late_poison_trampoline");}
static void late_stop(uint32_t at,const unsigned char *expected,void *fn){unsigned char *p=va(at);if(memcmp(p,expected,5))die("late step exit fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)fn-(uint32_t)p-5);}
static void late_setup(void){
 apply_extra(0x5fe097,0xae2364);
 for(unsigned i=0;i<3;i++)call_hook((uint32_t[]){0x711921,0x7119b5,0x7119be}[i],0x90cfc0,observe_tactic_rng);
 late_gate_entry=va(0x6d42a0);late_context_entry=va(0x6ce310);call_hook(0x7119d8,0x6d42a0,observe_late_fixture);call_hook(0x711a0a,0x6ce310,observe_late_context);
 late_stop(0x711a87,(unsigned char[]){0xd9,0x44,0x24,0x18,0xdc},late_normal);late_stop(0x7139cb,(unsigned char[]){0x8b,0xce,0xe8,0xae,0xb2},late_early);
 late_poison_trampoline=entry_hook(0x7118ea,(unsigned char[]){0x8a,0x44,0x24,0x68,0x84,0xc0},6,late_poison);late_poison_patch=patch_count-1;
}
static void late_begin(unsigned pass){
 late_exit=late_delta=late_argument=late_fixture_calls=late_context_calls=late_entry_sp=late_exit_sp=0;
 if(pass<2){Patch *p=patches+late_poison_patch;memcpy(p->site,p->before,p->length);FlushInstructionCache(GetCurrentProcess(),p->site,p->length);}
}
static uint32_t late_mask(void){for(unsigned j=0;j<draw_count;j++)if(draws[j].site==0x711921)return UINT32_MAX;return 255;}
static int late_register_mismatch(const uint32_t *expected,const uint32_t *actual,unsigned pass){
 if(pass==1)return memcmp(expected,actual,20)!=0;
 // EBX is not live into the tail. Preserve BL on skipped paths; a clock
 // draw defines all of EBX. EBP/ESI remain the cached record/source identity.
 return ((expected[1]^actual[1])&late_mask())||expected[2]!=actual[2]||expected[3]!=actual[3];
}
static void late_fixture(unsigned v,unsigned id,unsigned char *subject,unsigned char *meta){
 unsigned side=subject[0x27];
 put16(arena+0x8ed0,(uint16_t[]){0x8000,769,880,990,1100,0x7fff}[v%6]);
 ((unsigned char*)get32(subject+0x69))[0x5c]=(unsigned char[]){0,1,2,127,128,255}[(v/6)%6];
 if(v%4)arena[0x1ab+side]=(v%2)?3:4;
 meta[0x3a]=(unsigned char[]){0,1,9,2}[(v/12)%4];
 if(id>=164&&id<196){
  unsigned char *calendar=arena+0x30000;
  for(unsigned i=0;i<17;i++){put32(calendar+i*0xa6ef+0x9ace,(v%11==0));put32(calendar+i*0xa6ef+0x9a01,(v%13==0));}
 }
 // Initial inputs only. The complete prefix decides frame30 and source29;
 // nothing is overwritten at the new internal boundary.
 if(v%3==0)bridge_before[0x68]=0;
 if(v>=144){
  unsigned target=v-144,mode=(target/2)%8;
  // Extra raw entry fixtures exercise both sides, both exits and active
  // calendar/availability checks. No checkpoint answers are injected.
  subject[0x102]=(target/16)%2?4:0;subject[0x103]=side?2:9;subject[0x106]=(unsigned char[]){1,128,255}[target%3];subject[0x109]=0;put16(subject+0x29,0);
  for(unsigned i=0;i<40;i++)arena[0x4796+i*446+0x2b]=2;
  for(unsigned i=0;i<108;i++){arena[0x215e +i*90+0x58]=0;arena[0x215e +i*90+0x59]=0;}
  arena[0x8ea9]=0;arena[0x1ab+side]=(mode==1||mode==3)?3:0;
  put16(arena+0x8ed0,990);((unsigned char*)get32(subject+0x69))[0x5c]=(unsigned char[]){0,1,2,255}[target%4];
  bridge_before[0x68]=bridge_before[0x2bc]=0;put32(bridge_before+0x60,0);putfloat(bridge_before+0x18,12);bridge_cached=(uint32_t)subject;
  meta[0x3a]=mode==5?1:mode==7?9:0;meta[0x40]=mode==3||mode==6?0:1;
  arena[0xf5bd]=side?1:2;arena[0xf5f3]=side?2:1;meta[0x4b]=255;meta[0x4c]=0;put16(meta+0x30,0);put16(meta+0x38,0);
  put32(arena+0x9766+side*0x18e3,mode==4?0:0x4000);
  unsigned char *calendar=arena+0x30000;
  for(unsigned i=0;i<17;i++){put32(calendar+i*0xa6ef+0x9ace,mode==1?0x80000000u:0);put32(calendar+i*0xa6ef+0x9a01,mode==2?0xffffffffu:0);calendar[i*0xa6ef+0x9a05]=calendar[i*0xa6ef+0x9a06]=mode==3?0:1;}
 }

}
