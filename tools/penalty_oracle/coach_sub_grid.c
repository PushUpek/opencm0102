#define main scaling_main
#include "main.c"
#undef main
static void w32(void*p,uint32_t v){memcpy(p,&v,4);}
static void w16(void*p,uint16_t v){memcpy(p,&v,2);}
static unsigned char*image;
static LONG CALLBACK fault(EXCEPTION_POINTERS*p){fprintf(stderr,"sub-grid fault=%08lx\n",(unsigned long)((unsigned char*)p->ExceptionRecord->ExceptionAddress-image+0x400000));ExitProcess(2);return EXCEPTION_CONTINUE_SEARCH;}
int main(int argc,char**argv){
 if(argc!=3)die("sub-grid usage");image=map_image(argv[1]);AddVectoredExceptionHandler(1,fault);
 unsigned char*a=VirtualAlloc((void*)0x20000000,65536,MEM_COMMIT|MEM_RESERVE,PAGE_READWRITE);if(a!=(void*)0x20000000)die("sub-grid arena");
 typedef void(__attribute__((thiscall))*Add)(void*,void*);
 typedef void(__attribute__((thiscall))*Remove)(void*,void*,int);
 FILE*f=fopen(argv[2],"wb");uint32_t header[]={0x31475343,132,65536};if(!f||fwrite(header,4,3,f)!=3)die("sub-grid header");
 for(unsigned side=0;side<2;side++)for(unsigned count=1;count<=11;count++)for(unsigned variant=0;variant<6;variant++){
  memset(a,0,65536);
  for(unsigned j=0;j<40;j++){unsigned char*p=a+0x4796+j*446;p[0x19]=255;p[0x27]=j/20;p[0x28]=255;w32(p+0x19e,(uint32_t)a);}
  unsigned index=variant%3==0?0:variant%3==1?count/2:count-1;
  unsigned player=side*20+index;unsigned char*p=a+0x4796+player*446;unsigned operation=variant>=3;
  unsigned x=variant%2?8:4,y=variant%2?6:5;unsigned cell=0x215e +(x*12+y)*90;
  a[cell+0x58+side]=count;
  for(unsigned j=0;j<count;j++){unsigned char*q=a+0x4796+(side*20+j)*446;q[0x19]=j;q[0x28]=j;q[0x102]=x;q[0x103]=y;w32(a+cell+side*44+j*4,(uint32_t)q);}
  if(operation){
   player=side*20+13;p=a+0x4796+player*446;p[0x102]=8;p[0x103]=6;
   // The original helper also accepts an already populated entry cell.
   if(count==11&&x==8&&y==6){a[cell+0x58+side]=10;}
  }else{
   unsigned opposite=(1-side)*20;unsigned char*target=a+0x4796+(opposite+3)*446;
   w32(p+0x1aa,(uint32_t)target);target[0x101]=3;
   for(unsigned j=0;j<3;j++)w32(target+0x1ae +j*4,(uint32_t)(a+0x4796+(j==variant%3?player:opposite+4+j)*446));
   p[0x101]=3;for(unsigned j=0;j<3;j++){unsigned char*q=a+0x4796+(opposite+j)*446;w32(p+0x1ae +j*4,(uint32_t)q);w32(q+0x1aa,j==1?0:(uint32_t)p);}
  }
  uint32_t meta[]={operation,player};if(fwrite(meta,4,2,f)!=2||fwrite(a,65536,1,f)!=1)die("sub-grid entry");
  if(operation)((Add)(image+0x2cdd00))(a,p);else((Remove)(image+0x2cdd50))(a,p,-1);
  if(fwrite(a,65536,1,f)!=1)die("sub-grid return");
 }
 if(fclose(f))die("sub-grid close");fprintf(stderr,"completed sub-grid132\n");return 0;
}
