#define main scaling_main
#include "main.c"
#undef main
typedef void (__attribute__((thiscall)) *Parent)(void *,signed char);
int main(int argc,char **argv) {
 if(argc!=3)die("usage: derived head/seed original output");
 unsigned char *image=map_image(argv[1]);uint32_t v;
 unsigned char object[512]={0},player[128]={0};v=(uint32_t)player;memcpy(object+0x6d,&v,4);
 const unsigned short modes[]={0x7f,0x27f,0x37f};
 FILE *out=fopen(argv[2],"wb");if(!out)die("open");
 memset(image+0x2eecb9,0x90,5);
 const uint32_t sites[]={0x6eecd7,0x6eecdd};for(int i=0;i<2;i++){uint32_t a;memcpy(&a,image+sites[i]-0x400000+2,4);a=(uint32_t)image+a-0x400000;memcpy(image+sites[i]-0x400000+2,&a,4);}
 const unsigned char stop[]={0x88,0x9e,0xe4,0x01,0,0,0x5f,0x5e,0x5d,0x5b,0x83,0xc4,8,0xc2,4,0};memcpy(image+0x2eecea,stop,sizeof(stop));
 FlushInstructionCache(GetCurrentProcess(),image,0x700000);
 for(int mode=0;mode<3;mode++)for(int raw=0;raw<256;raw++) {
  player[0xf]=(unsigned char)raw;
  unsigned short before,after;__asm__ volatile("fnstcw %0":"=m"(before));__asm__ volatile("fldcw %0"::"m"(modes[mode]));((Parent)(image+0x2eecb0))(object,0);__asm__ volatile("fnstcw %0":"=m"(after));__asm__ volatile("fldcw %0"::"m"(before));if(after!=modes[mode])die("cw changed");
  if(fwrite(object+0x1e4,1,1,out)!=1)die("write");
 }
 if(fclose(out))die("close");VirtualFree(image,0,MEM_RELEASE);fprintf(stderr,"completed derived_seed\n");return 0;
}
