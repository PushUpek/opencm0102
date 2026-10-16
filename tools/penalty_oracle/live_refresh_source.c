#define main scaling_main
#include "main.c"
#undef main
typedef int (__attribute__((thiscall)) *Source)(void *);
typedef int8_t (__cdecl *Adjustment)(void *,void *);
typedef void *(__attribute__((thiscall)) *Lookup)(void *,void *,void *);
static void exact(FILE *f,void *p,size_t n){if(fread(p,1,n,f)!=n)die("short live source input");}
static void rebase(unsigned char *image,uint32_t site,uint32_t low,uint32_t high){
 uint32_t v;memcpy(&v,image+site-0x400000,4);if(v<low || v>high)die("source operand range");
 v=(uint32_t)image+v-0x400000;memcpy(image+site-0x400000,&v,4);
}
int main(int argc,char **argv) {
 if(argc!=4)die("usage: original input output");
 unsigned char *image=map_image(argv[1]);
 const uint32_t constants[]={0x6ebe0d,0x6ebe13,0x6ebe1d,0x6ebe40,0x6ebea6,0x6ebeaf,0x6ebec6,0x6ebed2,0x6ebede,0x6ebeea,0x6ebef6,0x6ebf02,0x6ebf0e,0x6ebf56,0x6ebf7b,0x6ebf88,0x6ebf8e,0x6ebf94,0x6ebfbb,0x6ebfc1,0x6ebfd1};
 for(unsigned i=0;i<sizeof(constants)/sizeof(*constants);i++)rebase(image,constants[i]+2,0x967000,0x96e000);
 const uint32_t globals[]={0x53ce9a,0x53cea3,0x53ceb6,0x53cec5,0x4cf610,0x4cf625,0x6ebe7b,0x6ebf69,0x53b97c,0x53b988,0x54cdb4,0x54ce36,0x54ce42,0x54cec4,0x54ced0,0x54cf3d};
 for(unsigned i=0;i<sizeof(globals)/sizeof(*globals);i++)rebase(image,globals[i],0xae1000,0xae3000);
 image[0x6e2418]=1;uint32_t v=(uint32_t)(image+0x2ebfe4);memcpy(image+0x2ebebe,&v,4);
 for(int i=0;i<9;i++)rebase(image,0x6ebfe4+i*4,0x6ebec2,0x6ebf18);
 FILE *in=fopen(argv[2],"rb");if(!in)die("open live source input");
 int32_t limits[3];uint32_t date,count;exact(in,limits,12);exact(in,&date,4);exact(in,&count,4);
 if(limits[0]<16 || limits[0]>1000000 || limits[1]<1 || limits[2]<0 || limits[2]>limits[1]/2 || count!=31)die("source input bounds");
 memcpy(image+0x6e2364,&limits[0],4);memcpy(image+0x6e235c,&limits[1],4);memcpy(image+0x6e2350,&limits[2],4);memcpy(image+0x6e2c90,&date,4);
 unsigned char *db=calloc((size_t)limits[0],79),*match=calloc(1,0x10000);if(!db || !match)die("source allocation");
 unsigned char staff[110],player[70],club[581],object[446],record[0x42]={0},row[79],links[160],manager[4];
 v=(uint32_t)db;memcpy(image+0x6e2d0c,&v,4);v=(uint32_t)links;memcpy(manager,&v,4);v=(uint32_t)manager;memcpy(image+0x6e1050,&v,4);
 v=(uint32_t)record;memcpy(match+0x4792,&v,4);
 FILE *out=fopen(argv[3],"wb");if(!out)die("open live source output");
 FlushInstructionCache(GetCurrentProcess(),image,0x700000);
 const unsigned short modes[]={0x007f,0x027f,0x037f};
 for(unsigned c=0;c<count;c++) {
  exact(in,staff,sizeof(staff));exact(in,player,sizeof(player));exact(in,club,sizeof(club));exact(in,object,sizeof(object));exact(in,row,sizeof(row));exact(in,links,sizeof(links));
  int32_t id,club_id,first,second;memcpy(&id,staff,4);memcpy(&club_id,club,4);memcpy(&first,row,4);memcpy(&second,row+4,4);
  if(id<0 || club_id<0 || club_id>=limits[1]-2*limits[2] || first < -1 || first>0 || second < -1 || second>1)die("source case bounds");
  if(id<limits[0]) {
   memcpy(db+id*79,row,79);
   /* This bounded corpus must never enter the unrelocated alias function. */
   if(first>=0 && memcmp(links+4,club,4) && (second<0 || memcmp(links+second*80+4,club,4)))die("alias path outside live source corpus");
  }
  v=(uint32_t)staff;memcpy(object+0x69,&v,4);v=(uint32_t)player;memcpy(object+0x6d,&v,4);v=(uint32_t)match;memcpy(object+0x19e,&v,4);
  v=(uint32_t)club;memcpy(record+0x1c,&v,4);memcpy(record+0x20,&v,4);
  for(unsigned mode=0;mode<3;mode++) {
   unsigned short before,after;__asm__ volatile("fnstcw %0":"=m"(before));__asm__ volatile("fldcw %0"::"m"(modes[mode]));
   void *found=((Lookup)(image+0xcf5f0))(manager,staff,club);
   int32_t selected=found?((unsigned char *)found-links)/80:-1;
   int8_t adjustment=((Adjustment)(image+0x13ce90))(staff,club);
   int8_t source=(int8_t)((Source)(image+0x2ebd70))(object);
   __asm__ volatile("fnstcw %0":"=m"(after));__asm__ volatile("fldcw %0"::"m"(before));
   if(after!=modes[mode])die("source changed x87");
   if(fwrite(&selected,4,1,out)!=1 || fwrite(&adjustment,1,1,out)!=1 || fwrite(&source,1,1,out)!=1)die("source output write");
  }
 }
 if(fgetc(in)!=EOF)die("trailing source input");
 fclose(in);if(fclose(out))die("source close");free(db);free(match);VirtualFree(image,0,MEM_RELEASE);
 return 0;
}
