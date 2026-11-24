/* Actual004B0700 and non-qualifying006854A0. Late standings calls are skipped,
 * marked unknown, and are not described as native return-value coverage. */
#define main baseline_publication_main
#include "late_player_publication.c"
#undef main
static void relocate(uint32_t site,uint32_t expected){
 if(get32(at(site))!=expected)die("league gate fingerprint");
 put32(at(site),REBASE+expected-IMAGE_BASE);
}
int main(int argc,char**argv){
 if(argc!=3)die("usage original output");map_image(argv[1]);
 const uint32_t sites[]={0x4b0706,0x4b0710,0x4b0718,0x4b0720,0x4b073e};
 const uint32_t globals[]={0x9cf6b0,0x9cf5d8,0x9cf548,0xae23d0,0xadadfc};
 for(unsigned k=0;k<5;k++)relocate(sites[k],globals[k]);
 unsigned char*mem=VirtualAlloc(NULL,0x10000,MEM_COMMIT|MEM_RESERVE,PAGE_READWRITE);if(!mem)die("records");
 unsigned char*fixture=mem,*competitions=mem+0x2000,*competition=competitions+7*107,*table=mem+0x4000,*league=mem+0x5000,*members=mem+0x6000,*first=mem+0x7000,*target=mem+0x8000;
 put32(at(0xae23d0),(uint32_t)(uintptr_t)competitions);put32(at(0xadadfc),(uint32_t)(uintptr_t)table);
 FILE*out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x31474c46,196608,64};fwrite(header,4,3,out);
 unsigned short saved;__asm__ volatile("fnstcw %0":"=m"(saved));unsigned called=0,unknown=0;
 for(unsigned pc=0;pc<3;pc++)for(unsigned j=0;j<65536;j++){
  unsigned short cw=(unsigned short)(0x7f+(pc==0?0:pc==1?0x200:0x300));__asm__ volatile("fnclex;fldcw %0"::"m"(cw));
  uint32_t row[16]={pc,j%4,(j>>2)&1,(j>>3)&1,(j>>4)%3,(j>>6)%3,(j>>8)&1,(j>>9)&3,(j>>11)&1?255:0,(j>>12)&1,0,(j*17)%3,0,0,0,0};
  const unsigned rounds[]={0,23,24,38};const int statuses[]={5,2,3,-2,-4,-5,0};row[10]=rounds[(j>>13)&3];row[12]=(uint32_t)statuses[(j*19)%7];
  for(unsigned k=0;k<3;k++)put32(at(globals[k]),row[1]==k+1?7:100+k);
  memset(league,0,218);memset(members,0,118);memset(first,0,107);memset(target,0,107);memset(fixture,0,80);
  put32(competition+0x5d,row[2]);put32(competition,7);put32(table+7*4,row[3]?(uint32_t)(uintptr_t)league:0);
  put32(league+4,(uint32_t)(uintptr_t)competition);w16(league+0x3e,(uint16_t)row[5]);league[0x43]=(unsigned char)row[4];put32(league+0xb1,row[6]?(uint32_t)(uintptr_t)members:0);league[0xd9]=(unsigned char)row[9];w16(league+0xa9,(uint16_t)row[10]);fixture[0x42]=(unsigned char)row[8];
  put32(first+0x57,row[7]&1?(uint32_t)(uintptr_t)competition:0);put32(first+0x60,row[7]&2?(uint32_t)(uintptr_t)competition:0);memcpy(target,first,107);
  put32(members,row[11]==1?(uint32_t)(uintptr_t)target:(uint32_t)(uintptr_t)first);put32(members+59,row[11]==2?(uint32_t)(uintptr_t)target:(uint32_t)(uintptr_t)(first+128));members[0x37]=members[59+0x37]=(unsigned char)row[12];
  unsigned short before,after,top0,top1;__asm__ volatile("fnstcw %0;fnstsw %1":"=m"(before),"=m"(top0));
  typedef int(*Classify)(int);row[13]=(uint32_t)((Classify)at(0x4b0700))(7);row[14]=0;
  if(row[13]){
   int safe=row[3]&&(row[8]!=255||!row[9]||row[10]<24||row[5]==0|| (row[6]&&(!(row[11]>=1&&row[11]<=row[5])||(int32_t)row[12]!=0)));
   if(safe){typedef int(__attribute__((thiscall))*Qualify)(void*,void*,void*);row[14]=(uint32_t)((Qualify)at(0x6854a0))(league,target,fixture);called++;}
   else{row[14]=0xffffffffu;unknown++;}
  }
  __asm__ volatile("fnstcw %0;fnstsw %1":"=m"(after),"=m"(top1));if(before!=cw||after!=cw||((top0^top1)&0x3800))die("CW/TOP");row[15]=1;
  if(fwrite(row,4,16,out)!=16)die("row");
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(out))die("close");fprintf(stderr,"cases196608 classification; native_qualifier_calls=%u unknown_late_or_missing=%u CW/TOP PASS\n",called,unknown);return 0;
}
