/* Complete original00866F60 and guarded method/update composition. */
#define main unused_penalty_main
#include "main.c"
#undef main
__attribute__((used)) static void *entry,*subject,*score_resume,*exit_resume[11];
__attribute__((used)) static uint32_t parent_mode,mask,saved_sp,abi_ok,result,seen,score,count,reason;
static unsigned char*image;static uint32_t parent_called,parent_result;
__attribute__((naked)) static void execute(void){__asm__ volatile(
"pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n"
"movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n"
"movl _subject,%ecx\n cmpl $0,_parent_mode\n je 1f\n pushl _mask\n 1: call *_entry\n movl %eax,_result\n movl $0,_abi_ok\n"
"cmpl _saved_sp,%esp\n jne 2f\n cmpl $0x12345678,%ebp\n jne 2f\n cmpl $0x23456789,%ebx\n jne 2f\n cmpl $0x3456789a,%esi\n jne 2f\n cmpl $0x456789ab,%edi\n jne 2f\n movl $1,_abi_ok\n"
"2: movl _saved_sp,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
__attribute__((naked)) static void score_observer(void){__asm__ volatile(
"movb %dl,_score\n movb %cl,_count\n movl $1,_seen\n movb 0x59(%esi),%al\n cmpb $15,%al\n jmp *_score_resume");}
__attribute__((naked)) static void exit_1(void){__asm__ volatile("movl $1,_reason\n movl $1,%eax\n jmp *_exit_resume+0");}
__attribute__((naked)) static void exit_2(void){__asm__ volatile("movl $2,_reason\n movl $1,%eax\n jmp *_exit_resume+4");}
__attribute__((naked)) static void exit_3(void){__asm__ volatile("movl $3,_reason\n movl $1,%eax\n jmp *_exit_resume+8");}
__attribute__((naked)) static void exit_4(void){__asm__ volatile("movl $4,_reason\n movl $1,%eax\n jmp *_exit_resume+12");}
__attribute__((naked)) static void exit_5(void){__asm__ volatile("movl $5,_reason\n movl $1,%eax\n jmp *_exit_resume+16");}
__attribute__((naked)) static void exit_6(void){__asm__ volatile("movl $6,_reason\n movl $1,%eax\n jmp *_exit_resume+20");}
__attribute__((naked)) static void exit_7(void){__asm__ volatile("movl $7,_reason\n movl $1,%eax\n jmp *_exit_resume+24");}
__attribute__((naked)) static void exit_8(void){__asm__ volatile("movl $8,_reason\n movl $1,%eax\n jmp *_exit_resume+28");}
__attribute__((naked)) static void exit_9(void){__asm__ volatile("movl $9,_reason\n movl $1,%eax\n jmp *_exit_resume+32");}
__attribute__((naked)) static void exit_10(void){__asm__ volatile("movl $10,_reason\n movl $1,%eax\n jmp *_exit_resume+36");}
__attribute__((naked)) static void exit_11(void){__asm__ volatile("movl $11,_reason\n movl $1,%eax\n jmp *_exit_resume+40");}
static uint32_t get32(const void*p){uint32_t v;memcpy(&v,p,4);return v;}
static void put32(void*p,uint32_t v){memcpy(p,&v,4);}
static void hook(uint32_t a,void*fn){unsigned char*p=image+a-0x400000;*p=0xe9;put32(p+1,(uint32_t)fn-(uint32_t)(p+5));}
static void __cdecl forbidden(void){die("outside veto/guarded update domain");}
static int __attribute__((thiscall)) parent_observer(void*self){if(self!=subject)die("parent subject");parent_called++;typedef int(__attribute__((thiscall))*Fn)(void*);parent_result=((Fn)(image+0x466f60))(self);return parent_result;}
#pragma pack(push,1)
typedef struct{uint32_t in[20],out[12];}Row;
#pragma pack(pop)
static uint32_t seed=0x866f60;static uint32_t next(void){seed=seed*1664525+1013904223;return seed;}
int main(int argc,char**argv){
 if(argc!=3||sizeof(Row)!=128)die("layout/usage");image=map_image(argv[1]);
 const uint32_t relocs[][2]={
#include "player_veto_relocations.inc"
#include "notify_active_player_relocations.inc"
 {0x004cf5af,0x00ae2364},{0x004cf5c5,0x00ae2d0c},
 };for(unsigned j=0;j<sizeof(relocs)/sizeof(*relocs);j++){if(get32(image+relocs[j][0]-0x400000)!=relocs[j][1])die("relocation");put32(image+relocs[j][0]-0x400000,(uint32_t)(image+relocs[j][1]-0x400000));}
 hook(0x8c5450,forbidden);hook(0x4d9460,forbidden);hook(0x90cfc0,forbidden);
 const uint32_t exits[]={0x867117,0x867135,0x867153,0x86716a,0x867189,0x8671ae,0x8671d3,0x8671e5,0x8671f7,0x867209,0x867229};
 void*observers[]={exit_1,exit_2,exit_3,exit_4,exit_5,exit_6,exit_7,exit_8,exit_9,exit_10,exit_11};
 for(unsigned j=0;j<11;j++){if(memcmp(image+exits[j]-0x400000,"\xb8\x01\x00\x00\x00",5))die("exit fingerprint");exit_resume[j]=image+exits[j]-0x400000+5;}
 if(memcmp(image+0x467107,"\x8a\x46\x59\x3c\x0f",5))die("score fingerprint");score_resume=image+0x46710c;
 unsigned char staff[880],players[640],club[581],aux[80],mapping[632],sb[880],pb[640],cb[581],ab[80],mb[632],baseline_mapping[632];uint32_t container[1];
 FILE*out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x31565055,20480,128};fwrite(header,4,3,out);
 const unsigned char attrs[]={0,1,2,5,6,9,10,14,15,16,19,20,75,127,128,255},morales[]={128,155,156,181,185,186,187,255,0,1,50,51,75,76,100,127};
 const uint32_t families[]={0x20000,0x40000,0x1000002,0x200600,0x2840,0x14,0x4582208};
 for(uint32_t k=0;k<20480;k++){
  Row row={0};uint32_t*v=row.in;v[0]=k;v[1]=k/2048;v[2]=k%8;
  for(unsigned j=3;j<=7;j++)v[j]=attrs[(next()>>24)%16];v[8]=morales[(next()>>24)%16];v[9]=(next()>>24)%2;v[10]=(k/8)%4!=0;v[11]=(uint16_t[]){0,5750,5751,7250,7251,32767,32768,65535}[k%8];v[12]=0x80000000;v[13]=0;v[16]=v[1]==9;v[17]=(uint32_t[]){0x20000,0x20,0x40}[k%3];v[18]=k%2?v[17]:0x999;v[19]=k%3?v[17]:0x888;
  if(v[1]==0){v[14]=k%3==0;v[15]=k%3==1;if(k%3==2)v[12]=0;}
  if(v[1]==1||v[1]==2)v[9]=0;
  if(v[1]==3){v[12]=0;for(unsigned j=0;j<7;j++)if(k&(1u<<j))v[12]|=families[j];v[13]=k/128%2?8:0;if(k%8==0)v[4]=1;}
  if(v[1]==4){v[4]=(unsigned char[]){14,15,16,128,255}[k%5];v[9]=k%2;}
  if(v[1]==5){v[12]=(uint32_t[]){2,0x20,0x200,0x20000,0x1000000}[k%5];v[9]=0;}
  if(v[1]==6){v[12]=4;v[9]=0;v[3]=(unsigned char[]){15,16,127,128}[k%4];v[6]=(unsigned char[]){9,10,255,0}[(k/4)%4];}
  if(v[1]==7){v[12]=(uint32_t[]){8,0x800,0x2000,0x80000,0x80000000}[k%5];v[13]=k%5==4?8:0;v[9]=0;}
  if(v[1]==8){v[12]=(uint32_t[]){1,0x10,0x100,0x80000000}[k%4];v[9]=0;}
  if(v[1]==9){v[12]=next();v[9]|=8;v[10]=1;v[14]=k%31==0;v[15]=k%37==0;}
  uint32_t baseline[6]={0};
  for(unsigned pass=0;pass<2;pass++){
   memset(staff,0x69,880);memset(players,0x69,640);memset(club,0,581);memset(aux,0x69,80);memset(mapping,0x69,632);
   for(unsigned j=0;j<8;j++){put32(staff+j*110,j);put32(players+j*80,j);put32(mapping+j*79,j);}
   unsigned char*s=staff+v[2]*110,*p=players+v[2]*80,*m=mapping+v[2]*79;subject=p;
   s[0x57]=v[3];s[0x59]=v[4];s[0x5a]=v[5];s[0x5b]=v[6];s[0x5d]=v[7];put32(s+0x61,v[10]?(uint32_t)aux:0);put32(s+0x39,(uint32_t)club);
   p[0x44]=v[8];p[0x4e]=v[9];put32(p+0x45,v[12]);put32(p+0x40,v[13]);p[0x35]=0;put32(p+4,0);p[0x49]=0;p[0x4f]=0x70;
   put32(club+0xcf,v[14]?(uint32_t)s:0);put32(club+0xd3,v[15]?(uint32_t)s:0);memcpy(aux+0xb,v+11,2);
   put32(m+0x27,0x12340000+k);put32(m+0x37,v[18]);put32(m+0x3b,0x56780000+k);put32(m+0x4b,v[19]);
   container[0]=(uint32_t)players;put32(image+0x6e1050,(uint32_t)container);put32(image+0x6e2364,8);put32(image+0x6e23bc,(uint32_t)staff);put32(image+0x6e23b4,(uint32_t)club);put32(image+0x6e2d0c,(uint32_t)mapping);put32(image+0x6e1080,0);
   memcpy(sb,staff,880);memcpy(pb,players,640);memcpy(cb,club,581);memcpy(ab,aux,80);memcpy(mb,mapping,632);
   for(unsigned j=0;j<11;j++){if(pass)hook(exits[j],observers[j]);else memcpy(image+exits[j]-0x400000,"\xb8\x01\x00\x00\x00",5);}
   if(pass)hook(0x867107,score_observer);else memcpy(image+0x467107,"\x8a\x46\x59\x3c\x0f",5);
   put32(image+0x4672dd,(uint32_t)(pass?(void*)parent_observer:(void*)(image+0x466f60))-(uint32_t)(image+0x4672e1));
   parent_mode=v[16];mask=v[17];entry=image+(parent_mode?0x4674e0:0x466f60);seen=score=count=reason=parent_called=parent_result=0;
   unsigned short cw0,cw1,sw0,sw1;uint32_t seh0,seh1;__asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw0),"=m"(sw0),"=r"(seh0));execute();__asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw1),"=m"(sw1),"=r"(seh1));
   if(!abi_ok||cw0!=cw1||((sw0^sw1)&0x3800)||seh0!=seh1||memcmp(staff,sb,880)||memcmp(club,cb,581)||memcmp(aux,ab,80))die("ABI/input/SEH/x87");
   if(!parent_mode){if(memcmp(players,pb,640)||memcmp(mapping,mb,632)||get32(image+0x6e1080))die("pure helper wrote state");}else{
    put32(pb+v[2]*80+0x45,v[12]&~v[17]);if(memcmp(players,pb,640))die("parent player guard");
    if(v[18]==v[17]){put32(mb+v[2]*79+0x27,0xffffffff);put32(mb+v[2]*79+0x37,0xffffffff);}else if(v[19]==v[17]){put32(mb+v[2]*79+0x3b,0xffffffff);put32(mb+v[2]*79+0x4b,0xffffffff);}if(memcmp(mapping,mb,632)||get32(image+0x6e1080)!=(uint32_t)p)die("parent cleanup/cache");
   }
   uint32_t state[]={get32(p+0x45),get32(image+0x6e1080)?1:0,get32(m+0x27),get32(m+0x37),get32(m+0x3b),get32(m+0x4b)};
   if(!pass){memcpy(baseline,state,24);memcpy(baseline_mapping,mapping,632);row.out[0]=result;}else{
    if(memcmp(baseline,state,24)||memcmp(baseline_mapping,mapping,632)||(!parent_mode&&row.out[0]!=result))die("observer changed original");
    row.out[0]=parent_mode?parent_result:result;row.out[1]=seen;row.out[2]=score;row.out[3]=count;row.out[4]=reason;row.out[5]=parent_called;memcpy(row.out+6,state,24);
   }
  }
  if(fwrite(&row,sizeof(row),1,out)!=1)die("write");
 }
 if(fclose(out))die("close");VirtualFree(image,0,MEM_RELEASE);return 0;
}
