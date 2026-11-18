/* Actual006D3610 and006D3DE0 on raw ordinary non-national records.
 * Paired manager/club outputs, PC24/53/64, CW/TOP and unchanged RNG.
 * Only verified absolute operands in the private mapped image are rebased. */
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
    {0x6d3917,0xb74350},
    {0x6d3924,0x9689a0},
    {0x6d393c,0x9689a0},
    {0x6d3951,0x968998},
    {0x6d395e,0x96d490},
    {0x6d3977,0x968968},
    {0x6d3980,0x9688a0},
    {0x6d398e,0x968ff8},
    {0x6d39f9,0xb74350},
    {0x6d3a06,0x9689a0},
    {0x6d3a1e,0x9689a0},
    {0x6d3a33,0x968998},
    {0x6d3a5d,0x968970},
    {0x6d3a70,0xb74350},
    {0x6d3a7d,0x9689a0},
    {0x6d3a95,0x9689a0},
    {0x6d3aaa,0x968998},
    {0x6d3af0,0x96a5c0},
    {0x6d3afb,0x968950},
    {0x6d3b11,0x96a5c0},
    {0x6d3b17,0x968950},
    {0x6d3b25,0x96a5c0},
    {0x6d3b2e,0x968950},
    {0x6d3bab,0x96d210},
    {0x6d3bd2,0x96d20c},
    {0x6d3c20,0x96d210},
    {0x6d3c47,0x96d208},
    {0x6d3c95,0x96d1a8},
    {0x6d3fd3,0xb74350},
    {0x6d3fdc,0x9689a0},
    {0x6d3ff1,0xb74350},
    {0x6d3ffa,0x9689a0},
    {0x6d4011,0x968998},
    {0x6d4027,0x968970},
    {0x6d405f,0x968968},
    {0x6d4065,0x9688a0},
    {0x6d406f,0x968ff8},
    {0x6d4092,0xb74350},
    {0x6d409b,0x9689a0},
    {0x6d40b0,0xb74350},
    {0x6d40b9,0x9689a0},
    {0x6d40d0,0x968998},
    {0x6d40fe,0x968970},
    {0x6d4111,0xb74350},
    {0x6d411e,0x9689a0},
    {0x6d4136,0x9689a0},
    {0x6d414b,0x968998},
    {0x6d4175,0x96a5c0},
    {0x6d417e,0x968950},
{0x7173a4,0x96d868},
    {0x53b97c,0xae2350},
    {0x53b988,0xae235c},
{0x90cfd6,0x00de2798},{0x90cfe1,0x00de1f60},
{0x90cfed,0x00aa2454},{0x90cff8,0x00de1f60},
{0x90d009,0x00de1f5c},{0x90d048,0x00970a70},
{0x946a15,0x00ad6c30},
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
static void w16(void*p,uint16_t v){memcpy(p,&v,2);}
int main(int argc,char**argv){
 if(argc!=3)die("usage: original output");map_image(argv[1]);put32(at(0xae2350),1);put32(at(0xae235c),10000);
 unsigned char*mem=VirtualAlloc(NULL,0x30000,MEM_COMMIT|MEM_RESERVE,PAGE_READWRITE);if(!mem)die("records");
 unsigned char*team=mem,*manager=mem+0x1000,*info=mem+0x2000,*own=mem+0x3000,*other=mem+0x4000,*fixture=mem+0x5000,*comp=mem+0x6000,*history=mem+0x7000,*match=mem+0x10000;
 put32(at(0xb74350),(uint32_t)(uintptr_t)history);
 FILE*out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x314d5446,196608,124};if(fwrite(header,4,3,out)!=3)die("header");
 unsigned short saved;__asm__ volatile("fnstcw %0":"=m"(saved));
 for(unsigned pc=0;pc<3;pc++){
  unsigned short cw=(unsigned short)(0x7f+(pc==0?0:pc==1?0x200:0x300));__asm__ volatile("fnclex;fldcw %0"::"m"(cw));
  for(unsigned j=0;j<65536;j++){
   uint32_t row[31]={0};row[0]=pc;float score=(float)((int)(j%89)-1)*0.125f;const uint32_t edge[]={0xbdcccccd,0x4125999a,0x40d99999,0x40d9999b,0,0x41200000};if((j&7)==0)memcpy(&score,&edge[(j>>3)%6],4);memcpy(row+1,&score,4);
   row[2]=(j*97)%10001;row[3]=(j*313)%10001;row[4]=(j*499)%10001;row[5]=(j*7)%21;row[6]=(j*73)%10001;row[7]=(j*37)%10001;row[8]=(j>>2)&1;row[9]=j%17==0?0xfffffffeu:72;row[10]=j%4;
   row[11]=(j&1)?0x1111:0;row[12]=(j%3)?0x1111:0;row[13]=(j%5)?0x2222:0;
   double count=j%13==0?0.0:(double)(1+j%997);double sum=count*6.0+(double)(j%997);memcpy(row+14,&sum,8);memcpy(row+16,&count,8);
   row[18]=(j>>7)&1;row[19]=(j>>6)&1;row[20]=j%11!=0;row[21]=j%7!=0;row[22]=(j*31)%10001;row[23]=(j*43)%10001;row[24]=(j*59)%10001;row[25]=j&1;
   memset(mem,0,0x7000);w16(team,(uint16_t)row[22]);w16(team+2,(uint16_t)row[23]);w16(team+4,(uint16_t)row[24]);put32(team+0x1b,row[20]?(uint32_t)(uintptr_t)manager:0);put32(manager+0x69,row[21]?(uint32_t)(uintptr_t)info:0);put32(manager+0x1a,row[11]);
   w16(info+8,(uint16_t)row[2]);w16(info+10,(uint16_t)row[3]);w16(info+12,(uint16_t)row[4]);put32(own+0x53,row[12]);w16(own+0x80,(uint16_t)row[7]);w16(other+0x80,(uint16_t)row[6]);
   put32(fixture,row[9]);put32(fixture+0x14,(uint32_t)(uintptr_t)comp);put32(fixture+0x1c,(uint32_t)(uintptr_t)(row[25]?other:own));put32(fixture+0x20,(uint32_t)(uintptr_t)(row[25]?own:other));fixture[0x40]=(unsigned char)row[8];fixture[0x3a]=(unsigned char)row[10];w16(comp+0x69,(uint16_t)row[5]);put32(comp+0x5d,row[13]);
   memcpy(history+0x10,&sum,8);memcpy(history+0x18,&count,8);memcpy(history+0x20,&sum,8);memcpy(history+0x28,&count,8);put32(match+0x4792,(uint32_t)(uintptr_t)fixture);w16(match+0x1d6,0x5a5a);w16(match+0x1d8,0x5a5a);
   put32(at(CRT_AT),0x12345678);put32(at(CURSOR_AT),0x76543210);put32(at(BIAS_AT),123);
   unsigned short before,after,top0,top1;__asm__ volatile("fnstcw %0;fnstsw %1":"=m"(before),"=m"(top0));
   typedef void(*FnM)(void*,void*,void*,void*,float,uint32_t,uint8_t);((FnM)at(0x6d3610))(team,own,other,fixture,score,row[18],(uint8_t)row[19]);
   typedef void(*FnC)(void*,uint32_t,float,uint32_t,uint8_t);((FnC)at(0x6d3de0))(match,row[25],score,row[18],(uint8_t)row[19]);
   __asm__ volatile("fnstcw %0;fnstsw %1":"=m"(after),"=m"(top1));if(before!=cw||after!=cw||((top0^top1)&0x3800))die("CW/TOP");
   if(get32(at(CRT_AT))!=0x12345678||get32(at(CURSOR_AT))!=0x76543210||get32(at(BIAS_AT))!=123)die("unexpected RNG");
   row[26]=(uint32_t)(int32_t)*(int16_t*)team;row[27]=(uint32_t)(int32_t)*(int16_t*)(team+2);row[28]=(uint32_t)(int32_t)*(int16_t*)(team+4);row[29]=(uint32_t)(int32_t)*(int16_t*)(match+0x1d6);row[30]=(uint32_t)(int32_t)*(int16_t*)(match+0x1d8);
   if(fwrite(row,4,31,out)!=31)die("row");
  }
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(out))die("close");fprintf(stderr,"cases196608 PC24/53/64 manager/team CW/TOP/no RNG PASS\n");return 0;
}
