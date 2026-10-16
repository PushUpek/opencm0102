#define main scaling_main
#include "main.c"
#undef main
static const uint32_t relocations[][2]={{0x600a9a,0xae2364},{0x600aba,0xb63c98},{0x600ace,0xb63c98},{0x600adb,0xb77c7a},{0x600ae7,0xb74c26},{0x600b47,0xb67a34},{0x600b50,0xae2364},{0x600ba7,0xb63c98},{0x600bd3,0xb63c98},{0x600c67,0xb67a34},{0x53b412,0xae23b4},{0x53b44e,0xae23a8},{0x53b4b1,0xb67a34},{0x53b4c4,0xae2350},{0x53b4d0,0xae235c},{0x540a19,0xb67a34},{0x540a2c,0xae235c},{0x540a32,0xae2350},{0x5fd491,0xb77c7a},{0x5fd49d,0xb74c26},{0x5fd4d8,0xae2364},{0x5fd578,0xb67a34},{0x5fd6d7,0xb77c7a},{0x5fd6e3,0xb74c26},{0x5fd722,0xae2364},{0x5fd7f5,0xb67a34},{0x5fe051,0xb77c7a},{0x5fe05d,0xb74c26},{0x5fe097,0xae2364},{0x5fe12c,0xb67a34},{0x53b969,0xb67a34},{0x53b97c,0xae2350},{0x53b988,0xae235c},{0x89834b,0xae2364},{0x898353,0xae235c},{0x898360,0xae2364},{0x89836a,0xae235c},{0x8983d8,0xb67a34},{0x8975fd,0xb67a34},{0x897641,0xae23bc}};

int main(int argc,char **argv) {
 if(argc!=3)die("usage");unsigned char *image=map_image(argv[1]);for(unsigned i=0;i<sizeof(relocations)/sizeof(*relocations);i++){uint32_t a;memcpy(&a,image+relocations[i][0]-0x400000,4);if(a!=relocations[i][1])die("graph operand");a=(uint32_t)image+a-0x400000;memcpy(image+relocations[i][0]-0x400000,&a,4);}
 const uint32_t base=0x10000000;uint32_t initialized=1;memcpy(image+0x6e23b4,&base,4);memcpy(image+0x6e23a8,&initialized,4);
 FILE *out=fopen(argv[2],"wb");if(!out)die("open");FlushInstructionCache(GetCurrentProcess(),image,0x700000);
 typedef void *(__cdecl *Parent)(void *);typedef int (__cdecl *Affiliate)(void *);
 for(int clubs=10;clubs<=200;clubs+=(clubs==10?90:100))for(int extra=0;extra<=5;extra+=(extra==0?1:4))for(int country=0;country<32;country++)for(int pattern=0;pattern<16;pattern++) {
  memcpy(image+0x6e235c,&clubs,4);memcpy(image+0x6e2350,&extra,4);
  int32_t ids[]={-2147483647-1,-1,0,clubs-extra-1,clubs-extra,clubs-extra+1,clubs-2*extra-1,clubs-2*extra,clubs-2*extra+1,clubs,2147483647,89,90,94,95,99},club=ids[pattern];
  uint32_t result=(uint32_t)((Parent)(image+0x13b3d0))(&country);
  uint32_t output[]={((Affiliate)(image+0x1409b0))(&club)!=0,(result-base)*1330626701u};if(fwrite(output,4,2,out)!=2)die("write");
 }
 if(fclose(out))die("close");VirtualFree(image,0,MEM_RELEASE);fprintf(stderr,"completed club parent\n");return 0;
}
