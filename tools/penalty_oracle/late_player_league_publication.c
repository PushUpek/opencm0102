/* Extended original006D26B0 oracle: raw classification IDs and first/second
 * non-NULL quality links. Includes the unchanged baseline image/RNG loader. */
#define main baseline_publication_main
#include "late_player_publication.c"
#undef main
static void league_rebase(uint32_t site,uint32_t expected){
 if(get32(at(site))!=expected)die("league operand fingerprint");
 put32(at(site),REBASE+expected-IMAGE_BASE);
}
static void league_patch_code(void){
 league_rebase(0x94606f,0xde2f84);league_rebase(0x94607c,0xad6c28);
 league_rebase(0x9461f5,0xad6c20);
 league_rebase(0x6d348d,0x6d35f4);
 for(unsigned i=0;i<5;i++){uint32_t site=0x6d35f4+4*i,v=get32(at(site));if(v<0x6d3491||v>0x6d3525)die("quality switch target");league_rebase(site,v);}
 const uint32_t sites[]={0x76d94c,0x76d956,0x76d95e,0x76d966,0x76d96e,0x76d976,0x76d97e,0x76d986,0x76d98e};
 const uint32_t ids[]={0x9cf79c,0x9cf7a0,0x9cf7a4,0x9cf7a8,0x9cf7ac,0x9cf790,0x9cf8a0,0x9cf78c,0x9cf964};
 for(unsigned i=0;i<9;i++){league_rebase(sites[i],ids[i]);put32(at(ids[i]),1000+i);}
}
int main(int argc,char**argv){
 if(argc!=4)die("usage: original table output");map_image(argv[1]);league_patch_code();
 put32(at(0xb74318),0);put32(at(0xae2350),1);put32(at(0xae235c),10000);
 FILE*t=fopen(argv[2],"rb");if(!t||fread(at(TABLE_AT),1,204000,t)!=204000)die("table");fclose(t);
 unsigned char*start=at(0x90cfc0);if(memcmp(start,"\x51\x56\x8b\x74\x24\x0c",6))die("RNG prologue");
 rng_tail=at(0x90cfc6);start[0]=0xe9;put32(start+1,(uint32_t)((unsigned char*)trace_rng_wrapper-start-5));start[5]=0x90;
 unsigned char*mem=VirtualAlloc(NULL,0x40000,MEM_COMMIT|MEM_RESERVE,PAGE_READWRITE);if(!mem)die("records");
 unsigned char*flags=mem,*staff=mem+0x1000,*info=mem+0x2000,*own=mem+0x3000,*other=mem+0x4000,*fixture=mem+0x6000,*comp=mem+0x7000,*history=mem+0x8000,*match=mem+0x9000;
 put32(at(0xb74350),(uint32_t)(uintptr_t)history);
 put32(at(0xae1050),(uint32_t)(uintptr_t)(mem+0x10000));put32(at(0xae2364),1);put32(at(0xae2d0c),(uint32_t)(uintptr_t)(mem+0x11000));
 FILE*out=fopen(argv[3],"wb");if(!out)die("output");uint32_t header[]={0x3240504c,196608,172};if(fwrite(header,4,3,out)!=3)die("header");
 unsigned short saved;__asm__ volatile("fnstcw %0":"=m"(saved));
 for(unsigned pc=0;pc<3;pc++){
  unsigned short cw=(unsigned short)(0x7f+(pc==0?0:pc==1?0x200:0x300));__asm__ volatile("fnclex;fldcw %0"::"m"(cw));
  for(unsigned j=0;j<65536;j++){
   uint32_t row[43]={0};row[0]=pc;float score=(float)(j%21)*0.5f;memcpy(row+1,&score,4);
   row[2]=(j>>5)&15;row[3]=(j*7)%21;row[4]=(j>>2)&1;row[5]=j%17==0?0xfffffffeu:72;row[6]=j%4;row[7]=(j*73)%10001;
   row[8]=(j&1)?0x1111:0;row[9]=(j%3)?0x1111:0;row[10]=(j%5)?0x2222:0;
   row[11]=(j*97)%10001;row[12]=(j*313)%10001;row[13]=(j*499)%10001;row[14]=(j*17)%201;row[15]=(j>>4)%21;row[16]=(j>>8)%21;
   const unsigned activity[]={0,7499,7500,7501,8000,9000,10000};row[17]=activity[j%7];
   double count=j%13==0?0.0:(double)(1+j%997);double sum=count*6.0+(double)(j%997);memcpy(row+18,&sum,8);memcpy(row+20,&count,8);
   row[22]=(j>>7)&1;row[23]=(j>>6)&1;row[24]=j*1664525u+1013904223u;row[25]=(j*79)%51000;row[26]=(j*3)%32768;row[27]=j%3?123:0xffffffffu;
   row[37]=j%128;row[38]=(j*137)%10001;row[39]=((j>>9)&15)*16+(j&15);row[40]=(j>>1)&1;row[41]=j%3?9999:1000+(j>>5)%9;row[42]=(j>>7)%3;
   memset(mem,0,0x8000);put32(staff+0x61,(uint32_t)(uintptr_t)info);put32(staff+0x1a,row[8]);staff[0x58]=(unsigned char)row[15];
   put32(own+0x53,row[9]);w16(other+0x80,(uint16_t)row[7]);put32(fixture,row[5]);put32(fixture+0x14,(uint32_t)(uintptr_t)comp);fixture[0x40]=(unsigned char)row[4];fixture[0x3a]=(unsigned char)row[6];
   w16(comp+0x69,(uint16_t)row[3]);put32(comp+0x5d,row[10]);w16(info+9,(uint16_t)row[11]);w16(info+0xb,(uint16_t)row[12]);w16(info+0xd,(uint16_t)row[13]);w16(info+5,(uint16_t)row[14]);
   flags[0xc]=(row[2]&1)!=0;flags[0x10]=(row[2]&2)!=0;flags[0xd]=(row[2]&4)!=0;flags[0x23]=(row[2]&8)!=0;flags[0x17]=(unsigned char)row[16];w16(flags+0x35,(uint16_t)row[17]);put32(flags+0x19e,(uint32_t)(uintptr_t)match);put32(match+0x477a,row[27]);
   staff[0x18]=(unsigned char)row[37];w16(own+0x80,(uint16_t)row[38]);put32(comp,row[41]);put32(at(0xb74318),row[40]);
   put32(mem+0x10000,row[42]?(uint32_t)(uintptr_t)(mem+0x12000):0);put32(mem+0x11000,0);put32(mem+0x11004,row[42]==2?1:0xffffffffu);
   memset(mem+0x12000,0,160);put32(mem+0x12004,row[42]==1?0:1);put32(mem+0x12054,0);mem[0x1204f]=(unsigned char)row[39];mem[0x1209f]=(unsigned char)row[39];
   memcpy(history+0x10,&sum,8);memcpy(history+0x18,&count,8);memcpy(history+0x20,&sum,8);memcpy(history+0x28,&count,8);
   put32(at(CRT_AT),row[24]);put32(at(CURSOR_AT),(uint32_t)(uintptr_t)at(TABLE_AT)+row[25]*4);put32(at(BIAS_AT),row[26]);put32(at(BIAS_TABLE_AT),(uint32_t)(uintptr_t)at(BIAS_TABLE2_AT));
   trace_count=0;trace_hash=2166136261u;unsigned short before,after,top0,top1;__asm__ volatile("fnstcw %0;fnstsw %1":"=m"(before),"=m"(top0));
   typedef void(*Fn)(void*,void*,void*,void*,void*,float,uint32_t,uint8_t);((Fn)at(0x6d26b0))(flags,staff,own,other,fixture,score,row[22],(uint8_t)row[23]);
   __asm__ volatile("fnstcw %0;fnstsw %1":"=m"(after),"=m"(top1));if(before!=cw||after!=cw||((top0^top1)&0x3800))die("CW/TOP");
   row[28]=(uint32_t)(int32_t)*(int16_t*)(flags+0x47);row[29]=(uint32_t)(int32_t)*(int16_t*)(flags+0x49);row[30]=(uint32_t)(int32_t)*(int16_t*)(flags+0x4b);row[31]=flags[0x17];row[32]=get32(at(CRT_AT));row[33]=(get32(at(CURSOR_AT))-(uint32_t)(uintptr_t)at(TABLE_AT))/4;row[34]=get32(at(BIAS_AT));row[35]=trace_count;row[36]=trace_hash;
   if(fwrite(row,4,43,out)!=43)die("row");
  }
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(out))die("close");fprintf(stderr,"league cases196608 PC24/53/64 CW/TOP PASS\n");return 0;
}
