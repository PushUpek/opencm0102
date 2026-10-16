#define main scaling_main
#include "main.c"
#undef main
static void rebase_data(unsigned char *image,uint32_t start,uint32_t end,uint32_t old,unsigned expected) {
 unsigned count=0;uint32_t address=(uint32_t)image+old-0x400000;
 for(uint32_t p=start;p+4<=end;p++){uint32_t value;memcpy(&value,image+p-0x400000,4);if(value==old){memcpy(image+p-0x400000,&address,4);count++;p+=3;}}
 if(count!=expected)die("relocation count");
}

static int (__cdecl *original_bounded)(int);
static uint32_t draw_count;
static int32_t draw_bounds[2],draw_values[2];
static int __cdecl capture_bounded(int bound) {
 int value=original_bounded(bound);if(draw_count>=2)die("too many draws");draw_bounds[draw_count]=bound;draw_values[draw_count]=value;draw_count++;return value;
}
typedef void (__attribute__((thiscall)) *Fragment)(void *);
int main(int argc,char **argv) {
 if(argc!=3)die("usage: trait-draws original output");
 unsigned char *image=map_image(argv[1]);
 const unsigned char prologue[]={0x83,0xec,0x54,0x53,0x55,0x56,0x57,0x8b,0xf1,0x8b,0xae,0xa2,0x01,0,0,0xe9};
 unsigned char *q=image+0x2ec010;memcpy(q,prologue,sizeof(prologue));q+=sizeof(prologue);uint32_t v=(uint32_t)(image+0x2ee503)-(uint32_t)(q+4);memcpy(q,&v,4);
  rebase_data(image,0x9469fa,0x946a23,0xad6c30,3);
 rebase_data(image,0x90cfc0,0x90d126,0xde1f60,7);
 rebase_data(image,0x90cfc0,0x90d126,0xde2798,2);
 rebase_data(image,0x90cfc0,0x90d126,0xde1f5c,3);
 rebase_data(image,0x90cfc0,0x90d126,0xaa2454,4);
 rebase_data(image,0x90cfc0,0x90d126,0xad4130,2);
 rebase_data(image,0x90cfc0,0x90d126,0x970a70,1);

 original_bounded=(void *)(image+0x50cfc0);
 const uint32_t calls[]={0x6ee59e,0x6ee6af};for(int i=0;i<2;i++){v=(uint32_t)capture_bounded-(uint32_t)(image+calls[i]-0x400000+5);memcpy(image+calls[i]-0x400000+1,&v,4);}
 const uint32_t sites[]={0x6ee53a,0x6ee54c,0x6ee55e,0x6ee570,0x6ee582,0x6ee594,0x6ee5b7,0x6ee5c9,0x6ee5db,0x6ee5ed,0x6ee5ff,0x6ee611,0x6ee64b,0x6ee65d,0x6ee66f,0x6ee681,0x6ee693,0x6ee6a5,0x6ee6c8,0x6ee6da,0x6ee6ec,0x6ee6fe,0x6ee710,0x6ee722};
 for(unsigned i=0;i<sizeof(sites)/sizeof(*sites);i++){uint32_t a;memcpy(&a,image+sites[i]-0x400000+2,4);if(a!=0x96d38c&&a!=0x96a32c&&a!=0x96b014)die("factor");a=(uint32_t)image+a-0x400000;memcpy(image+sites[i]-0x400000+2,&a,4);}
 unsigned char object[512]={0},staff[128]={0},link[80]={0},other[128]={0};v=(uint32_t)staff;memcpy(object+0x69,&v,4);v=(uint32_t)link;memcpy(object+0x1a2,&v,4);
 const uint32_t ends[]={0x6ee61d,0x6ee72e};unsigned char saved[2][32];for(int i=0;i<2;i++)memcpy(saved[i],image+ends[i]-0x400000,32);
 const unsigned short modes[]={0x7f,0x27f,0x37f};
 const uint32_t flags_list[]={0,0x20000,0x40,0x20040,0x40000,0x60040,0x60000,0x40040};
 const signed char a_values[]={-128,4,5,19,20,24,25,127},b_values[]={-128,5,6,127,1,0,9,10},d_values[]={-128,9,10,127};
 const int16_t strengths[]={-32768,5249,5250,5251,32767,0};
 const uint32_t bits[]={0,0x80000000,0x37800000,0xb7800000,0x3f800001,0xbf800001,0x41800001,0xc1800001,0x47800000,0xc7800000,0x4b000001,0xcb000001};
 FILE *out=fopen(argv[2],"wb");if(!out)die("open");
 for(int phase=0;phase<2;phase++) {
  for(int i=0;i<2;i++)memcpy(image+ends[i]-0x400000,saved[i],32);
  const unsigned char epilogue[]={0x5f,0x5e,0x5d,0x5b,0x83,0xc4,0x54,0xc3};memcpy(image+ends[phase]-0x400000,epilogue,sizeof(epilogue));FlushInstructionCache(GetCurrentProcess(),image,0x700000);
  for(int mode=0;mode<3;mode++)for(int profile=0;profile<32;profile++)for(int pattern=0;pattern<8;pattern++)for(int raw=0;raw<256;raw++) {
   uint32_t flags=flags_list[pattern];memcpy(link+0x45,&flags,4);
   signed char a=a_values[raw%8],b=b_values[profile%8],d=d_values[pattern%4];staff[0x5a]=(unsigned char)a;staff[0x5b]=(unsigned char)b;staff[0x5d]=(unsigned char)d;
   int has_other=(a<5&&b<6&&d<10&&(flags&0x20040))||raw%2;v=has_other?(uint32_t)other:0;memcpy(staff+0x61,&v,4);memcpy(other+0xd,&strengths[(raw/8)%6],2);
   for(int j=0;j<34;j++){v=bits[(raw+j+profile)%12];memcpy(object+0x71+j*4,&v,4);}
   uint32_t seed=(uint32_t)raw*2654435761u+(uint32_t)profile,index=(raw*199+profile*17)%51000;if(raw%4==0)index=50999;else if(raw%4==1)index=50998;else if(raw%4==2)index=0;
   memcpy(image+0x6d6c30,&seed,4);v=(uint32_t)(image+0x6a2454)+index*4;memcpy(image+0x9e1f60,&v,4);v=(uint32_t)(image+0x6d4130);memcpy(image+0x9e2798,&v,4);v=seed&32767;memcpy(image+0x9e1f5c,&v,4);
   draw_count=0;memset(draw_bounds,0,sizeof(draw_bounds));memset(draw_values,0,sizeof(draw_values));
   unsigned short before,after;__asm__ volatile("fnstcw %0":"=m"(before));__asm__ volatile("fldcw %0"::"m"(modes[mode]));((Fragment)(image+0x2ec010))(object);__asm__ volatile("fnstcw %0":"=m"(after));__asm__ volatile("fldcw %0"::"m"(before));if(after!=modes[mode])die("cw changed");
   uint32_t result[42];memcpy(result,object+0x71,136);memcpy(result+34,image+0x6d6c30,4);memcpy(&v,image+0x9e1f60,4);result[35]=(v-(uint32_t)(image+0x6a2454))/4;memcpy(result+36,image+0x9e1f5c,4);result[37]=draw_count;memcpy(result+38,draw_bounds,8);memcpy(result+40,draw_values,8);
   if(fwrite(result,4,42,out)!=42)die("write");
  }
 }
 if(fclose(out))die("close");VirtualFree(image,0,MEM_RELEASE);fprintf(stderr,"completed trait draws\n");return 0;
}
