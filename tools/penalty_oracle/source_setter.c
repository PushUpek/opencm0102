#define main scaling_main
#include "main.c"
#undef main
typedef int (__attribute__((thiscall)) *Row)(void *,void *,int);
typedef int (__attribute__((thiscall)) *Set)(void *,void *,int,int);
int main(int argc,char **argv) {
 if(argc!=3)die("usage: source selector original output");
 unsigned char *image=map_image(argv[1]);
 const uint32_t operands[]={0x8975fd,0x897641,0x89834b,0x898353,0x898360,0x89836a,0x8983d8,0x600a9a,0x600aba,0x600ace,0x600adb,0x600b47,0x600b50,0x600ba7,0x600bd3,0x600c67,0x540a19,0x540a2c,0x540a32,0x53b969,0x53b97c,0x53b988};
 for(unsigned i=0;i<sizeof(operands)/sizeof(*operands);i++){uint32_t a;memcpy(&a,image+operands[i]-0x400000,4);a=(uint32_t)image+a-0x400000;memcpy(image+operands[i]-0x400000,&a,4);}
 uint32_t v=16;memcpy(image+0x6e2364,&v,4);v=100;memcpy(image+0x6e235c,&v,4);v=5;memcpy(image+0x6e2350,&v,4);
 unsigned char ctx[0x610]={0},club[0x250]={0},human[128]={0},rows[132*145],staff[32*110]={0};
 v=(uint32_t)rows;memcpy(ctx+0x601,&v,4);v=(uint32_t)staff;memcpy(image+0x6e23bc,&v,4);
 for(int j=0;j<32;j++){int32_t id=j*101-500;memcpy(staff+j*110,&id,4);}
 FlushInstructionCache(GetCurrentProcess(),image+0x13b900,0x360000);
 Row get_row=(Row)(image+0x4982b0);Set set=(Set)(image+0x497760);
 const int alternates[]={0,1,255},fallbacks[]={0,1,-1,(-2147483647-1)};
 FILE *out=fopen(argv[2],"wb");if(!out)die("open");unsigned count=0;
 for(int profile=0;profile<32;profile++)for(int path=0;path<7;path++)for(int ai=0;ai<3;ai++)for(int fi=0;fi<20;fi++)for(int pattern=0;pattern<25;pattern++) {
  int32_t club_id=path==2?90:path==3?95:path==5?4:path==6?94:3;memcpy(club,&club_id,4);
  int32_t hid=path==4?-1:profile;memcpy(human,&hid,4);v=(path==0||path==5)?0:(uint32_t)human;memcpy(club+0xcf,&v,4);
  for(int r=0;r<132;r++) {
   int target_index=pattern==24?0:r%32,other=(target_index+1)%32;int32_t target=target_index*101-500;memcpy(rows+r*145+0x52,&target,4);
   for(int slot=0;slot<20;slot++) {
    int32_t index=pattern==21?-1:other;
    if(pattern<20 && slot==(pattern+r)%20)index=target_index;
    if(pattern==22 && (slot==0||slot==19))index=target_index;
    if(pattern==23 && slot==19)index=target_index;
    if(pattern==24 && slot==0)index=0;
    memcpy(rows+r*145+2+slot*4,&index,4);
   }
  }
  int32_t row=get_row(ctx,club,alternates[ai]);int result=set(ctx,club,fi,alternates[ai]);int32_t target=-12345;if(row>=0)memcpy(&target,rows+row*145+0x52,4);
  if(fwrite(&row,4,1,out)!=1 || fwrite(&result,4,1,out)!=1 || fwrite(&target,4,1,out)!=1)die("write");count++;
 }
 if(fclose(out))die("close");VirtualFree(image,0,MEM_RELEASE);fprintf(stderr,"completed source setter %u\n",count);return 0;
}
