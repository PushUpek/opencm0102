#define main scaling_main
#include "main.c"
#undef main
typedef int (__attribute__((thiscall)) *Row)(void *,void *,int);
typedef int8_t (__attribute__((thiscall)) *Select)(void *,void *,int,int);
static void exact(FILE *f,void *p,size_t n){if(fread(p,1,n,f)!=n)die("short live input");}
int main(int argc,char **argv) {
 if(argc!=4)die("usage: original input output");
 unsigned char *image=map_image(argv[1]);
 const uint32_t operands[]={0x8975fd,0x897641,0x89834b,0x898353,0x898360,0x89836a,0x8983d8,0x600a9a,0x600aba,0x600ace,0x600adb,0x600b47,0x600b50,0x600ba7,0x600bd3,0x600c67,0x540a19,0x540a2c,0x540a32,0x53b969,0x53b97c,0x53b988};
 for(unsigned i=0;i<sizeof(operands)/sizeof(*operands);i++){
  uint32_t a;memcpy(&a,image+operands[i]-0x400000,4);
  if(a<0x400000 || a>0xffffff)die("operand range");
  a=(uint32_t)image+a-0x400000;memcpy(image+operands[i]-0x400000,&a,4);
 }
 FILE *in=fopen(argv[2],"rb");if(!in)die("open live input");
 int32_t limits[3];uint32_t count;exact(in,limits,sizeof(limits));exact(in,&count,4);
 if(limits[0]<16 || limits[1]<1 || limits[1]>100000 || limits[2]<0 || limits[2]>limits[1]/2 || !count || count>1000000)die("input bounds");
 memcpy(image+0x6e2364,&limits[0],4);memcpy(image+0x6e235c,&limits[1],4);memcpy(image+0x6e2350,&limits[2],4);
 unsigned char *staff=calloc(count,110),*rows=calloc((size_t)limits[1]+32,145);
 if(!staff || !rows)die("live allocation");
 for(uint32_t i=0;i<count;i++)exact(in,staff+i*110,4);
 unsigned char ctx[0x610]={0},club[0x245]={0},human[110]={0};
 uint32_t v=(uint32_t)rows;memcpy(ctx+0x601,&v,4);v=(uint32_t)staff;memcpy(image+0x6e23bc,&v,4);
 FILE *out=fopen(argv[3],"wb");if(!out)die("open live output");
 FlushInstructionCache(GetCurrentProcess(),image+0x13b900,0x360000);
 for(unsigned c=0;c<4;c++) {
  int32_t fields[5];unsigned char data[145];exact(in,fields,sizeof(fields));exact(in,data,sizeof(data));
  int32_t club_id=fields[0],human_id=fields[1],present=fields[2],alternate=fields[3],row=fields[4];
  if(club_id<0 || club_id>=limits[1]-2*limits[2] || row<0 || row>=limits[1]+32 || present<0 || present>1 || alternate<0 || alternate>1)die("live case bounds");
  for(int i=0;i<20;i++){int32_t index;memcpy(&index,data+2+i*4,4);if(index!=-1 && (index<0 || (uint32_t)index>=count))die("live staff index");}
  memcpy(club,&club_id,4);memcpy(human,&human_id,4);v=present?(uint32_t)human:0;memcpy(club+0xcf,&v,4);
  memcpy(rows+row*145,data,145);
  int32_t actual_row=((Row)(image+0x4982b0))(ctx,club,alternate);
  if(actual_row!=row)die("original row disagrees with captured plan");
  int8_t slot=((Select)(image+0x497590))(ctx,club,alternate,0);
  if(fwrite(&actual_row,4,1,out)!=1 || fwrite(&slot,1,1,out)!=1)die("live output write");
 }
 if(fgetc(in)!=EOF)die("trailing live input");
 fclose(in);if(fclose(out))die("close live output");
 free(staff);free(rows);VirtualFree(image,0,MEM_RELEASE);
 fprintf(stderr,"completed live source selector 4\n");return 0;
}
