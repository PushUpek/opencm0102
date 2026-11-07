#define main unused_penalty_main
#include "main.c"
#undef main
static void put(void*p,uint32_t v){memcpy(p,&v,4);}
static __attribute__((naked)) int invoke(void *player,int delta,void *code){
 __asm__ volatile("movl 4(%esp),%ecx\nmovl 8(%esp),%edx\nmovl 12(%esp),%eax\npushl %edx\ncall *%eax\nmovzbl %al,%eax\nret\n");
}
int main(int argc,char**argv){
 if(argc!=3)die("arguments");
 unsigned char *image=map_image(argv[1]),*code=image+0x3172d0;
 uint32_t address=(uint32_t)(image+0x568d60);put(image+0x31739e,address);
 address=(uint32_t)(image+0x56d868);put(image+0x3173a4,address);
 unsigned char *arena=calloc(1,1048576),player[512]={0};
 if(!arena)die("arena");put(player+0x19e,(uint32_t)arena);
 FILE*out=fopen(argv[2],"wb");if(!out)die("output");
 const uint16_t controls[]={0x7f,0x27f,0x37f};
 const int16_t activity[]={-32768,0,7499,7500,7501,9999,10000,15000,32767};
 unsigned cases=0;
 for(int mode=0;mode<3;mode++)for(int old=1;old<=20;old++)for(int delta=-2;delta<=0;delta++)for(int i=0;i<9;i++)for(int flag=0;flag<2;flag++){
  if(delta<0&&old+delta<10)continue; /* This corpus isolates paths with no RNG. */
  put(arena+0x477a,flag?0xffffffff:0);player[0x17]=(unsigned char)old;
  memcpy(player+0x35,&activity[i],2);
  __asm__ volatile("fnclex; fldcw %0"::"m"(controls[mode]));
  int changed=invoke(player,delta,code);
  unsigned char row[]={mode,old,(unsigned char)delta,flag,(unsigned char)activity[i],(unsigned char)((uint16_t)activity[i]>>8),player[0x17],changed};
  if(fwrite(row,1,8,out)!=8)die("write");cases++;
 }
 fclose(out);printf("cases=%u\n",cases);return 0;
}
