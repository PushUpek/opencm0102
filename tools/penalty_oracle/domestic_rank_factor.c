/* Actual006DF9FC..006DFB74 plus original CRT power in a private PE. */
#define DOMESTIC_LOOKUP_NO_MAIN
#include "domestic_lookup.c"
__attribute__((used))static void *entry,*team_pointer;
__attribute__((used))static uint64_t stored;
__attribute__((used))static uint32_t form_bits,rank_byte,other_rank;
__attribute__((used))static unsigned char answer[10];
__attribute__((naked))static void execute(void){__asm__ volatile(
 "pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n subl $128,%esp\n"
 "movl _stored,%eax\n movl %eax,0x3c(%esp)\n movl _stored+4,%eax\n movl %eax,0x40(%esp)\n"
 "movl _form_bits,%eax\n movl %eax,0x14(%esp)\n movl _rank_byte,%eax\n movl %eax,0x18(%esp)\n"
 "movl _team_pointer,%esi\n movl _other_rank,%ebx\n call *_entry\n fstpt _answer\n"
 "addl $128,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
#pragma pack(push,1)
typedef struct{int32_t count,competition,reputation,difference,status;uint32_t form;uint64_t stored;unsigned char answer[10];}Row;
#pragma pack(pop)
int main(int argc,char**argv){
 if(argc!=3||sizeof(Row)!=42)die("rank usage");unsigned char*image=map_image(argv[1]);
 if(image[0x2df9fc]!=0x8b||image[0x2dfb74]!=0x0f)die("rank fingerprint");
 const uint32_t relocs[][2]={
#include "domestic_factor_relocations.inc"
 };for(unsigned j=0;j<sizeof(relocs)/sizeof(*relocs);j++)relocate(image,relocs[j][0],relocs[j][1]);
 image[0x2dfb74]=0xc3;entry=image+0x2df9fc;
 unsigned char team[128]={0},fixture[80]={0},club[130]={0},competition[110]={0},match[512]={0},league[64]={0};
 uint32_t table[1]={(uint32_t)league};put(image,0x6dadfc,(uint32_t)table);
 put(team,0x12,(uint32_t)match);put(team,0x2f,(uint32_t)club);put(team,0x37,(uint32_t)fixture);put(fixture,0x14,(uint32_t)competition);team_pointer=team;
 FILE*f=fopen(argv[2],"wb");uint32_t header[]={0x31465244,8192,42};if(!f||fwrite(header,4,3,f)!=3)die("rank header");
 unsigned short saved,cw=0x27f;__asm__ volatile("fnstcw %0":"=m"(saved));
 for(unsigned j=0;j<8192;j++){
  Row row={0};row.count=j%129;row.competition=j%31;row.reputation=3000+j*113%17000;rank_byte=j%5;
  row.difference=1+j*7%(255-rank_byte);other_rank=rank_byte+row.difference;row.status=(int)(j%5)-2;
  float form=(float)((int)(j%201)-100);double initial=0.1+(double)(j%100)/10;
  memcpy(&form_bits,&form,4);row.form=form_bits;memcpy(&stored,&initial,8);row.stored=stored;
  int16_t v=(int16_t)row.count;memcpy(league+0x3e,&v,2);v=(int16_t)row.competition;memcpy(competition+0x69,&v,2);v=(int16_t)row.reputation;memcpy(club+0x80,&v,2);match[0x1ad]=(unsigned char)row.status;
  unsigned short before,after,got;__asm__ volatile("fnclex;fldcw %1;fnstsw %0":"=m"(before):"m"(cw));execute();__asm__ volatile("fnstsw %0;fnstcw %1":"=m"(after),"=m"(got));if(got!=cw||((before^after)&0x3800))die("rank CW/TOP");
  memcpy(row.answer,answer,10);if(fwrite(&row,sizeof(row),1,f)!=1)die("rank row");
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(f))die("rank close");return 0;
}
