/* Original entry through kind16 variant commands at006C8CCC. No winner. */
#include "action_target_factor_support.inc"
#pragma pack(push,1)
typedef struct{uint32_t id,precision;unsigned char source[446],candidate[446];int8_t x,y,phase;uint8_t match_byte;uint32_t flags[2],team_flags,tactic,before[3],after[3],factor,distance,hit,flags_calls;Draw draws[8];uint32_t draw_count,gate_base,gate_threshold;int32_t gate_bound,gate_result;uint32_t gate_accepted,source_role,variant,commands;}FactorRow;
#pragma pack(pop)
__attribute__((used)) static uint32_t factor_value,factor_distance,factor_hit,flag_calls;
__attribute__((used)) static void*factor_epilogue,*flag_entry,*factor_resume,*gate_reject_resume;
__attribute__((used)) static uint32_t gate_threshold,gate_accepted,variant_value,variant_commands;
__attribute__((used)) static void*variant_resume;
__attribute__((naked)) static void variant_stop(void){__asm__ volatile("movl %eax,_variant_value\n pushal\n movl 0x31(%esp),%eax\n andl $0xffffff,%eax\n movl %eax,_variant_commands\n popal\n jmp *_factor_epilogue");}

static int32_t gate_bound,gate_result;static unsigned gate_observed;
static int __cdecl gate_rng(int bound){gate_bound=bound;unsigned index=draw_count;gate_result=gate_observed?observe_rng(bound):((int(__cdecl*)(int))va(0x90cfc0))(bound);if(gate_observed)draws[index].site=0x6c8dc6;return gate_result;}
__attribute__((naked)) static void gate_accept(void){__asm__ volatile("pushal\n movl 0x34(%esp),%eax\n movl %eax,_gate_threshold\n movl $1,_gate_accepted\n popal\n pushl $4\n movb $0x21,0x17(%esp)\n jmp *_variant_resume");}
__attribute__((naked)) static void gate_reject(void){__asm__ volatile("pushal\n movl 0x34(%esp),%eax\n movl %eax,_gate_threshold\n movl $0,_gate_accepted\n popal\n movl 0x3c(%esp),%edi\n movl 0x40(%esp),%ebx\n jmp *_gate_reject_resume");}

__attribute__((naked)) static void factor_stop(void){__asm__ volatile("pushal\n movl 0x3c(%esp),%eax\n movl %eax,_factor_value\n movl 0x48(%esp),%eax\n movl %eax,_factor_distance\n incl _factor_hit\n popal\n movsbl 0x258(%esp),%eax\n jmp *_factor_resume");}
__attribute__((naked)) static void observe_flags(void){__asm__ volatile("pushfl\n incl _flag_calls\n popfl\n jmp *_flag_entry");}
static LONG WINAPI factor_fault(EXCEPTION_POINTERS*e){fprintf(stderr,"factor fault va=%08lx\n",e->ContextRecord->Eip-(DWORD)image+0x400000);fprintf(stderr," eax=%08lx ecx=%08lx edx=%08lx edi=%08lx esi=%08lx ebp=%08lx\n",e->ContextRecord->Eax,e->ContextRecord->Ecx,e->ContextRecord->Edx,e->ContextRecord->Edi,e->ContextRecord->Esi,e->ContextRecord->Ebp);ExitProcess(2);return EXCEPTION_CONTINUE_SEARCH;}
int main(int argc,char**argv){if(argc!=3||sizeof(FactorRow)!=1316)die("usage/layout");image=map_image(argv[1]);AddVectoredExceptionHandler(1,factor_fault);
 const uint32_t rel[][2]={
#include "choice_relocations.inc"
#include "action_target_factor_relocations.inc"
 };for(unsigned j=0;j<sizeof(rel)/sizeof(*rel);j++){uint32_t old=get32(va(rel[j][0]));if(old!=rel[j][1]&&old!=(uint32_t)va(rel[j][1]))die("factor relocation");put32(va(rel[j][0]),(uint32_t)va(rel[j][1]));}
 if(memcmp(va(0x6c8b3c),"\x0f\xbe\x84\x24\x58",5))die("factor boundary");*(unsigned char*)va(0x6c8b3c)=0xe9;put32(va(0x6c8b3d),(uint32_t)factor_stop-(uint32_t)va(0x6c8b41));factor_epilogue=va(0x6c98ab);flag_entry=va(0x7163c0);
 variant_resume=va(0x6c8dec);
 if(get32(va(0x6c8e00))!=0x6c9c70)die("variant operand");put32(va(0x6c8e00),(uint32_t)va(0x6c9c70));for(unsigned j=0;j<4;j++){uint32_t addr=0x6c9c70+j*4;put32(va(addr),(uint32_t)va(get32(va(addr))));}
 if(memcmp(va(0x6c8ccc),"\x85\xed\x0f\x84",4))die("variant stop");*(unsigned char*)va(0x6c8ccc)=0xe9;put32(va(0x6c8ccd),(uint32_t)variant_stop-(uint32_t)va(0x6c8cd1));
 factor_resume=va(0x6c8b44);gate_reject_resume=va(0x6c9873);
 if(get32(va(0x6c8b54))!=0x6c9c0c||get32(va(0x6c8b5b))!=0x6c9be8)die("selector operands");
 put32(va(0x6c8b54),(uint32_t)va(0x6c9c0c));put32(va(0x6c8b5b),(uint32_t)va(0x6c9be8));
 for(unsigned j=0;j<9;j++){uint32_t addr=0x6c9be8+j*4;put32(va(addr),(uint32_t)va(get32(va(addr))));}
 *(unsigned char*)va(0x6c8de5)=0xe9;put32(va(0x6c8de6),(uint32_t)gate_accept-(uint32_t)va(0x6c8dea));
 *(unsigned char*)va(0x6c986b)=0xe9;put32(va(0x6c986c),(uint32_t)gate_reject-(uint32_t)va(0x6c9870));
 put32(va(0x6c8dc7),(uint32_t)gate_rng-(uint32_t)va(0x6c8dcb));

 unsigned char*arena=VirtualAlloc((void*)0x20000000,65536,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE),*initial=malloc(65536),*baseline=malloc(65536);if(arena!=(void*)0x20000000||!initial||!baseline)die("arena");source=arena+0x4796;unsigned char*candidate=arena+0xc000;
 FILE*f=fopen(argv[2],"wb");if(!f)die("out");uint32_t header[]={0x31565441,12288,sizeof(FactorRow)};fwrite(header,4,3,f);unsigned short old,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(old));
 for(unsigned k=0;k<12288;k++){unsigned v=k/3,pc=k%3;FactorRow row={0};row.id=k;row.precision=(unsigned[]){24,53,64}[pc];row.x=(int8_t)(v%9);row.y=(int8_t)(v/9%12);row.phase=(int8_t[]){-128,-1,0,1,3,4,5,127}[v/108%8];row.match_byte=v/7%3==0?5:0;
 memset(arena,0,65536);row.source[0x27]=v/11%2;int16_t word=(int16_t[]){-32768,32767,-1,0,1200,(int16_t)(v*379)}[v%6];memcpy(row.source+0x19c,&word,2);put32(row.source+0x19e,(uint32_t)arena);
 row.candidate[0x19]=(unsigned char)(v%16);row.candidate[0x27]=(unsigned char)(row.source[0x27]==0);row.candidate[0x24]=(unsigned char)(v*53);row.candidate[0x106]=(unsigned char)(v*17);put32(row.candidate+0x19e,(uint32_t)arena);put32(row.candidate+0x1a6,v%4&1?(uint32_t)source:0);put32(row.candidate+0x1aa,v%4&2?(uint32_t)source:0);
 const uint32_t floats[]={0,0x80000000,0x37800000,0xb7800000,0x3f800000,0xbf800000,0x459c4000,0x461c4000,0xc61c4000,0x47000000};put32(row.candidate+0x75,floats[v/5%10]);put32(row.candidate+0x4d,floats[v/17%10]);
 row.flags[0]=(uint32_t[]){0,0x200,0x800,0x1000,0xa00,0x1800,0x1a00,0xffffffff}[v/3%8];row.flags[1]=0xabcdef00+v;row.team_flags=(uint32_t[]){0,0x20,0x40,0x60}[v/13%4];row.tactic=(unsigned[]){0,1,2,0xffff}[v/19%4];
 row.candidate[0x10a]=(unsigned char)(v*37);row.candidate[0x10d]=(unsigned char)(v*71);row.candidate[0x199]=(v%2)?1:0;
 memcpy(source,row.source,446);memcpy(candidate,row.candidate,446);arena[0x8ea7]=row.x;arena[0x8ea8]=row.y;arena[0x8ea9]=row.phase;unsigned side=row.source[0x27]==0,bucket=0x215e +(row.y+row.x*12)*90;put32(arena+bucket+side*44,(uint32_t)candidate);arena[bucket+0x58+side]=1;arena[0x1ab+side]=row.match_byte;
 unsigned flag_offset=0xaa6d+row.candidate[0x27]*0x18e3+row.candidate[0x19]*8;put32(arena+flag_offset,row.flags[0]);put32(arena+flag_offset+4,row.flags[1]);put32(arena+0x9766+side*0x18e3,row.team_flags);put32(arena+0x8ebc+row.candidate[0x27]*4,(uint32_t)(arena+0xd000));memcpy(arena+0xd000+row.candidate[0x19]*2,&row.tactic,2);
 put32(arena+0x8ebc+row.source[0x27]*4,(uint32_t)(arena+0xe000));uint16_t source_role=v%3==0?1:0;memcpy(arena+0xe000,&source_role,2);row.source_role=source_role;row.gate_base=source_role==1?3:(row.candidate[0x199]&1)?5:10;
 memcpy(initial,arena,65536);row.before[0]=0x91ea30+v;row.before[1]=(unsigned[]){0,50999,50998,(v*53)%51000}[v/7%4];row.before[2]=(v*17)%32768;uint32_t expected[11]={0};
 for(unsigned pass=0;pass<2;pass++){memcpy(arena,initial,65536);reset_rng(row.before);factor_value=factor_distance=factor_hit=flag_calls=draw_count=draw_depth=0;gate_observed=pass;gate_bound=gate_result=0;gate_threshold=gate_accepted=variant_value=variant_commands=0;memset(draws,0,sizeof(draws));
 const uint32_t rngs[]={0x6c8a66,0x6c8a7c,0x90d06e,0x6c8dec};for(unsigned j=0;j<4;j++)put32(va(rngs[j]+1),(uint32_t)(pass?(void*)observe_rng:va(0x90cfc0))-(uint32_t)va(rngs[j]+5));const uint32_t flags[]={0x6c897b,0x6c89c0,0x6c89da};for(unsigned j=0;j<3;j++)put32(va(flags[j]+1),(uint32_t)(pass?(void*)observe_flags:flag_entry)-(uint32_t)va(flags[j]+5));
 unsigned char a=0xa5,b=0xa5,kind=0x7e,gate=0xa5;int16_t score=0x5a5a;unsigned short sw0,sw1,cw;__asm__ volatile("fnclex\n fldcw %1\n fnstsw %0":"=m"(sw0):"m"(modes[pc]));
 void*ret=((void*(__attribute__((thiscall))*)(void*,void*,int,int,void*,void*,void*,void*,void*,int))va(0x6c87e0))(arena,source,row.source[0x27],16,&a,&b,&score,&kind,&gate,0);
 __asm__ volatile("fnstsw %0\n fnstcw %1":"=m"(sw1),"=m"(cw));state(row.after);if(ret||factor_hit!=1||gate||a!=0xa5||b!=0xa5||kind!=0x7e||score!=0x5a5a||cw!=modes[pc]||((sw0^sw1)&0x3800)||memcmp(initial,arena,65536))die("factor state/stack");
 uint32_t values[]={factor_value,factor_distance,row.after[0],row.after[1],row.after[2],gate_threshold,(uint32_t)gate_bound,(uint32_t)gate_result,gate_accepted,variant_value,variant_commands};if(!pass){memcpy(expected,values,sizeof(values));memcpy(baseline,arena,65536);}else if(memcmp(expected,values,sizeof(values))||memcmp(baseline,arena,65536))die("factor observation");
 }
 row.variant=variant_value;row.commands=variant_commands;row.gate_threshold=gate_threshold;row.gate_bound=gate_bound;row.gate_result=gate_result;row.gate_accepted=gate_accepted;row.factor=factor_value;row.distance=factor_distance;row.hit=factor_hit;row.flags_calls=flag_calls;memcpy(row.draws,draws,sizeof(draws));row.draw_count=draw_count;if(fwrite(&row,sizeof(row),1,f)!=1)die("write");
 }__asm__ volatile("fldcw %0"::"m"(old));if(fclose(f))die("close");return 0;}
