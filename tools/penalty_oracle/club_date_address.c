/* Whole original 0076E040. Private PE; returned synthetic address is never read. */
#define main unused_penalty_main
#include "main.c"
#undef main
__attribute__((used)) static void *entry;
__attribute__((used)) static uint32_t manager[2],record_id,selector,result,saved_sp,abi_ok;
__attribute__((naked)) static void execute(void){__asm__ volatile(
 "pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n"
 "movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n"
 "pushl _selector\n pushl $_record_id\n movl $_manager,%ecx\n call *_entry\n movl %eax,_result\n movl $0,_abi_ok\n"
 "cmpl _saved_sp,%esp\n jne 1f\n cmpl $0x12345678,%ebp\n jne 1f\n cmpl $0x23456789,%ebx\n jne 1f\n"
 "cmpl $0x3456789a,%esi\n jne 1f\n cmpl $0x456789ab,%edi\n jne 1f\n movl $1,_abi_ok\n"
 "1: movl _saved_sp,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
int main(int argc,char **argv){
 if(argc!=3)return 1;
 unsigned char *image=map_image(argv[1]);entry=image+0x76e040-0x400000;
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");
 uint32_t header[]={0x31414443,65536,20};fwrite(header,4,3,out);
 for(uint32_t k=0;k<65536;k++){
  uint32_t group=k>>8;
  uint32_t ids[]={0,1,0x7fffffff,0x80000000,0xffffffff,0x0253c825,0x40000000,group*0x1020305};
  record_id=ids[group%8];selector=(k*0x9e377900u&0xffffff00u)|(k&255);
  manager[0]=0xdeadbeef;manager[1]=(uint32_t[]){0,1,0x7fffffff,0x80000000,0xfffffff0,group*0x19731973u}[group%6];
  uint32_t before[2];memcpy(before,manager,8);uint32_t id_before=record_id;
  unsigned short cw0,cw1,sw0,sw1;uint32_t seh0,seh1;
  __asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw0),"=m"(sw0),"=r"(seh0));execute();
  __asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw1),"=m"(sw1),"=r"(seh1));
  if(!abi_ok||cw0!=cw1||((sw0^sw1)&0x3800)||seh0!=seh1||memcmp(before,manager,8)||id_before!=record_id)die("ABI or input mutation");
  uint32_t row[]={k,manager[1],record_id,selector,result};if(fwrite(row,4,5,out)!=5)die("write");
 }
 if(fclose(out))die("close");
 VirtualFree(image,0,MEM_RELEASE);return 0;
}
