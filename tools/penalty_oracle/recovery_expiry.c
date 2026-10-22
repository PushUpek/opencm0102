/* Whole original 0062E700: type 51, no reached history/notification calls. */
#define main unused_penalty_main
#include "main.c"
#undef main
__attribute__((used)) static void *entry;
__attribute__((used)) static uint32_t manager[4],flag,result,saved_sp,abi_ok;
__attribute__((used)) static unsigned char staff[110];
__attribute__((naked)) static void execute(void){__asm__ volatile(
 "pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n"
 "movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n"
 "pushl _flag\n pushl $_staff\n movl $_manager,%ecx\n call *_entry\n movl %eax,_result\n movl $0,_abi_ok\n"
 "cmpl _saved_sp,%esp\n jne 1f\n cmpl $0x12345678,%ebp\n jne 1f\n cmpl $0x23456789,%ebx\n jne 1f\n"
 "cmpl $0x3456789a,%esi\n jne 1f\n cmpl $0x456789ab,%edi\n jne 1f\n movl $1,_abi_ok\n"
 "1: movl _saved_sp,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}

static void put32(void *p,uint32_t v){memcpy(p,&v,4);}
#pragma pack(push,1)
typedef struct {uint32_t k,id,count,index,flag,club,type;unsigned char before[31],after[31],ib[48],ia[48];} Row;
#pragma pack(pop)
int main(int argc,char **argv){
 if(argc!=3||sizeof(Row)!=186)return 1;
 unsigned char *image=map_image(argv[1]);entry=image+0x62e700-0x400000;
 uint32_t v;memcpy(&v,image+0x62e780-0x400000,4);if(v!=0xae2364)die("relocation");put32(image+0x62e780-0x400000,(uint32_t)(image+0xae2364-0x400000));put32(image+0xae2364-0x400000,8);
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x31584552,12288,186};fwrite(header,4,3,out);
 for(uint32_t k=0;k<12288;k++){
  Row row;memset(&row,0,sizeof(row));uint32_t scenario=k/2048,variant=k/8%256;
  row.k=k;row.id=scenario==0?8:2;row.count=8;row.index=scenario==1?0xffffffff:variant%3;
  row.flag=(uint32_t[]){0,1,8,255,256,0x80000000,0xdead0000,0xffffffff}[k%8];row.club=scenario==0||scenario==1||scenario==2;row.type=scenario<2?variant:0x51;
  if(scenario==2||scenario==4)row.flag=0;
  for(unsigned j=0;j<31;j++)row.before[j]=(unsigned char)(k*37+j*73);put32(row.before+14,row.index);
  for(unsigned j=0;j<48;j++)row.ib[j]=(unsigned char)(k*19+j*31);row.ib[0]=(unsigned char)row.type;
  unsigned char rows[8*31+32],rows_before[sizeof(rows)],injuries[3*48+32],injuries_before[sizeof(injuries)],staff_before[110];
  memset(rows,0xa5,sizeof(rows));memcpy(rows+16+2*31,row.before,31);memcpy(rows_before,rows,sizeof(rows));
  memset(injuries,0x5a,sizeof(injuries));unsigned index=row.index==0xffffffff?0:row.index;memcpy(injuries+16+index*48,row.ib,48);memcpy(injuries_before,injuries,sizeof(injuries));
  memset(staff,0x69,sizeof(staff));put32(staff,row.id);put32(staff+0x39,row.club);memcpy(staff_before,staff,sizeof(staff));
  manager[0]=(uint32_t)(rows+16);manager[1]=(uint32_t)(injuries+16);manager[2]=0;manager[3]=0;flag=row.flag;
  unsigned short cw0,cw1,sw0,sw1;uint32_t seh0,seh1;
  __asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw0),"=m"(sw0),"=r"(seh0));execute();
  __asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw1),"=m"(sw1),"=r"(seh1));
  if(!abi_ok||cw0!=cw1||((sw0^sw1)&0x3800)||seh0!=seh1||memcmp(staff,staff_before,110))die("ABI/x87/SEH/source");
  memcpy(row.after,rows+16+2*31,31);memcpy(row.ia,injuries+16+index*48,48);
  memcpy(rows_before+16+2*31+14,row.after+14,4);injuries_before[16+index*48]=row.ia[0];
  if(memcmp(rows_before,rows,sizeof(rows))||memcmp(injuries_before,injuries,sizeof(injuries)))die("unexpected table writes");
  if(fwrite(&row,sizeof(row),1,out)!=1)die("write");
 }
 if(fclose(out))die("close");
 VirtualFree(image,0,MEM_RELEASE);return 0;
}
