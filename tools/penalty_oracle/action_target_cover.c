/* Full original006CB780, actual role/distance/angle helpers, no PRNG. */
#include "action_target_factor_support.inc"
#pragma pack(push,1)
typedef struct {int8_t slot,side,x,y;uint32_t match;} Player;
typedef struct {uint32_t id,pc;unsigned char source[446];Player players[40];uint16_t roles[2][11];int16_t angle;int8_t bucket;uint8_t pad;uint32_t threshold,value,threshold_hit,role_calls,distance_calls;}CoverRow;
#pragma pack(pop)
__attribute__((used)) static uint32_t cover_threshold,cover_hit,cover_roles,cover_distances;
__attribute__((used)) static void *cover_resume,*cover_role_entry,*cover_distance_entry;
__attribute__((naked)) static void threshold_observer(void){__asm__ volatile("pushal\n movl 0x34(%esp),%eax\n movl %eax,_cover_threshold\n incl _cover_hit\n popal\n movb 0x27(%edi),%al\n xorl %ecx,%ecx\n jmp *_cover_resume");}
__attribute__((naked)) static void role_observer(void){__asm__ volatile("pushfl\n incl _cover_roles\n popfl\n jmp *_cover_role_entry");}
__attribute__((naked)) static void distance_observer(void){__asm__ volatile("pushfl\n incl _cover_distances\n popfl\n jmp *_cover_distance_entry");}
static LONG WINAPI cover_fault(EXCEPTION_POINTERS*e){fprintf(stderr,"cover fault va=%08lx\n",e->ContextRecord->Eip-(DWORD)image+0x400000);ExitProcess(2);return EXCEPTION_CONTINUE_SEARCH;}
int main(int argc,char**argv){if(argc!=3||sizeof(CoverRow)!=842)die("cover usage/layout");image=map_image(argv[1]);AddVectoredExceptionHandler(1,cover_fault);const uint32_t rel[][2]={
#include "choice_relocations.inc"
#include "action_target_cover_relocations.inc"
};for(unsigned j=0;j<sizeof(rel)/sizeof(*rel);j++){uint32_t old=get32(va(rel[j][0]));if(old!=rel[j][1]&&old!=(uint32_t)va(rel[j][1]))die("cover relocation");put32(va(rel[j][0]),(uint32_t)va(rel[j][1]));}
if(memcmp(va(0x6cb7fa),"\x8a\x47\x27\x33\xc9",5))die("threshold opcode");*(unsigned char*)va(0x6cb7fa)=0xe9;put32(va(0x6cb7fb),(uint32_t)threshold_observer-(uint32_t)va(0x6cb7ff));cover_resume=va(0x6cb7ff);cover_role_entry=va(0x717410);cover_distance_entry=va(0x6f09b0);
unsigned char*arena=VirtualAlloc((void*)0x20000000,65536,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE),*initial=malloc(65536);if(arena!=(void*)0x20000000||!initial)die("arena");unsigned char*subject=arena+0xf000;FILE*f=fopen(argv[2],"wb");if(!f)die("out");uint32_t header[]={0x31544341,6144,sizeof(CoverRow)};fwrite(header,4,3,f);unsigned short old,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(old));
for(unsigned k=0;k<6144;k++){unsigned v=k/3,profile=v/216%8;CoverRow row={0};row.id=k;row.pc=(unsigned[]){24,53,64}[k%3];row.source[0x27]=v/108%2;row.source[0x102]=v%9;row.source[0x103]=v/9%12;int16_t angle=(int16_t[]){0,74,75,76,179,180,359,-1,32767,-32768}[v/7%10];memcpy(row.source+0x19a,&angle,2);put32(row.source+0x19e,(uint32_t)arena);row.angle=(int16_t[]){0,75,180,359,-32768,32767}[v/11%6];row.bucket=profile==1?(int8_t)(v%3+1):0;
memset(arena,0,65536);memcpy(subject,row.source,446);unsigned side=row.source[0x27],goal=side==0?11:0;int x=row.source[0x102],y=row.source[0x103];arena[0x215e +(y+x*12)*90+0x58+(side==0)]=(unsigned char)row.bucket;
for(unsigned s=0;s<2;s++){put32(arena+0x8ebc+s*4,(uint32_t)(arena+0xd000+s*0x100));for(unsigned j=0;j<11;j++){row.roles[s][j]=(uint16_t[]){0,1,2,65535}[(v+j+s)%4];memcpy(arena+0xd000+s*0x100+j*2,&row.roles[s][j],2);}}
for(unsigned j=0;j<40;j++){Player*p=row.players+j;p->side=j/20;p->slot=(int8_t[]){-128,-1,0,1,10,11,19,127}[(v+j)%8];p->x=(v+j*3)%9;p->y=(v/9+j*5)%12;p->match=(v+j)%3!=0;
if(profile==2||profile==3||profile==4||profile==7)p->slot=-1;
if(profile==2&&j==(side==0?20:0)){p->slot=11;p->x=4;p->y=goal;}
if(profile==4&&j==side*20){p->slot=11;p->x=4;p->y=goal;}
if(profile==6){p->slot=0;p->match=1;row.roles[p->side][0]=1;uint16_t one=1;memcpy(arena+0xd000+p->side*0x100,&one,2);}
unsigned char*player=arena+0x4796+j*446;player[0x19]=p->slot;player[0x27]=p->side;player[0x102]=p->x;player[0x103]=p->y;put32(player+0x19e,p->match?(uint32_t)arena:0);}
memcpy(va(0xb67c30+((4-x)*24+(goal-y))*2),&row.angle,2);memcpy(initial,arena,65536);uint32_t rng[]={0x12345678,50999,1234};uint32_t expected[3]={0};
for(unsigned pass=0;pass<2;pass++){reset_rng(rng);cover_threshold=cover_hit=cover_roles=cover_distances=0;const uint32_t roles[]={0x6cb827,0x6cb8a3},distances[]={0x6cb83f,0x6cb85b,0x6cb8bb,0x6cb8d3};for(unsigned j=0;j<2;j++)put32(va(roles[j]+1),(uint32_t)(pass?(void*)role_observer:cover_role_entry)-(uint32_t)va(roles[j]+5));for(unsigned j=0;j<4;j++)put32(va(distances[j]+1),(uint32_t)(pass?(void*)distance_observer:cover_distance_entry)-(uint32_t)va(distances[j]+5));
unsigned short cw,sw0,sw1;__asm__ volatile("fnclex\n fldcw %1\n fnstsw %0":"=m"(sw0):"m"(modes[k%3]));row.value=(uint8_t)((unsigned(__attribute__((thiscall))*)(void*,void*))va(0x6cb780))(arena,subject);__asm__ volatile("fnstcw %0\n fnstsw %1":"=m"(cw),"=m"(sw1));uint32_t after[3];state(after);if(memcmp(rng,after,12)||memcmp(initial,arena,65536)||cw!=modes[k%3]||((sw0^sw1)&0x3800)||row.value>2)die("cover state");uint32_t values[]={row.value,cover_threshold,cover_hit};if(!pass)memcpy(expected,values,12);else if(memcmp(expected,values,12))die("cover observer");}
row.threshold=cover_threshold;row.threshold_hit=cover_hit;row.role_calls=cover_roles;row.distance_calls=cover_distances;if(fwrite(&row,sizeof(row),1,f)!=1)die("write");}
__asm__ volatile("fldcw %0"::"m"(old));if(fclose(f))die("close");return 0;}
