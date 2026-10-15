#define main scaling_main
#include "main.c"
#undef main
static LONG CALLBACK fail_reference(EXCEPTION_POINTERS *e) {fprintf(stderr,"oracle exception %lx\n",e->ExceptionRecord->ExceptionCode);ExitProcess(2);return 0;}
typedef int (__cdecl *Reference)(uint32_t,char,uint32_t,int16_t *);
int main(int argc,char **argv) {
    if(argc!=3)return 1;
    AddVectoredExceptionHandler(1,fail_reference);
    unsigned char *image=map_image(argv[1]);
    Reference reference=(Reference)(image+0x1b7e60);
    FILE *out=fopen(argv[2],"wb");if(!out)die("open reference output");
    unsigned count=0;
    for(unsigned mask=0;mask<8192;mask++) {
        if(!(mask&0x7f) || (!(mask&1) && !(mask&0xf80)))continue;
        for(int state=0;state<2;state++)for(int x=0;x<3;x++)for(int y=0;y<4;y++) {
            int16_t point[2];if(!reference(mask,state,x|(y<<16),point))die("reference rejected");
            if(fwrite(point,4,1,out)!=1)die("write reference");count++;
        }
    }
    if(fclose(out))die("close reference");
    fprintf(stderr,"completed %u original reference points\n",count);return 0;
}
