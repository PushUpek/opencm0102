/* Execute only original0071004F..007100AB, never the game entrypoint. */
#define main unused_penalty_main
#include "main.c"
#undef main
static unsigned char*image;
static void*va(uint32_t a){return image+a-0x400000;}
static uint32_t get32(void*p){uint32_t v;memcpy(&v,p,4);return v;}
static void put32(void*p,uint32_t v){memcpy(p,&v,4);}
__attribute__((used))static void*energy_entry,*energy_player;
__attribute__((used))static uint32_t energy_sp,energy_ok;
__attribute__((naked))static void energy_execute(void){__asm__ volatile("pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n subl $64,%esp\n movl %esp,_energy_sp\n movl _energy_player,%esi\n movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%edi\n call *_energy_entry\n movl $0,_energy_ok\n cmpl _energy_sp,%esp\n jne 1f\n cmpl $0x12345678,%ebp\n jne 1f\n cmpl $0x23456789,%ebx\n jne 1f\n cmpl $0x3456789a,%edi\n jne 1f\n cmpl _energy_player,%esi\n jne 1f\n movl $1,_energy_ok\n 1: addl $64,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
int main(int argc,char**argv){
 if(argc!=3)die("usage");image=map_image(argv[1]);
 const uint32_t sites[]={0x710057,0x710096},targets[]={0x96d3b8,0x9688a8};for(unsigned j=0;j<2;j++){if(get32(va(sites[j]))!=targets[j])die("relocation");put32(va(sites[j]),(uint32_t)va(targets[j]));}
 if(get32(va(0x96d3b8))!=0x3f866666||*(unsigned char*)va(0x7100ab)!=0x8a)die("fingerprint");*(unsigned char*)va(0x7100ab)=0xc3;energy_entry=va(0x71004f);
 const uint32_t raw[]={0,0x80000000,0x37800000,0xb7800000,0x3f800000,0xbf800000,0x42be79e7,0x42be79e8,0x42be79e9,0xc2be79e8,0x42c7ffff,0x42c80000,0x42c80001,0x459c4000,0xc59c4000,0x40000001};
 unsigned char player[448],before[448],record[110];energy_player=player;unsigned short saved,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(saved));
 FILE*f=fopen(argv[2],"wb");if(!f)die("output");uint32_t header[]={0x31454f50,12288,20};fwrite(header,4,3,f);
 for(unsigned k=0;k<12288;k++){
  unsigned v=k/3,pc=k%3;uint32_t row[]={k,(unsigned[]){24,53,64}[pc],raw[v/256],(uint32_t)(int32_t)(int8_t)v,0};
  memset(player,0x5a,sizeof(player));memset(record,0xa5,sizeof(record));put32(player+0x69,(uint32_t)record);put32(player+0x1a2,row[2]);record[0x5d]=(unsigned char)v;memcpy(before,player,sizeof(player));
  unsigned short cw,sw0,sw1;__asm__ volatile("fnclex; fldcw %1; fnstsw %0":"=m"(sw0):"m"(modes[pc]));energy_execute();__asm__ volatile("fnstcw %0; fnstsw %1":"=m"(cw),"=m"(sw1));if(!energy_ok||cw!=modes[pc]||((sw0^sw1)&0x3800))die("ABI/CW/TOP");
  row[4]=get32(player+0x1a2);put32(player+0x1a2,row[2]);if(memcmp(before,player,sizeof(player))||record[0x5d]!=(unsigned char)v)die("write footprint");fwrite(row,4,5,f);
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(ferror(f)||fclose(f))die("close");return 0;
}
