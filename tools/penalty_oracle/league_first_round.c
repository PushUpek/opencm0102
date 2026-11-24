#define main unused_main
#include "late_player_publication.c"
#undef main
static void*allocate(unsigned n){return malloc(n);}
static void release(void*p){free(p);}
static void sort_rows(void*p,unsigned n,unsigned size,int(*cmp)(const void*,const void*)){qsort(p,n,size,cmp);}
static LONG CALLBACK fault(EXCEPTION_POINTERS*p){fprintf(stderr,"league first round fault code%lx native%lx\n",p->ExceptionRecord->ExceptionCode,(unsigned long)((uint32_t)p->ExceptionRecord->ExceptionAddress-(uint32_t)image+0x400000));fprintf(stderr,"EIP%lx EAX%lx EBX%lx ECX%lx EDX%lx ESP%lx stack%lx %lx %lx %lx\n",p->ContextRecord->Eip,p->ContextRecord->Eax,p->ContextRecord->Ebx,p->ContextRecord->Ecx,p->ContextRecord->Edx,p->ContextRecord->Esp,((unsigned long*)p->ContextRecord->Esp)[0],((unsigned long*)p->ContextRecord->Esp)[1],((unsigned long*)p->ContextRecord->Esp)[2],((unsigned long*)p->ContextRecord->Esp)[3]);ExitProcess(9);return 0;}
int main(int argc,char**argv){
 if(argc!=3)die("first round usage");AddVectoredExceptionHandler(1,fault);map_image(argv[1]);
 const Patch relocs[]={
#include "league-first-round-relocations.inc"
 };for(unsigned j=0;j<sizeof(relocs)/sizeof(*relocs);j++){if(get32(at(relocs[j].site))!=relocs[j].value)die("first round operand");put32(at(relocs[j].site),(uint32_t)at(relocs[j].value));}
 struct{uint32_t address;unsigned char bytes[5];}hooks[]={
#include "league-first-round-hooks.inc"
 };void*functions[]={allocate,release,sort_rows};for(unsigned j=0;j<3;j++){unsigned char*p=at(hooks[j].address);if(memcmp(p,hooks[j].bytes,5))die("first round runtime fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)functions[j]-(uint32_t)(p+5));}
 unsigned char comp[8*107]={0},club[20][107]={0},league[218],members[20][59],fixture[80],history[20][100];uint32_t table[8]={0};
 put32(at(0xae23d0),(uint32_t)comp);put32(at(0xadadfc),(uint32_t)table);put32(at(0x9cf6b0),100);put32(at(0x9cf5d8),101);put32(at(0x9cf548),102);put32(comp+7*107,7);put32(comp+7*107+0x5d,1);table[7]=(uint32_t)league;
 if(get32(at(0x969d1c+0x90))!=0x68aad0)die("first round points virtual fingerprint");put32(at(0x969d1c+0x90),(uint32_t)at(0x68aad0));
 FILE*f=fopen(argv[2],"wb");uint32_t header[]={0x3152464c,8192,64};if(!f||fwrite(header,4,3,f)!=3)die("first round header");
 unsigned short saved;__asm__ volatile("fnstcw %0":"=m"(saved));
 for(unsigned j=0;j<8192;j++){
  unsigned n=3+j%18,rounds=2+j%60;uint32_t row[16]={n,rounds,j%16,j/16%16,j%2,j%3,0,0,0,0,0,0,0,0,0,0};
  memset(league,0,sizeof(league));memset(members,0,sizeof(members));memset(fixture,0,sizeof(fixture));memset(history,0xaa,sizeof(history));
  put32(league,(uint32_t)at(0x969d1c));put32(league+4,(uint32_t)(comp+7*107));put32(league+0xb1,(uint32_t)members);w16(league+0x3e,n);w16(league+0xa7,rounds);w16(league+0xa9,38);league[0x43]=2;league[0x44]=255;league[0x30]=255;league[0xc2]=3;league[0xc3]=1;league[0xc5]=3;league[0xd9]=3;
  for(unsigned k=0;k<n;k++){put32(club[k],k);put32(club[k]+0x57,(uint32_t)(comp+7*107));put32(members[k],(uint32_t)club[k]);members[k][4]=k;members[k][0x37]=255;if(row[4])put32(members[k]+9,(uint32_t)history[k]);}
  put32(fixture+0x1c,(uint32_t)club[0]);put32(fixture+0x20,(uint32_t)club[1]);fixture[0x42]=255;fixture[0x43]=row[2];fixture[0x44]=row[3];fixture[0x47]=255;
  unsigned short mode=(unsigned short[]){0x7f,0x27f,0x37f}[j%3],before,after,top0,top1;__asm__ volatile("fnclex;fldcw %2;fnstsw %1;fnstcw %0":"=m"(before),"=m"(top0):"m"(mode));unsigned char members_before[20][59];memcpy(members_before,members,sizeof(members));
  typedef int(__attribute__((thiscall))*Fn)(void*,void*,void*);row[6]=((Fn)at(0x6854a0))(league,club[row[5]],fixture);
  __asm__ volatile("fnstcw %0;fnstsw %1":"=m"(after),"=m"(top1));if(before!=mode||after!=mode||((top0^top1)&0x3800)||memcmp(members_before,members,sizeof(members)))die("first round CW/TOP/member footprint");row[7]=j%3;row[8]=mode;
  if(row[6])die("first round unexpectedly clinched");
  if(fwrite(row,4,16,f)!=16)die("first round row");
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(f))die("first round close");return 0;
}
