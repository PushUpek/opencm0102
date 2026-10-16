/* Original dispatcher 007110BB through exclusive exits 007111F9/00711339. */
#define main unused_penalty_main
#include "main.c"
#undef main
static void put32p(unsigned char *p,uint32_t v){memcpy(p,&v,4);}
static uint32_t seedp;
static uint32_t nextp(void){seedp=seedp*1664525u+1013904223u;return seedp;}
static void normalize(unsigned char *out,const unsigned char *p,unsigned char *match){
 memcpy(out,p,446);uint32_t m;memcpy(&m,p+0x19e,4);if(m && m!=(uint32_t)match)die("foreign match");put32p(out+0x19e,m!=0);
 for(int k=0;k<4;k++){uint32_t v;memcpy(&v,p+0x1ae + k*4,4);if(v){uint32_t d=v-(uint32_t)(match+0x4796);if(d%446 || d/446>=12)die("foreign link");v=d/446+1;}put32p(out+0x1ae + k*4,v);}
}
typedef unsigned char (__attribute__((thiscall)) *PressureFn)(void *,void *,int16_t *,void *);
typedef void (__attribute__((thiscall)) *AppendFn)(void *,void *,int);
#pragma pack(push,1)
typedef struct {uint8_t side,mode,home,away,previous_home,previous_away;int16_t fixture_type;uint16_t flags;int16_t period;} StepScore;
typedef struct {uint32_t site,depth;int32_t bound,result;uint32_t before[3],after[3];} Draw;
#pragma pack(pop)
__attribute__((used)) static unsigned char *step_image,*bridge_subject,*bridge_code;
__attribute__((used)) static volatile uint32_t bridge_cached,bridge_cached_after,bridge_bl_after,bridge_exit;
__attribute__((used)) static unsigned char frame_before[0x300],frame_after[0x300];
static Draw draws[8];static unsigned draw_count,depth;
typedef int (__cdecl *StepBounded)(int);
static StepBounded original_step_bounded;
static PressureFn original_step_pressure;
static unsigned char pressure_called,pressure_count;static int16_t pressure_sum;
static unsigned char __attribute__((thiscall)) capture_step_pressure(void *match,void *subject,int16_t *sum,void *list){pressure_called=1;unsigned char value=original_step_pressure(match,subject,sum,list);pressure_count=value;pressure_sum=*sum;return value;}
static void step_state(uint32_t *out){uint32_t p;memcpy(out,step_image+0x6d6c30,4);memcpy(&p,step_image+0x9e1f60,4);out[1]=(p-(uint32_t)(step_image+0x6a2454))/4;memcpy(out+2,step_image+0x9e1f5c,4);if(out[1]>=51000)die("RNG pointer");}
static int __cdecl capture_step_bounded(int bound){
 if(draw_count>=8)die("draw capacity");unsigned at=draw_count++;Draw *d=draws+at;d->site=(uint32_t)__builtin_return_address(0)-(uint32_t)step_image+0x400000-5;d->depth=depth++;d->bound=bound;step_state(d->before);d->result=original_step_bounded(bound);step_state(d->after);depth--;return d->result;
}
static void relocate_step_data(unsigned char *image,uint32_t start,uint32_t end,uint32_t old,unsigned expected){
 unsigned count=0;uint32_t address=(uint32_t)image+old-0x400000;for(uint32_t p=start;p+4<=end;p++){uint32_t value;memcpy(&value,image+p-0x400000,4);if(value==old){memcpy(image+p-0x400000,&address,4);count++;p+=3;}}if(count!=expected)die("step relocation count");
}
__attribute__((naked)) static void execute_decision(void){
 __asm__ volatile(".intel_syntax noprefix\n push ebp\n push ebx\n push esi\n push edi\n sub esp,0x300\n"
 "mov edi,esp\n mov esi,offset _frame_before+4\n mov ecx,0x2fc\n rep movsb\n"
 "mov esi,[_bridge_subject]\n movzx ebx,byte ptr [esi+0x27]\n mov eax,[_bridge_cached]\n call dword ptr [_bridge_code]\n"
 "mov [_bridge_cached_after],ebp\n mov [_bridge_bl_after],ebx\n mov esi,esp\n mov edi,offset _frame_after+4\n mov ecx,0x2fc\n rep movsb\n"
 "add esp,0x300\n pop edi\n pop esi\n pop ebx\n pop ebp\n ret\n .att_syntax prefix":::"memory");
}
static int32_t cached_index(unsigned char *match,uint32_t value){if(!value)return -1;uint32_t d=value-(uint32_t)(match+0x4796);if(d%446||d/446>=12)die("cache identity");return d/446;}
static void normalize_frame(unsigned char *frame){int16_t count;memcpy(&count,frame+0x78,2);if(count<0||count>3)die("frame list count");put32p(frame+0x7a,count?1:0);put32p(frame+0x7e,count);memset(frame,0,4);}
int main(int argc,char **argv){
 if(argc!=3)die("usage decision_step original output");if(sizeof(StepScore)!=12||sizeof(Draw)!=40)die("record layout");unsigned char *image=map_image(argv[1]);step_image=image;
 const uint32_t relocations[][2]={
#include "pressure_relocations.inc"
 };
 for(unsigned k=0;k<sizeof(relocations)/sizeof(relocations[0]);k++){uint32_t a;memcpy(&a,image+relocations[k][0],4);if(a!=relocations[k][1])die("relocation fingerprint");put32p(image+relocations[k][0],(uint32_t)(image+a-0x400000));}
 const uint32_t operands[]={0x311128,0x311141,0x311147,0x31117e,0x3111e0},constants[]={0x968e38,0x96d7b0,0x96d844,0x969040,0x969040};
 for(int i=0;i<5;i++){uint32_t a;memcpy(&a,image+operands[i],4);if(a!=constants[i])die("step constant fingerprint");put32p(image+operands[i],(uint32_t)(image+a-0x400000));}
 relocate_step_data(image,0x9469fa,0x946a23,0xad6c30,3);relocate_step_data(image,0x90cfc0,0x90d126,0xde1f60,7);relocate_step_data(image,0x90cfc0,0x90d126,0xde2798,2);relocate_step_data(image,0x90cfc0,0x90d126,0xde1f5c,3);relocate_step_data(image,0x90cfc0,0x90d126,0xaa2454,4);relocate_step_data(image,0x90cfc0,0x90d126,0xad4130,2);relocate_step_data(image,0x90cfc0,0x90d126,0x970a70,1);
 original_step_pressure=(PressureFn)(image+0x2bcbd0);if(image[0x311113]!=0xe8)die("pressure call fingerprint");put32p(image+0x311114,(uint32_t)capture_step_pressure-(uint32_t)(image+0x311118));
 original_step_bounded=(StepBounded)(image+0x50cfc0);const uint32_t draw_sites[]={0x3111a9,0x50d06e};for(int i=0;i<2;i++){if(image[draw_sites[i]]!=0xe8)die("draw call fingerprint");put32p(image+draw_sites[i]+1,(uint32_t)capture_step_bounded-(uint32_t)(image+draw_sites[i]+5));}
 unsigned char *exit_code=VirtualAlloc(NULL,4096,MEM_COMMIT|MEM_RESERVE,PAGE_EXECUTE_READWRITE);if(!exit_code)die("exit code");uint32_t ends[]={0x3111f9,0x311339};const unsigned char fingerprints[]={0x8a,0x66};
 for(int i=0;i<2;i++){if(image[ends[i]]!=fingerprints[i])die("exit fingerprint");unsigned char *p=exit_code+i*16;p[0]=0xc7;p[1]=0x05;put32p(p+2,(uint32_t)&bridge_exit);put32p(p+6,i);p[10]=0xc3;image[ends[i]]=0xe9;put32p(image+ends[i]+1,(uint32_t)p-(uint32_t)(image+ends[i]+5));}
 HANDLE heap=HeapCreate(0,0,0);if(!heap)die("private heap");put32p(image+0x9e4400,(uint32_t)heap);put32p(image+0x9e4404,0);put32p(image+0x567154,(uint32_t)HeapAlloc);FlushInstructionCache(GetCurrentProcess(),image,0x600000);FlushInstructionCache(GetCurrentProcess(),exit_code,32);
 AppendFn append=(AppendFn)(image+0x28d0d0);bridge_code=image+0x3110bb;
 unsigned char *match=calloc(1,65536),*saved=malloc(65536),tactics[44],roles[256],norm[446],fixture[0x50]={0};if(!match||!saved)die("memory");
 put32p(match+0x8ebc,(uint32_t)tactics);put32p(match+0x8ec0,(uint32_t)(tactics+22));put32p(match+0x4792,(uint32_t)fixture);
 unsigned short old,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(old));
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x32545344,3072};fwrite(header,4,2,out);unsigned exits[2]={0},all_draws=0,recursive=0;
 for(int mode=0;mode<3;mode++){seedp=0x6bcbd0;
  for(int n=0;n<1024;n++){
   memset(match+0x215e,0,108*90);
   for(int k=0;k<44;k++)tactics[k]=0;for(int k=0;k<22;k++){uint16_t word=nextp()%5;memcpy(tactics+k*2,&word,2);}
   for(int k=0;k<256;k++)roles[k]=nextp()>>24;
   for(int i=0;i<12;i++){
    unsigned char *p=match+0x4796+i*446;for(int k=0;k<446;k++)p[k]=nextp()>>24;
    p[0x19]=(n<32)?i%11:(nextp()%8==0?255:nextp()%128);p[0x27]=i?1:0;p[0x101]=0;p[0x102]=4;p[0x103]=5;
    put32p(p+0x19e,(uint32_t)match);for(int k=0;k<4;k++)put32p(p+0x1ae + k*4,0);
   }
   unsigned char *subject=match+0x4796;subject[0x27]=n&1;subject[0x107]=n<32?0:nextp()>>24;int16_t value=n<32?0:(int16_t)(nextp()>>16);memcpy(subject+0x19c,&value,2);
   unsigned char count=n<32?(n==0?0:11):nextp()%14; if(count==12)count=255;if(count==13)count=128;
   subject[0x101]=n<32?(n%3==0?4:0):nextp()%5;
   for(int k=0;k<4;k++)put32p(subject+0x1ae + k*4,(uint32_t)(subject+(k+1)*446));
   for(int i=1;i<12;i++){
    unsigned char *p=subject+i*446;p[0x27]=1-subject[0x27];
    if(n<32){p[0x2b]=0;p[0x108]=10;p[0x10a]=(unsigned char)(n-8);uint16_t flags=0x100;memcpy(p+0x198,&flags,2);memset(tactics,0,44);}
   }
   if(n>=32 && n<48){int16_t strength=-30000;memcpy(subject+0x19c,&strength,2);subject[0x107]=156;subject[0x101]=4;count=11;for(int i=1;i<12;i++){unsigned char *p=subject+i*446;p[0x19]=i%11;p[0x2b]=0;p[0x108]=127;p[0x10a]=127;memset(tactics,0,44);}}
   for(int side=0;side<2;side++)memcpy(match+0x9796+side*0x18e3,roles+side*128,128);
   if(n>=32)for(int i=1;i<12;i++)if(i>(signed char)subject[0x101] && nextp()%7==0)put32p(subject+i*446+0x19e,0);
   unsigned char ids[11];for(int i=0;i<11;i++)ids[i]=n%17==16?1:1+(i+n%11)%11;
   if(n>=48 && n<80)count=0;
   unsigned other=1-subject[0x27];unsigned char *cell=match+0x215e + (5+4*12)*90;cell[0x58+other]=count;for(int i=0;i<11;i++)put32p(cell+other*44+i*4,(uint32_t)(subject+ids[i]*446));
   unsigned char list[14]={0};unsigned char list_present=1,existing=n%7==0;
   if(existing)append(list,subject+11*446,446);
   StepScore score={subject[0x27],0,nextp()>>24,nextp()>>24,nextp()>>24,nextp()>>24,(int16_t)(nextp()>>16),(uint16_t)(nextp()>>16),(int16_t)(nextp()>>16)};
   match[0xf5bd]=score.home;match[0xf5f3]=score.away;memcpy(match+0x8ed4,&score.period,2);fixture[0x4b]=score.previous_home;fixture[0x4c]=score.previous_away;memcpy(fixture+0x30,&score.fixture_type,2);memcpy(fixture+0x38,&score.flags,2);match[0x8ea9]=n%13==0?255:0;
   for(int k=0;k<0x300;k++)frame_before[k]=nextp()>>24;memset(frame_before,0,4);memcpy(frame_before+0x78,list,14);const uint32_t distances[]={0,0x40600000,0x3fb47ae1,0x459c4000,0x4159999a,0x40000000,0x80000000,0x2f800000,0x405fffff,0x40600001,0x3f7fffff,0x3f800001};put32p(frame_before+0x60,distances[n%12]);frame_before[0x2bc]=n%11==0?4:n%256;
   uint32_t rng_before[3]={nextp(),n%3==0?50999:(unsigned)(n*53)%51000,nextp()&32767},rng_after[3];put32p(image+0x6d6c30,rng_before[0]);put32p(image+0x9e1f60,(uint32_t)(image+0x6a2454)+rng_before[1]*4);put32p(image+0x9e1f5c,rng_before[2]);put32p(image+0x9e2798,(uint32_t)(image+0x6d4130));
   int32_t cached=n%9==0?-1:n%12;bridge_subject=subject;bridge_cached=cached<0?0:(uint32_t)(subject+cached*446);memset(draws,0,sizeof(draws));draw_count=0;depth=0;pressure_called=0;pressure_count=0;pressure_sum=0;bridge_exit=99;memset(frame_after,0,sizeof(frame_after));
   uint32_t precision=mode==0?24:mode==1?53:64;fwrite(&precision,4,1,out);for(int i=0;i<12;i++){normalize(norm,subject+i*446,match);fwrite(norm,446,1,out);}fwrite(tactics,44,1,out);fwrite(roles,256,1,out);fwrite(&count,1,1,out);fwrite(&list_present,1,1,out);fwrite(&existing,1,1,out);fwrite(ids,11,1,out);fwrite(&score,12,1,out);fwrite(match+0x8ea9,1,1,out);fwrite(&cached,4,1,out);fwrite(rng_before,12,1,out);
   unsigned char normalized_frame[0x300];memcpy(normalized_frame,frame_before,sizeof(normalized_frame));normalize_frame(normalized_frame);fwrite(normalized_frame,0x300,1,out);
   memcpy(saved,match,65536);unsigned char saved_tactics[44],saved_fixture[0x50];memcpy(saved_tactics,tactics,44);memcpy(saved_fixture,fixture,0x50);unsigned short before,after,cw;__asm__ volatile("fldcw %0"::"m"(modes[mode]));__asm__ volatile("fnstsw %0":"=m"(before));execute_decision();__asm__ volatile("fnstsw %0\n fnstcw %1":"=m"(after),"=m"(cw));
   if(bridge_exit>1||depth||((before^after)&0x3800)||cw!=modes[mode])die("step control");exits[bridge_exit]++;step_state(rng_after);
   if(bridge_exit==1 && memcmp(saved+0x4796+0x29,subject+0x29,2))die("mode4 changed player");
   if(!draw_count && memcmp(rng_before,rng_after,12))die("RNG without calls");
   memcpy(saved+0x4796+0x29,subject+0x29,2);if(memcmp(saved,match,65536)||memcmp(saved_tactics,tactics,44)||memcmp(saved_fixture,fixture,0x50))die("unexpected match/fixture write");
   memcpy(list,frame_after+0x78,14);int16_t length;memcpy(&length,list,2);if(length<0||length>3)die("list count");int32_t cached_after=cached_index(match,bridge_cached_after);if(cached_after!=cached)die("cache not preserved");normalize_frame(frame_after);
   uint32_t exit_id=bridge_exit;fwrite(&exit_id,4,1,out);fwrite(subject+0x29,2,1,out);fwrite(&cached_after,4,1,out);unsigned char bl=bridge_bl_after;fwrite(&bl,1,1,out);fwrite(&pressure_called,1,1,out);fwrite(&pressure_count,1,1,out);fwrite(&pressure_sum,2,1,out);fwrite(frame_after,0x300,1,out);fwrite(rng_after,12,1,out);fwrite(&draw_count,4,1,out);fwrite(draws,sizeof(draws),1,out);fwrite(&length,2,1,out);
   all_draws+=draw_count;for(unsigned k=0;k<draw_count;k++)if(draws[k].depth)recursive++;
   uint32_t node,last=0;memcpy(&node,list+2,4);for(int k=0;k<3;k++){
    if(k<length){if(!node)die("short chain");unsigned char *p=(void *)node;uint32_t data,next,prev;int16_t size;memcpy(&data,p,4);memcpy(&size,p+4,2);memcpy(&next,p+6,4);memcpy(&prev,p+10,4);if(size!=446||prev!=last)die("node fields");normalize(norm,(void *)data,match);fwrite(norm,446,1,out);last=node;node=next;}else{memset(norm,0,446);fwrite(norm,446,1,out);}
   }
   uint32_t tail,extra;memcpy(&tail,list+6,4);memcpy(&extra,list+10,4);if(node||tail!=last||extra)die("list shape");memcpy(&node,list+2,4);while(node){unsigned char *p=(void *)node;uint32_t data,next;memcpy(&data,p,4);memcpy(&next,p+6,4);if(!HeapFree(heap,0,(void *)data)||!HeapFree(heap,0,p))die("free original allocation");node=next;}
  }
 }
 __asm__ volatile("fldcw %0"::"m"(old));if(ferror(out)||fclose(out)||!HeapDestroy(heap))die("close");fprintf(stderr,"decision original cases=3072 normal=%u mode4=%u draws=%u recursive=%u\n",exits[0],exits[1],all_draws,recursive);return 0;
}
