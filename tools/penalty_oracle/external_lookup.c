#define main unused_penalty_main
#include "main.c"
#undef main
#pragma pack(push,1)
typedef struct {int32_t id,parent,competition;} Club;
typedef struct {int32_t year,score;uint8_t owner;} Competition;
typedef struct {int32_t base,generated,year;Club clubs[4];Competition competitions[4];uint8_t availability[17][2];uint32_t mapping[160];int32_t entries[160][2];uint32_t subject,records;int32_t mode;int8_t selector;uint8_t eligible;int32_t index;uint32_t token;} Row;
#pragma pack(pop)
volatile uint32_t parent_calls,availability05_calls,availability06_calls;void *parent_trampoline,*availability05_trampoline,*availability06_trampoline;
__attribute__((naked)) static void parent_observer(void){__asm__ volatile("pushfl\n incl _parent_calls\n popfl\n jmp *_parent_trampoline");}
__attribute__((naked)) static void availability05_observer(void){__asm__ volatile("pushfl\n incl _availability05_calls\n popfl\n jmp *_availability05_trampoline");}
__attribute__((naked)) static void availability06_observer(void){__asm__ volatile("pushfl\n incl _availability06_calls\n popfl\n jmp *_availability06_trampoline");}
static void put32(unsigned char *p,uint32_t v){memcpy(p,&v,4);}
static uint32_t seed=0x897dc0;static uint32_t next_value(void){seed=seed*1664525u+1013904223u;return seed;}
static void relocations(unsigned char *image){static const struct{unsigned offset;uint32_t expected;} refs[]={
#include "external_lookup_relocations.inc"
};for(unsigned n=0;n<sizeof(refs)/sizeof(*refs);n++){uint32_t v;memcpy(&v,image+refs[n].offset,4);if(v!=refs[n].expected)die("relocation fingerprint");put32(image+refs[n].offset,(uint32_t)image+v-0x400000);}}
static void *observe_entry(unsigned char *p,const unsigned char *expected,unsigned length,void *observer){
 if(memcmp(p,expected,length))die("entry fingerprint");unsigned char *t=VirtualAlloc(NULL,32,MEM_RESERVE|MEM_COMMIT,PAGE_EXECUTE_READWRITE);if(!t)die("observer memory");memcpy(t,p,length);t[length]=0xe9;put32(t+length+1,(uint32_t)(p+length)-(uint32_t)(t+length+5));p[0]=0xe9;put32(p+1,(uint32_t)observer-(uint32_t)(p+5));memset(p+5,0x90,length-5);return t;
}
int main(int argc,char **argv){
 if(argc!=3||sizeof(Row)!=2072)die("usage/layout");unsigned char *image=map_image(argv[1]);relocations(image);
 const unsigned char prefix10[]={0x8b,0x44,0x24,4,0x81,0xec,0,2,0,0},prefix6[]={0x81,0xec,0,2,0,0};
 parent_trampoline=observe_entry(image+0x13b3d0,prefix10,10,parent_observer);availability05_trampoline=observe_entry(image+0x1fd480,prefix10,10,availability05_observer);availability06_trampoline=observe_entry(image+0x1fd6b0,prefix6,6,availability06_observer);
 uint32_t rng_before[3],rng_after[3];memcpy(rng_before,image+0x6d6c30,4);memcpy(rng_before+1,image+0x9e1f60,4);memcpy(rng_before+2,image+0x9e1f5c,4);unsigned short cw_before,cw_after,sw_before,sw_after;__asm__ volatile("fnstcw %0\n fnstsw %1":"=m"(cw_before),"=m"(sw_before));
 typedef int (__attribute__((cdecl)) *Eligible)(void *,int,int,void *,int);typedef int (__attribute__((thiscall)) *Index)(void *,void *,int);typedef void *(__attribute__((thiscall)) *Lookup)(void *,void *,int,int);
 Eligible eligible=(Eligible)(image+0x200a50);Index index=(Index)(image+0x4982b0);Lookup lookup=(Lookup)(image+0x497dc0);
 unsigned char object[0x610]={0},clubs[4][0x245],competitions[4][0x30],owners[4][0x60],scores[4][0x90],parent_ids[4][4],entries[160*145],records[64*110];
 unsigned char *generated=calloc(160,0x245),*calendar=calloc(17,0xa6ef);unsigned char *saved_calendar=malloc(17*0xa6ef),*saved_generated=malloc(160*0x245);if(!saved_calendar||!saved_generated)die("snapshot memory");uint32_t calendar_header[]={(uint32_t)calendar,17};if(!generated||!calendar)die("memory");put32(object+0x601,(uint32_t)entries);
 put32(image+0x6e23bc,(uint32_t)records);put32(image+0x6e23b4,(uint32_t)generated);put32(image+0x6e23a8,1);put32(image+0x763c98,(uint32_t)calendar_header);put32(image+0x767a34,0x12345678);
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x314c5845,12288,2072};fwrite(header,4,3,out);
 for(unsigned k=0;k<12288;k++){
 Row r={0};r.base=(int[]){32,64,128}[k%3];r.generated=(k%2)?4:8;r.year=1990+k%40;r.records=64;r.subject=0;r.mode=(int[]){0,1,2,-1}[k%4];r.selector=(k/4)%2;
 unsigned pattern=(k/8)%16;
 for(unsigned c=0;c<4;c++){
  Club *v=r.clubs+c;v->id=(int[]){0,r.base-2*r.generated-1,r.base-2*r.generated,r.base-r.generated-1}[next_value()%4];v->parent=c+1;v->competition=(int32_t)(next_value()%5)-1;
  r.competitions[c].year=r.year-(int[]){0,1,15,16,17}[next_value()%5];r.competitions[c].owner=(k+c)%2;r.competitions[c].score=(int[]){-1,399,400,401,1000}[(k+c)%5];
 }
 // Explicit finite parent walks: zero to three generated records before a terminal.
 unsigned chain=pattern%4;for(unsigned c=0;c<chain;c++){r.clubs[c].id=r.base-r.generated+c;r.clubs[c].competition= -1;}
 if(pattern>=4 && pattern<8){r.clubs[0].competition=0;r.competitions[0].year=r.year-17;} // retained old pointer
 if(pattern>=8 && pattern<12){r.clubs[0].competition=0;r.competitions[0].year=r.year-(pattern-8)*5;} // direct recent
 if(pattern>=12){r.clubs[0].competition= -1;if(chain){r.clubs[chain].competition=1;r.competitions[1].year=r.year-16+(k%17);}}
 if(k%127==0){r.clubs[0].id= -1;r.clubs[0].competition= -1;} // genuine -1 sentinel
 for(unsigned c=0;c<17;c++){r.availability[c][0]=(uint8_t[]){0,1,128,255}[(k+c)%4];r.availability[c][1]=(uint8_t[]){0,1,128,255}[(k+c+2)%4];calendar[c*0xa6ef+0x9a05]=r.availability[c][0];calendar[c*0xa6ef+0x9a06]=r.availability[c][1];}
 for(unsigned i=0;i<160;i++){r.mapping[i]=3;r.entries[i][0]=(int32_t)(next_value()%68)-4;r.entries[i][1]=(int32_t)(next_value()%68)-4;memcpy(entries+i*145+0x56,r.entries[i],8);}
 for(unsigned c=0;c<3;c++)r.mapping[r.base-2*r.generated+c+1]=c+1;
 memset(clubs,0,sizeof(clubs));memset(competitions,0,sizeof(competitions));memset(owners,0,sizeof(owners));memset(scores,0,sizeof(scores));
 for(unsigned c=0;c<4;c++){put32(clubs[c],r.clubs[c].id);put32(parent_ids[c],r.clubs[c].parent);put32(clubs[c]+0x53,(uint32_t)parent_ids[c]);put32(clubs[c]+0xcf,r.clubs[c].competition<0?0:(uint32_t)competitions[r.clubs[c].competition]);put32(competitions[c],r.competitions[c].year);put32(competitions[c]+0x24,r.competitions[c].owner?(uint32_t)owners[c]:0);put32(owners[c]+0x53,(uint32_t)scores[c]);put32(scores[c]+0x88,r.competitions[c].score);}
 for(unsigned i=0;i<160;i++)memcpy(generated+i*0x245,clubs[r.mapping[i]],0x245);
 // The contiguous generated table is authoritative after a parent lookup.
 put32(image+0x6e2350,r.generated);put32(image+0x6e235c,r.base);put32(image+0x6e2364,r.year);
 unsigned char saved_object[sizeof(object)],saved_owners[sizeof(owners)],saved_scores[sizeof(scores)],saved_parents[sizeof(parent_ids)];memcpy(saved_object,object,sizeof(object));memcpy(saved_owners,owners,sizeof(owners));memcpy(saved_scores,scores,sizeof(scores));memcpy(saved_parents,parent_ids,sizeof(parent_ids));unsigned char saved_clubs[sizeof(clubs)],saved_entries[sizeof(entries)],saved_competitions[sizeof(competitions)];memcpy(saved_clubs,clubs,sizeof(clubs));memcpy(saved_entries,entries,sizeof(entries));memcpy(saved_competitions,competitions,sizeof(competitions));memcpy(saved_calendar,calendar,17*0xa6ef);memcpy(saved_generated,generated,160*0x245);
 r.eligible=eligible(clubs[r.subject],1,1,NULL,0);r.index=index(object,clubs[r.subject],r.mode);void *result=lookup(object,clubs[r.subject],r.selector,r.mode);r.token=0;
 if(result){uintptr_t delta=(uintptr_t)result-(uintptr_t)records;if(delta%110||delta/110>=64)die("return identity");r.token=delta/110+1;}
 if(memcmp(saved_object,object,sizeof(object))||memcmp(saved_owners,owners,sizeof(owners))||memcmp(saved_scores,scores,sizeof(scores))||memcmp(saved_parents,parent_ids,sizeof(parent_ids))||memcmp(saved_clubs,clubs,sizeof(clubs))||memcmp(saved_entries,entries,sizeof(entries))||memcmp(saved_competitions,competitions,sizeof(competitions))||memcmp(saved_calendar,calendar,17*0xa6ef)||memcmp(saved_generated,generated,160*0x245))die("input state changed");
 uint32_t diagnostic;memcpy(&diagnostic,image+0x767a34,4);if(diagnostic!=0x12345678)die("unexpected diagnostics");fwrite(&r,sizeof(r),1,out);
 }
 memcpy(rng_after,image+0x6d6c30,4);memcpy(rng_after+1,image+0x9e1f60,4);memcpy(rng_after+2,image+0x9e1f5c,4);__asm__ volatile("fnstcw %0\n fnstsw %1":"=m"(cw_after),"=m"(sw_after));if(memcmp(rng_before,rng_after,12)||cw_before!=cw_after||((sw_before^sw_after)&0x3800))die("RNG/x87 changed");fprintf(stderr,"parent_calls=%u availability05_calls=%u availability06_calls=%u\n",parent_calls,availability05_calls,availability06_calls);
 if(ferror(out)||fclose(out))die("close");return 0;
}
