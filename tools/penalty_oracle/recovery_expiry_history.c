/* Whole original 0062E700 -> 0058E340; notifications disabled, real file I/O adapters. */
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

static unsigned char *image;static unsigned char *watched_injury,*watched_row;static unsigned char original_injury[48];static uint32_t original_index,archives;static uint32_t io_counts[6];
static FILE * __cdecl io_open(const char *path,const char *mode){io_counts[0]++;FILE *f=fopen(path,mode);if(!f)die("history fopen");return f;}
static int __cdecl io_seek(FILE *f,long offset,int whence){io_counts[1]++;int r=fseek(f,offset,whence);if(r)die("history fseek");return r;}
static long __cdecl io_tell(FILE *f){io_counts[2]++;long r=ftell(f);if(r<0)die("history ftell");return r;}
static size_t __cdecl io_write(const void *p,size_t size,size_t count,FILE *f){io_counts[3]++;if(p==watched_injury){uint32_t index;memcpy(&index,watched_row+14,4);if(size!=48||count!=1||memcmp(p,original_injury,48)||index!=original_index)die("archive ordering");archives++;}size_t r=fwrite(p,size,count,f);if(r!=count)die("history fwrite");return r;}
static size_t __cdecl io_read(void *p,size_t size,size_t count,FILE *f){io_counts[4]++;size_t r=fread(p,size,count,f);if(r!=count)die("history fread");return r;}
static int __cdecl io_close(FILE *f){io_counts[5]++;int r=fclose(f);if(r)die("history fclose");return r;}
static void __cdecl forbidden(void){die("unexpected diagnostic");}
static void put32(void *p,uint32_t v){memcpy(p,&v,4);}
static void hook(uint32_t a,void *fn){unsigned char *p=image+a-0x400000;*p=0xe9;put32(p+1,(uint32_t)fn-(uint32_t)(p+5));}
#pragma pack(push,1)
typedef struct{uint32_t k,scenario,id,count,index,flag,club,lb,la,archives;unsigned char rb[31],ra[31],ib[48],ia[48],fb[208],fa[208];}Row;
#pragma pack(pop)
int main(int argc,char **argv){
 if(argc!=4||sizeof(Row)!=614)return 1;
 image=map_image(argv[1]);entry=image+0x62e700-0x400000;
 uint32_t v;memcpy(&v,image+0x62e780-0x400000,4);if(v!=0xae2364)die("count relocation");put32(image+0x62e780-0x400000,(uint32_t)(image+0xae2364-0x400000));put32(image+0xae2364-0x400000,8);
 const uint32_t relocs[][2]={
#include "injury_history_relocations.inc"
 };for(unsigned j=0;j<sizeof(relocs)/sizeof(*relocs);j++){memcpy(&v,image+relocs[j][0]-0x400000,4);if(v!=relocs[j][1])die("history relocation");put32(image+relocs[j][0]-0x400000,(uint32_t)(image+relocs[j][1]-0x400000));}
 hook(0x945b00,io_open);hook(0x946a22,io_seek);hook(0x946aae,io_tell);hook(0x945ce6,io_write);hook(0x945bfe,io_read);hook(0x945a09,io_close);
 hook(0x944cff,forbidden);hook(0x90d130,forbidden);hook(0x944c9f,forbidden);hook(0x66f4e0,forbidden);hook(0x5e8290,forbidden);hook(0x600a50,forbidden);hook(0x630ee0,forbidden);
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x31484552,4096,614};fwrite(header,4,3,out);
 for(uint32_t k=0;k<4096;k++){
  Row row;memset(&row,0,sizeof(row));row.k=k;row.scenario=k/1024;unsigned kind=k/4%256,variant=k%4;
  row.id=variant==2?8:2;row.count=8;row.index=variant==3?0xffffffff:(k/4)%3;row.flag=variant==1?0xdead0000:0;row.club=variant!=1;
  row.lb=row.scenario==0?0:row.scenario==2?156:104;
  memset(row.fb,0xa5,208);for(unsigned j=0;j<row.lb;j++)row.fb[j]=(unsigned char)(k*73+j*31);
  for(unsigned j=0;j<row.lb/52;j++)put32(row.fb+j*52+48,0xffffffff);
  if(row.scenario==2)put32(row.fb+100,104);
  for(unsigned j=0;j<31;j++)row.rb[j]=(unsigned char)(k*37+j*73);
  put32(row.rb+14,row.index);put32(row.rb+20,row.scenario==0?0xffffffff:row.scenario==3?52:0);put32(row.rb+24,row.scenario==0||row.scenario==3?0xffffffff:52);
  for(unsigned j=0;j<48;j++)row.ib[j]=(unsigned char)(k*19+j*31);row.ib[0]=kind;
  unsigned char rows[8*31+32],rows_before[sizeof(rows)],injuries[3*48+32],injuries_before[sizeof(injuries)],staff_before[110];
  memset(rows,0xa5,sizeof(rows));memcpy(rows+16+2*31,row.rb,31);memcpy(rows_before,rows,sizeof(rows));
  memset(injuries,0x5a,sizeof(injuries));unsigned index=row.index==0xffffffff?0:row.index;memcpy(injuries+16+index*48,row.ib,48);memcpy(injuries_before,injuries,sizeof(injuries));
  memset(staff,0x69,sizeof(staff));put32(staff,row.id);put32(staff+0x39,row.club);memcpy(staff_before,staff,110);
  FILE *f=fopen(argv[3],"wb");if(!f||fwrite(row.fb,1,row.lb,f)!=row.lb||fclose(f))die("fixture file");
  uint32_t history[2]={(uint32_t)argv[3],48};manager[0]=(uint32_t)(rows+16);manager[1]=(uint32_t)(injuries+16);manager[2]=0;manager[3]=(uint32_t)history;flag=row.flag;
  watched_row=rows+16+2*31;watched_injury=injuries+16+index*48;memcpy(original_injury,row.ib,48);original_index=row.index;archives=0;
  unsigned short cw0,cw1,sw0,sw1;uint32_t seh0,seh1;
  __asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw0),"=m"(sw0),"=r"(seh0));execute();
  __asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw1),"=m"(sw1),"=r"(seh1));
  if(!abi_ok||cw0!=cw1||((sw0^sw1)&0x3800)||seh0!=seh1||memcmp(staff,staff_before,110))die("ABI/x87/SEH/source");
  memcpy(row.ra,watched_row,31);memcpy(row.ia,watched_injury,48);row.archives=archives;
  memcpy(rows_before+16+2*31+14,row.ra+14,4);memcpy(rows_before+16+2*31+20,row.ra+20,8);injuries_before[16+index*48]=row.ia[0];
  if(memcmp(rows_before,rows,sizeof(rows))||memcmp(injuries_before,injuries,sizeof(injuries)))die("unexpected table writes");
  f=fopen(argv[3],"rb");if(!f)die("result file");fseek(f,0,SEEK_END);row.la=ftell(f);rewind(f);if(row.la>208)die("file bound");memset(row.fa,0xa5,208);if(fread(row.fa,1,row.la,f)!=row.la||fclose(f))die("result read");
  if(fwrite(&row,sizeof(row),1,out)!=1)die("write");
 }
 if(fclose(out)||remove(argv[3]))die("cleanup");
 printf("open=%u seek=%u tell=%u write=%u read=%u close=%u\n",io_counts[0],io_counts[1],io_counts[2],io_counts[3],io_counts[4],io_counts[5]);
 VirtualFree(image,0,MEM_RELEASE);return 0;
}
