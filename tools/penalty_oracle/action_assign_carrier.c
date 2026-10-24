/* Complete006F0630, actual RET, whole normalized match and aliases. */
#define ACTION_DIRECTION_PREFIX_NO_MAIN
#include "action_direction_prefix.c"
__attribute__((naked))static void carrier_execute(void){__asm__ volatile("pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n movl _match_pointer,%ecx\n call *_entry\n movl $0,_abi_ok\n cmpl _saved_sp,%esp\n jne 1f\n cmpl $0x12345678,%ebp\n jne 1f\n cmpl $0x23456789,%ebx\n jne 1f\n cmpl $0x3456789a,%esi\n jne 1f\n cmpl $0x456789ab,%edi\n jne 1f\n movl $1,_abi_ok\n 1: popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
int main(int argc,char**argv){
 if(argc!=3)die("carrier usage");image=map_image(argv[1]);entry=va(0x6f0630);unsigned char*match=VirtualAlloc((void*)0x20000000,65536,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE);if(match!=(void*)0x20000000)die("carrier arena");match_pointer=match+0x4796;
 FILE*f=fopen(argv[2],"wb");if(!f)die("carrier output");uint32_t header[]={0x31435241,3072,131088};fwrite(header,4,3,f);unsigned short saved,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(saved));
 for(unsigned k=0;k<3072;k++){
  unsigned v=k/3;uint32_t row[]={k,(unsigned[]){24,53,64}[k%3],(uint32_t)match,0};memset(match,(v*73)&255,65536);unsigned char*s=match+0x4796,*p=match+0x4796+20*446,*old=match+0x4796+21*446;
  for(unsigned j=0;j<40;j++){unsigned char*q=match+0x4796+j*446;put32(q+0x19e,(uint32_t)match);q[0x27]=(j/20);q[0x19]=j%11;}
  put32(s+0x19e,v%17==0?0:(uint32_t)match);s[0x19]=(unsigned char[]){0,1,10,11,127,128,255}[v/108%7];s[0x27]=v%2;s[0x102]=v%9;s[0x103]=v/9%12;p[0x27]=v/7%2;
  for(unsigned side=0;side<2;side++){put32(match+0x8ebc+side*4,(uint32_t)match+0xe000+side*32);for(unsigned j=0;j<11;j++)put16(match+0xe000+side*32+j*2,(uint16_t[]){0,1,0x1234}[(v/36+side+j)%3]);}
  put32(match+0xf582,(uint32_t[]){0,(uint32_t)s,(uint32_t)old}[v/3%3]);put32(match+0xf576,(uint32_t[]){0,(uint32_t)s,(uint32_t)p,(uint32_t)old}[v/11%4]);match[0x8eab]=(unsigned char[]){0,1,255}[v/13%3];match[0x8d46]=(unsigned char[]){0,1,9,10,127,128,255}[v/19%7];match[0x8d47]=(unsigned char[]){255,128,127,10,9,1,0}[v/23%7];match[0x1a5]=v/31%2;match[0x1a6]=v/37%2;
  fwrite(row,4,4,f);fwrite(match,1,65536,f);unsigned short cw,sw0,sw1;__asm__ volatile("fnclex; fldcw %1; fnstsw %0":"=m"(sw0):"m"(modes[k%3]));carrier_execute();__asm__ volatile("fnstcw %0; fnstsw %1":"=m"(cw),"=m"(sw1));if(!abi_ok||cw!=modes[k%3]||((sw0^sw1)&0x3800))die("carrier ABI/CW/TOP");fwrite(match,1,65536,f);
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(f))die("carrier close");return 0;
}
