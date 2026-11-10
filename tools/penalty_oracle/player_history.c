/* Real007C1E30 ->007C3920 ->007C2150, regular history kinds1..6. */
#define main unused_penalty_main
#include "main.c"
#undef main
static void wr(void*p,uint32_t v){memcpy(p,&v,4);}
static void relocate(unsigned char*image,unsigned at,unsigned expected){
 uint32_t value;memcpy(&value,image+at-0x400000,4);if(value!=expected)die("history relocation fingerprint");
 wr(image+at-0x400000,(uint32_t)(image+expected-0x400000));
}
int main(int argc,char**argv){
 if(argc!=3&&argc!=4)die("usage: history original output [fixture]");unsigned char*image=map_image(argv[1]);
 relocate(image,0x7c1ec1,0xae236c);
 relocate(image,0x7c21a9,0x7c254c);relocate(image,0x7c3983,0x7c3a28);
 for(unsigned i=0;i<22;i++){
  uint32_t value;memcpy(&value,image+0x3c254c+i*4,4);if(value<0x7c21ad||value>0x7c253c)die("history value jump table");relocate(image,0x7c254c+i*4,value);
 }
 for(unsigned i=0;i<6;i++)relocate(image,0x7c3a28+i*4,0x7c3987+(i==0?0:i*5-1));
 const unsigned constants[]={0x968960,0x968970,0x96d61c,0x96b004,0x968940};unsigned rewritten=0;
 for(unsigned at=0x3c1e30;at+4<=0x3c254c;at++){
  uint32_t value;memcpy(&value,image+at,4);
  for(unsigned i=0;i<sizeof(constants)/sizeof(constants[0]);i++)if(value==constants[i]){wr(image+at,(uint32_t)(image+value-0x400000));rewritten++;at+=3;break;}
 }
 if(rewritten!=13)die("history constant count");
 wr(image+0x6e236c,8);
 typedef long double(__attribute__((thiscall))*Query)(void*,void*,int,int,float);
 typedef void*(__attribute__((thiscall))*Lookup)(void*,void*,int);
 Query query=(Query)(image+0x3c1e30);Lookup lookup=(Lookup)(image+0x3c3920);
 unsigned char manager[64]={0},indices[39],records[6*32],info[70]={0};
 wr(manager+4,(uint32_t)records);wr(manager+0x30,(uint32_t)indices);
 const unsigned fields[]={1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,20,21,22};
 const uint32_t fallback[]={0,0x3faccccd,0x40d00000,0x40d9999a};
 uint32_t header[]={0x31485350,196608,72},rng=0x7c1e30;
 FILE*fixture=argc==4?fopen(argv[3],"rb"):NULL;
 if(argc==4){if(!fixture||fread(header,4,3,fixture)!=3||header[0]!=0x31485350||header[2]!=72||header[1]%3||header[1]>196608)die("history fixture header");}
 FILE*f=fopen(argv[2],"wb");if(!f||fwrite(header,4,3,f)!=3)die("history header");
 unsigned short saved;__asm__ volatile("fnstcw %0":"=m"(saved));
 for(unsigned pc=0;pc<3;pc++){
  unsigned short cw=(unsigned short)(0x7f+(pc==0?0:pc==1?0x200:0x300));__asm__ volatile("fnclex;fldcw %0"::"m"(cw));
  for(unsigned j=0;j<header[1]/3;j++){
   unsigned char row[72]={0};uint32_t data[]={pc,j%17==0?8:j%8,8,1+(j/21)%6,fields[j%21],j%7!=0,fallback[(j/7)%4]};memcpy(row,data,28);
   for(unsigned i=0;i<32;i++){rng=rng*1664525+1013904223;row[28+i]=(unsigned char)(rng>>16);}
   // Explicitly exercise0,19,20 and255 appearance boundaries as well as all bytes.
   if(j%8==0)row[28]=0;else if(j%8==1)row[28]=19;else if(j%8==2)row[28]=20;else if(j%8==3)row[28]=255;
   if(fixture){if(fread(row,1,72,fixture)!=72)die("history fixture row");memcpy(data,row,28);if(data[0]!=pc||data[3]<1||data[3]>6||data[4]<1||data[4]>22||data[4]==19||data[1]>1000000||data[2]>1000000)die("history fixture domain");}
   wr(image+0x6e236c,data[2]);wr(manager+0x30,(uint32_t)indices-data[1]*39);
   memset(indices,0xff,sizeof(indices));memset(records,0xa5,sizeof(records));wr(info,data[1]);
   if(data[1]<data[2]){wr(indices+(data[3]-1)*4,data[5]?data[3]-1:(uint32_t)-2);memcpy(records+(data[3]-1)*32,row+28,32);
    void*actual=lookup(manager,info,(int)data[3]);if(actual!=(data[5]?records+(data[3]-1)*32:NULL))die("history lookup pointer");}
   float base;memcpy(&base,data+6,4);unsigned short before,after,top0,top1;__asm__ volatile("fnstcw %0;fnstsw %1":"=m"(before),"=m"(top0));
   long double result=query(manager,info,(int)data[3],(int)data[4],base);memcpy(row+60,&result,10);
   __asm__ volatile("fnstcw %0;fnstsw %1":"=m"(after),"=m"(top1));if(before!=cw||after!=cw||((top0^top1)&0x3800))die("history CW/TOP");
   if(memcmp(records+(data[3]-1)*32,row+28,32)&&data[1]<data[2])die("history mutated row");
   if(fwrite(row,1,72,f)!=72)die("history row");
  }
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(f))die("history close");if(fixture&&(fgetc(fixture)!=EOF||fclose(fixture)))die("history fixture trailing bytes");return 0;
}
