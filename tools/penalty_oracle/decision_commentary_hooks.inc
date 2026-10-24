static uint32_t commentary_calls;
static unsigned char commentary_variants[3*272];
__attribute__((used))static void*commentary_original;
__attribute__((used,noinline))static void commentary_capture(unsigned char*frame,uint32_t ret,uint32_t self,uint32_t bp){post_capture(frame,ret-(uint32_t)image+0x400000-5,7,self,bp);commentary_calls++;}
__attribute__((naked,used))static void commentary_after(void){__asm__ volatile("jmp *_exec_epilogue");}
__attribute__((naked))static void commentary_call(void){__asm__ volatile("pushfl\n pushal\n leal 68(%esp),%eax\n movl 36(%esp),%edx\n pushl %ebp\n pushl %ecx\n pushl %edx\n pushl %eax\n call _commentary_capture\n addl $16,%esp\n popal\n popfl\n movl $_commentary_after,(%esp)\n jmp *_commentary_original");}
static void commentary_setup(void){
 commentary_original=va(0x6d6f70);
 const uint32_t ds[]={0x6d7092,0x6d71ab,0x6d71b4,0x6d71c1,0x6d71d9,0x6d72d2,0x6d72dc,0x6d7480,0x6d74e9,0x6d7507,0x6d75cb,0x6d75e1};
 for(unsigned j=0;j<sizeof(ds)/sizeof(*ds);j++){uint32_t b=get32(va(ds[j]));if(b<0xb68788||b>0xb6879a)die("comment definition relocation");direction_rebase(ds[j],b);}
 direction_rebase(0x6d7737,0x6d7874);direction_rebase(0x6d773e,0x6d7868);for(unsigned j=0;j<3;j++)direction_rebase(0x6d7868+j*4,get32(va(0x6d7868+j*4)));
 for(unsigned j=0;j<3;j++)put16(commentary_variants+j*272,j+1);
 for(unsigned j=0;j<677;j++){unsigned char*d=va(0xb68788+j*18);memset(d,0,18);put32(d+8,(uint32_t)commentary_variants);put16(d+12,3);put32(d+14,6);}
 const uint32_t rng[]={0x6d61fd,0x6d628f,0x6d6542,0x6d6653,0x6d66f6,0x6d68b8,0x6d6908,0x6d6958,0x6d69af,0x6d6b62,0x6d6e58,0x6d5d8a,0x6d5fcf,0x6d71b9};for(unsigned j=0;j<sizeof(rng)/sizeof(*rng);j++)call_hook(rng[j],0x90cfc0,observe_tactic_rng);
 const uint32_t sites[]={0x70eee4,0x70fa6f,0x70fbcc,0x7100ce,0x71024e};
 for(unsigned j=0;j<5;j++){uint32_t a=sites[j];if(*(unsigned char*)va(a)!=0xe8||get32(va(a+1))+a+5!=0x6d6f70)die("comment call fingerprint");put32(va(a+1),(uint32_t)commentary_call-(uint32_t)va(a+5));}
}
static void commentary_write(FILE*f){
 uint32_t meta[]={commentary_calls,post_values[1]&&commentary_calls?post_values[1]+5:0,0,0};fwrite(meta,4,4,f);fwrite(arena+0x25000,1,0x2d6c,f);
 for(unsigned side=0;side<2;side++)for(unsigned j=0;j<677;j++){uint32_t at=4*(0x1f40+j+1000*side)-0x7ae2;fwrite(arena+at,4,1,f);}
}
