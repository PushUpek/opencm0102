/* Observe the real cleanup while preserving the earlier checkpoint frame. */
static void*clean_nodes[2],*clean_data[2];static HANDLE clean_heap;
static BOOL WINAPI clean_free(HANDLE h,DWORD flags,LPVOID p){
 if(h!=clean_heap||flags||clean_meta[7]>=4)die("continuous cleanup heap");uint32_t token=0;
 for(unsigned j=0;j<pressure_length;j++){if(p==clean_data[j])token=200+j;if(p==clean_nodes[j])token=100+j;}
 if(!token)die("continuous cleanup unknown free");for(unsigned j=0;j<clean_meta[7];j++)if(clean_meta[8+j]==token)die("continuous cleanup double free");
 clean_meta[8+clean_meta[7]++]=token;return reg_real_free(h,flags,p);
}
static void clean_normalize_abi(unsigned char*p){memcpy(p,bridge_before,16);memcpy(p+0x2ac,bridge_before+0x2ac,20);}
__attribute__((used,noinline))static void clean_capture(uint32_t*regs){
 unsigned char*s=(void*)clean_sp;memcpy(bridge_after,s,768);bridge_regs[0]=regs[7];bridge_regs[1]=regs[4];bridge_regs[2]=regs[2];bridge_regs[3]=regs[1];bridge_regs[4]=regs[0];
 unsigned char*node=(void*)get32(s+0x7a);unsigned n=0;while(node){if(n>=2)die("continuous cleanup nodes");clean_nodes[n]=node;clean_data[n]=(void*)get32(node);node=(void*)get32(node+6);n++;}
 clean_meta[0]=1;clean_heap=(HANDLE)get32(va(0xde4400));normalize_pipeline_list(clean_heap);clean_normalize_abi(bridge_after);put32(va(0x96715c),(uint32_t)clean_free);
}
__attribute__((naked))static void clean_observe(void){__asm__ volatile("pushfl\n pushal\n movl _clean_sp,%eax\n addl $0x2ac,%eax\n movl %eax,%fs:0\n pushl %esp\n call _clean_capture\n addl $4,%esp\n popal\n popfl\n jmp *_clean_body");}
__attribute__((used,noinline))static void clean_finish_capture(uint32_t*regs){
 if(!clean_meta[0]){memcpy(bridge_after,(void*)clean_sp,768);bridge_regs[0]=regs[7];bridge_regs[1]=regs[4];bridge_regs[2]=regs[2];bridge_regs[3]=regs[1];bridge_regs[4]=regs[0];clean_normalize_abi(bridge_after);}
 else{unsigned char*s=(void*)clean_sp;clean_meta[12]=get32(s+0x7a);clean_meta[13]=*(uint16_t*)(s+0x78);uint32_t tail=get32(s+0x7e);for(unsigned j=0;j<pressure_length;j++)if(tail==(uint32_t)clean_nodes[j])clean_meta[14]=100+j;clean_meta[15]=get32(s+0x82);put32(va(0x96715c),(uint32_t)reg_real_free);}
}
__attribute__((naked,used))static void clean_finish(void){__asm__ volatile(
 "pushal\n pushl %esp\n call _clean_finish_capture\n addl $4,%esp\n popal\n movl _clean_old_seh,%eax\n movl %eax,%fs:0\n movl _clean_outer,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
static void clean_setup(void){
 clean_handler=va(0x95d46b);clean_body=post_permanent(0x713cc5,(unsigned char[]){0x8d,0x4c,0x24,0x78,0xc7,0x84,0x24,0xb4,2,0,0,0xff,0xff,0xff,0xff},15,clean_observe);
}

static void clean_seed_initial(HANDLE heap,unsigned emitted){
 unsigned n=((emitted>=54&&emitted<=56)||(emitted>=63&&emitted<=65)||(emitted>=158&&emitted<=160)||(emitted>=366&&emitted<=368))?1:0;
 memset(bridge_before+0x78,0,14);if(!n)return;
 unsigned char*node=HeapAlloc(heap,HEAP_ZERO_MEMORY,14),*data=HeapAlloc(heap,HEAP_ZERO_MEMORY,446);if(!node||!data)die("initial owner allocation");
 put16(bridge_before+0x78,1);put32(bridge_before+0x7a,(uint32_t)node);put32(bridge_before+0x7e,(uint32_t)node);put32(node,(uint32_t)data);put16(node+4,446);
}
