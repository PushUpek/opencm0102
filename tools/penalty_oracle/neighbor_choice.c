/* Original 006BCE80 flags 0, including two real RNG calls and per-cell x87 observations. */
#define main unused_penalty_main
#include "main.c"
#undef main
#pragma pack(push,1)
typedef struct {int8_t count;uint8_t ids[11];} NCell;
typedef struct {int8_t slot;uint8_t side;int8_t x,y;uint8_t busy,has_match;} NPlayer;
typedef struct {uint32_t site,depth;int32_t bound,result;uint32_t before[3],after[3];} NDraw;
typedef struct {uint8_t x,y;unsigned char score[10];uint32_t best_before;} NEvent;
typedef struct {NCell cells[2][108];NPlayer players[40];uint16_t tactics[2][11];uint8_t subject,a105,a107,in_x,in_y;uint32_t before[3],precision;uint8_t accepted,out_x,out_y;uint32_t draw_count;NDraw draws[2];uint32_t event_count;NEvent events[9];uint32_t after[3];} NRow;
#pragma pack(pop)
static unsigned char *neighbor_image;static uint32_t seed;
static NDraw observed_draws[2];static unsigned observed_draw_count;
static NEvent observed_events[9];static unsigned observed_event_count;
static uint32_t next_value(void){seed=seed*1664525u+1013904223u;return seed;}
static void put32(unsigned char *p,uint32_t v){memcpy(p,&v,4);}
static void rng_state(uint32_t *out){uint32_t p;memcpy(out,neighbor_image+0x6d6c30,4);memcpy(&p,neighbor_image+0x9e1f60,4);out[1]=(p-(uint32_t)(neighbor_image+0x6a2454))/4;memcpy(out+2,neighbor_image+0x9e1f5c,4);if(out[1]>=51000)die("RNG cursor");}
static int __cdecl observe_rng(int bound){if(observed_draw_count>=2)die("unexpected draw");NDraw *d=observed_draws+observed_draw_count++;d->site=(uint32_t)__builtin_return_address(0)-(uint32_t)neighbor_image+0x400000-5;d->bound=bound;rng_state(d->before);typedef int (__cdecl *Bounded)(int);d->result=((Bounded)(neighbor_image+0x50cfc0))(bound);rng_state(d->after);return d->result;}
__attribute__((used,noinline)) static void capture_start(unsigned char *frame){if(observed_event_count>=9)die("events capacity");NEvent *e=observed_events+observed_event_count++;e->x=frame[0x1c];e->y=frame[0x20];}
__attribute__((used,noinline)) static void capture_score(unsigned char *frame){if(!observed_event_count)die("score without event");NEvent *e=observed_events+observed_event_count-1;memcpy(&e->best_before,frame+0x34,4);__asm__ volatile("fstpt %0\n fldt %0":"=m"(e->score));}
__attribute__((naked)) static void observe_start(void){__asm__ volatile(".intel_syntax noprefix\n pushfd\n pushad\n lea eax,[esp+40]\n push eax\n call _capture_start\n add esp,4\n popad\n popfd\n movsx edi,byte ptr [esp+0x20]\n ret\n .att_syntax prefix");}
__attribute__((naked)) static void observe_score(void){__asm__ volatile(".intel_syntax noprefix\n pushfd\n pushad\n lea eax,[esp+40]\n push eax\n call _capture_score\n add esp,4\n popad\n popfd\n fcom dword ptr [esp+0x38]\n fnstsw ax\n ret\n .att_syntax prefix");}
static void rebase(unsigned char *image,uint32_t start,uint32_t end,uint32_t old,unsigned expected){unsigned count=0;for(uint32_t p=start;p+4<=end;p++){uint32_t v;memcpy(&v,image+p-0x400000,4);if(v==old){put32(image+p-0x400000,(uint32_t)(image+old-0x400000));count++;p+=3;}}if(count!=expected)die("relocation count");}
static void patch(unsigned char *image,uint32_t rva,void *target,const unsigned char *fingerprint,unsigned length){if(length<5||memcmp(image+rva,fingerprint,length))die("observer fingerprint");image[rva]=0xe8;put32(image+rva+1,(uint32_t)target-(uint32_t)(image+rva+5));memset(image+rva+5,0x90,length-5);}
int main(int argc,char **argv){
 if(argc!=3||sizeof(NRow)!=3144||sizeof(NEvent)!=16)die("usage/layout");unsigned char *image=map_image(argv[1]);neighbor_image=image;
 const uint32_t constants[][2]={
#include "neighbor_relocations.inc"
 };
 for(unsigned k=0;k<sizeof(constants)/sizeof(constants[0]);k++)rebase(image,0x6bce80,0x6bd5a4,constants[k][0],constants[k][1]);rebase(image,0x6f09b0,0x6f09f0,0xa15e44,1);
 rebase(image,0x9469fa,0x946a23,0xad6c30,3);rebase(image,0x90cfc0,0x90d126,0xde1f60,7);rebase(image,0x90cfc0,0x90d126,0xde2798,2);rebase(image,0x90cfc0,0x90d126,0xde1f5c,3);rebase(image,0x90cfc0,0x90d126,0xaa2454,4);rebase(image,0x90cfc0,0x90d126,0xad4130,2);rebase(image,0x90cfc0,0x90d126,0x970a70,1);
 patch(image,0x2bceec,observe_rng,(unsigned char[]){0xe8,0xcf,0x00,0x25,0x00},5);patch(image,0x2bcef5,observe_rng,(unsigned char[]){0xe8,0xc6,0x00,0x25,0x00},5);patch(image,0x2bd13b,observe_start,(unsigned char[]){0x0f,0xbe,0x7c,0x24,0x1c},5);patch(image,0x2bd536,observe_score,(unsigned char[]){0xd8,0x54,0x24,0x34,0xdf,0xe0},6);FlushInstructionCache(GetCurrentProcess(),image,0x600000);
 typedef unsigned char (__attribute__((thiscall)) *NeighborFn)(void *,void *,unsigned char *,unsigned char *,int);NeighborFn fn=(NeighborFn)(image+0x2bce80);
 unsigned char *match=calloc(1,65536),*saved=malloc(65536);if(!match||!saved)die("memory");FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x3142484e,12288,3144};fwrite(header,4,3,out);unsigned short old,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(old));unsigned draws=0,events=0,accepted=0;
 for(int pc=0;pc<3;pc++)for(unsigned fixture=0;fixture<8;fixture++){
  seed=0x6bce80+fixture;
  for(unsigned n=0;n<512;n++){
   NRow row={0};memset(match,0,65536);unsigned side=(n/108)%2;row.subject=side*20;row.precision=pc==0?24:pc==1?53:64;
   for(int i=0;i<40;i++){NPlayer *p=row.players+i;p->slot=fixture==0?-1:(int8_t[]){-128,-1,0,1,10,11,127}[next_value()%7];p->side=i/20;p->x=next_value()%9;p->y=next_value()%12;p->busy=(unsigned char[]){0,1,2,127,128,255}[next_value()%6];p->has_match=next_value()%5!=0;}
   for(int s=0;s<2;s++)for(int slot=0;slot<11;slot++)row.tactics[s][slot]=(uint16_t[]){0,1,2,3,0x10,0x20,0x30,0x880,0x890,0x8b0,0xffff}[next_value()%11];
   NPlayer *subject=row.players+row.subject;subject->x=n%9;subject->y=(n/9)%12;subject->slot=fixture==0?0:subject->slot;if(fixture==0)row.tactics[side][0]=0;
   row.a105=(unsigned char[]){0,1,255}[n%3];row.a107=(unsigned char[]){0,0,1,128}[(n/3)%4];row.in_x=next_value()>>24;row.in_y=next_value()>>24;
   for(int s=0;s<2;s++)for(int cell=0;cell<108;cell++){NCell *c=&row.cells[s][cell];c->count=fixture==0?0:(int8_t[]){0,1,2,7,11,-1,-128}[next_value()%7];for(int k=0;k<11;k++)c->ids[k]=next_value()%40;}
   for(int i=0;i<40;i++){unsigned char *p=match+0x4796+i*446;NPlayer *v=row.players+i;p[0x19]=v->slot;p[0x27]=v->side;p[0x102]=v->x;p[0x103]=v->y;p[0x2b]=v->busy;put32(p+0x19e,v->has_match?(uint32_t)match:0);}
   unsigned char *p=match+0x4796+row.subject*446;p[0x105]=row.a105;p[0x107]=row.a107;put32(match+0x8ebc,(uint32_t)row.tactics[0]);put32(match+0x8ec0,(uint32_t)row.tactics[1]);
   for(int s=0;s<2;s++)for(int cell=0;cell<108;cell++){NCell *c=&row.cells[s][cell];unsigned char *raw=match+0x215e + cell*90;raw[0x58+s]=c->count;for(int k=0;k<11;k++)put32(raw+s*44+k*4,(uint32_t)(match+0x4796+c->ids[k]*446));}
   row.before[0]=next_value();row.before[1]=n%3==0?50999:n*53%51000;row.before[2]=next_value()&32767;put32(image+0x6d6c30,row.before[0]);put32(image+0x9e1f60,(uint32_t)(image+0x6a2454)+row.before[1]*4);put32(image+0x9e1f5c,row.before[2]);put32(image+0x9e2798,(uint32_t)(image+0x6d4130));
   memset(observed_events,0,sizeof(observed_events));memset(observed_draws,0,sizeof(observed_draws));observed_event_count=observed_draw_count=0;row.out_x=row.in_x;row.out_y=row.in_y;memcpy(saved,match,65536);uint16_t saved_tactics[2][11];memcpy(saved_tactics,row.tactics,44);unsigned short before,after,cw;__asm__ volatile("fldcw %0"::"m"(modes[pc]));__asm__ volatile("fnstsw %0":"=m"(before));row.accepted=fn(match,p,&row.out_x,&row.out_y,0);__asm__ volatile("fnstsw %0\n fnstcw %1":"=m"(after),"=m"(cw));
   if(cw!=modes[pc]||((before^after)&0x3800))die("x87 control");if(memcmp(match,saved,65536)||memcmp(row.tactics,saved_tactics,44))die("unexpected write");row.draw_count=observed_draw_count;memcpy(row.draws,observed_draws,sizeof(observed_draws));row.event_count=observed_event_count;memcpy(row.events,observed_events,sizeof(observed_events));rng_state(row.after);draws+=row.draw_count;events+=row.event_count;accepted+=row.accepted;fwrite(&row,sizeof(row),1,out);
  }
 }
 __asm__ volatile("fldcw %0"::"m"(old));if(ferror(out)||fclose(out))die("close");fprintf(stderr,"neighbor cases=12288 draws=%u events=%u accepted=%u\n",draws,events,accepted);return 0;
}
