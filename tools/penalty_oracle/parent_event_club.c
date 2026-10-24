/* Bounded original41994E..4199FB; private RET at checkpoint. */
#define main unused_penalty_main
#include "main.c"
#undef main
static unsigned char*image;
static uint32_t get32(const void*p){uint32_t v;memcpy(&v,p,4);return v;}
static void put32(void*p,uint32_t v){memcpy(p,&v,4);}
static void rebase_rng(uint32_t start,uint32_t end,uint32_t old,unsigned expected){unsigned count=0;for(uint32_t a=start;a+4<=end;a++){if(get32(image+a-0x400000)==old){put32(image+a-0x400000,(uint32_t)(image+old-0x400000));count++;a+=3;}}if(count!=expected)die("RNG relocations");}

__attribute__((used)) static void *entry,*source_arg;
__attribute__((used)) static uint32_t saved_sp,stack_ok;
__attribute__((naked)) static void execute(void){__asm__ volatile(
"pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n subl $32,%esp\n movl %esp,_saved_sp\n movl _source_arg,%esi\n call *_entry\n movl $0,_stack_ok\n cmpl _saved_sp,%esp\n jne 1f\n movl $1,_stack_ok\n 1: movl _saved_sp,%esp\n addl $32,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
#pragma pack(push,1)
typedef struct{uint32_t site;int32_t bound,result;uint32_t before,after;}Draw;
typedef struct{uint32_t site,first,second;}Call;
typedef struct{uint32_t in[12],roster[50];int8_t attrs[8][2];uint32_t map[8],before[8][6],after[8][6];Draw draws[160];Call calls[53];uint32_t out[6];}Row;
#pragma pack(pop)
static Row*current;static unsigned char people[8][110];static uint32_t dc,nc,pc,pr;
static uint32_t token(void*p){if(!p)return 0;for(unsigned j=0;j<8;j++)if(p==people[j])return j+1;die("identity");return 0;}
static uint32_t rngindex(void){return(get32(image+0x9e1f60)-(uint32_t)(image+0x6a2454))/4;}
static int __cdecl observe(int bound){if(dc>=160)die("draw capacity");Draw*d=current->draws+dc++;d->site=(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5;d->bound=bound;d->before=rngindex();d->result=((int(__cdecl*)(int))(image+0x50cfc0))(bound);d->after=rngindex();return d->result;}
static void __cdecl relation(void*a,void*b,int c){if(nc>=53||c!=1)die("relation arguments");current->calls[nc++]=(Call){(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5,token(a),token(b)};((void(__cdecl*)(void*,void*,int))(image+0x147af0))(a,b,c);}
static int __cdecl policy(void*a,int b,int c,void*d,int e){if(b!=1||c!=1||d||e)die("policy args");pc++;pr=((int(__cdecl*)(void*,int,int,void*,int))(image+0x200a50))(a,b,c,d,e);return pr;}
static void patch_call(uint32_t site,void*p){if(image[site-0x400000]!=0xe8)die("call fingerprint");put32(image+site-0x400000+1,(uint32_t)p-(uint32_t)(image+site-0x400000+5));}
static void forbidden(void){die("excluded policy branch");}
static void hook(uint32_t site){unsigned char*p=image+site-0x400000;*p=0xe9;put32(p+1,(uint32_t)forbidden-(uint32_t)(p+5));}
int main(int argc,char**argv){
 if(argc!=3||sizeof(Row)!=4540)die("usage/layout");image=map_image(argv[1]);entry=image+0x1994e;
 const uint32_t rel[][2]={
#include "club_notify_relocations.inc"
 };for(unsigned j=0;j<sizeof(rel)/sizeof(*rel);j++){if(get32(image+rel[j][0]-0x400000)!=rel[j][1])die("relocation");put32(image+rel[j][0]-0x400000,(uint32_t)(image+rel[j][1]-0x400000));}
 rebase_rng(0x9469fa,0x946a23,0xad6c30,3);const uint32_t vars[]={0xde1f60,0xde2798,0xde1f5c,0xaa2454,0xad4130,0x970a70};const unsigned counts[]={7,2,3,4,2,1};for(unsigned j=0;j<6;j++)rebase_rng(0x90cfc0,0x90d126,vars[j],counts[j]);
 if(memcmp(image+0x199fb,"\x8b\x16\x53",3))die("checkpoint");image[0x199fb]=0xc3;
 const uint32_t banned[]={0x944cff,0x90d130,0x944c9f,0x5e8290,0x5fd480,0x5fd6b0,0x53b3d0};for(unsigned j=0;j<7;j++)hook(banned[j]);
 FILE*f=fopen(argv[2],"wb");if(!f)die("output");uint32_t header[]={0x31434550,12800,sizeof(Row)};fwrite(header,4,3,f);fwrite(image+0x6a2454,4,51000,f);
 unsigned char club[581],relations[8][80],pb[8][110],cb[581],rb[8][80],baseline[8][80];uint32_t base_state[3];
 for(unsigned k=0;k<12800;k++){
  Row row={0};current=&row;unsigned group=k/256,top=group/5,pattern=group%5,i=k%256;
  row.in[0]=k;row.in[1]=group;row.in[2]=top!=0;row.in[3]=i%4==0?0:i%4==1?1:2;row.in[4]=i%9;row.in[5]=(i&4)?16:15;row.in[6]=top>=8?50999-i%3:k*37%50900;row.in[7]=i*131%32768;row.in[8]=0x12345678;row.in[9]=top;row.in[10]=pattern;
  for(unsigned j=0;j<50;j++){uint32_t t=0;if(top==2)t=1;if(top==3&&j==i%50)t=3;if(top==4)t=j%8+1;if(top==5)t=3;if(top==6)t=(j&1)?3:4;if(top>=7)t=(j*13+i)%9;row.roster[j]=t;}
  const int8_t vals[]={0,1,2,3,5,12,127,-1,-2,-128,64,-64};
  for(unsigned j=0;j<8;j++){row.attrs[j][0]=vals[(i+j)%12];row.attrs[j][1]=vals[(i/4+j*3)%12];row.map[j]=top==9?1:j+1;if(i%16==0&&j==i/16%8)row.map[j]=0;for(unsigned q=0;q<6;q++){uint32_t t=0;if(pattern==1&&q==i%3)t=1;if(pattern==2&&q==3+i%3)t=1;if(pattern==3)t=8;if(pattern==4)t=(q+i+j)%9;row.before[j][q]=t;}}
  for(unsigned pass=0;pass<2;pass++){
   memset(people,0x69,sizeof(people));memset(club,0x69,sizeof(club));memset(relations,0x69,sizeof(relations));
   for(unsigned j=0;j<8;j++){put32(people[j],j==0?0:j==1?row.in[5]:j);put32(people[j]+0x65,row.map[j]?(uint32_t)relations[row.map[j]-1]:0);people[j][0x59]=row.attrs[j][0];people[j][0x5b]=row.attrs[j][1];for(unsigned q=0;q<6;q++)put32(relations[j]+0x1c+q*4,row.before[j][q]?(uint32_t)people[row.before[j][q]-1]:0);}
   put32(people[0]+0x39,row.in[2]?(uint32_t)club:0);put32(club,0);put32(club+0xcf,row.in[3]?(uint32_t)people[row.in[3]-1]:0);put32(club+0xbf,row.in[4]?(uint32_t)people[row.in[4]-1]:0);for(unsigned j=0;j<50;j++)put32(club+0xd7+j*4,row.roster[j]?(uint32_t)people[row.roster[j]-1]:0);
   memcpy(pb,people,sizeof(pb));memcpy(cb,club,sizeof(cb));memcpy(rb,relations,sizeof(rb));put32(image+0x6e2364,32);put32(image+0x6e2350,8);put32(image+0x6e235c,32);
   put32(image+0x9e1f60,(uint32_t)(image+0x6a2454+row.in[6]*4));put32(image+0x9e2798,(uint32_t)(image+0x6d4130));put32(image+0x9e1f5c,row.in[7]);put32(image+0x6d6c30,row.in[8]);
   const uint32_t rs[]={0x4199ae,0x4199bf,0x547b9a},cs[]={0x419963,0x41998d,0x4199cf,0x4199ef};for(unsigned j=0;j<3;j++)patch_call(rs[j],pass?(void*)observe:(void*)(image+0x50cfc0));for(unsigned j=0;j<4;j++)patch_call(cs[j],pass?(void*)relation:(void*)(image+0x147af0));patch_call(0x419974,pass?(void*)policy:(void*)(image+0x200a50));
   dc=nc=pc=pr=0;source_arg=people;unsigned short cw0,cw1,sw0,sw1;uint32_t seh0,seh1;__asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw0),"=m"(sw0),"=r"(seh0));execute();__asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw1),"=m"(sw1),"=r"(seh1));
   if(!stack_ok||cw0!=cw1||((sw0^sw1)&0x3800)||seh0!=seh1||memcmp(pb,people,sizeof(pb))||memcmp(cb,club,sizeof(cb)))die("stack/x87/SEH/inputs");for(unsigned j=0;j<8;j++)for(unsigned q=0;q<80;q++)if((q<0x1c||q>=0x34)&&rb[j][q]!=relations[j][q])die("relation guard");
   uint32_t state[]={rngindex(),get32(image+0x9e1f5c),get32(image+0x6d6c30)};if(!pass){memcpy(baseline,relations,sizeof(baseline));memcpy(base_state,state,12);}else{if(memcmp(baseline,relations,sizeof(baseline))||memcmp(base_state,state,12))die("observer changed state");for(unsigned j=0;j<8;j++)for(unsigned q=0;q<6;q++)row.after[j][q]=token((void*)get32(relations[j]+0x1c+q*4));row.out[0]=dc;row.out[1]=nc;row.out[2]=pc;row.out[3]=pr;row.out[4]=state[0];row.out[5]=state[1];row.in[11]=state[2];}
  }
  if(fwrite(&row,sizeof(row),1,f)!=1)die("write");
 }
 if(fclose(f))die("close");VirtualFree(image,0,MEM_RELEASE);return 0;
}
