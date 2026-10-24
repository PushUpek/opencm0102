/* Original419840 through three RNG/x87 writes. A private JMP at41994E
 * returns via its own419AB9 epilogue; club/date/list continuation is NOT run. */
#define main unused_penalty_main
#include "main.c"
#undef main
static unsigned char*image;
static uint32_t get32(const void*p){uint32_t v;memcpy(&v,p,4);return v;}
static void put32(void*p,uint32_t v){memcpy(p,&v,4);}
static void put16(void*p,uint16_t v){memcpy(p,&v,2);}
static void rebase_rng(uint32_t start,uint32_t end,uint32_t old,unsigned expected){unsigned count=0;for(uint32_t a=start;a+4<=end;a++){if(get32(image+a-0x400000)==old){put32(image+a-0x400000,(uint32_t)(image+old-0x400000));count++;a+=3;}}if(count!=expected)die("RNG relocations");}
__attribute__((used)) static void *entry,*context_arg,*source_arg,*ftol_entry;
__attribute__((used)) static uint32_t saved_sp,abi_ok,conversions,lo[3],hi[3];
__attribute__((used)) static unsigned char extended[3][10];
__attribute__((naked)) static void execute(void){__asm__ volatile(
"pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n pushl $4\n pushl $0\n pushl _source_arg\n movl _context_arg,%ecx\n call *_entry\n movl $0,_abi_ok\n cmpl _saved_sp,%esp\n jne 1f\n cmpl $0x12345678,%ebp\n jne 1f\n cmpl $0x23456789,%ebx\n jne 1f\n cmpl $0x3456789a,%esi\n jne 1f\n cmpl $0x456789ab,%edi\n jne 1f\n movl $1,_abi_ok\n 1: movl _saved_sp,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
__attribute__((naked)) static void ftol_observer(void){__asm__ volatile(
"pushfl\n pushal\n movl _conversions,%eax\n imull $10,%eax,%eax\n fld %st(0)\n fstpt _extended(%eax)\n incl _conversions\n popal\n popfl\n call *_ftol_entry\n pushfl\n pushal\n movl _conversions,%ecx\n decl %ecx\n movl 28(%esp),%eax\n movl %eax,_lo(,%ecx,4)\n movl 20(%esp),%eax\n movl %eax,_hi(,%ecx,4)\n popal\n popfl\n ret");}
#pragma pack(push,1)
typedef struct{uint32_t site;int32_t bound,result;uint32_t before,after;}Draw;
typedef struct{uint32_t in[16];int16_t before[3],after[3];uint32_t flag;Draw draws[3];unsigned char extended[3][10];uint32_t lo[3],hi[3],out[6];}Row;
#pragma pack(pop)
static Draw draws[3];static uint32_t draw_count;
static uint32_t rngindex(void){return (get32(image+0x9e1f60)-(uint32_t)(image+0x6a2454))/4;}
static int __cdecl observe(int bound){if(draw_count>=3||bound!=41)die("prefix RNG domain");Draw*d=draws+draw_count++;d->site=(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5;d->bound=bound;d->before=rngindex();typedef int(__cdecl*Fn)(int);d->result=((Fn)(image+0x50cfc0))(bound);d->after=rngindex();return d->result;}
int main(int argc,char**argv){
 if(argc!=3||sizeof(Row)!=218)die("usage/layout");image=map_image(argv[1]);entry=image+0x19840;ftol_entry=image+0x545640;
 const uint32_t rel[][2]={
#include "parent_event_prefix_relocations.inc"
 };for(unsigned j=0;j<sizeof(rel)/sizeof(*rel);j++){if(get32(image+rel[j][0]-0x400000)!=rel[j][1])die("relocation");put32(image+rel[j][0]-0x400000,(uint32_t)(image+rel[j][1]-0x400000));}
 rebase_rng(0x9469fa,0x946a23,0xad6c30,3);const uint32_t vars[]={0xde1f60,0xde2798,0xde1f5c,0xaa2454,0xad4130,0x970a70};const unsigned counts[]={7,2,3,4,2,1};for(unsigned j=0;j<6;j++)rebase_rng(0x90cfc0,0x90d126,vars[j],counts[j]);
 const unsigned char old[]={0x8b,0x46,0x39,0x85,0xc0};if(memcmp(image+0x1994e,old,5))die("checkpoint fingerprint");image[0x1994e]=0xe9;put32(image+0x1994f,0x419ab9-0x419953);
 FILE*out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x31504550,38400,218};fwrite(header,4,3,out);fwrite(image+0x6a2454,4,51000,out);
 const int16_t values[]={0,1,-1,2,-2,3,-3,99,-99,100,-100,5750,5751,7249,7250,7251,9000,9850,10000,-5750,-7250,-10000,-32768,32767,32766,-32767,16384,-16384,255,-255};
 const uint32_t rngsites[]={0x4198b1,0x4198e6,0x41991b},ftolsites[]={0x4198d8,0x41990d,0x419945};unsigned short modes[]={0x007f,0x027f,0x037f},saved;__asm__ volatile("fnstcw %0":"=m"(saved));
 for(uint32_t k=0;k<38400;k++){
  Row row={0};uint32_t*v=row.in,g=k/768,i=k/3;v[0]=k;v[1]=g;v[2]=k%3;v[3]=i%8;v[4]=16;v[5]=v[6]=1;v[7]=0x28;v[8]=i*37%50997;v[9]=i*131%32768;v[10]=0x12345678;v[11]=g==45||g==46?2:1;v[12]=g==44||g==46;
  row.before[0]=(int16_t)(i*73);row.before[1]=(int16_t)(i*131);row.before[2]=(int16_t)(i*313);
  if(g==0)v[5]=0;if(g==1)v[6]=0;if(g==2)v[4]=v[3];if(g==3)v[4]=v[3]?v[3]-1:0xffffffff;
  if(g==4)v[7]=1;if(g==5)v[7]=255;if(g==6)v[7]=0;if(g==7)v[7]=254;
  if(g>=8&&g<=37)for(unsigned j=0;j<3;j++)row.before[j]=values[g-8];
  if(g>=38&&g<=40)v[8]=50999-(g-38);
  if(g==41)v[9]=0;if(g==42)v[9]=32767;if(g==43){v[10]=0xffffffff;v[8]=50999;}
  if(g==47)v[7]=0x80;if(g==48){v[7]=(i*2)&254;v[3]=(i/8)%8;}
  unsigned char source[110],aux[80],context[32],flags[64],sb[110],ab[80],cb[32],fb[64],baseline_source[110],baseline_aux[80],baseline_flags[64];uint32_t baseline_rng[3];
  for(unsigned pass=0;pass<2;pass++){
   memset(source,0x69,110);memset(aux,0x69,80);memset(context,0x69,32);memset(flags,0x69,64);unsigned char*a=v[12]?source:aux;
   put32(source,v[3]);put32(source+0x24,0);put32(source+0x39,0);put32(source+0x61,v[6]?(uint32_t)a:0);put16(a+0xb,(uint16_t)row.before[0]);put16(a+9,(uint16_t)row.before[1]);put16(a+0xd,(uint16_t)row.before[2]);flags[v[3]]=v[7];put32(context+0xc,(uint32_t)flags);
   memcpy(sb,source,110);memcpy(ab,aux,80);memcpy(cb,context,32);memcpy(fb,flags,64);
   put32(image+0x6e2364,v[4]);put32(image+0x9e1f60,(uint32_t)(image+0x6a2454+v[8]*4));put32(image+0x9e2798,(uint32_t)(image+0x6d4130));put32(image+0x9e1f5c,v[9]);put32(image+0x6d6c30,v[10]);
   for(unsigned j=0;j<3;j++){put32(image+rngsites[j]-0x400000+1,(uint32_t)(pass?(void*)observe:(void*)(image+0x50cfc0))-(uint32_t)(image+rngsites[j]-0x400000+5));put32(image+ftolsites[j]-0x400000+1,(uint32_t)(pass?(void*)ftol_observer:ftol_entry)-(uint32_t)(image+ftolsites[j]-0x400000+5));}
   draw_count=conversions=0;memset(draws,0,sizeof(draws));memset(extended,0,sizeof(extended));memset(lo,0,sizeof(lo));memset(hi,0,sizeof(hi));source_arg=v[5]?(void*)source:NULL;context_arg=context;
   unsigned short cw=modes[v[2]],cw1,sw0,sw1;uint32_t seh0,seh1;__asm__ volatile("fldcw %0"::"m"(cw));
   __asm__ volatile("fnstsw %0;movl %%fs:0,%1":"=m"(sw0),"=r"(seh0));
   for(unsigned repeat=0;repeat<v[11];repeat++){execute();if(!abi_ok)die("ABI");}
   __asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw1),"=m"(sw1),"=r"(seh1));if(cw!=cw1||((sw0^sw1)&0x3800)||seh0!=seh1)die("CW/TOP/SEH");
   for(unsigned j=0;j<3;j++){unsigned off=(unsigned[]){0xb,9,0xd}[j];if(v[12])memcpy(sb+off,source+off,2);else memcpy(ab+off,aux+off,2);}
   fb[v[3]]=flags[v[3]];if(memcmp(source,sb,110)||memcmp(aux,ab,80)||memcmp(context,cb,32)||memcmp(flags,fb,64))die("buffer guards");
   uint32_t state[]={rngindex(),get32(image+0x9e1f5c),get32(image+0x6d6c30)};
   if(!pass){memcpy(baseline_source,source,110);memcpy(baseline_aux,aux,80);memcpy(baseline_flags,flags,64);memcpy(baseline_rng,state,12);}else{
    if(memcmp(source,baseline_source,110)||memcmp(aux,baseline_aux,80)||memcmp(flags,baseline_flags,64)||memcmp(state,baseline_rng,12))die("observer changed state");
    row.flag=flags[v[3]];for(unsigned j=0;j<3;j++)memcpy(row.after+j,a+(unsigned[]){0xb,9,0xd}[j],2);memcpy(row.draws,draws,sizeof(draws));memcpy(row.extended,extended,sizeof(extended));memcpy(row.lo,lo,sizeof(lo));memcpy(row.hi,hi,sizeof(hi));row.out[0]=draw_count;row.out[1]=conversions;memcpy(row.out+2,state,12);row.out[5]=v[11];
   }
  }
  if(fwrite(&row,sizeof(row),1,out)!=1)die("write");
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(out))die("close");VirtualFree(image,0,MEM_RELEASE);return 0;
}
