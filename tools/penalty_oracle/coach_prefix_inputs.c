/* Original006E1090 to006E1415 on an exported computed arena. Only this
 * private observer replaces assignment, dead ownership result, and two RNG
 * values chosen to exercise the same recorded policy arm. */
#define main unused_penalty_main
#include "main.c"
#undef main
static uint32_t observed[145],rng_count;static void*entry,*team;
static uint32_t rd(const void*p){uint32_t v;memcpy(&v,p,4);return v;}
static void wr(void*p,uint32_t v){memcpy(p,&v,4);}
static void patch_jump(unsigned char*image,unsigned address,void*target){unsigned char*p=image+address-0x400000;p[0]=0xe9;wr(p+1,(uint32_t)((unsigned char*)target-p-5));}
static int __cdecl bounded(int bound){if(rng_count==0&&bound==2000){rng_count++;return 100;}if(rng_count==1&&bound==-4000){rng_count++;return -3000;}die("unexpected prefix RNG");return 0;}
static void __cdecl record(const uint32_t*args,const unsigned char*frame){
 observed[0]=args[8];observed[1]=(uint8_t)args[1];observed[2]=(uint8_t)args[3];observed[3]=args[6];observed[4]=args[13];
 if(observed[1]>20||observed[2]>20)die("prefix count");
 const uint32_t*candidates=(void*)args[0];const uint16_t*roles=(void*)args[2],*other=(void*)args[14];const uint64_t*options=(void*)args[11];const unsigned char*bytes=(void*)args[12];
 for(unsigned i=0;i<observed[1];i++)observed[5+i]=candidates[i];
 for(unsigned i=0;i<observed[2];i++){observed[25+i]=roles[i];observed[45+i]=other[i];observed[65+i]=frame[0x2c+i];observed[85+i]=bytes[i];observed[105+i]=(uint32_t)options[i];observed[125+i]=(uint32_t)(options[i]>>32);}
}
__attribute__((naked)) static void observe(void){__asm__ volatile("leal 4(%esp),%eax\n leal 0x40(%esp),%edx\n pushl %edx\n pushl %eax\n call _record\n addl $8,%esp\n ret");}
__attribute__((naked)) static void execute(void){__asm__ volatile("pushl %ebx\n pushl %esi\n pushl %edi\n pushl %ebp\n pushl $0\n movl _team,%ecx\n call *_entry\n popl %ebp\n popl %edi\n popl %esi\n popl %ebx\n ret");}
static void relocate(unsigned char*image,unsigned at,unsigned expected){if(rd(image+at-0x400000)!=expected)die("prefix relocation fingerprint");wr(image+at-0x400000,(uint32_t)(image+expected-0x400000));}
int main(int argc,char**argv){
 if(argc!=4)die("usage: prefix original arena output");unsigned char*image=map_image(argv[1]);unsigned char*a=VirtualAlloc((void*)0x20000000,1048576,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE);if(a!=(void*)0x20000000)die("prefix fixed arena");
 FILE*f=fopen(argv[2],"rb");if(!f||fread(a,1,1048576,f)!=1048576)die("prefix arena read");fclose(f);unsigned char*before=malloc(1048576);memcpy(before,a,1048576);
 relocate(image,0x6e10f9,0x6e0df0);relocate(image,0x6e110b,0x6e0fe0);relocate(image,0x53b97c,0xae2350);relocate(image,0x53b988,0xae235c);
 wr(image+0xae2350-0x400000,rd(a+0xff264));wr(image+0xae235c-0x400000,rd(a+0xff268));
 patch_jump(image,0x90cfc0,bounded);patch_jump(image,0x6e2000,observe);
 memcpy(image+0x200a50,"\x31\xc0\xc3",3); /* Pure result dead with club+CF null. */
 if(image[0x2e141a]!=0x83||image[0x2e1933]!=0x5f)die("prefix return fingerprint");
 image[0x2e141a]=0x83;image[0x2e141b]=0xc4;image[0x2e141c]=0x3c;patch_jump(image,0x6e141d,image+0x2e1933);
 entry=image+0x2e1090;team=a+0x9032;unsigned short saved,cw=0x27f,after,top0,top1;
 __asm__ volatile("fnstcw %0;fnstsw %1;fldcw %2":"=m"(saved),"=m"(top0):"m"(cw));execute();__asm__ volatile("fnstcw %0;fnstsw %1;fldcw %2":"=m"(after),"=m"(top1):"m"(saved));
 if(after!=cw||((top0^top1)&0x3800)||rng_count!=2||memcmp(before,a,1048576))die("prefix effects/CW/TOP");
 f=fopen(argv[3],"wb");if(!f||fwrite(observed,4,145,f)!=145||fclose(f))die("prefix result write");return 0;
}
