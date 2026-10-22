/* Real 005409B0 -> 0076D780 -> 0076E040, nonnull record. */
#define main unused_penalty_main
#include "main.c"
#undef main
__attribute__((used)) static void *entry_pred,*entry_sel,*entry_address;
__attribute__((used)) static uint32_t manager[2],record_id,flag,result,predicate,selected,saved_sp,abi_ok;
__attribute__((naked)) static void execute(void){__asm__ volatile(
 "pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n"
 "movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n"
 "pushl $_record_id\n call *_entry_pred\n addl $4,%esp\n movl %eax,_predicate\n"
 "pushl _flag\n pushl $_record_id\n movl $_manager,%ecx\n call *_entry_sel\n movzbl %al,%edx\n movl %edx,_selected\n"
 "pushl %eax\n pushl $_record_id\n movl $_manager,%ecx\n call *_entry_address\n movl %eax,_result\n movl $0,_abi_ok\n"
 "cmpl _saved_sp,%esp\n jne 1f\n cmpl $0x12345678,%ebp\n jne 1f\n cmpl $0x23456789,%ebx\n jne 1f\n"
 "cmpl $0x3456789a,%esi\n jne 1f\n cmpl $0x456789ab,%edi\n jne 1f\n movl $1,_abi_ok\n"
 "1: movl _saved_sp,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
int main(int argc,char **argv){
 if(argc!=3)return 1;
 unsigned char *image=map_image(argv[1]);entry_pred=image+0x5409b0-0x400000;entry_sel=image+0x76d780-0x400000;entry_address=image+0x76e040-0x400000;
 uint32_t value;memcpy(&value,image+0x540a2c-0x400000,4);if(value!=0xae235c)die("relocation hi");
 value=(uint32_t)(image+0xae235c-0x400000);memcpy(image+0x540a2c-0x400000,&value,4);
 memcpy(&value,image+0x540a32-0x400000,4);if(value!=0xae2350)die("relocation lo");
 value=(uint32_t)(image+0xae2350-0x400000);memcpy(image+0x540a32-0x400000,&value,4);
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");
 uint32_t header[]={0x31534443,65536,36};fwrite(header,4,3,out);
 for(uint32_t k=0;k<65536;k++){
  uint32_t g=k/8;uint32_t edge[]={0,1,0x7fffffff,0x80000000,0xffffffff,0x80000001,0x7ffffffe,g*0x19731973u};
  uint32_t lo=edge[(g/8)%8],hi=edge[g%8],threshold=hi-lo;
  record_id=(uint32_t[]){threshold-1,threshold,threshold+1,0,0x7fffffff,0x80000000,0xffffffff,g*0x1020305u}[(g/64)%8];
  flag=(uint32_t[]){0,1,8,255,256,0x80000000,0xdead0000,0xffffffff}[k%8];
  manager[0]=0xdeadbeef;manager[1]=edge[(g/512)%8];
  memcpy(image+0xae2350-0x400000,&lo,4);memcpy(image+0xae235c-0x400000,&hi,4);
  uint32_t before[2];memcpy(before,manager,8);uint32_t id_before=record_id,flag_before=flag;
  unsigned short cw0,cw1,sw0,sw1;uint32_t seh0,seh1;
  __asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw0),"=m"(sw0),"=r"(seh0));execute();
  __asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw1),"=m"(sw1),"=r"(seh1));
  if(!abi_ok||cw0!=cw1||((sw0^sw1)&0x3800)||seh0!=seh1||memcmp(before,manager,8)||id_before!=record_id||flag_before!=flag)die("ABI or input mutation");
  if(memcmp(image+0xae2350-0x400000,&lo,4)||memcmp(image+0xae235c-0x400000,&hi,4))die("global mutation");
  uint32_t row[]={k,lo,hi,record_id,flag,manager[1],predicate,selected,result};if(fwrite(row,4,9,out)!=9)die("write");
 }
 if(fclose(out))die("close");
 VirtualFree(image,0,MEM_RELEASE);return 0;
}
