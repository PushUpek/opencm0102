/* Actual006D26B0 and007172D0 on raw synthetic records, non-NULL flags,
 * ordinary non-national stages0..3 and raw NULL quality-list head/index0.
 * PC24/53/64, exact ordered RNG-bound hash/count, final RNG and CW/TOP.
 * Rebased in-memory image only; original executable remains unchanged. */
#include <windows.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <setjmp.h>

#define IMAGE_BASE 0x400000u
#define REBASE 0x20000000u
#define TABLE_AT 0xaa2454u
#define CRT_AT 0xad6c30u
#define CURSOR_AT 0xde1f60u
#define BIAS_AT 0xde1f5cu
#define BIAS_TABLE_AT 0xde2798u
#define BIAS_TABLE2_AT 0xad4130u

static unsigned char *image;
static uint32_t image_size;
static void *at(uint32_t va){return image+(va-IMAGE_BASE);}
static void die(const char *s){fprintf(stderr,"%s (winerr=%lu)\n",s,GetLastError());exit(1);}
static void put32(void *p,uint32_t v){memcpy(p,&v,4);}
static uint32_t get32(const void *p){uint32_t v;memcpy(&v,p,4);return v;}

typedef struct {uint32_t site,value;} Patch;
static const Patch patches[]={
    {0x71739e,0x968d60},{0x7173a4,0x96d868},
    {0x6d2726,0xb74318},
    {0x53b97c,0xae2350},
    {0x53b988,0xae235c},
    {0x5447e2,0xae1050},
    {0x4cf610,0xae2364},
    {0x4cf625,0xae2d0c},
    {0x90cfd1,0x00de1f60},{0x90cfd6,0x00de2798},{0x90cfe1,0x00de1f60},
    {0x90cfe9,0x00de1f60},{0x90cfed,0x00aa2454},{0x90cff8,0x00de1f60},
    {0x90d002,0x00de1f5c},{0x90d009,0x00de1f5c},{0x90d048,0x00970a70},
    {0x946a05,0x00ad6c30},{0x946a15,0x00ad6c30},
    {0x6d2770,0x968f10},
    {0x6d2788,0x96d48c},
    {0x6d279d,0x96d488},
    {0x6d27b9,0x96d488},
    {0x6d27ce,0x96d48c},
    {0x6d2926,0xb74318},
    {0x6d2957,0x968988},
    {0x6d29fb,0x96af90},
    {0x6d2a03,0x9690b8},
    {0x6d2a12,0x9690b8},
    {0x6d2a34,0x96af90},
    {0x6d2a3c,0x96d480},
    {0x6d2a4b,0x96d480},
    {0x6d2a6e,0x96af90},
    {0x6d2a76,0x968dc8},
    {0x6d2a85,0x968dc8},
    {0x6d2ac0,0x969000},
    {0x6d2ac8,0x96d478},
    {0x6d2ad7,0x96d478},
    {0x6d2af3,0x968988},
    {0x6d2afb,0x96d470},
    {0x6d2b0c,0x96d470},
    {0x6d2b23,0x96d470},
    {0x6d2b34,0x96d470},
    {0x6d2b3e,0x96a670},
    {0x6d2b44,0x96d468},
    {0x6d2b53,0x96d468},
    {0x6d2b5e,0x96a670},
    {0x6d2b68,0x96d468},
    {0x6d2ca4,0x968eb0},
    {0x6d2cf5,0x968988},
    {0x6d2cfd,0x96d470},
    {0x6d2d0e,0x96d470},
    {0x6d2d25,0x96d470},
    {0x6d2d36,0x96d470},
    {0x6d2d40,0x96a670},
    {0x6d2d46,0x96d468},
    {0x6d2d55,0x96d468},
    {0x6d2d60,0x96a670},
    {0x6d2d6a,0x96d468},
    {0x6d2d79,0x96d468},
    {0x6d2db3,0x968f10},
    {0x6d2df1,0x968f10},
    {0x6d2dfb,0x96afd8},
    {0x6d2e14,0x968a80},
    {0x6d2e1f,0x968a80},
    {0x6d2e4a,0xb74350},
    {0x6d2e57,0x9689a0},
    {0x6d2e6f,0x9689a0},
    {0x6d2e84,0x968998},
    {0x6d2e8e,0x968970},
    {0x6d2eb5,0x968968},
    {0x6d2ebf,0x9688a0},
    {0x6d2ecd,0x968ff8},
    {0x6d2f1f,0xb74350},
    {0x6d2f2c,0x9689a0},
    {0x6d2f44,0x9689a0},
    {0x6d2f59,0x968998},
    {0x6d2f83,0x968970},
    {0x6d2f96,0xb74350},
    {0x6d2fa3,0x9689a0},
    {0x6d2fbb,0x9689a0},
    {0x6d2fd0,0x968998},
    {0x6d3081,0x96a6b0},
    {0x6d308f,0x967890},
    {0x6d3095,0x968968},
    {0x6d30cf,0x968940},
    {0x6d3149,0x9689e0},
    {0x6d31b9,0x96a5c0},
    {0x6d31cb,0x968950},
    {0x6d31dc,0x96a5c0},
    {0x6d31ea,0x968950},
    {0x6d31fb,0x96a5c0},
    {0x6d3204,0x968950},
    {0x6d3271,0x96d210},
    {0x6d3298,0x96d20c},
    {0x6d3303,0x96d210},
    {0x6d332a,0x96d208},
    {0x6d339e,0x96d1a8},
    {0x6d341a,0xae1050},
    {0x6d3441,0x96d460},
    {0x6d345e,0x96a578},
    {0x6d3464,0x968930},
    {0x6d3472,0x968968},
    {0x6d34a6,0x968978},
    {0x6d34c6,0x9689c0},
    {0x6d3500,0x9689b0},
    {0x6d3540,0x967880},
    {0x6d354e,0x9689d8},
};
static void patch_code(void){
    for(unsigned i=0;i<sizeof(patches)/sizeof(patches[0]);i++){
        uint32_t actual;memcpy(&actual,image+(patches[i].site-IMAGE_BASE),4);
        if(actual!=patches[i].value){fprintf(stderr,"patch %x has %x not %x\n",patches[i].site,actual,patches[i].value);die("patch mismatch");}
        uint32_t moved=REBASE+(patches[i].value-IMAGE_BASE);
        memcpy(image+(patches[i].site-IMAGE_BASE),&moved,4);
    }
}
static void map_image(const char *path){
    FILE *f=fopen(path,"rb");if(!f)die("open EXE");
    fseek(f,0,SEEK_END);long size=ftell(f);rewind(f);
    unsigned char *raw=malloc(size);if(!raw||fread(raw,1,size,f)!=(size_t)size)die("read EXE");fclose(f);
    IMAGE_DOS_HEADER *dos=(void*)raw;if(dos->e_magic!=IMAGE_DOS_SIGNATURE)die("DOS");
    IMAGE_NT_HEADERS32 *nt=(void*)(raw+dos->e_lfanew);
    if(nt->Signature!=IMAGE_NT_SIGNATURE||nt->OptionalHeader.ImageBase!=IMAGE_BASE)die("PE");
    image_size=nt->OptionalHeader.SizeOfImage;
    image=VirtualAlloc((void*)(uintptr_t)REBASE,image_size,MEM_RESERVE|MEM_COMMIT,PAGE_EXECUTE_READWRITE);
    if(!image)die("reserve image");
    memcpy(image,raw,nt->OptionalHeader.SizeOfHeaders);
    IMAGE_SECTION_HEADER *sec=IMAGE_FIRST_SECTION(nt);
    for(unsigned i=0;i<nt->FileHeader.NumberOfSections;i++) memcpy(image+sec[i].VirtualAddress,raw+sec[i].PointerToRawData,sec[i].SizeOfRawData);
    free(raw);
    patch_code();
    FlushInstructionCache(GetCurrentProcess(),image,image_size);
}
static uint32_t trace_count,trace_hash;
static void *rng_tail;
void trace_bound(int bound){trace_count++;trace_hash=(trace_hash^(uint32_t)bound)*16777619u;}
void trace_rng_wrapper(void);
__asm__(".text\n.globl _trace_rng_wrapper\n_trace_rng_wrapper:\npushfl\npushal\npush 40(%esp)\ncall _trace_bound\nadd $4,%esp\npopal\npopfl\npush %ecx\npush %esi\nmov 12(%esp),%esi\njmp *_rng_tail\n");
static void w16(void*p,uint16_t v){memcpy(p,&v,2);}
int main(int argc,char**argv){
 if(argc!=4)die("usage: original table output");map_image(argv[1]);
 put32(at(0xb74318),0);put32(at(0xae2350),1);put32(at(0xae235c),10000);
 FILE*t=fopen(argv[2],"rb");if(!t||fread(at(TABLE_AT),1,204000,t)!=204000)die("table");fclose(t);
 unsigned char*start=at(0x90cfc0);if(memcmp(start,"\x51\x56\x8b\x74\x24\x0c",6))die("RNG prologue");
 rng_tail=at(0x90cfc6);start[0]=0xe9;put32(start+1,(uint32_t)((unsigned char*)trace_rng_wrapper-start-5));start[5]=0x90;
 unsigned char*mem=VirtualAlloc(NULL,0x40000,MEM_COMMIT|MEM_RESERVE,PAGE_READWRITE);if(!mem)die("records");
 unsigned char*flags=mem,*staff=mem+0x1000,*info=mem+0x2000,*own=mem+0x3000,*other=mem+0x4000,*fixture=mem+0x6000,*comp=mem+0x7000,*history=mem+0x8000,*match=mem+0x9000;
 put32(at(0xb74350),(uint32_t)(uintptr_t)history);
 put32(at(0xae1050),(uint32_t)(uintptr_t)(mem+0x10000));put32(at(0xae2364),1);put32(at(0xae2d0c),(uint32_t)(uintptr_t)(mem+0x11000));
 FILE*out=fopen(argv[3],"wb");if(!out)die("output");uint32_t header[]={0x3150504c,196608,148};if(fwrite(header,4,3,out)!=3)die("header");
 unsigned short saved;__asm__ volatile("fnstcw %0":"=m"(saved));
 for(unsigned pc=0;pc<3;pc++){
  unsigned short cw=(unsigned short)(0x7f+(pc==0?0:pc==1?0x200:0x300));__asm__ volatile("fnclex;fldcw %0"::"m"(cw));
  for(unsigned j=0;j<65536;j++){
   uint32_t row[37]={0};row[0]=pc;float score=(float)(j%21)*0.5f;memcpy(row+1,&score,4);
   row[2]=(j>>5)&15;row[3]=(j*7)%21;row[4]=(j>>2)&1;row[5]=j%17==0?0xfffffffeu:72;row[6]=j%4;row[7]=(j*73)%10001;
   row[8]=(j&1)?0x1111:0;row[9]=(j%3)?0x1111:0;row[10]=(j%5)?0x2222:0;
   row[11]=(j*97)%10001;row[12]=(j*313)%10001;row[13]=(j*499)%10001;row[14]=(j*17)%201;row[15]=(j>>4)%21;row[16]=(j>>8)%21;
   const unsigned activity[]={0,7499,7500,7501,8000,9000,10000};row[17]=activity[j%7];
   double count=j%13==0?0.0:(double)(1+j%997);double sum=count*6.0+(double)(j%997);memcpy(row+18,&sum,8);memcpy(row+20,&count,8);
   row[22]=(j>>7)&1;row[23]=(j>>6)&1;row[24]=j*1664525u+1013904223u;row[25]=(j*79)%51000;row[26]=(j*3)%32768;row[27]=j%3?123:0xffffffffu;
   memset(mem,0,0x8000);put32(staff+0x61,(uint32_t)(uintptr_t)info);put32(staff+0x1a,row[8]);staff[0x58]=(unsigned char)row[15];
   put32(own+0x53,row[9]);w16(other+0x80,(uint16_t)row[7]);put32(fixture,row[5]);put32(fixture+0x14,(uint32_t)(uintptr_t)comp);fixture[0x40]=(unsigned char)row[4];fixture[0x3a]=(unsigned char)row[6];
   w16(comp+0x69,(uint16_t)row[3]);put32(comp+0x5d,row[10]);w16(info+9,(uint16_t)row[11]);w16(info+0xb,(uint16_t)row[12]);w16(info+0xd,(uint16_t)row[13]);w16(info+5,(uint16_t)row[14]);
   flags[0xc]=(row[2]&1)!=0;flags[0x10]=(row[2]&2)!=0;flags[0xd]=(row[2]&4)!=0;flags[0x23]=(row[2]&8)!=0;flags[0x17]=(unsigned char)row[16];w16(flags+0x35,(uint16_t)row[17]);put32(flags+0x19e,(uint32_t)(uintptr_t)match);put32(match+0x477a,row[27]);
   memcpy(history+0x10,&sum,8);memcpy(history+0x18,&count,8);memcpy(history+0x20,&sum,8);memcpy(history+0x28,&count,8);
   put32(at(CRT_AT),row[24]);put32(at(CURSOR_AT),(uint32_t)(uintptr_t)at(TABLE_AT)+row[25]*4);put32(at(BIAS_AT),row[26]);put32(at(BIAS_TABLE_AT),(uint32_t)(uintptr_t)at(BIAS_TABLE2_AT));
   trace_count=0;trace_hash=2166136261u;unsigned short before,after,top0,top1;__asm__ volatile("fnstcw %0;fnstsw %1":"=m"(before),"=m"(top0));
   typedef void(*Fn)(void*,void*,void*,void*,void*,float,uint32_t,uint8_t);((Fn)at(0x6d26b0))(flags,staff,own,other,fixture,score,row[22],(uint8_t)row[23]);
   __asm__ volatile("fnstcw %0;fnstsw %1":"=m"(after),"=m"(top1));if(before!=cw||after!=cw||((top0^top1)&0x3800))die("CW/TOP");
   row[28]=(uint32_t)(int32_t)*(int16_t*)(flags+0x47);row[29]=(uint32_t)(int32_t)*(int16_t*)(flags+0x49);row[30]=(uint32_t)(int32_t)*(int16_t*)(flags+0x4b);row[31]=flags[0x17];row[32]=get32(at(CRT_AT));row[33]=(get32(at(CURSOR_AT))-(uint32_t)(uintptr_t)at(TABLE_AT))/4;row[34]=get32(at(BIAS_AT));row[35]=trace_count;row[36]=trace_hash;
   if(fwrite(row,4,37,out)!=37)die("row");
  }
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(out))die("close");fprintf(stderr,"cases196608 PC24/53/64 CW/TOP PASS\n");return 0;
}
