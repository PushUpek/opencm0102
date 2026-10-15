#define main scaling_main
#include "main.c"
#undef main
static void rebase_data(unsigned char *image,uint32_t start,uint32_t end,uint32_t old,unsigned expected) {
 unsigned count=0;uint32_t address=(uint32_t)image+old-0x400000;
 for(uint32_t p=start;p+4<=end;p++){uint32_t value;memcpy(&value,image+p-0x400000,4);if(value==old){memcpy(image+p-0x400000,&address,4);count++;p+=3;}}
 if(count!=expected)die("relocation count");
}
static void emit32(unsigned char **q,uint32_t n){memcpy(*q,&n,4);*q+=4;}
static void setup_entry(unsigned char *image) {
 unsigned char *q=image+0x2ec010;
 const unsigned char prologue[]={0x83,0xec,0x54,0x53,0x55,0x56,0x57,0x8b,0xf1,0x8b,0x9e,0x9e,0x01,0,0,0x8b,0x7e,0x6d,0x33,0xed,0x8b,0x4e,0x69,0x8a,0x41,0x18,0x88,0x44,0x24,0x12,0x8b,0x86,0xa2,0x01,0,0,0x89,0x44,0x24,0x2c,0x85,0xc9,0xe9};
 memcpy(q,prologue,sizeof(prologue));q+=sizeof(prologue);emit32(&q,(uint32_t)(image+0x2ee239)-(uint32_t)(q+4));
}
typedef void (__attribute__((thiscall)) *Fragment)(void *);
typedef int (__cdecl *Bounded)(int);
static Bounded original_bounded;
static int32_t observed_draw;
static int __cdecl capture_bounded(int bound){int value=original_bounded(bound);observed_draw=value;return value;}
int main(int argc,char **argv) {
 if(argc!=3)die("usage: after-f5 original output");
 unsigned char *image=map_image(argv[1]);
 setup_entry(image);
 original_bounded=(Bounded)(image+0x50cfc0);uint32_t call_rel=(uint32_t)capture_bounded-(uint32_t)(image+0x2ee2ed);memcpy(image+0x2ee2e9,&call_rel,4);
 rebase_data(image,0x9469fa,0x946a23,0xad6c30,3);
 rebase_data(image,0x90cfc0,0x90d126,0xde1f60,7);
 rebase_data(image,0x90cfc0,0x90d126,0xde2798,2);
 rebase_data(image,0x90cfc0,0x90d126,0xde1f5c,3);
 rebase_data(image,0x90cfc0,0x90d126,0xaa2454,4);
 rebase_data(image,0x90cfc0,0x90d126,0xad4130,2);
 rebase_data(image,0x90cfc0,0x90d126,0x970a70,1);
 const uint32_t globals[]={0x6ee23f,0x6ee256};
 for(unsigned i=0;i<2;i++){uint32_t a;memcpy(&a,image+globals[i]-0x400000,4);a=(uint32_t)image+a-0x400000;memcpy(image+globals[i]-0x400000,&a,4);}
 const uint32_t constants[]={0x6ee26a,0x6ee279,0x6ee28b,0x6ee29d,0x6ee2af,0x6ee2c1,0x6ee308,0x6ee31a,0x6ee32c,0x6ee33e,0x6ee350,0x6ee362,0x6ee3e3,0x6ee3f2,0x6ee407,0x6ee419,0x6ee42b,0x6ee43d,0x6ee44f};
 for(unsigned i=0;i<sizeof(constants)/sizeof(*constants);i++){uint32_t a;memcpy(&a,image+constants[i]-0x400000+2,4);if(a!=0x96b014&&a!=0x96a32c)die("factor constant");a=(uint32_t)image+a-0x400000;memcpy(image+constants[i]-0x400000+2,&a,4);}
 unsigned char object[512]={0},staff[128]={0},player[128]={0},link[80]={0},other[128]={0},club[0x250]={0},record[128]={0},db[16*79]={0};
 unsigned char *match=calloc(1,0x10000);if(!match)die("allocate");
 uint32_t v=(uint32_t)staff;memcpy(object+0x69,&v,4);v=(uint32_t)player;memcpy(object+0x6d,&v,4);v=(uint32_t)match;memcpy(object+0x19e,&v,4);v=(uint32_t)record;memcpy(match+0x4792,&v,4);v=(uint32_t)club;memcpy(record+0x1c,&v,4);memcpy(record+0x20,&v,4);
 v=16;memcpy(image+0x6e2364,&v,4);v=(uint32_t)db;memcpy(image+0x6e2d0c,&v,4);
 const uint32_t ends[]={0x6ee2cd,0x6ee36e,0x6ee45b};unsigned char saved[3][32];
 for(int i=0;i<3;i++)memcpy(saved[i],image+ends[i]-0x400000,32);
 const uint32_t bits[]={0,0x80000000,0x37800000,0xb7800000,0x3f800001,0xbf800001,0x41800001,0xc1800001,0x47800000,0xc7800000,0x4b000001,0xcb000001};
 const int32_t ids[]={0,15,16,17,2147483647};
 const unsigned char database[]={0,8,9,127,128,255,9,8};
 const signed char qualities[]={-128,9,10,14,15,16,127,-1};
 const signed char moods[]={-76,-75,-26,-25,0,127,-128,14};
 const signed char ages[]={-128,0,17,23,36,127};
 const int16_t strengths[]={3749,3750,3751,4000,32767,-32768};
 const int16_t reputations[]={3499,3500,3501,3750,32767,-32768};
 const unsigned short modes[]={0x7f,0x27f,0x37f};
 FILE *out=fopen(argv[2],"wb");if(!out)die("open");
 for(int phase=0;phase<3;phase++) {
  for(int i=0;i<3;i++)memcpy(image+ends[i]-0x400000,saved[i],32);
  if(phase>0){v=ends[phase]-0x6ee2d9;memcpy(image+0x2ee2d5,&v,4);}
  unsigned char *q=image+ends[phase]-0x400000;
  const unsigned char marker[]={0xc7,0x86,0xd8,0x01,0,0,1,0,0,0,0x5f,0x5e,0x5d,0x5b,0x83,0xc4,0x54,0xc3};memcpy(q,marker,sizeof(marker));
  FlushInstructionCache(GetCurrentProcess(),image,0x700000);
  for(int mode=0;mode<3;mode++)for(int profile=0;profile<32;profile++)for(int pattern=0;pattern<8;pattern++)for(int raw=0;raw<256;raw++) {
   memcpy(staff,&ids[profile%5],4);staff[0x18]=(unsigned char)ages[profile%6];staff[0x5a]=(unsigned char)(raw*13+profile);staff[0x5b]=(unsigned char)qualities[profile%8];
   for(int j=0;j<16;j++)db[j*79+0xa]=database[pattern];
   v=pattern%4==0?0:(uint32_t)link;memcpy(object+0x1a2,&v,4);
   v=pattern%2?0x40000:0;memcpy(link+0x45,&v,4);link[0x44]=(unsigned char)moods[profile%8];
   v=pattern%3==0?0:(uint32_t)other;memcpy(staff+0x61,&v,4);other[0x44]=(unsigned char)(raw%2?14:15);memcpy(other+0xb,&strengths[raw%6],2);memcpy(club+0x80,&reputations[pattern%6],2);
   object[0x27]=profile%2;v=0;memcpy(object+0x1d8,&v,4);
   for(int j=0;j<34;j++){v=bits[(raw+j+profile)%12];memcpy(object+0x71+j*4,&v,4);}
   uint32_t seed=(uint32_t)raw*2654435761u+(uint32_t)profile;
   uint32_t index=raw%3==0?50999:(raw*199+profile*17)%51000;
   memcpy(image+0x6d6c30,&seed,4);v=(uint32_t)(image+0x6a2454)+index*4;memcpy(image+0x9e1f60,&v,4);v=(uint32_t)(image+0x6d4130);memcpy(image+0x9e2798,&v,4);v=seed&32767;memcpy(image+0x9e1f5c,&v,4);
   observed_draw=INT32_MIN;
   unsigned short before,after;__asm__ volatile("fnstcw %0":"=m"(before));__asm__ volatile("fldcw %0"::"m"(modes[mode]));
   ((Fragment)(image+0x2ec010))(object);
   __asm__ volatile("fnstcw %0":"=m"(after));__asm__ volatile("fldcw %0"::"m"(before));if(after!=modes[mode])die("cw changed");
   uint32_t result[39];memcpy(result,object+0x71,34*4);memcpy(result+34,object+0x1d8,4);memcpy(result+35,image+0x6d6c30,4);memcpy(&v,image+0x9e1f60,4);result[36]=(v-(uint32_t)(image+0x6a2454))/4;memcpy(result+37,image+0x9e1f5c,4);
   result[38]=(uint32_t)observed_draw;
   if(fwrite(result,4,39,out)!=39)die("write");
  }
 }
 if(fclose(out))die("close");free(match);VirtualFree(image,0,MEM_RELEASE);fprintf(stderr,"completed after-f5 corrections\n");return 0;
}
