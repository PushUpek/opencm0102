/* Whole original 006E86D0 + real 005407E0/005408C0/00544410.
 * Controlled raw records; international eligibility beyond equal nationality
 * is outside this corpus. No helper result is supplied as an input. */
#define main scaling_main
#include "main.c"
#undef main
static unsigned char *rating_image;
static void *rating_va(uint32_t a){return rating_image+a-0x400000;}
static void rating_put(void *p,uint32_t value){memcpy(p,&value,4);}
static uint32_t rating_get(void *p){uint32_t v;memcpy(&v,p,4);return v;}
__attribute__((used))static void *rating_manager_entry,*rating_relation_entry;
__attribute__((used))static uint32_t rating_manager_calls,rating_relation_calls;
__attribute__((naked))static void rating_manager_observe(void){__asm__ volatile("pushfl\n incl _rating_manager_calls\n popfl\n jmp *_rating_manager_entry");}
__attribute__((naked))static void rating_relation_observe(void){__asm__ volatile("pushfl\n incl _rating_relation_calls\n popfl\n jmp *_rating_relation_entry");}
static LONG WINAPI rating_fault(EXCEPTION_POINTERS *e){fprintf(stderr,"rating fault va=%08lx\n",e->ContextRecord->Eip-(DWORD)rating_image+0x400000);ExitProcess(2);return EXCEPTION_CONTINUE_SEARCH;}
static void rating_reloc(uint32_t operand,uint32_t target){unsigned char *p=rating_va(operand);if(rating_get(p)!=target)die("rating operand fingerprint");rating_put(p,(uint32_t)rating_va(target));}
static void rating_call(uint32_t site,void *target,uint32_t expected){unsigned char *p=rating_va(site);if(p[0]!=0xe8 || rating_get(p+1)!=(uint32_t)rating_va(expected)-(uint32_t)(p+5))die("rating call fingerprint");rating_put(p+1,(uint32_t)target-(uint32_t)(p+5));}
int main(int argc,char **argv){
 if(argc!=3)die("rating usage");rating_image=map_image(argv[1]);AddVectoredExceptionHandler(1,rating_fault);
 rating_reloc(0x6e86d3,0xdd7120);rating_reloc(0x6e87e5,0x967898);rating_reloc(0x6e8803,0x96afb0);rating_reloc(0x6e8848,0x968968);
 const uint32_t constants[]={0x544431,0x544437,0x544441,0x54444b,0x544451,0x544457,0x544466,0x544473,0x544482,0x54448c};
 for(unsigned j=0;j<10;j++){unsigned char *p=rating_va(constants[j]+2);uint32_t target=rating_get(p);if(target<0x967000||target>0x96e000)die("manager constant");rating_reloc(constants[j]+2,target);}
 rating_manager_entry=rating_va(0x544410);rating_relation_entry=rating_va(0x5407e0);
 const uint32_t sites[]={0x6e8791,0x6e8815,0x6e882f};for(unsigned j=0;j<3;j++)rating_call(sites[j],rating_manager_observe,0x544410);rating_call(0x6e8724,rating_relation_observe,0x5407e0);
 FlushInstructionCache(GetCurrentProcess(),rating_image,0x9e7000);
 unsigned char arena[1536],initial[1536];unsigned char *source=arena,*coach=arena+128,*owner=arena+256,*info=arena+384,*manager=arena+512,*club0=arena+640,*club1=arena+896;
 const unsigned short modes[]={0x7f,0x27f,0x37f};const int ratings[]={-32768,-1,0,49,50,2499,10000,32767};
 const int words[]={-32768,-100,0,1,49,50,5000,9999,10000,32767};const int bytes[]={-128,-1,0,1,10,20,21,23,26,127};const uint32_t seeds[]={0,1,9,10,100,101,199,200,12345,0x7fffffff,0x80000000};
 FILE *f=fopen(argv[2],"wb");if(!f)die("rating output");uint32_t header[]={0x31544152,63360,128};fwrite(header,4,3,f);
 for(unsigned k=0;k<63360;k++){
  unsigned v=k;uint32_t row[32]={0};unsigned pc=v%3;v/=3;unsigned domain=v%6;v/=6;unsigned mode=v%4;v/=4;unsigned supplied=v%8;v/=8;unsigned profile=v%10;v/=10;unsigned seed=v%11;
  row[0]=k;row[1]=(unsigned[]){24,53,64}[pc];row[2]=seeds[seed];row[3]=1234+profile;row[4]=42000+profile;
  row[5]=domain!=0&&domain!=4;row[6]=domain==4;row[7]=profile%3!=0;row[8]=domain;row[9]=(unsigned[]){0,1,2,255}[mode];row[10]=(uint32_t)(int32_t)(int16_t)ratings[supplied];
  for(unsigned j=11;j<=15;j++)row[j]=(uint32_t)(int32_t)(int16_t)words[(profile+j-11)%10];row[16]=(uint32_t)(int32_t)(int8_t)bytes[profile];row[17]=profile%2?20:0;row[18]=(uint32_t)(int32_t)(int16_t)words[(profile+3)%10];row[19]=(uint32_t)(int32_t)(int8_t)bytes[(profile+2)%10];row[20]=(uint32_t)(int32_t)(int8_t)bytes[(profile+7)%10];
  row[21]=domain==5?0:1;row[22]=(domain==2||domain==3||domain==5)?2:1;row[23]=1;row[24]=domain==3?2:1;row[25]=row[26]=3;
  memset(arena,0,sizeof(arena));rating_put(source,row[3]);rating_put(coach,row[4]);rating_put(owner,row[4]);
  rating_put(source+0x39,row[21]?(uint32_t)club0:0);rating_put(coach+0x39,row[22]==1?(uint32_t)club0:(uint32_t)club1);rating_put(owner+0x39,(uint32_t)club0);rating_put(club0+0x53,row[23]);rating_put(club1+0x53,row[24]);rating_put(source+0x1a,row[25]);rating_put(coach+0x1a,row[26]);rating_put(owner+0x1a,row[26]);
  rating_put(source+0x61,(uint32_t)info);source[0x18]=(uint8_t)row[16];info[0xf]=(uint8_t)row[17];
  for(unsigned j=0;j<5;j++){int16_t value=row[11+j];memcpy(info+5+j*2,&value,2);}int16_t manager_word=row[18];memcpy(manager+4,&manager_word,2);manager[0x17]=(uint8_t)row[19];manager[0x18]=(uint8_t)row[20];
  if(row[7])rating_put(coach+0x69,(uint32_t)manager);if(row[6])rating_put(club0+0xcf,(uint32_t)owner);rating_put(rating_va(0xdd7120),row[2]);memcpy(initial,arena,sizeof(arena));
  int16_t value=0;uint32_t counts[2]={0};
  for(unsigned pass=0;pass<2;pass++){
   for(unsigned j=0;j<3;j++)rating_put((unsigned char*)rating_va(sites[j])+1,(uint32_t)(pass?(void*)rating_manager_observe:rating_manager_entry)-(uint32_t)rating_va(sites[j]+5));
   rating_put((unsigned char*)rating_va(0x6e8724)+1,(uint32_t)(pass?(void*)rating_relation_observe:rating_relation_entry)-(uint32_t)rating_va(0x6e8729));
   FlushInstructionCache(GetCurrentProcess(),rating_image,0x9e7000);
   unsigned short before,cw,sw0,sw1;__asm__ volatile("fnstcw %0":"=m"(before));__asm__ volatile("fnclex\n fldcw %1\n fnstsw %0":"=m"(sw0):"m"(modes[pc]));rating_manager_calls=rating_relation_calls=0;
   int16_t actual=((int(__attribute__((cdecl))*)(void*,void*,void*,int,int))rating_va(0x6e86d0))(row[5]?coach:NULL,source,club0,row[9],(int16_t)row[10]);
   __asm__ volatile("fnstcw %0\n fnstsw %1":"=m"(cw),"=m"(sw1));__asm__ volatile("fldcw %0"::"m"(before));
   if(cw!=modes[pc]||((sw0^sw1)&0x3800)||memcmp(arena,initial,sizeof(arena))||rating_get(rating_va(0xdd7120))!=row[2])die("rating invariant");
   if(pass&&actual!=value)die("rating observer changed result");value=actual;counts[0]=rating_manager_calls;counts[1]=rating_relation_calls;
  }
  row[27]=(uint32_t)(int32_t)value;row[28]=counts[0];row[29]=counts[1];row[30]=row[31]=1;if(fwrite(row,4,32,f)!=32)die("rating write");
 }
 if(fclose(f))die("rating close");fprintf(stderr,"rating cases=63360 observer_identical=true raw_graph=true invariants=true\n");return 0;
}
