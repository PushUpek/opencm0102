#define main scaling_main
#include "main.c"
#undef main
static LONG CALLBACK fail_random(EXCEPTION_POINTERS *e) {fprintf(stderr,"oracle exception %lx\n",e->ExceptionRecord->ExceptionCode);ExitProcess(2);return 0;}
static void relocate(unsigned char *image,uint32_t start,uint32_t end,uint32_t old,unsigned expected) {
    unsigned count=0;uint32_t address=(uint32_t)image+old-0x400000;
    for(uint32_t p=start;p+4<=end;p++) {
        uint32_t value;memcpy(&value,image+p-0x400000,4);
        if(value==old) {memcpy(image+p-0x400000,&address,4);count++;p+=3;}
    }
    if(count!=expected)die("unexpected relocation count");
}
typedef int (__cdecl *Bounded)(int);
typedef void (__cdecl *Seed)(uint32_t);
static void snapshot(FILE *out,unsigned char *image,int result) {
    uint32_t pointer,state[4];memcpy(&state[0],image+0x6d6c30,4);memcpy(&pointer,image+0x9e1f60,4);
    state[1]=(pointer-(uint32_t)(image+0x6a2454))/4;
    memcpy(&state[2],image+0x9e1f5c,4);memcpy(&state[3],&result,4);
    if(state[1]>=51000 || fwrite(state,4,4,out)!=4)die("write snapshot");
}
int main(int argc,char **argv) {
    if(argc!=4)return 1;
    AddVectoredExceptionHandler(1,fail_random);
    unsigned char *image=map_image(argv[1]);
    relocate(image,0x9469fa,0x946a23,0xad6c30,3);
    relocate(image,0x90cfc0,0x90d126,0xde1f60,7);
    relocate(image,0x90cfc0,0x90d126,0xde2798,2);
    relocate(image,0x90cfc0,0x90d126,0xde1f5c,3);
    relocate(image,0x90cfc0,0x90d126,0xaa2454,4);
    relocate(image,0x90cfc0,0x90d126,0xad4130,2);
    relocate(image,0x90cfc0,0x90d126,0x970a70,1);
    // Omit only diagnostic seed-string formatting; seed=0/clock path is not executed.
    if(image[0x50d0c8]!=0xe8)die("unexpected log call");
    memset(image+0x50d0c8,0x90,5);
    FlushInstructionCache(GetCurrentProcess(),image+0x50cfc0,0x200);
    FlushInstructionCache(GetCurrentProcess(),image+0x5469fa,0x30);
    FILE *in=fopen(argv[2],"rb"),*out=fopen(argv[3],"wb");if(!in||!out)die("open random bundles");
    Seed seed=(Seed)(image+0x50d0a0);Bounded bounded=(Bounded)(image+0x50cfc0);
    uint32_t sequences;if(fread(&sequences,4,1,in)!=1||sequences>300000)die("bad sequence count");
    uint32_t steps=0;
    unsigned short before;__asm__ volatile("fnstcw %0":"=m"(before));
    for(uint32_t i=0;i<sequences;i++) {
        uint32_t h[5];if(fread(h,4,5,in)!=5||h[4]>1000000)die("bad sequence");
        unsigned short cw=(unsigned short)h[3];if(cw!=0x7f&&cw!=0x27f&&cw!=0x37f)die("bad precision");
        __asm__ volatile("fldcw %0"::"m"(cw));
        if(h[0]==0) {
            if(h[1]==0)die("clock seed excluded");seed(h[1]);
        } else if(h[0]==1) {
            if(h[2]>=51000)die("invalid injected index");
            memcpy(image+0x6d6c30,&h[1],4);
            uint32_t p=(uint32_t)(image+0x6a2454)+h[2]*4;memcpy(image+0x9e1f60,&p,4);
            p=(uint32_t)(image+0x6d4130);memcpy(image+0x9e2798,&p,4);
            p=h[1]&32767;memcpy(image+0x9e1f5c,&p,4);
        } else die("bad mode");
        snapshot(out,image,0);
        for(uint32_t j=0;j<h[4];j++) {
            int bound;if(fread(&bound,4,1,in)!=1)die("read bound");
            int value=bounded(bound);snapshot(out,image,value);steps++;
        }
    }
    __asm__ volatile("fldcw %0"::"m"(before));
    if(fclose(in)||fclose(out))die("close random bundles");
    fprintf(stderr,"completed %u random sequences / %u draws\n",sequences,steps);return 0;
}
