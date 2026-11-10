/* Execute the original 00713C9A..00713CC5 pushes. Only the shot body is
 * replaced by an ABI observer; 006BBA80 executes its real empty-slot path. */
#define main unused_penalty_main
#include "main.c"
#undef main
static uint32_t seen[7];
static uint32_t __attribute__((thiscall)) receive_shot(void *player,uint32_t action,int32_t score,uint32_t message,uint32_t event,uint32_t flag,const uint32_t *flag_pointer){
 seen[0]=(uint32_t)player;seen[1]=action;seen[2]=(uint32_t)score;seen[3]=message;
 seen[4]=event&255;seen[5]=flag;seen[6]=flag_pointer?*flag_pointer:0xdeadbeef;return 1;
}
static uint32_t read32(void *p){uint32_t value;memcpy(&value,p,4);return value;}
static void write32(void *p,uint32_t value){memcpy(p,&value,4);}
int main(int argc,char **argv){
 if(argc!=2)die("usage: shot-caller original");unsigned char *image=map_image(argv[1]);
 unsigned char *entry=image+0x313c9a,*shot=image+0x302050;
 if(memcmp(entry,"\x8b\x54\x24\x78",4)||image[0x313caa]!=0xe8||read32(image+0x313cab)+0x713caf!=0x6bba80||image[0x313cc0]!=0xe8||read32(image+0x313cc1)+0x713cc5!=0x702050||image[0x2bbb4d]!=0xc3)die("shot caller fingerprint");
 shot[0]=0xe9;write32(shot+1,(uint32_t)receive_shot-(uint32_t)(shot+5));image[0x313cc5]=0xc3;
 unsigned char *match=calloc(65536,1),player[446]={0};if(!match)die("match allocation");write32(player+0x19e,(uint32_t)match);
 const uint32_t flags[]={0,1,20,255,0x12345678,0x80000000,0xffff0001,0xffffffff};
 for(unsigned k=0;k<8;k++){
  uint32_t flag=flags[k],action=0x12340005,message=0xabcd1f86,sp0,sp1;int32_t score=31337-(int)k;
  memset(seen,0,sizeof(seen));
  __asm__ volatile("movl %%esp,%0\n subl $0x300,%%esp\n movl %2,%%eax\n movl %%eax,0x74(%%esp)\n movl %3,%%eax\n movl %%eax,0x84(%%esp)\n movl %4,%%eax\n movl %%eax,0x60(%%esp)\n call *%%ebx\n addl $0x300,%%esp\n movl %%esp,%1"
   :"=m"(sp0),"=m"(sp1):"m"(flag),"m"(action),"m"(message),"S"(player),"D"(score),"b"(entry):"eax","ecx","edx","memory","cc");
  if(sp0!=sp1||seen[0]!=(uint32_t)player||seen[1]!=action||seen[2]!=(uint32_t)score||seen[3]!=message||seen[4]!=1||seen[5]!=flag||seen[6]!=flag)die("shot caller arguments/stack");
 }
 free(match);puts("{\"cases\":8,\"mismatches\":0,\"arguments\":6,\"fifth_source\":\"frame+78\",\"callee_cleanup_bytes\":24}");return 0;
}
