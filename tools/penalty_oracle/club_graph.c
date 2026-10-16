#define main scaling_main
#include "main.c"
#undef main
static const uint32_t relocations[][2]={{0x600a9a,0xae2364},{0x600aba,0xb63c98},{0x600ace,0xb63c98},{0x600adb,0xb77c7a},{0x600ae7,0xb74c26},{0x600b47,0xb67a34},{0x600b50,0xae2364},{0x600ba7,0xb63c98},{0x600bd3,0xb63c98},{0x600c67,0xb67a34},{0x53b412,0xae23b4},{0x53b44e,0xae23a8},{0x53b4b1,0xb67a34},{0x53b4c4,0xae2350},{0x53b4d0,0xae235c},{0x540a19,0xb67a34},{0x540a2c,0xae235c},{0x540a32,0xae2350},{0x5fd491,0xb77c7a},{0x5fd49d,0xb74c26},{0x5fd4d8,0xae2364},{0x5fd578,0xb67a34},{0x5fd6d7,0xb77c7a},{0x5fd6e3,0xb74c26},{0x5fd722,0xae2364},{0x5fd7f5,0xb67a34},{0x5fe051,0xb77c7a},{0x5fe05d,0xb74c26},{0x5fe097,0xae2364},{0x5fe12c,0xb67a34},{0x53b969,0xb67a34},{0x53b97c,0xae2350},{0x53b988,0xae235c},{0x89834b,0xae2364},{0x898353,0xae235c},{0x898360,0xae2364},{0x89836a,0xae235c},{0x8983d8,0xb67a34},{0x8975fd,0xb67a34},{0x897641,0xae23bc}};

static void ptr(unsigned char *dst,void *p){uint32_t v=(uint32_t)p;memcpy(dst,&v,4);}
typedef int (__cdecl *Resolve)(void *,int,int,void *,int);
typedef int (__attribute__((thiscall)) *Row)(void *,void *,int);
typedef int8_t (__attribute__((thiscall)) *Select)(void *,void *,int,int);
int main(int argc,char **argv) {
 if(argc!=3)die("usage");unsigned char *image=map_image(argv[1]);for(unsigned i=0;i<sizeof(relocations)/sizeof(*relocations);i++){uint32_t a;memcpy(&a,image+relocations[i][0]-0x400000,4);if(a!=relocations[i][1])die("graph operand");a=(uint32_t)image+a-0x400000;memcpy(image+relocations[i][0]-0x400000,&a,4);}
 uint32_t v=32;memcpy(image+0x6e2364,&v,4);v=100;memcpy(image+0x6e235c,&v,4);v=5;memcpy(image+0x6e2350,&v,4);v=1;memcpy(image+0x6e23a8,&v,4);
 unsigned char *clubs=calloc(132,581),*states=calloc(32,42735),manager[8]={0},human[4][128]={{0}},nation[3][0x90]={{0}},human_club[4][0x250]={{0}},human_country[4][0x90]={{0}},ctx[0x610]={0},*rows=calloc(132,145),staff[32*110]={0};if(!clubs||!states||!rows)die("allocate");
 ptr(image+0x6e23b4,clubs);ptr(manager,states);v=32;memcpy(manager+4,&v,4);ptr(image+0x763c98,manager);ptr(ctx+0x601,rows);ptr(image+0x6e23bc,staff);
 for(int i=0;i<132;i++){int32_t id=i;memcpy(clubs+i*581,&id,4);}
 for(int i=0;i<32;i++){int32_t id=i*101-500;memcpy(staff+i*110,&id,4);}
 const int32_t root_ids[]={3,89,90,94,95,99},flags[]={0,1,-1,(-2147483647-1)},human_ids[]={15,16,17,16};const unsigned char bytes[]={0,1,128,255};
 Resolve resolve=(Resolve)(image+0x200a50);Row row_fn=(Row)(image+0x4982b0);Select select=(Select)(image+0x497590);FlushInstructionCache(GetCurrentProcess(),image,0x700000);
 FILE *out=fopen(argv[2],"wb");if(!out)die("open");
 for(int path=0;path<6;path++)for(int profile=0;profile<32;profile++)for(int raw=0;raw<256;raw++) {
  for(int h=0;h<4;h++){memcpy(human[h],human_ids+h,4);ptr(human[h]+0x24,(profile+h)%2?human_club[h]:NULL);ptr(human_club[h]+0x53,human_country[h]);int32_t rank=399+(profile+h)%3;memcpy(human_country[h]+0x88,&rank,4);}
  for(int i=0;i<32;i++){memcpy(states+i*42735+0x9ace,flags+profile%4,4);memcpy(states+i*42735+0x9a01,flags+(profile/4)%4,4);states[i*42735+0x9a05]=bytes[(profile+i)%4];states[i*42735+0x9a06]=bytes[(profile/2+i)%4];}
  const int slots[]={3,90,92},ids[]={root_ids[path],profile%3==0?95:profile%3==1?90:3,profile%2?90:3},humans[]={raw%5,(raw/5)%5,(raw/25)%5},countries[]={0,2,0};
  for(int j=0;j<3;j++){unsigned char *club=clubs+slots[j]*581;memcpy(club,ids+j,4);ptr(club+0xcf,humans[j]?human[humans[j]-1]:NULL);memcpy(nation[j],countries+j,4);ptr(club+0x53,nation[j]);}
  int context=(raw+profile)%5,alternate=(profile&16)!=0,fallback=(raw/24)%2?-1:0;
  int controlled=resolve(clubs+3*581,(profile&1)!=0,bytes[(profile/2)%4],context?human[context-1]:NULL,(profile&8)!=0);
  int32_t row=row_fn(ctx,clubs+3*581,alternate);
  if(row>=0 && row<132){int32_t target=profile*101-500;memcpy(rows+row*145+0x52,&target,4);for(int slot=0;slot<20;slot++){int pattern=raw%24;int32_t index=pattern==20?-1:(profile+1)%32;if(pattern<20 && slot==(pattern+row)%20)index=profile;if(pattern==22 && (slot==0||slot==19))index=profile;if(pattern==23 && slot==19)index=profile;memcpy(rows+row*145+2+slot*4,&index,4);}}
  int32_t slot=select(ctx,clubs+3*581,alternate,fallback);int32_t output[]={controlled,row,slot};if(fwrite(output,4,3,out)!=3)die("write");
 }
 if(fclose(out))die("close");free(rows);free(clubs);free(states);VirtualFree(image,0,MEM_RELEASE);fprintf(stderr,"completed club graph\n");return 0;
}
