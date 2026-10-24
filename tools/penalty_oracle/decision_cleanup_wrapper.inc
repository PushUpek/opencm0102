__attribute__((used))static uint32_t clean_sp,clean_outer,clean_old_seh,clean_meta[16];
__attribute__((used))static void *clean_body,*clean_handler;
static void clean_setup(void);
__attribute__((naked))static void execute_pipeline(void){__asm__ volatile(
 "pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_clean_outer\n subl $0x310,%esp\n movl %esp,_clean_sp\n"
 "movl %esp,%edi\n movl $_bridge_before,%esi\n movl $768,%ecx\n rep movsb\n"
 "movl $0x456789ab,0(%esp)\n movl $0x3456789a,4(%esp)\n movl $0x12345678,8(%esp)\n movl $0x23456789,12(%esp)\n"
 "movl %fs:0,%eax\n movl %eax,_clean_old_seh\n movl %eax,0x2ac(%esp)\n movl _clean_handler,%eax\n movl %eax,0x2b0(%esp)\n "
 "movl $1f,0x2b8(%esp)\n movl _bridge_subject,%esi\n movzbl 0x27(%esi),%ebx\n movl _bridge_cached,%eax\n jmp *_bridge_entry\n"
 "1: movl $1,_clean_meta+4\n movzbl %al,%eax\n movl %eax,_clean_meta+20\n movl %esp,%eax\n subl _clean_sp,%eax\n movl %eax,_clean_meta+12\n movl -12(%esp),%eax\n movl %eax,_clean_meta+16\n movl %fs:0,%eax\n cmpl _clean_old_seh,%eax\n sete %al\n movzbl %al,%eax\n movl %eax,_clean_meta+8\n"
 "movl $0,_clean_meta+24\n cmpl $0x456789ab,%edi\n jne 2f\n cmpl $0x3456789a,%esi\n jne 2f\n cmpl $0x12345678,%ebp\n jne 2f\n cmpl $0x23456789,%ebx\n jne 2f\n movl $1,_clean_meta+24\n 2: jmp _clean_finish");}
