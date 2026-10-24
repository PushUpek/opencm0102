/* Original notification message preparation; dispatcher is a capture boundary. */
#define main unused_penalty_main
#include "main.c"
#undef main
__attribute__((used)) static void *entry;
__attribute__((used)) static uint32_t manager[4],first,kind,route,extra,result,saved_sp,abi_ok;
__attribute__((used)) static unsigned char staff[110];
__attribute__((naked)) static void execute(void){__asm__ volatile(
 "pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n"
 "movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n"
 "pushl _extra\n pushl _route\n pushl _kind\n pushl _first\n pushl $_staff\n movl $_manager,%ecx\n call *_entry\n movl %eax,_result\n movl $0,_abi_ok\n"
 "cmpl _saved_sp,%esp\n jne 1f\n cmpl $0x12345678,%ebp\n jne 1f\n cmpl $0x23456789,%ebx\n jne 1f\n"
 "cmpl $0x3456789a,%esi\n jne 1f\n cmpl $0x456789ab,%edi\n jne 1f\n movl $1,_abi_ok\n"
 "1: movl _saved_sp,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}


static unsigned char *image,message[222];static uint32_t captures;static void *expected_club,*expected_nation;static uint32_t expected_nation_id;
static uint32_t __attribute__((thiscall)) capture(void *self,const void *msg,void *club,uint32_t zero,void *nation,uint32_t nation_id,uint32_t route_value){
 (void)self;if(club!=expected_club||zero||nation!=expected_nation||nation_id!=expected_nation_id||route_value!=route)die("handoff arguments");memcpy(message,msg,222);captures++;return 1;
}
static void put32(void *p,uint32_t v){memcpy(p,&v,4);}
static void __cdecl forbidden(void){die("excluded notification branch");}
static void hook(uint32_t a,void *fn){unsigned char *p=image+a-0x400000;*p=0xe9;put32(p+1,(uint32_t)fn-(uint32_t)(p+5));}
static void rebase_rng(uint32_t start,uint32_t end,uint32_t old,unsigned expected){unsigned count=0;for(uint32_t a=start;a+4<=end;a++){uint32_t v;memcpy(&v,image+a-0x400000,4);if(v==old){put32(image+a-0x400000,(uint32_t)(image+old-0x400000));count++;a+=3;}}if(count!=expected)die("RNG relocation count");}
static uint32_t get32(const void*p){uint32_t v;memcpy(&v,p,4);return v;}
static uint32_t rngindex(void){return (get32(image+0x9e1f60)-(uint32_t)(image+0x6a2454))/4;}
#pragma pack(push,1)
typedef struct{uint32_t site;int32_t bound,result;uint32_t before,after;}Draw;
typedef struct{uint32_t in[12],out[5];Draw draws[3];unsigned char message[222],tables[880];}Row;
#pragma pack(pop)
static Draw draws[3];static uint32_t draw_count;
static int __cdecl observe(int bound){if(draw_count>=3)die("trace overflow");Draw*d=draws+draw_count++;d->site=(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5;d->bound=bound;d->before=rngindex();d->result=((int(__cdecl*)(int))(image+0x50cfc0))(bound);d->after=rngindex();return d->result;}
int main(int argc,char**argv){
 if(argc!=3||sizeof(Row)!=1230)die("usage/layout");image=map_image(argv[1]);entry=image+0x230ee0;
 const uint32_t relocs[][2]={
#include "notify_message_relocations.inc"
 };for(unsigned j=0;j<sizeof(relocs)/sizeof(*relocs);j++){if(get32(image+relocs[j][0]-0x400000)!=relocs[j][1])die("relocation");put32(image+relocs[j][0]-0x400000,(uint32_t)(image+relocs[j][1]-0x400000));}
 rebase_rng(0x9469fa,0x946a23,0xad6c30,3);
 const uint32_t vars[]={0xde1f60,0xde2798,0xde1f5c,0xaa2454,0xad4130,0x970a70};const unsigned counts[]={7,2,3,4,2,1};for(unsigned j=0;j<6;j++)rebase_rng(0x90cfc0,0x90d126,vars[j],counts[j]);
 hook(0x786090,capture);hook(0x7875e0,forbidden);hook(0x944cff,forbidden);hook(0x90d130,forbidden);hook(0x944c9f,forbidden);hook(0x5e8290,forbidden);
 const uint32_t excluded[]={0x4cf5a0,0x547840,0x547c50,0x547a10,0x547810,0x547c10,0x547af0};for(unsigned j=0;j<7;j++)hook(excluded[j],forbidden);
 unsigned char tables[880],names[3][64],before[880],staff_before[110],names_before[192];
 FILE*out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x3152414e,3072,1230};fwrite(header,4,3,out);fwrite(image+0x6a2454,4,51000,out);
 const uint32_t sites[]={0x63101e,0x63146e,0x6314a3};
 for(uint32_t k=0;k<3072;k++){
  Row row={0};const uint32_t values[]={0,1,4,5,29499,29500,29999,30000,31999,17,100,20000};const unsigned char attrs[]={128,255,0,1,4,5,10,11,15,16,127,20,9,12,14,17};
  uint32_t index=k*13%50996,bias=(values[(k/16)%12]+32000-get32(image+0x6a2454+(index+1)*4)%32000)%32000;
  row.in[0]=k;row.in[1]=(uint32_t[]){0,1,128,255}[(k/192)%4];row.in[2]=77+k/768;row.in[3]=k%8;row.in[4]=attrs[k%16];row.in[5]=attrs[(k/16+k)%16];row.in[6]=attrs[(k/192+k)%16];row.in[7]=k%256;row.in[8]=k%3==0?255:(k*17)%256;row.in[9]=(unsigned char[]){0,1,254,255}[k%4];row.in[10]=index;row.in[11]=bias;
  for(unsigned pass=0;pass<2;pass++){
   memset(tables,0x69,880);tables[row.in[3]*31+0x12]=row.in[7];tables[row.in[3]*31+0x13]=row.in[8];tables[248+row.in[3]*79+12]=row.in[9];memcpy(before,tables,880);
   memset(names,0x69,sizeof(names));memset(staff,0x5a,110);put32(staff,row.in[3]);for(unsigned j=0;j<3;j++){put32(staff+4+j*4,(uint32_t)names[j]);put32(names[j]+0x33,100+j);}put32(staff+0x39,0);put32(staff+0x1a,0);staff[0x59]=row.in[4];staff[0x57]=row.in[5];staff[0x5d]=row.in[6];memcpy(staff_before,staff,110);
   memcpy(names_before,names,192);manager[0]=(uint32_t)tables;put32(image+0x6e2d0c,(uint32_t)(tables+248));memset(image+0x6e2c90,0x37,8);image[0x6e2c88]=0x42;
   put32(image+0x9e1f60,(uint32_t)(image+0x6a2454+index*4));put32(image+0x9e2798,(uint32_t)(image+0x6d4130));put32(image+0x9e1f5c,bias);put32(image+0x6d6c30,0x12345678);
   for(unsigned j=0;j<3;j++){if(image[sites[j]-0x400000]!=0xe8)die("RNG call fingerprint");put32(image+sites[j]-0x400000+1,(uint32_t)(pass?(void*)observe:(void*)(image+0x50cfc0))-(uint32_t)(image+sites[j]-0x400000+5));}
   first=row.in[1];kind=row.in[2];route=1;extra=0;expected_club=expected_nation=NULL;expected_nation_id=0;captures=draw_count=0;memset(draws,0,sizeof(draws));memset(message,0xa5,222);
   unsigned short cw0,cw1,sw0,sw1;uint32_t seh0,seh1;__asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw0),"=m"(sw0),"=r"(seh0));execute();__asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw1),"=m"(sw1),"=r"(seh1));
   if(!abi_ok||cw0!=cw1||((sw0^sw1)&0x3800)||seh0!=seh1||memcmp(staff,staff_before,110)||memcmp(names,names_before,192)||captures!=1)die("ABI/source/capture");
   uint32_t state[]={captures,rngindex(),get32(image+0x9e1f5c),get32(image+0x6d6c30)};
   if(!pass){memcpy(row.out,state,16);memcpy(row.message,message,222);memcpy(row.tables,tables,880);}else{if(memcmp(row.out,state,16)||memcmp(row.message,message,222)||memcmp(row.tables,tables,880))die("observer perturbed original");row.out[4]=draw_count;memcpy(row.draws,draws,sizeof(draws));}
   for(unsigned j=0;j<880;j++)if(j!=row.in[3]*31+0x12&&j!=row.in[3]*31+0x13&&j!=248+row.in[3]*79+12&&tables[j]!=before[j])die("table guard");
  }
  if(fwrite(&row,sizeof(row),1,out)!=1)die("write");
 }
 if(fclose(out))die("close");VirtualFree(image,0,MEM_RELEASE);return 0;
}
