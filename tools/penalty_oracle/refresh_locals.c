#define main scaling_main
#include "main.c"
#undef main
typedef int8_t (__cdecl *Link)(void *,void *);
typedef int (__attribute__((thiscall)) *Source)(void *);
static int8_t evaluate(Source source,void *object,unsigned short cw) {
 unsigned short before,after;__asm__ volatile("fnstcw %0":"=m"(before));__asm__ volatile("fldcw %0"::"m"(cw));
 int result=source(object);__asm__ volatile("fnstcw %0":"=m"(after));__asm__ volatile("fldcw %0"::"m"(before));if(after!=cw)die("cw changed");return (int8_t)result;
}

typedef int8_t (__attribute__((thiscall)) *Select)(void *,void *,int,int);
static void run_locals(void *entry,unsigned char *object,unsigned char *selected,unsigned short cw,uint32_t *output) {
 unsigned short before,after;uint32_t a,b,c;
 __asm__ volatile("fnstcw %0":"=m"(before));__asm__ volatile("fldcw %0"::"m"(cw));
 __asm__ volatile("pushl %%ebp\n\txorl %%ebp,%%ebp\n\tsubl $112,%%esp\n\tmovl $0,16(%%esp)\n\tcall *%%ebx\n\tmovl 20(%%esp),%%eax\n\tmovl 32(%%esp),%%ecx\n\tmovl 36(%%esp),%%edx\n\taddl $112,%%esp\n\tpopl %%ebp"
 :"=a"(a),"=c"(b),"=d"(c),"+b"(entry),"+D"(selected):"S"(object):"memory","cc","st","st(1)");
 __asm__ volatile("fnstcw %0":"=m"(after));__asm__ volatile("fldcw %0"::"m"(before));if(after!=cw)die("locals cw");output[0]=a;output[1]=b;output[2]=c;
}

int main(int argc,char **argv) {
 if(argc!=3)die("usage: refresh modifier original output");
 unsigned char *image=map_image(argv[1]);
 const uint32_t sites[]={0x6ec685,0x6ec745,0x6ec70a,0x6ec719,0x6ec827,0x6ec836,0x6ec84f};
 for(unsigned i=0;i<sizeof(sites)/sizeof(*sites);i++){uint32_t a;memcpy(&a,image+sites[i]-0x400000+2,4);if(a<0x967000||a>0x96e000)die("constant");a=(uint32_t)image+a-0x400000;memcpy(image+sites[i]-0x400000+2,&a,4);}
 const uint32_t operands[]={0x6ec669,0x6ec756,0x53ce9a,0x53cea3,0x53ceb6,0x53cec5,0x4cf610,0x4cf625};
 for(unsigned i=0;i<sizeof(operands)/sizeof(*operands);i++){uint32_t a;memcpy(&a,image+operands[i]-0x400000,4);if(a<0xae1000||a>0xae3000)die("global");a=(uint32_t)image+a-0x400000;memcpy(image+operands[i]-0x400000,&a,4);}
 uint32_t v=16;memcpy(image+0x6e2364,&v,4);v=100;memcpy(image+0x6e235c,&v,4);v=5;memcpy(image+0x6e2350,&v,4);
 unsigned char db[16*79]={0},links[160]={0},manager[4],object[512]={0},staff[128]={0},player[128]={0},club[0x250]={0},record[128]={0};
 unsigned char *match=calloc(1,0x10000);if(!match)die("allocate");
 v=(uint32_t)db;memcpy(image+0x6e2d0c,&v,4);v=(uint32_t)links;memcpy(manager,&v,4);v=(uint32_t)manager;memcpy(image+0x6e1050,&v,4);
 v=(uint32_t)staff;memcpy(object+0x69,&v,4);v=(uint32_t)player;memcpy(object+0x6d,&v,4);v=(uint32_t)match;memcpy(object+0x19e,&v,4);v=(uint32_t)record;memcpy(match+0x4792,&v,4);
 const uint32_t source_sites[]={0x6ebe0d,0x6ebe13,0x6ebe1d,0x6ebe40,0x6ebea6,0x6ebeaf,0x6ebec6,0x6ebed2,0x6ebede,0x6ebeea,0x6ebef6,0x6ebf02,0x6ebf0e,0x6ebf56,0x6ebf7b,0x6ebf88,0x6ebf8e,0x6ebf94,0x6ebfbb,0x6ebfc1,0x6ebfd1};
 for(unsigned i=0;i<sizeof(source_sites)/sizeof(*source_sites);i++){uint32_t a;memcpy(&a,image+source_sites[i]-0x400000+2,4);if(a<0x967000||a>0x96e000)die("source constant");a=(uint32_t)image+a-0x400000;memcpy(image+source_sites[i]-0x400000+2,&a,4);}
 const uint32_t extra[]={0x6ebe7b,0x6ebf69,0x53b97c,0x53b988,0x54cdb4,0x54ce36,0x54ce42,0x54cec4,0x54ced0,0x54cf3d};
 for(unsigned i=0;i<sizeof(extra)/sizeof(*extra);i++){uint32_t a;memcpy(&a,image+extra[i]-0x400000,4);if(a<0xae1000||a>0xae3000)die("source global");a=(uint32_t)image+a-0x400000;memcpy(image+extra[i]-0x400000,&a,4);}
 image[0x6e2418]=1;
 v=(uint32_t)(image+0x2ebfe4);memcpy(image+0x2ebebe,&v,4);
 for(int j=0;j<9;j++){memcpy(&v,image+0x2ebfe4+j*4,4);if(v<0x6ebec2||v>0x6ebf18)die("source jump");v=(uint32_t)image+v-0x400000;memcpy(image+0x2ebfe4+j*4,&v,4);}
 Source source=(Source)(image+0x2ebd70);
 const uint32_t selection_ops[]={0x8975fd,0x897641,0x89834b,0x898353,0x898360,0x89836a,0x8983d8,0x600a9a,0x600aba,0x600ace,0x600adb,0x600b47,0x600b50,0x600ba7,0x600bd3,0x600c67,0x540a19,0x540a2c,0x540a32};
 for(unsigned i=0;i<sizeof(selection_ops)/sizeof(*selection_ops);i++){uint32_t a;memcpy(&a,image+selection_ops[i]-0x400000,4);a=(uint32_t)image+a-0x400000;memcpy(image+selection_ops[i]-0x400000,&a,4);}
 const uint32_t local_sites[]={0x6ec0e3,0x6ec0ed,0x6ec16c,0x6ec174,0x6ec197,0x6ec1da,0x6ec207,0x6ec22b,0x6ec231,0x6ec237,0x6ec24f,0x6ec25d,0x6ec26b,0x6ec27f,0x6ec28d,0x6ec29b,0x6ec2af,0x6ec2bd,0x6ec2cb,0x6ec2e3,0x6ec31a,0x6ec336,0x6ec33c};
 for(unsigned i=0;i<sizeof(local_sites)/sizeof(*local_sites);i++){uint32_t a;memcpy(&a,image+local_sites[i]-0x400000+2,4);if(a<0x967000||a>0x96e000)die("local constant");a=(uint32_t)image+a-0x400000;memcpy(image+local_sites[i]-0x400000+2,&a,4);}
 v=(uint32_t)(image+0x9e1d08);memcpy(image+0x2ec11e,&v,4);
 v=(uint32_t)(image+0x6e2c90);memcpy(image+0x2ec2f9,&v,4);
 unsigned char selection_ctx[0x610]={0},rows[132*145]={0},selection_staff[32*110]={0};
 unsigned char source_staff[40][128]={0},source_players[40][128]={0};
 v=(uint32_t)rows;memcpy(selection_ctx+0x601,&v,4);v=(uint32_t)selection_ctx;memcpy(image+0x9e1d08,&v,4);v=(uint32_t)selection_staff;memcpy(image+0x6e23bc,&v,4);
 for(int j=0;j<32;j++){int id=j*101-500;memcpy(selection_staff+j*110,&id,4);}
 for(int side=0;side<2;side++){v=(uint32_t)(match+0x930f+side*0x18e3);memcpy(match+0x8ebc+side*4,&v,4);}
 image[0x2ec34a]=0xc3;
 Select select=(Select)(image+0x497590);FlushInstructionCache(GetCurrentProcess(),image,0x700000);
 Link helper=(Link)(image+0x13ce90);
 const unsigned short modes[]={0x007f,0x027f,0x037f};
 const float floats[]={0,0.0000152587890625f,-0.0000152587890625f,0.125f,5.5f,20,65536,-65536};
 const int16_t bases[]={-32768,-1,0,29,30,31,150,32767};
 FILE *out=fopen(argv[2],"wb");if(!out)die("open");
 const signed char ages[]={-128,0,17,18,19,20,21,22,23,24,31,35,36,127};
 const signed char qualities[]={-128,-1,0,9,10,11,20,127};
 for(int mode=0;mode<3;mode++)for(int profile=0;profile<32;profile++)for(int pattern=0;pattern<4;pattern++)for(int raw=0;raw<256;raw++) {
  int side=profile%2,club_id=3;memcpy(club,&club_id,4);v=(uint32_t)club;memcpy(record+0x1c,&v,4);memcpy(record+0x20,&v,4);
  int target=profile*101-500;memcpy(rows+3*145+0x52,&target,4);
  for(int slot=0;slot<20;slot++){int32_t index=-1;if(pattern==0 && slot==profile%20)index=profile;if(pattern==2 && (slot==profile%20||slot==19))index=profile;if(pattern==3 && slot==0)index=0;memcpy(rows+3*145+2+slot*4,&index,4);}
  if(pattern==3){target=-500;memcpy(rows+3*145+0x52,&target,4);}
  int32_t first=0,second=1;for(int j=0;j<16;j++){memcpy(db+j*79,&first,4);memcpy(db+j*79+4,&second,4);}
  memcpy(links+4,&club_id,4);memcpy(links+84,&club_id,4);links[79]=raw;links[0x44]=(unsigned char)(profile*23);
  int16_t club_rep=(int16_t)(profile*4703-32768);memcpy(club+0x80,&club_rep,2);
  int16_t td=profile*31;uint16_t ty=2001+profile%3;memcpy(image+0x6e2c90,&td,2);memcpy(image+0x6e2c92,&ty,2);
  for(int j=0;j<40;j++) {
   unsigned char *o=match+0x4796+j*0x1be,*st=source_staff[j],*pl=source_players[j];
   int32_t id=j%16;memcpy(st,&id,4);st[0x18]=(unsigned char)ages[(profile+j)%14];st[0x59]=(unsigned char)(profile*17+j);st[0x5b]=(unsigned char)qualities[(profile+j)%8];
   int16_t day=j*11;uint16_t year=1997+j%7;memcpy(st+0x3e,&day,2);memcpy(st+0x40,&year,2);
   int16_t rep=bases[(profile+j)%8],ability=(int16_t)(profile*4003+j*1001);memcpy(pl+0xd,&rep,2);memcpy(pl+5,&ability,2);
   pl[0x2f]=raw;pl[0x39]=(unsigned char)(profile*17+j*7);pl[0x44]=(unsigned char)(profile*13+j*11);
   v=(uint32_t)st;memcpy(o+0x69,&v,4);v=(uint32_t)pl;memcpy(o+0x6d,&v,4);v=(uint32_t)match;memcpy(o+0x19e,&v,4);o[0x27]=j/20;o[0x19]=j%20;
   // Only selected slots 0..19, but position reader accepts 0..10.
   uint16_t mask=(profile+j)%3==0?0:(profile+j)%3==1?1:0x101;
   if(j%20<11)memcpy(match+0x930f+(j/20)*0x18e3+(j%20)*2,&mask,2);
  }
  object[0x27]=side;
  int8_t slot=select(selection_ctx,club,1,0);unsigned char *selected=match+0x4796+(side*20+slot)*0x1be;
  int8_t value=evaluate(source,selected,modes[mode]);uint32_t local[3];run_locals(image+0x2ec0c0,object,selected,modes[mode],local);
  if(fwrite(&slot,1,1,out)!=1||fwrite(&value,1,1,out)!=1||fwrite(local,4,3,out)!=3)die("write");
 }

 if(fclose(out))die("close");free(match);VirtualFree(image,0,MEM_RELEASE);fprintf(stderr,"completed refresh locals\n");return 0;
}
