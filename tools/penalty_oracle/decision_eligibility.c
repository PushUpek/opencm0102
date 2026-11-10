#define main unused_penalty_main
#include "main.c"
#undef main
#pragma pack(push,1)
typedef struct {int32_t id,parent,competition;} Club;
typedef struct {int32_t year,score;uint8_t owner;} Competition;
typedef struct {int32_t base,generated,year;Club clubs[4];Competition competitions[4];uint8_t availability[17][2];uint32_t blocks[17][2],mapping[160],side;uint8_t type,byte,state[2];uint32_t flags[2],eligible,allowed;} Row;
#pragma pack(pop)
static void put32(unsigned char *p,uint32_t v){memcpy(p,&v,4);}
static void relocations(unsigned char *image){static const struct{unsigned offset;uint32_t expected;} refs[]={
#include "external_lookup_relocations.inc"
{0x1fe097,0xae2364},
};for(unsigned n=0;n<sizeof(refs)/sizeof(*refs);n++){uint32_t v;memcpy(&v,image+refs[n].offset,4);if(v!=refs[n].expected)die("relocation fingerprint");put32(image+refs[n].offset,(uint32_t)image+v-0x400000);}}
volatile uint32_t parent_calls,availability05_calls,availability06_calls,block_calls;
void *parent_trampoline,*availability05_trampoline,*availability06_trampoline,*block_trampoline;
#define OBSERVER(name) __attribute__((naked)) static void name##_observer(void){__asm__ volatile("pushfl\n incl _" #name "_calls\n popfl\n jmp *_" #name "_trampoline");}
OBSERVER(parent)
OBSERVER(availability05)
OBSERVER(availability06)
OBSERVER(block)
static void *observe_entry(unsigned char *p,const unsigned char *expected,unsigned length,void *observer){
 if(memcmp(p,expected,length))die("entry fingerprint");unsigned char *t=VirtualAlloc(NULL,32,MEM_RESERVE|MEM_COMMIT,PAGE_EXECUTE_READWRITE);if(!t)die("observer memory");memcpy(t,p,length);t[length]=0xe9;put32(t+length+1,(uint32_t)(p+length)-(uint32_t)(t+length+5));p[0]=0xe9;put32(p+1,(uint32_t)observer-(uint32_t)(p+5));memset(p+5,0x90,length-5);return t;
}
int main(int argc,char **argv){
 if((argc!=3&&argc!=4&&argc!=5)||sizeof(Row)!=930)die("usage/layout");unsigned char *image=map_image(argv[1]);relocations(image);
 const unsigned char prefix10[]={0x8b,0x44,0x24,4,0x81,0xec,0,2,0,0},prefix6[]={0x81,0xec,0,2,0,0};
 int observed=argc>=4;
 int calendar_profile=argc==5?(strcmp(argv[4],"clear")==0?1:strcmp(argv[4],"blocked")==0?2:0):0;
 if(argc==5&&!calendar_profile)die("calendar profile");
 if(observed){parent_trampoline=observe_entry(image+0x13b3d0,prefix10,10,parent_observer);availability05_trampoline=observe_entry(image+0x1fd480,prefix10,10,availability05_observer);availability06_trampoline=observe_entry(image+0x1fd6b0,prefix6,6,availability06_observer);block_trampoline=observe_entry(image+0x1fe040,prefix10,10,block_observer);}
 typedef int (__attribute__((cdecl)) *Eligible)(void *,int,int,void *,int);typedef unsigned char (__attribute__((thiscall)) *Gate)(void *,int);
 Eligible eligible=(Eligible)(image+0x200a50);Gate gate=(Gate)(image+0x2d42a0);
 unsigned char clubs[4][0x245],competitions[4][0x30],owners[4][0x60],scores[4][0x90],parent_ids[4][4],fixture[0x50],match[0xb100];
 unsigned char *generated=calloc(160,0x245),*calendar=calloc(17,0xa6ef);if(!generated||!calendar)die("memory");uint32_t calendar_header[]={(uint32_t)calendar,17};
 put32(image+0x6e23b4,(uint32_t)generated);put32(image+0x6e23a8,1);put32(image+0x763c98,(uint32_t)calendar_header);put32(image+0x767a34,0x12345678);
 uint32_t rng_before[3],rng_after[3];memcpy(rng_before,image+0x6d6c30,4);memcpy(rng_before+1,image+0x9e1f60,4);memcpy(rng_before+2,image+0x9e1f5c,4);unsigned short cw0,cw1,sw0,sw1;__asm__ volatile("fnstcw %0\n fnstsw %1":"=m"(cw0),"=m"(sw0));
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x31474544,32768,sizeof(Row)};fwrite(header,4,3,out);
 for(unsigned k=0;k<32768;k++){
 Row r={0};r.base=(int[]){32,64,128}[k%3];r.generated=4;r.year=1990+k%40;r.side=k%2;r.type=(uint8_t[]){0,1,9,2,128,255}[(k/2)%6];r.byte=(uint8_t[]){0,1,128,255}[(k/12)%4];
 r.state[0]=(uint8_t[]){0,2,3,4,5,128,255}[(k/48)%7];r.state[1]=(uint8_t[]){255,128,5,4,3,2,0}[(k/48)%7];r.flags[0]=(uint32_t[]){0,0x4000,0x4001,0x8000}[(k/336)%4];r.flags[1]=(uint32_t[]){0x8000,0x4001,0x4000,0}[(k/336)%4];
 unsigned pattern=k/1344,chain=pattern%4;
 for(unsigned c=0;c<4;c++){
 r.clubs[c]=(Club){c<chain?r.base-r.generated+(int)c:(int[]){0,r.base-2*r.generated-1,r.base-2*r.generated,r.base-r.generated-1}[(k/7+c)%4],(int)c+1,-1};
 r.competitions[c]=(Competition){r.year-(int[]){0,1,15,16,17}[(k/11+c)%5],(int[]){-1,399,400,401}[(k/13+c)%4],(k/17+c)%2};
 }
 // Direct, inherited, and retained mismatched competition identities.
 if(pattern%3==0)r.clubs[0].competition=0;
 if(pattern%3==1)r.clubs[chain].competition=1;
 if(pattern%3==2){r.clubs[0].competition=0;r.competitions[0].year=r.year-17;r.clubs[chain].competition=1;}
 for(unsigned c=0;c<17;c++){
 r.availability[c][0]=(uint8_t[]){0,1,128,255}[(k/19+c)%4];r.availability[c][1]=(uint8_t[]){255,128,1,0}[(k/23+c)%4];
 r.blocks[c][0]=(uint32_t[]){0,0,0,1,0x80000000u}[(k/29+c)%5];r.blocks[c][1]=(uint32_t[]){0,0,0,0xffffffffu,7}[(k/31+c)%5];
 if(calendar_profile){r.blocks[c][0]=calendar_profile==2;r.blocks[c][1]=calendar_profile==2;}
 put32(calendar+c*0xa6ef+0x9ace,r.blocks[c][0]);put32(calendar+c*0xa6ef+0x9a01,r.blocks[c][1]);calendar[c*0xa6ef+0x9a05]=r.availability[c][0];calendar[c*0xa6ef+0x9a06]=r.availability[c][1];}
 for(unsigned i=0;i<160;i++)r.mapping[i]=3;
 for(unsigned c=0;c<3;c++)r.mapping[r.base-2*r.generated+c+1]=c+1;
 memset(clubs,0,sizeof(clubs));memset(competitions,0,sizeof(competitions));memset(owners,0,sizeof(owners));memset(scores,0,sizeof(scores));memset(match,0,sizeof(match));memset(fixture,0,sizeof(fixture));
 for(unsigned c=0;c<4;c++){put32(clubs[c],r.clubs[c].id);put32(parent_ids[c],r.clubs[c].parent);put32(clubs[c]+0x53,(uint32_t)parent_ids[c]);put32(clubs[c]+0xcf,r.clubs[c].competition<0?0:(uint32_t)competitions[r.clubs[c].competition]);put32(competitions[c],r.competitions[c].year);put32(competitions[c]+0x24,r.competitions[c].owner?(uint32_t)owners[c]:0);put32(owners[c]+0x53,(uint32_t)scores[c]);put32(scores[c]+0x88,r.competitions[c].score);}
 for(unsigned i=0;i<160;i++)memcpy(generated+i*0x245,clubs[r.mapping[i]],0x245);
 put32(image+0x6e2350,r.generated);put32(image+0x6e235c,r.base);put32(image+0x6e2364,r.year);
 fixture[0x3a]=r.type;fixture[0x40]=r.byte;put32(fixture+0x1c,(uint32_t)clubs[0]);put32(fixture+0x20,(uint32_t)clubs[1]);put32(match+0x4792,(uint32_t)fixture);
 for(unsigned side=0;side<2;side++){match[0x1ab+side]=r.state[side];put32(match+0x9766+side*0x18e3,r.flags[side]);}
 // Check all reachable input storage, including generated copies and raw calendar.
 unsigned char *buffers[]={&clubs[0][0],&competitions[0][0],&owners[0][0],&scores[0][0],&parent_ids[0][0],fixture,match,generated,calendar,(unsigned char*)calendar_header};
 size_t sizes[]={sizeof(clubs),sizeof(competitions),sizeof(owners),sizeof(scores),sizeof(parent_ids),sizeof(fixture),sizeof(match),160*0x245,17*0xa6ef,sizeof(calendar_header)};unsigned char *saved[10];
 for(unsigned i=0;i<10;i++){saved[i]=malloc(sizes[i]);if(!saved[i])die("snapshot");memcpy(saved[i],buffers[i],sizes[i]);}
 r.eligible=eligible(clubs[r.side],0,r.byte,NULL,0);r.allowed=gate(match,r.side);
 for(unsigned i=0;i<10;i++){if(memcmp(saved[i],buffers[i],sizes[i]))die("input state changed");free(saved[i]);}
 uint32_t diagnostic;memcpy(&diagnostic,image+0x767a34,4);if(diagnostic!=0x12345678)die("unexpected diagnostics");fwrite(&r,sizeof(r),1,out);
 }
 memcpy(rng_after,image+0x6d6c30,4);memcpy(rng_after+1,image+0x9e1f60,4);memcpy(rng_after+2,image+0x9e1f5c,4);__asm__ volatile("fnstcw %0\n fnstsw %1":"=m"(cw1),"=m"(sw1));if(memcmp(rng_before,rng_after,12)||cw0!=cw1||((sw0^sw1)&0x3800))die("RNG/x87 changed");
 fprintf(stderr,"parent_calls=%u availability05_calls=%u availability06_calls=%u block_calls=%u\n",parent_calls,availability05_calls,availability06_calls,block_calls);
 if(ferror(out)||fclose(out))die("close");return 0;
}
