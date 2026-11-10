/* Actual0062C590,0062C400,0062C680,0054CC30 and CRT; bounded refresh domain. */
#define main unused_penalty_main
#include "main.c"
#undef main
static unsigned char*image;
static void*va(uint32_t a){return image+a-0x400000;}
static uint32_t get32(const void*p){uint32_t v;memcpy(&v,p,4);return v;}
static void put32(void*p,uint32_t v){memcpy(p,&v,4);}
static void put16(void*p,uint16_t v){memcpy(p,&v,2);}
static void __cdecl unexpected_rng(void){die("unexpected RNG");}
#pragma pack(push,1)
typedef struct {uint32_t pc,id,count,present,info_present,percent,index_limit,club24,club39,info34;unsigned char before[31],current[8],scratch[8],injury[48],after[31],scratch_after[8];int32_t value;} Row;
#pragma pack(pop)
int main(int argc,char**argv){
 if(argc!=3||sizeof(Row)!=178)die("recovery condition arguments/row");image=map_image(argv[1]);
 const uint32_t relocs[][2]={
#include "recovery_relocations.inc"
 };for(unsigned j=0;j<sizeof(relocs)/sizeof(*relocs);j++){if(get32(va(relocs[j][0]))!=relocs[j][1])die("recovery relocation");put32(va(relocs[j][0]),(uint32_t)va(relocs[j][1]));}
 unsigned rewritten=0;for(unsigned at=0x62c400;at+4<=0x62c654;at++){uint32_t v=get32(va(at));if(v==0xae2364||v==0xae2c90||v==0x96bac8||v==0x968968){put32(va(at),(uint32_t)va(v));at+=3;rewritten++;}}
 if(rewritten!=7)die("condition relocation count");
 *(unsigned char*)va(0x90cfc0)=0xe9;put32(va(0x90cfc1),(uint32_t)unexpected_rng-(uint32_t)va(0x90cfc5));
 typedef int16_t (__attribute__((thiscall))*Condition)(void*,void*,int);
 FILE*f=fopen(argv[2],"wb");uint32_t header[]={0x314e4352,196608,178};if(!f||fwrite(header,4,3,f)!=3)die("condition header");
 unsigned short saved;__asm__ volatile("fnstcw %0":"=m"(saved));
 const int16_t words[]={-32768,-1,0,99,100,1000,3999,7000,8999,9000,9001,10000,12500,20000,32767,9850};
 for(unsigned pc=0;pc<3;pc++)for(unsigned j=0;j<65536;j++){
  Row row;memset(&row,0,sizeof(row));row.pc=pc;row.id=j%13==0?8:2;row.count=8;row.present=j%17!=0;row.info_present=j%11!=0;row.percent=j&1;row.index_limit=0;row.info34=j%256;
  int cold=j%5==0;row.club24=!cold&&(j&2)!=0;row.club39=!cold&&(j&4)!=0;
  put16(row.current,(uint16_t)(j%366));put16(row.current+2,(uint16_t)(2000+j/32768));put32(row.current+4,0x12345678);
  memcpy(row.before,row.current,8);if(cold)put16(row.before+2,(uint16_t)(2000+j/32768-1));
  put16(row.before+8,(uint16_t)words[j%16]);put16(row.before+10,(uint16_t)words[j/16%16]);put16(row.before+12,(uint16_t)words[j/256%16]);
  put32(row.before+14,cold||j%3==0?0xffffffffu:0);row.before[30]=(unsigned char)(j*73);
  memcpy(row.injury+0x20,row.current,8);put16(row.injury+0x20,(uint16_t)((j*17)%366));put16(row.injury+0x28,(uint16_t)(j%400));put16(row.injury+0x2a,(uint16_t)(j/7%200));
  put32(row.scratch,0x24681357);put32(row.scratch+4,0x55aa7711);
  unsigned char staff[110]={0},info[70]={0},table[8*31],table_before[8*31],injury[48];uint32_t manager[3];memset(table,0xa5,sizeof(table));memcpy(table+2*31,row.before,31);memcpy(table_before,table,sizeof(table));memcpy(injury,row.injury,48);
  put32(staff,row.id);put32(staff+0x24,row.club24);put32(staff+0x39,row.club39);put32(staff+0x61,row.info_present?(uint32_t)info:0);info[0x34]=(unsigned char)row.info34;
  manager[0]=(uint32_t)table;manager[1]=(uint32_t)injury;manager[2]=row.index_limit;put32(va(0xae2364),row.count);*(unsigned char*)va(0xae249d)=1;*(unsigned char*)va(0xb63d10)=7;memcpy(va(0xae2428),row.scratch,8);memcpy(va(0xae2c90),row.current,8);
  unsigned short cw=(unsigned short)(0x7f+(pc==0?0:pc==1?0x200:0x300)),after,sw0,sw1;__asm__ volatile("fnclex;fldcw %1;fnstsw %0":"=m"(sw0):"m"(cw));
  row.value=((Condition)va(0x62c590))(manager,row.present?staff:NULL,row.percent);
  __asm__ volatile("fnstcw %0;fnstsw %1":"=m"(after),"=m"(sw1));if(cw!=after||((sw0^sw1)&0x3800))die("condition CW/TOP");
  memcpy(row.after,table+2*31,31);memcpy(row.scratch_after,va(0xae2428),8);memcpy(table_before+2*31,row.after,31);
  if(memcmp(table,table_before,sizeof(table))||memcmp(injury,row.injury,48))die("condition guard writes");
  if(fwrite(&row,sizeof(row),1,f)!=1)die("condition row");
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(f))die("condition close");return 0;
}
