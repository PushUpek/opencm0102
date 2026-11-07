#define main unused_penalty_main
#include "main.c"
#undef main
static uint32_t get(const void*p){uint32_t v;memcpy(&v,p,4);return v;}
static void put(void*p,uint32_t v){memcpy(p,&v,4);}
static unsigned char *image;
static unsigned char *at(uint32_t va){return image+va-0x400000;}
static uint32_t find_operand(uint32_t low,uint32_t high,uint32_t address){
 unsigned count=0;
 for(uint32_t i=low;i+4<=high;i++)if(get(at(i))==address){put(at(i),(uint32_t)at(address));count++;}
 return count;
}
int main(int argc,char**argv){
 if(argc!=5 || (strcmp(argv[4],"0") && strcmp(argv[4],"1")))die("arguments");
 int full_time=argv[4][0]=='1';
 image=map_image(argv[1]);
 if(find_operand(0x62c3d0,0x62c3f4,0xae2364)!=1 ||
    find_operand(0x6f5810,0x6f5b12,0xb63d28)!=5 ||
    find_operand(0x6f5810,0x6f5b12,0x968910)!=3 ||
    find_operand(0x6f5810,0x6f5b12,0x968dc0)!=1 ||
    find_operand(0x6f5810,0x6f5b12,0x96a608)!=1)die("operand count");
 if(full_time){
  if(find_operand(0x6f5810,0x6f5b12,0x96d790)!=2 ||
     find_operand(0x6f5810,0x6f5b12,0x96d798)!=2 ||
     find_operand(0x62c400,0x62c50d,0xae2364)!=1 ||
     find_operand(0x62c400,0x62c50d,0xae2c90)!=1 ||
     find_operand(0x62c590,0x62c652,0xae2364)!=1 ||
     find_operand(0x62c680,0x62c796,0xae2364)!=1 ||
     find_operand(0x62c680,0x62c796,0xb63d10)!=6 ||
     find_operand(0x62c680,0x62c796,0xae2c90)!=1 ||
     find_operand(0x62c680,0x62c796,0xae2c92)!=1 ||
     find_operand(0x54cc30,0x54cd96,0xae249d)!=2 ||
     find_operand(0x54cc30,0x54cd96,0xae2428)!=5 ||
     find_operand(0x54cc30,0x54cd96,0xae242a)!=2 ||
     find_operand(0x54cc30,0x54cd96,0xae242c)!=2)die("full-time operand count");
  *at(0xb63d10)=7;
  *at(0xae249d)=1;
 }
 unsigned char *arena=VirtualAlloc((void*)0x20000000,1048576,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE);
 if(arena!=(void*)0x20000000)die("arena base");
 FILE* in=fopen(argv[2],"rb"); if(!in || fseek(in,48,SEEK_SET) || fread(arena,1,1048576,in)!=1048576)die("arena input");
 fclose(in);
 uint32_t count=get((void*)get(arena+0xff018));
 if(count>1000000)die("recovery count");
 unsigned char *rows=calloc(count,31),*source=malloc(1048576);
 if(!rows || !source)die("allocation");
 put(at(0xae2364),count);
 uint32_t manager[]={ (uint32_t)rows, get(arena+0xff028), get(arena+0xff02c)-1 };
 put(at(0xb63d28),(uint32_t)manager);
 uint32_t current=get(arena+0xff01c);
 if(full_time)memcpy(at(0xae2c90),(void*)current,8);
 for(int j=0;j<40;j++){
  unsigned char *p=arena+0x4796+j*446;
  uint32_t staff=get(p+0x69), row=get(arena+0xff040+j*4);
  if(staff && row){
   uint32_t id=get((void*)staff);
   if(id>=count)die("recovery row");
   if(full_time && get((void*)row)!=get((void*)current))die("full-time fixture requires warm rows");
   memcpy(rows+31*id,(void*)row,31);
  }
 }
 memcpy(source,arena,1048576);
 FILE* out=fopen(argv[3],"wb"); if(!out)die("output");
 const uint16_t modes[]={0x7f,0x27f,0x37f};
 typedef void (__attribute__((thiscall)) *Restore)(void*,int);
 for(int mode=0;mode<3;mode++){
  for(int sample=0;sample<4;sample++){
   memcpy(arena,source,1048576);
   for(int j=0;j<40;j++){
    unsigned char *p=arena+0x4796+j*446;
    uint32_t staff=get(p+0x69), raw=get(arena+0xff040+j*4);
    if(staff && raw){
     uint32_t id=get((void*)staff);
     int16_t recovery=sample==1?1001:sample==2?2247:sample==3?800:0;
     if(sample)memcpy(rows+31*id+12,&recovery,2);
     if(sample==3)p[0x1f]=255;
    }
    if(full_time && sample){
     p[0x20]=sample==1?51:sample==2?255:65;
     p[0x21]=sample==2?58:255;
     put(p+0x4d,sample==3?0x44fa0000:0x45af0000);
    }
    __asm__ volatile("fnclex; fldcw %0"::"m"(modes[mode]));
    ((Restore)at(0x6f5810))(p,full_time);
    if(fwrite(p+0x4d,1,8,out)!=8)die("write");
   }
  }
 }
 if(fclose(out))die("close");
 return 0;
}
