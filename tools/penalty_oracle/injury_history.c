/* Original 0058E340 with real temporary-file CRT adapters, successful paths. */
#define main unused_penalty_main
#include "main.c"
#undef main
__attribute__((used)) static void *entry;
__attribute__((used)) static uint32_t manager[2],result,saved_sp,abi_ok;
__attribute__((used)) static int32_t head,tail;
__attribute__((used)) static unsigned char payload[48];
__attribute__((naked)) static void execute(void){__asm__ volatile(
 "pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n"
 "movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n"
 "pushl $_payload\n pushl $_tail\n pushl $_head\n movl $_manager,%ecx\n call *_entry\n movl %eax,_result\n movl $0,_abi_ok\n"
 "cmpl _saved_sp,%esp\n jne 1f\n cmpl $0x12345678,%ebp\n jne 1f\n cmpl $0x23456789,%ebx\n jne 1f\n"
 "cmpl $0x3456789a,%esi\n jne 1f\n cmpl $0x456789ab,%edi\n jne 1f\n movl $1,_abi_ok\n"
 "1: movl _saved_sp,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}

static unsigned char *image;static uint32_t io_counts[6];
static FILE * __cdecl io_open(const char *path,const char *mode){io_counts[0]++;FILE *f=fopen(path,mode);if(!f)die("history fopen");return f;}
static int __cdecl io_seek(FILE *f,long offset,int whence){io_counts[1]++;int r=fseek(f,offset,whence);if(r)die("history fseek");return r;}
static long __cdecl io_tell(FILE *f){io_counts[2]++;long r=ftell(f);if(r<0)die("history ftell");return r;}
static size_t __cdecl io_write(const void *p,size_t size,size_t count,FILE *f){io_counts[3]++;size_t r=fwrite(p,size,count,f);if(r!=count)die("history fwrite");return r;}
static size_t __cdecl io_read(void *p,size_t size,size_t count,FILE *f){io_counts[4]++;size_t r=fread(p,size,count,f);if(r!=count)die("history fread");return r;}
static int __cdecl io_close(FILE *f){io_counts[5]++;int r=fclose(f);if(r)die("history fclose");return r;}
static void __cdecl forbidden(void){die("unexpected diagnostic");}
static void put32(void *p,uint32_t v){memcpy(p,&v,4);}
static void hook(uint32_t a,void *fn){unsigned char *p=image+a-0x400000;*p=0xe9;put32(p+1,(uint32_t)fn-(uint32_t)(p+5));}
#pragma pack(push,1)
typedef struct{uint32_t k,scenario;int32_t hb,tb;uint32_t lb;int32_t ha,ta;uint32_t la;unsigned char data[48],before[208],after[208];}Row;
#pragma pack(pop)
int main(int argc,char **argv){
 if(argc!=4||sizeof(Row)!=496)return 1;
 image=map_image(argv[1]);entry=image+0x58e340-0x400000;
 const uint32_t relocs[][2]={
#include "injury_history_relocations.inc"
 };for(unsigned j=0;j<sizeof(relocs)/sizeof(*relocs);j++){uint32_t v;memcpy(&v,image+relocs[j][0]-0x400000,4);if(v!=relocs[j][1])die("relocation");put32(image+relocs[j][0]-0x400000,(uint32_t)(image+relocs[j][1]-0x400000));}
 hook(0x945b00,io_open);hook(0x946a22,io_seek);hook(0x946aae,io_tell);hook(0x945ce6,io_write);hook(0x945bfe,io_read);hook(0x945a09,io_close);
 hook(0x944cff,forbidden);hook(0x90d130,forbidden);hook(0x944c9f,forbidden);hook(0x66f4e0,forbidden);hook(0x5e8290,forbidden);
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x31484949,1024,496};fwrite(header,4,3,out);
 for(uint32_t k=0;k<1024;k++){
  Row row;memset(&row,0,sizeof(row));row.k=k;row.scenario=k/256;row.hb=row.scenario==0?-1:row.scenario==3?52:0;row.tb=row.scenario==0||row.scenario==3?-1:52;row.lb=row.scenario==0?0:row.scenario==2?156:104;
  memset(row.before,0xa5,208);for(unsigned j=0;j<row.lb;j++)row.before[j]=(unsigned char)(k*73+j*31);
  for(unsigned j=0;j<row.lb/52;j++)put32(row.before+j*52+48,0xffffffff);
  if(row.scenario==2)put32(row.before+100,104);
  for(unsigned j=0;j<48;j++)row.data[j]=(unsigned char)(k+j*37);memcpy(payload,row.data,48);head=row.hb;tail=row.tb;
  FILE *f=fopen(argv[3],"wb");if(!f||fwrite(row.before,1,row.lb,f)!=row.lb||fclose(f))die("fixture file");
  manager[0]=(uint32_t)argv[3];manager[1]=48;
  unsigned short cw0,cw1,sw0,sw1;uint32_t seh0,seh1;
  __asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw0),"=m"(sw0),"=r"(seh0));execute();
  __asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw1),"=m"(sw1),"=r"(seh1));
  if(!abi_ok||cw0!=cw1||((sw0^sw1)&0x3800)||seh0!=seh1||memcmp(payload,row.data,48))die("ABI/input/x87/SEH");
  row.ha=head;row.ta=tail;f=fopen(argv[3],"rb");if(!f)die("read result");fseek(f,0,SEEK_END);row.la=ftell(f);rewind(f);if(row.la>208)die("file bound");memset(row.after,0xa5,208);if(fread(row.after,1,row.la,f)!=row.la||fclose(f))die("result file");
  if(fwrite(&row,sizeof(row),1,out)!=1)die("write");
 }
 if(fclose(out)||remove(argv[3]))die("cleanup");
 printf("open=%u seek=%u tell=%u write=%u read=%u close=%u\n",io_counts[0],io_counts[1],io_counts[2],io_counts[3],io_counts[4],io_counts[5]);
 VirtualFree(image,0,MEM_RELEASE);return 0;
}
