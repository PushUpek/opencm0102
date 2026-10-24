/* Actual 006D6F70 RET28 for six direct messages, with original weighted RNG. */
#define ACTION_DIRECTION_PREFIX_NO_MAIN
#include "action_direction_prefix.c"
typedef struct {uint32_t v[34];unsigned char before[0x2d6c],after[0x2d6c];Draw draws[3];} QueueRow;
static Draw qlogs[3];static unsigned qcount,qdepth;
static int __cdecl queue_rng(int bound){if(qcount>=3)die("queue RNG capacity");Draw*d=qlogs+qcount++;d->site=(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5;d->bound=bound;d->padding=qdepth++;state(d->before);d->result=((int(__cdecl*)(int))va(0x90cfc0))(bound);state(d->after);qdepth--;return d->result;}
static void queue_hook(uint32_t site,int pass){if(*(unsigned char*)va(site)!=0xe8)die("queue rng fingerprint");put32(va(site+1),(uint32_t)(pass?(void*)queue_rng:va(0x90cfc0))-(uint32_t)va(site+5));}
int main(int argc,char**argv){
 if(argc!=3||sizeof(QueueRow)!=23512)die("queue usage/layout");image=map_image(argv[1]);entry=va(0x6d6f70);
 const uint32_t relocs[][2]={
#include "choice_relocations.inc"
 };for(unsigned j=0;j<sizeof(relocs)/sizeof(*relocs);j++){if(get32(va(relocs[j][0]))!=relocs[j][1])die("relocation");put32(va(relocs[j][0]),(uint32_t)va(relocs[j][1]));}
 const uint32_t def_sites[]={0x6d7092,0x6d71ab,0x6d71b4,0x6d71c1,0x6d71d9,0x6d72d2,0x6d72dc,0x6d7480,0x6d74e9,0x6d7507,0x6d75cb,0x6d75e1};
 for(unsigned j=0;j<sizeof(def_sites)/sizeof(*def_sites);j++){uint32_t at=def_sites[j],target=get32(va(at));if(target<0xb68788||target>0xb6879a)die("queue definition relocation");put32(va(at),(uint32_t)va(target));}
 unsigned char*match=calloc(1,0x10000),*match_copy=calloc(1,0x10000),*queue=malloc(0x2d6c),variants[8*272]={0};if(!match||!queue||!match_copy)die("queue allocation");match_pointer=queue;
 QueueRow row;unsigned char baseline[0x2d6c];uint32_t baseline_rng[3];unsigned short saved,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(saved));
 FILE*f=fopen(argv[2],"wb");if(!f)die("queue output");uint32_t header[]={0x31514d43,6144,sizeof(row)};fwrite(header,4,3,f);
 for(unsigned k=0;k<6144;k++){
  memset(&row,0,sizeof(row));unsigned v=k/3;uint32_t*x=row.v;x[0]=k;x[1]=(unsigned[]){24,53,64}[k%3];x[2]=(unsigned[]){0x2168,0x211d,0x2133,0x216d,0x1f40,0x21de}[v%6];x[3]=v*31;x[4]=v/6%2;x[5]=v*17;x[6]=(unsigned[]){0xffffffff,0,1}[v/12%3];x[7]=v*0x123457;x[8]=(uint32_t)(int32_t)(int16_t[]){0,1,495,990,1155,1320,-1,77}[v/5%8];x[9]=(uint32_t)(int32_t)(int16_t)(v*73);x[10]=v%2;x[11]=v/3%5;x[12]=v/7%13;x[13]=v/11%2;x[14]=v/13%2;x[15]=v/17%9;x[16]=0;
  for(unsigned j=0;j<8;j++){x[17+j]=(unsigned[]){0,1,3,20}[((v/19)+j)%4];if(j<x[15])x[16]+=x[17+j];}
  x[25]=0x12345678+v*0x81345;x[26]=(unsigned[]){0,50999,50998,v*17%51000}[v%4];x[27]=v*11%32768;
  memset(row.before,0xa5,sizeof(row.before));row.before[0]=v/23%4;row.before[1]=(unsigned char[]){255,0,1}[v/29%3];row.before[2]=v/31%2;row.before[3]=0;row.before[4]=v/37%2;row.before[5]=v/41%2;
  put16(row.before+6,(unsigned[]){0,1,697,699,700}[v/43%5]);put16(row.before+8,v%12);put16(row.before+10,v/47%12);put16(row.before+12,v/53%12);put16(row.before+14,v/59%12);put32(row.before+0x2d68,v/61%2?x[8]:0x12345678);
  for(unsigned j=0;j<12;j++)put16(row.before+0x30+j*14,(v+j)%4?0x1f40+(v+j)%677:0);
  if(v%101==0)x[4]=255;if(v%103==0)x[6]=2;if(v%107==0)x[2]=0x1f3f;
  unsigned char*def=va(0xb68788+18*(x[2]>=0x1f40?x[2]-0x1f40:0));
  for(unsigned pass=0;pass<2;pass++){
   for(unsigned j=0;j<677;j++){memset(va(0xb68788+j*18),0,18);*(unsigned char*)va(0xb68788+j*18)=j%5;}
   def[0]=x[11];def[2]=x[13];def[4]=x[12];def[7]=x[14];put32(def+8,(uint32_t)variants);put16(def+12,x[15]);put32(def+14,x[16]);for(unsigned j=0;j<8;j++)put16(variants+j*272,x[17+j]);
   memcpy(queue,row.before,0x2d6c);memset(match,0x5a,0x10000);match[0]=x[10];match[0x8eb3]=2;put32(match+0x4792,0);put16(match+0x8ed0,x[9]);put16(match+0x8ed4,x[8]);memcpy(match_copy,match,0x10000);
   arguments[0]=x[2];arguments[1]=(uint32_t)match;arguments[2]=x[3];arguments[3]=x[4];arguments[4]=x[5];arguments[5]=x[6];arguments[6]=x[7];reset(x+25);qcount=qdepth=0;memset(qlogs,0,sizeof(qlogs));queue_hook(0x6d71b9,pass);queue_hook(0x90d06e,pass);
   unsigned short cw,sw0,sw1;__asm__ volatile("fnclex; fldcw %1; fnstsw %0":"=m"(sw0):"m"(modes[k%3]));execute();__asm__ volatile("fnstcw %0; fnstsw %1":"=m"(cw),"=m"(sw1));if(!abi_ok||cw!=modes[k%3]||((sw0^sw1)&0x3800))die("queue ABI/CW/TOP");state(x+28);x[31]=qcount;
   x[33]=(int8_t)x[4]>=0&&(int8_t)x[4]<=1&&(int8_t)x[6]>=-1&&(int8_t)x[6]<=1&&(int16_t)x[2]>=0x1f40;
   x[32]=x[33]?4*(x[2]+1000*(int8_t)x[4])-0x7ae2:0;
   if(x[33]){if(get32(match+x[32])!=1)die("queue mark");put32(match+x[32],get32(match_copy+x[32]));}
   if(memcmp(match,match_copy,0x10000))die("queue match footprint");
   if(!pass){memcpy(baseline,queue,0x2d6c);memcpy(baseline_rng,x+28,12);}else if(memcmp(baseline,queue,0x2d6c)||memcmp(baseline_rng,x+28,12))die("queue observer difference");
  }
  memcpy(row.after,queue,0x2d6c);memcpy(row.draws,qlogs,sizeof(qlogs));if(fwrite(&row,sizeof(row),1,f)!=1)die("queue write");
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(f))die("queue close");return 0;
}
