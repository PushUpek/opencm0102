/* Original006E0FE0 including actual00717410/006C38C0 and CRT FTOL. */
#define main unused_penalty_main
#include "main.c"
#undef main
static void put16(unsigned char*p,int at,uint16_t v){memcpy(p+at,&v,2);}
static void put32(unsigned char*p,int at,uint32_t v){memcpy(p+at,&v,4);}
static int sort_cases(unsigned char*image,const char*path){
 typedef int(__cdecl *Compare)(void*,void*);
 typedef void(__cdecl *Sort)(void*,unsigned,unsigned,Compare);
 Compare compare=(Compare)(image+0x2e0fe0);Sort sort=(Sort)(image+0x545333);
 static unsigned char matches[20][65536],players[20][446],aux[20][70];
 const uint16_t roles[]={0,1,2,4,8,16,32,64};
 FILE*f=fopen(path,"wb");uint32_t header[]={0x32504343,12288,648};if(!f||fwrite(header,4,3,f)!=3)die("coach sort header");
 unsigned short saved;__asm__ volatile("fnstcw %0":"=m"(saved));
 for(unsigned precision=0;precision<3;precision++){
  unsigned short cw=(unsigned short)(0x7f+(precision==0?0:precision==1?0x200:0x300));__asm__ volatile("fnclex;fldcw %0"::"m"(cw));
  for(unsigned j=0;j<4096;j++){
   uint32_t row[162]={precision,9+j%12};void*ptrs[20];
   for(unsigned i=0;i<20;i++){
    unsigned k=j*31+i*97;uint32_t*w=row+2+i*7;
    w[0]=1;w[1]=k%13!=0;w[2]=k%7==0?254:0;w[3]=roles[(k/7)%8];w[4]=k%23;w[5]=(uint16_t)(j%5==0?0:(int16_t)(k*97));
    float energy=j%5==0?9000.0f:(float)(int16_t)(k*31)*0.25f+9000.0f;memcpy(w+6,&energy,4);
    memset(players[i],0,446);players[i][0x19]=(unsigned char)w[2];
    put16(players[i],0x35,(uint16_t)w[5]);put32(players[i],0x4d,w[6]);put32(players[i],0x19e,(uint32_t)matches[i]);
    put32(players[i],0x6d,w[1]?(uint32_t)aux[i]:0);aux[i][0xf]=(unsigned char)w[4];
    put32(matches[i],0x8ebc,(uint32_t)(matches[i]+0x930f));put16(matches[i],0x930f,(uint16_t)w[3]);ptrs[i]=players[i];
   }
   unsigned short top0,top1,after;__asm__ volatile("fnstsw %0":"=m"(top0));sort(ptrs,row[1],4,compare);__asm__ volatile("fnstsw %0;fnstcw %1":"=m"(top1),"=m"(after));
   if(after!=cw||((top0^top1)&0x3800))die("coach sort CW/TOP");
   for(unsigned i=0;i<row[1];i++){unsigned found=0;for(unsigned k=0;k<20;k++)if(ptrs[i]==players[k]){row[142+i]=k+1;found=1;break;}if(!found)die("coach sort pointer");}
   if(fwrite(row,4,162,f)!=162)die("coach sort row");
  }
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(f))die("coach sort close");return 0;
}
int main(int argc,char**argv){
 if(argc!=3&&argc!=4)die("usage: coach comparator original output [sort]");
 unsigned char*image=map_image(argv[1]);
 if(image[0x2e0fe0]!=0x8b||image[0x317410]!=0x8b||image[0x545640]!=0x55)die("coach fingerprint");
 if(argc==4)return sort_cases(image,argv[2]);
 typedef int(__cdecl *Compare)(void*,void*);Compare compare=(Compare)(image+0x2e0fe0);
 static unsigned char arena[65536],players[2][446],aux[2][70];
 put32(arena,0x8ebc,(uint32_t)(arena+0x930f));
 FILE*f=fopen(argv[2],"wb");uint32_t header[]={0x31504343,196608,64};
 if(!f||fwrite(header,4,3,f)!=3)die("coach header");
 const uint16_t roles[]={0,1,2,4,8,16,32,64};
 unsigned short saved;__asm__ volatile("fnstcw %0":"=m"(saved));
 for(unsigned precision=0;precision<3;precision++){
  unsigned short cw=(unsigned short)(0x7f+(precision==0?0:precision==1?0x200:0x300));
  __asm__ volatile("fnclex;fldcw %0"::"m"(cw));
  for(unsigned j=0;j<65536;j++){
   uint32_t row[16]={precision};void*ptrs[2];
   for(unsigned side=0;side<2;side++){
    unsigned k=j+(side?193:0);uint32_t*w=row+1+side*7;
    w[0]=k%11!=0;w[1]=k%13!=0;w[2]=k%7==0?254:side;w[3]=roles[(k/7)%8];w[4]=k%23;w[5]=(uint16_t)(k*97);
    float energy=(float)(int16_t)(k*31)*0.25f+9000.0f;memcpy(w+6,&energy,4);
    memset(players[side],0,446);players[side][0x19]=(unsigned char)w[2];players[side][0x27]=0;
    put16(players[side],0x35,(uint16_t)w[5]);put32(players[side],0x4d,w[6]);
    put32(players[side],0x19e,(uint32_t)arena);put32(players[side],0x6d,w[1]?(uint32_t)aux[side]:0);
    aux[side][0xf]=(unsigned char)w[4];put16(arena,0x930f+side*2,(uint16_t)w[3]);
    ptrs[side]=w[0]?players[side]:0;
   }
   unsigned short before,after,top0,top1;__asm__ volatile("fnstcw %0;fnstsw %1":"=m"(before),"=m"(top0));
   row[15]=(uint32_t)compare(ptrs,ptrs+1);
   __asm__ volatile("fnstcw %0;fnstsw %1":"=m"(after),"=m"(top1));
   if(before!=cw||after!=cw||((top0^top1)&0x3800))die("coach CW/TOP");
   if(fwrite(row,4,16,f)!=16)die("coach row");
  }
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(f))die("coach close");return 0;
}
