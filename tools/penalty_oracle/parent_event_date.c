/* Real54C5B0 positive path; atexit registration is an explicit boundary. */
#define main unused_penalty_main
#include "main.c"
#undef main
static unsigned char *image;
static void put32(void*p,uint32_t v){memcpy(p,&v,4);}
static uint32_t get32(void*p){uint32_t v;memcpy(&v,p,4);return v;}
static uint32_t registrations;
static int __cdecl registration(void*fn){if(fn!=image+0x14c760)die("atexit callback");registrations++;return 0;}
__attribute__((used)) static void *entry,*source,*output;
__attribute__((used)) static uint32_t delta,saved_sp,abi_ok,result;
__attribute__((naked)) static void execute(void){__asm__ volatile(
"pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n pushl _delta\n pushl _output\n movl _source,%ecx\n call *_entry\n movl %eax,_result\n movl $0,_abi_ok\n cmpl _saved_sp,%esp\n jne 1f\n cmpl $0x12345678,%ebp\n jne 1f\n cmpl $0x23456789,%ebx\n jne 1f\n cmpl $0x3456789a,%esi\n jne 1f\n cmpl $0x456789ab,%edi\n jne 1f\n movl $1,_abi_ok\n 1: movl _saved_sp,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
int main(int argc,char**argv){
 if(argc!=3)die("usage");image=map_image(argv[1]);entry=image+0x14c5b0;
 const uint32_t rel[][2]={
#include "parent_event_date_relocations.inc"
 };for(unsigned j=0;j<sizeof(rel)/sizeof(*rel);j++){if(get32(image+rel[j][0]-0x400000)!=rel[j][1])die("relocation");put32(image+rel[j][0]-0x400000,(uint32_t)(image+rel[j][1]-0x400000));}
 image[0x54627a]=0xe9;put32(image+0x54627b,(uint32_t)registration-(uint32_t)(image+0x54627f));
 FILE*f=fopen(argv[2],"wb");if(!f)die("output");uint32_t head[]={0x31444550,12800,80};fwrite(head,4,3,f);
 const uint16_t years[]={0,1,4,100,400,1900,1999,2000,2100,65535},days[]={0,58,59,364,365};const uint32_t amounts[]={0,1,2,30,31,32,170,365,366,1461,32767,65536,65537,65706,98303,7};
 for(unsigned k=0;k<12800;k++){
  uint32_t row[20]={0};unsigned g=k/256,i=k%256;row[0]=k;row[1]=g;row[2]=days[g%5];row[3]=years[g/5];row[4]=0xabcdef00u+i;row[5]=amounts[i%16];row[6]=(i&1)?255:254;row[7]=(i/16)%5;row[8]=i%366;row[9]=1996+i%8;row[10]=i*7919;
  unsigned char src[40],dst[40],sb[40],db[40];memset(src,0x69,40);memset(dst,0x69,40);uint32_t words[]={row[2]|row[3]<<16,row[4]},scratch[]={row[8]|row[9]<<16,row[10]};memcpy(src+16,words,8);memcpy(image+0x6e2420,scratch,8);image[0x6e2469]=row[6];
  source=(row[7]==2||row[7]==4)?image+0x6e2420:src+16;if(row[7]==2||row[7]==4)memcpy(source,words,8);output=row[7]==1?source:row[7]>=3?image+0x6e2420:dst+16;delta=row[5];memcpy(sb,src,40);memcpy(db,dst,40);registrations=0;
  unsigned short cw0,cw1,sw0,sw1;uint32_t seh0,seh1;__asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw0),"=m"(sw0),"=r"(seh0));execute();__asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw1),"=m"(sw1),"=r"(seh1));
  if(!abi_ok||result!=(uint32_t)output||cw0!=cw1||((sw0^sw1)&0x3800)||seh0!=seh1)die("ABI/x87/SEH/return");if(output==src+16)memcpy(sb+16,src+16,8);if(output==dst+16)memcpy(db+16,dst+16,8);if(memcmp(src,sb,40)||memcmp(dst,db,40))die("guards");
  memcpy(row+12,output,8);memcpy(row+14,source,8);memcpy(row+16,image+0x6e2420,8);row[18]=image[0x6e2469];row[19]=registrations;if(fwrite(row,80,1,f)!=1)die("write");
 }
 if(fclose(f))die("close");VirtualFree(image,0,MEM_RELEASE);return 0;
}
