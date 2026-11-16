/* Actual004A4850 constructors, bsearch and004AD1A0 comparator.
 * Original PE is privately mapped; exact operands are rebased after checking.
 * No game entrypoint, helper substitution or attachment to a live process. */
#define main unused_penalty_main
#include "main.c"
#undef main
static void put(void*p,unsigned off,uint32_t v){memcpy((unsigned char*)p+off,&v,4);}
static void relocate(unsigned char*image,uint32_t site,uint32_t target){uint32_t got;memcpy(&got,image+site-0x400000,4);if(got!=target)die("domestic operand");put(image,site-0x400000,(uint32_t)(image+target-0x400000));}
#ifndef DOMESTIC_LOOKUP_NO_MAIN
int main(int argc,char**argv){
 if(argc!=3)die("lookup usage");unsigned char*image=map_image(argv[1]);
 if(image[0xa4850]!=0x6a||image[0xad230]!=0x8b)die("lookup fingerprint");
 const uint32_t relocs[][2]={
#include "domestic_lookup_relocations.inc"
 };for(unsigned j=0;j<sizeof(relocs)/sizeof(*relocs);j++)relocate(image,relocs[j][0],relocs[j][1]);
 typedef void*(__attribute__((thiscall))*Lookup)(void*,void*);
 Lookup lookup=(Lookup)(image+0xa4850);
 FILE*f=fopen(argv[2],"wb");uint32_t header[]={0x314B4C44,8192,132};
 if(!f||fwrite(header,4,3,f)!=3)die("lookup header");
 for(unsigned j=0;j<8192;j++){
  uint32_t row[132]={0};unsigned char stats[0x56a]={0},entries[128][0x76]={0};
  unsigned count=j%129;row[0]=count;
  for(unsigned i=0;i<count;i++){row[2+i]=i*37+j%17;put(entries[i],0,row[2+i]);entries[i][0x72]=(unsigned char)i;}
  uint32_t club=count&&j%3?row[2+(j*13)%count]:100000+j;row[1]=club;
  put(stats,0xc,(uint32_t)entries);put(stats,0x14,count);stats[0x18]=255;
  void*result=lookup(stats,&club);row[130]=result?(uint32_t)(((unsigned char*)result-(unsigned char*)entries)/0x76):0xffffffff;
  row[131]=stats[0x18];if(row[131]!=255)die("lookup order mutated");
  if(fwrite(row,4,132,f)!=132)die("lookup row");
 }
 if(fclose(f))die("lookup close");return 0;
}
#endif
