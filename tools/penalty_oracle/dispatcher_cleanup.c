/* Execute original dispatcher cleanup and real SEH/RET4 epilogue on a private frame. */
#define ACTION_DIRECTION_PREFIX_NO_MAIN
#include "action_direction_prefix.c"
#include "event_registration.inc"
__attribute__((used))static void*cleanup_entry,*cleanup_handler;
__attribute__((used))static unsigned char inline_list[14],after_list[14];
__attribute__((used))static uint32_t outer_sp,old_seh,final_seh,stack_ok,regs_ok,cleanup_state,cleanup_al;
__attribute__((naked))static void cleanup_execute(void){__asm__ volatile(
 "pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_outer_sp\n subl $0x2c0,%esp\n"
 "movl $0x456789ab,0(%esp)\n movl $0x3456789a,4(%esp)\n movl $0x12345678,8(%esp)\n movl $0x23456789,12(%esp)\n"
 "movl %fs:0,%eax\n movl %eax,_old_seh\n movl %eax,0x2ac(%esp)\n movl _cleanup_handler,%eax\n movl %eax,0x2b0(%esp)\n movl $7,0x2b4(%esp)\n leal 0x2ac(%esp),%eax\n movl %eax,%fs:0\n"
 "movl $1f,0x2b8(%esp)\n movl $0xabba1234,0x2bc(%esp)\n movl %esp,%edi\n addl $0x78,%edi\n movl $_inline_list,%esi\n movl $14,%ecx\n rep movsb\n jmp *_cleanup_entry\n"
 "1: movzbl %al,%eax\n movl %eax,_cleanup_al\n movl %fs:0,%eax\n movl %eax,_final_seh\n movl -12(%esp),%eax\n movl %eax,_cleanup_state\n movl $0,_stack_ok\n cmpl _outer_sp,%esp\n jne 2f\n movl $1,_stack_ok\n 2: movl $0,_regs_ok\n cmpl $0x456789ab,%edi\n jne 3f\n cmpl $0x3456789a,%esi\n jne 3f\n cmpl $0x12345678,%ebp\n jne 3f\n cmpl $0x23456789,%ebx\n jne 3f\n movl $1,_regs_ok\n"
 "3: leal -0x248(%esp),%esi\n movl $_after_list,%edi\n movl $14,%ecx\n rep movsb\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
int main(int argc,char**argv){
 if(argc!=3)die("cleanup usage");image=map_image(argv[1]);reg_init_image();cleanup_entry=va(0x713cc5);cleanup_handler=va(0x95d46b);
 if(memcmp(va(0x713cc5),"\x8d\x4c\x24\x78",4)||memcmp(va(0x713bf6),"\xc2\x04\x00",3))die("cleanup fingerprint");
 FILE*f=fopen(argv[2],"wb");if(!f)die("cleanup output");uint32_t header[]={0x31434453,1536,128};fwrite(header,4,3,f);unsigned short old,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(old));
 for(unsigned k=0;k<1536;k++){
  unsigned profile=k/3;RegSnap seed={0};seed.present=1;seed.n=profile%9;seed.count=profile%11==0?65535:seed.n;seed.cursor=seed.n?100+profile%seed.n:0;
  for(unsigned j=0;j<seed.n;j++){seed.nodes[j].data[0]=j;seed.nodes[j].size=6;}
  reg_seed(&seed);memcpy(inline_list,reg_header,14);reg_hooks(0);
  unsigned short cw,sw0,sw1;__asm__ volatile("fnclex; fldcw %1; fnstsw %0":"=m"(sw0):"m"(modes[k%3]));cleanup_execute();__asm__ volatile("fnstcw %0; fnstsw %1":"=m"(cw),"=m"(sw1));
  if(!stack_ok||!regs_ok||final_seh!=old_seh||cleanup_state!=0xffffffff||cleanup_al||cw!=modes[k%3]||((sw0^sw1)&0x3800))die("cleanup ABI/SEH/CW/TOP");
  uint32_t row[32]={0};row[0]=k;row[1]=(unsigned[]){24,53,64}[k%3];row[2]=seed.n;row[3]=seed.count;row[4]=seed.cursor;row[5]=reg_free_count;
  memcpy(row+6,reg_free_tokens,reg_free_count*4);row[24]=(uint16_t)(after_list[0]|after_list[1]<<8);row[25]=reg_token((void*)get32(after_list+2));row[26]=reg_token((void*)get32(after_list+6));row[27]=reg_token((void*)get32(after_list+10));row[28]=stack_ok;row[29]=regs_ok;row[30]=final_seh==old_seh;row[31]=cleanup_state;
  ((void(__cdecl*)(void*))va(0x944c94))(reg_header);reg_header=NULL;reg_cleanup();
  if(fwrite(row,4,32,f)!=32)die("cleanup write");
 }
 __asm__ volatile("fldcw %0"::"m"(old));if(fclose(f))die("cleanup close");return 0;
}
