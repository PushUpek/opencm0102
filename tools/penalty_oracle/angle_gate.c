/* Full 006F9F90 closure in pitch/finite input domain; all used helpers original. */
#define main unused_penalty_main
#include "main.c"
#undef main
#pragma pack(push,1)
typedef struct {uint32_t site,depth;int32_t bound,result;uint32_t before[3],after[3];} AngleDraw;
typedef struct {uint8_t side,x,y,tx,ty,attribute,mode,present,output;int16_t current,target;uint32_t first,second,before[3];uint8_t accepted,output_after,threshold_called;int16_t threshold;uint32_t after[3],draw_count;AngleDraw draw;uint8_t box_called,box_result;} AngleRow;
#pragma pack(pop)
static unsigned char *angle_image;static uint32_t seed;
__attribute__((used)) static volatile int16_t observed_threshold;
__attribute__((used)) static volatile unsigned char observed_threshold_called;
static AngleDraw observed_draw;static unsigned observed_draw_count;
__attribute__((used)) static volatile unsigned char observed_box_called,observed_box;
static uint32_t next_value(void){seed=seed*1664525u+1013904223u;return seed;}
static void put32(unsigned char *p,uint32_t v){memcpy(p,&v,4);}
static void angle_state(uint32_t *out){uint32_t p;memcpy(out,angle_image+0x6d6c30,4);memcpy(&p,angle_image+0x9e1f60,4);out[1]=(p-(uint32_t)(angle_image+0x6a2454))/4;memcpy(out+2,angle_image+0x9e1f5c,4);if(out[1]>=51000)die("RNG pointer");}
static int __cdecl observe_draw(int bound){if(observed_draw_count++)die("unexpected nested/multiple draw");observed_draw.site=0x6fa116;observed_draw.bound=bound;angle_state(observed_draw.before);typedef int (__cdecl *Bounded)(int);observed_draw.result=((Bounded)(angle_image+0x50cfc0))(bound);angle_state(observed_draw.after);return observed_draw.result;}
__attribute__((naked)) static void observe_box(void){__asm__ volatile(".intel_syntax noprefix\n mov byte ptr [_observed_box_called],1\n mov byte ptr [_observed_box],al\n test al,al\n movsx eax,byte ptr [esi+0x10b]\n ret\n .att_syntax prefix");}
__attribute__((naked)) static void observe_threshold(void){__asm__ volatile(".intel_syntax noprefix\n mov word ptr [_observed_threshold],di\n mov byte ptr [_observed_threshold_called],1\n movsx eax,word ptr [esi+0x19a]\n ret\n .att_syntax prefix");}
static void rebase(unsigned char *image,uint32_t start,uint32_t end,uint32_t old,unsigned expected){unsigned count=0;for(uint32_t p=start;p+4<=end;p++){uint32_t v;memcpy(&v,image+p-0x400000,4);if(v==old){put32(image+p-0x400000,(uint32_t)(image+old-0x400000));count++;p+=3;}}if(count!=expected)die("relocation count");}
int main(int argc,char **argv){
 if(argc!=3||sizeof(AngleRow)!=96||sizeof(AngleDraw)!=40)die("usage/layout");unsigned char *image=map_image(argv[1]);angle_image=image;
 rebase(image,0x6cbc00,0x6cc070,0xa15e44,2);rebase(image,0x6cb9b0,0x6cbad0,0xa15e44,1);rebase(image,0x6cb9b0,0x6cbad0,0x96d2dc,1);rebase(image,0x6cb9b0,0x6cbad0,0x968940,1);
 const uint32_t data[]={0xb67c30,0x968a78,0x96d7b0,0x96d664,0xa15e44,0x96afb0,0x969560};const unsigned occurrences[]={1,2,1,1,1,1,1};for(int k=0;k<7;k++)rebase(image,0x6f9f90,0x6fa137,data[k],occurrences[k]);
 rebase(image,0x9469fa,0x946a23,0xad6c30,3);rebase(image,0x90cfc0,0x90d126,0xde1f60,7);rebase(image,0x90cfc0,0x90d126,0xde2798,2);rebase(image,0x90cfc0,0x90d126,0xde1f5c,3);rebase(image,0x90cfc0,0x90d126,0xaa2454,4);rebase(image,0x90cfc0,0x90d126,0xad4130,2);rebase(image,0x90cfc0,0x90d126,0x970a70,1);
 if(image[0x2fa116]!=0xe8||memcmp(image+0x2fa0bb,"\x0f\xbf\x86\x9a\x01\x00\x00",7))die("observer fingerprint");put32(image+0x2fa117,(uint32_t)observe_draw-(uint32_t)(image+0x2fa11b));image[0x2fa0bb]=0xe8;put32(image+0x2fa0bc,(uint32_t)observe_threshold-(uint32_t)(image+0x2fa0c0));image[0x2fa0c0]=image[0x2fa0c1]=0x90;FlushInstructionCache(GetCurrentProcess(),image,0x600000);
 if(memcmp(image+0x2f9ff2,"\x84\xc0\x0f\xbe\x86\x0b\x01\x00\x00",9))die("box observer fingerprint");image[0x2f9ff2]=0xe8;put32(image+0x2f9ff3,(uint32_t)observe_box-(uint32_t)(image+0x2f9ff7));memset(image+0x2f9ff7,0x90,4);FlushInstructionCache(GetCurrentProcess(),image,0x600000);
 typedef unsigned char (__attribute__((thiscall)) *AngleFn)(void *,int,int,int,float,float,unsigned char *);AngleFn fn=(AngleFn)(image+0x2f9f90);
 unsigned char *match=calloc(1,65536),*saved=malloc(65536);if(!match||!saved)die("memory");unsigned short old,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(old));
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x31474e41,24,4096};fwrite(header,4,3,out);unsigned draws=0,thresholds=0,accepts=0;
 for(int pc=0;pc<3;pc++)for(int fixture=0;fixture<8;fixture++){
  seed=0x6f9f90+fixture;memset(match,0,65536);for(int i=0;i<40;i++){unsigned char *p=match+0x4796+i*446;p[0x19]=fixture==0?0:next_value()%4==0?255:next_value()%11;p[0x2b]=fixture==0?0:(unsigned char[]){0,1,2,127,128,255}[next_value()%6];}
  unsigned char *subject=match+0x4796;put32(subject+0x19e,(uint32_t)match);uint32_t precision=pc==0?24:pc==1?53:64;fwrite(&precision,4,1,out);
  for(int side=0;side<2;side++)for(int cell=0;cell<108;cell++){unsigned char *c=match+0x215e + cell*90;unsigned char count=fixture==0?11:(unsigned char[]){0,1,7,11,128,255}[next_value()%6];c[0x58+side]=count;fwrite(&count,1,1,out);for(int k=0;k<11;k++){unsigned char *p=match+0x4796+next_value()%40*446;put32(c+side*44+k*4,(uint32_t)p);fwrite(p+0x19,1,1,out);fwrite(p+0x2b,1,1,out);}}
  for(unsigned n=0;n<4096;n++){
   AngleRow row={0};row.side=n%2;row.x=next_value()%9;row.y=next_value()%12;row.tx=next_value()%9;row.ty=next_value()%12;row.attribute=next_value()>>24;row.mode=n%3==0?0:n%3==1?1:255;row.present=(n/3)%2;row.output=next_value()>>24;row.target=next_value()%360;
   const int delta[]={0,29,30,74,75,76,134,135,136,179,180,181,359,-360,-32768,32767};row.current=(int16_t)(row.target+delta[n%16]);if(n%19==0)row.current=row.target;
   memcpy(&row.first,image+0x615e44+(next_value()%108)*4,4);memcpy(&row.second,image+0x615e44+(next_value()%108)*4,4);if(n%17==0)row.first=0x459c4000;if(n%23==0)row.second=0xc0600000;if(n%29==0)row.first=0x2f800000;if(row.current==row.target){row.first=0x7fc00000;row.second=0xff800000;}
   if(fixture==0 && n<6){row.side=0;row.x=0;row.y=0;row.tx=8;row.ty=11;row.current=0;row.target=(int16_t[]){1,1,75,74,181,359}[n];row.attribute=n==1?128:127;row.mode=0;row.present=1;row.first=0x7fc00000;row.second=0xff800000;if(n==1){row.tx=0;row.ty=0;}}
   subject[0x27]=row.side;subject[0x102]=row.x;subject[0x103]=row.y;subject[0x10b]=row.attribute;memcpy(subject+0x19a,&row.current,2);match[0x8eae]=row.side;int table_index=(int)(int8_t)(row.ty-row.y)+(int8_t)(row.tx-row.x)*24;memcpy(image+0x767c30+table_index*2,&row.target,2);
   row.before[0]=next_value();row.before[1]=n%3==0?50999:n*53%51000;row.before[2]=next_value()&32767;put32(image+0x6d6c30,row.before[0]);put32(image+0x9e1f60,(uint32_t)(image+0x6a2454)+row.before[1]*4);put32(image+0x9e1f5c,row.before[2]);put32(image+0x9e2798,(uint32_t)(image+0x6d4130));
   observed_draw_count=0;memset(&observed_draw,0,sizeof(observed_draw));observed_threshold=0;observed_threshold_called=0;observed_box_called=observed_box=0;unsigned char output=row.output;float a,b;memcpy(&a,&row.first,4);memcpy(&b,&row.second,4);memcpy(saved,match,65536);unsigned short before,after,cw;__asm__ volatile("fldcw %0"::"m"(modes[pc]));
   __asm__ volatile("fnstsw %0":"=m"(before));row.accepted=fn(subject,row.tx,row.ty,row.mode,a,b,row.present?&output:NULL);__asm__ volatile("fnstsw %0\n fnstcw %1":"=m"(after),"=m"(cw));if(cw!=modes[pc]||((before^after)&0x3800))die("x87 control");if(memcmp(match,saved,65536))die("match changed");
   row.output_after=output;row.threshold_called=observed_threshold_called;row.threshold=observed_threshold;row.draw_count=observed_draw_count;row.draw=observed_draw;row.box_called=observed_box_called;row.box_result=observed_box;angle_state(row.after);fwrite(&row,sizeof(row),1,out);draws+=row.draw_count;thresholds+=row.threshold_called;accepts+=row.accepted;
  }
 }
 __asm__ volatile("fldcw %0"::"m"(old));if(ferror(out)||fclose(out))die("close");fprintf(stderr,"angle cases=98304 draws=%u thresholds=%u accepted=%u\n",draws,thresholds,accepts);return 0;
}
