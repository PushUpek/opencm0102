#define main scaling_main
#include "main.c"
#undef main
typedef int (__cdecl *Helper)(void *,void *);
int main(int argc,char **argv) {
 if(argc!=3)die("usage: relation helpers original output");
 unsigned char *image=map_image(argv[1]);
 const unsigned addresses[]={0x547d60,0x547d30,0x547810,0x547840};
 unsigned char staff[128]={0};uint32_t relations[13]={0},objects[2]={7,7};
 FILE *out=fopen(argv[2],"wb");if(!out)die("open");
 for(unsigned mask=0;mask<4096;mask++)for(unsigned variant=0;variant<8;variant++)for(unsigned target=0;target<3;target++) {
  for(unsigned i=0;i<12;i++)relations[i+1]=(mask&(1u<<i))?(uint32_t)&objects[0]:((variant&4)?0:(uint32_t)&objects[1]);
  uint32_t ptr=(variant&2)?0:(uint32_t)relations;memcpy(staff+0x65,&ptr,4);
  void *s=(variant&1)?NULL:staff,*t=target?&objects[target-1]:NULL;
  for(unsigned group=0;group<4;group++) {
   Helper fn=(Helper)(image+addresses[group]-0x400000);
   uint32_t value=group<2?fn(s,t):fn(t,s);
   if(fwrite(&value,4,1,out)!=1)die("write");
  }
 }
 if(fclose(out))die("close");VirtualFree(image,0,MEM_RELEASE);fprintf(stderr,"completed relation helpers\n");return 0;
}
