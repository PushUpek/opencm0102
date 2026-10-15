#define main scaling_main
#include "main.c"
#undef main
static LONG CALLBACK fail_visibility(EXCEPTION_POINTERS *e) {fprintf(stderr,"oracle exception %lx\n",e->ExceptionRecord->ExceptionCode);ExitProcess(2);return 0;}
typedef int (__attribute__((thiscall)) *Overview)(void *,int,int *);
typedef int (__attribute__((thiscall)) *Grid)(void *,int,int,uint32_t,int *);
int main(int argc,char **argv) {
    if(argc!=4)return 1;AddVectoredExceptionHandler(1,fail_visibility);
    unsigned char *image=map_image(argv[1]);
    Overview overview=(Overview)(image+0x1b3460);Grid grid=(Grid)(image+0x1b4ee0);
    FILE *in=fopen(argv[2],"rb"),*out=fopen(argv[3],"wb");if(!in||!out)die("open visibility bundles");
    uint32_t count;if(fread(&count,4,1,in)!=1||count>10000)die("bad visibility count");
    for(uint32_t i=0;i<count;i++) {
        uint32_t size;if(fread(&size,4,1,in)!=1||size<1373||size>4096)die("bad tactic length");
        unsigned char data[4096],context[0x18e3]={0};
        if(fread(data,1,size,in)!=size)die("read tactic");
        memcpy(context+0x12d,data+258,22);memcpy(context+0x143,data+280,11);memcpy(context+0x164,data+313,1056);
        for(int slot=0;slot<11;slot++) {
            int overlap=0,visible=overview(context,slot,&overlap);
            unsigned char values[50];values[0]=(unsigned char)visible;values[1]=(unsigned char)overlap;
            int offset=2;
            for(int state=0;state<2;state++)for(int x=0;x<3;x++)for(int y=0;y<4;y++) {
                overlap=0;visible=grid(context,slot,state,(uint32_t)x|((uint32_t)y<<16),&overlap);
                values[offset++]=(unsigned char)visible;values[offset++]=(unsigned char)overlap;
            }
            if(fwrite(values,1,50,out)!=50)die("write visibility");
        }
    }
    if(fclose(in)||fclose(out))die("close visibility bundles");
    fprintf(stderr,"completed %u original visibility tactics\n",count);return 0;
}
