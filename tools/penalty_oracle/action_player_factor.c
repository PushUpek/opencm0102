/* Complete original 007165B0, including both real ftol calls and RET4. */
#define main unused_penalty_main
#include "main.c"
#undef main
static unsigned char *image;
static void *va(uint32_t a){return image+a-0x400000;}
static void relocate(uint32_t site,uint32_t target){uint32_t old,value=(uint32_t)va(target);memcpy(&old,va(site),4);if(old!=target)die("relocation fingerprint");memcpy(va(site),&value,4);}
int main(int argc,char **argv){
 if(argc!=3)return 1;image=map_image(argv[1]);
 uint32_t sites[]={0x7165cf,0x7165dc,0x7165e8,0x716603,0x71660d,0x716619,0x71661f};
 uint32_t targets[]={0x967898,0x969040,0x968e18,0x967898,0x969040,0x9688a0,0x968968};
 for(unsigned i=0;i<7;i++)relocate(sites[i],targets[i]);
 const uint32_t fields[]={0,0x80000000,0x2f800000,0xaf800000,0x3e800000,0xbe800000,0x3f800000,0xbf800000,0x3dcccccd,0xbdcccccd,0x42040000,0xc2040000,0x42480000,0xc2480000,0x42c80000,0xc2c80000,0x47000000,0xc7000000,0x42c7ffff,0x42c80001,0x4247ffff,0x42480001,0x3f7fffff,0x3f800001,0x41c7ffff,0x41c80001,0x42800000,0x42aa0000,0x42aa0001,0xc2aa0001,0x3a800000,0xba800000};
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x31465041,73728,24};fwrite(header,4,3,out);
 unsigned short modes[]={0x007f,0x027f,0x037f},saved;__asm__ volatile("fnstcw %0":"=m"(saved));
 for(uint32_t k=0;k<73728;k++){
  uint32_t alias=k/256%3,pc=k/768%3,field=fields[k/2304],row[6]={k,pc,field,k%256,alias,0};
  unsigned char player[448];memset(player,0xa5,sizeof(player));memcpy(player+0x1a2,&field,4);player[0xff]=(unsigned char)k;
  uint32_t target=alias==0?0:0x12345678,arg=alias==0?0:alias==1?target:0x87654321;memcpy(player+0x1a6,&target,4);
  unsigned char before[448];memcpy(before,player,sizeof(player));unsigned short cw=modes[pc],after,sw0,sw1;
  __asm__ volatile("fldcw %0"::"m"(cw));
  __asm__ volatile("fnstsw %0":"=m"(sw0));
  typedef int (__attribute__((thiscall)) *Fn)(void*,uint32_t);
  row[5]=(uint32_t)((Fn)va(0x7165b0))(player,arg);
  __asm__ volatile("fnstcw %0; fnstsw %1":"=m"(after),"=m"(sw1));
  if(cw!=after||((sw0^sw1)&0x3800)||memcmp(before,player,sizeof(player)))die("CW/TOP or player writes");
  if(fwrite(row,sizeof(row),1,out)!=1)die("write");
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(out))die("close");VirtualFree(image,0,MEM_RELEASE);return 0;
}
