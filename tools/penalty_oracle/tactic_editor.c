#define main scaling_main
#include "main.c"
#undef main

typedef int (__attribute__((thiscall)) *EditorPoint)(void *,int,uint32_t);
typedef void (__attribute__((thiscall)) *Summarize)(void *);
static unsigned char *mapped_base;

static LONG CALLBACK fail_on_exception(EXCEPTION_POINTERS *exception) {
    fprintf(stderr,"oracle exception 0x%08lx at original VA 0x%08lx, memory 0x%08lx\n",
            exception->ExceptionRecord->ExceptionCode,
            (unsigned long)((unsigned char *)exception->ExceptionRecord->ExceptionAddress-mapped_base+0x400000),
            (unsigned long)exception->ExceptionRecord->ExceptionInformation[1]);
    fflush(stderr);ExitProcess(2);return EXCEPTION_CONTINUE_SEARCH;
}

int main(int argc,char **argv) {
    if(argc!=4){fprintf(stderr,"usage: tactic_actions_oracle original.exe input.bundle output.bin\n");return 1;}
    AddVectoredExceptionHandler(1,fail_on_exception);
    unsigned char *image=map_image(argv[1]);
    mapped_base=image;
    /* Only live absolute data references on the valid-input path of 0x005B3560. */
    uint32_t table=(uint32_t)(image+0x5cc368);
    memcpy(image+0x1b3640+1,&table,4);
    memcpy(image+0x1b37e4+1,&table,4);
    memcpy(image+0x1b365f+3,&table,4);
    uint32_t address=(uint32_t)(image+0x1b5c4c);
    memcpy(image+0x1b5a8d+2,&address,4);
    address=(uint32_t)(image+0x1b5c2c);
    memcpy(image+0x1b5a93+3,&address,4);
    for(int i=0;i<8;i++) {
        memcpy(&address,image+0x1b5c2c+i*4,4);
        if(address<0x5b5a60||address>0x5b5c2c)die("unexpected formation jump target");
        address=(uint32_t)image+address-0x400000;
        memcpy(image+0x1b5c2c+i*4,&address,4);
    }
    FlushInstructionCache(GetCurrentProcess(),image+0x1b3560,0x5100);
    EditorPoint edit_point=(EditorPoint)(image+0x4a9e90);
    Summarize summarize=(Summarize)(image+0x1b59a0);
    FILE *in=fopen(argv[2],"rb"),*out=fopen(argv[3],"wb");if(!in||!out)die("open bundles");
    uint32_t count;if(fread(&count,4,1,in)!=1||count>10000)die("bad bundle count");
    for(uint32_t i=0;i<count;i++) {
        uint32_t size;if(fread(&size,4,1,in)!=1||size>4096||size<1373)die("bad tactic length");
        unsigned char data[4096],ui[0xc500]={0};
        unsigned char *context=ui+0xe44;
        if(fread(data,1,size,in)!=size)die("read tactic");
        uint32_t marker;memcpy(&marker,data,4);marker-=0x75bcd15;
        if(marker!=0x98ec5c && marker!=0x98ec5e)die("unsupported tactic marker");
        memcpy(context+0x33,data+4,250);
        memcpy(context+0x187b,data+254,4);
        memcpy(context+0x12d,data+258,22);
        memcpy(context+0x143,data+280,11);
        memcpy(context+0x14e,data+291,22);
        memcpy(context+0x164,data+313,1056);
        summarize(context);
        uint32_t actions;if(fread(&actions,4,1,in)!=1 || actions>10000)die("bad action count");
        for(uint32_t step=0;step<actions;step++) {
            uint32_t action[5];if(fread(action,4,5,in)!=5)die("read editor action");
            int slot=(int)action[0],mode=(int)action[1],locked=(int)action[2];
            int16_t cell[2],point[2];memcpy(cell,&action[3],4);memcpy(point,&action[4],4);
            if(slot<0||slot>10||mode<1||mode>3||locked<0||locked>1||cell[0]<0||cell[0]>2||cell[1]<0||cell[1]>3||point[0]<0||point[0]>26||point[1]<0||point[1]>35)die("invalid editor action");
            memcpy(ui+0xe40,&locked,4);ui[0x2727]=(unsigned char)mode;memcpy(ui+0x2729,&action[3],4);
            memset(ui+0xc4de,0,4);memset(ui+0x4a5f,0,4);memset(ui+0x4a63,0,0x3c1f);
            uint32_t result=(uint32_t)edit_point(ui,slot,action[4]);
            unsigned char *parts[2]={context,ui+0x4a63};
            for(int part=0;part<2;part++) {
                unsigned char *t=parts[part];
                if(fwrite(t+0x12d,2,11,out)!=11 || fwrite(t+0x14e,2,11,out)!=11 ||
                   fwrite(t+0x143,1,11,out)!=11 || fwrite(t+0x187b,4,1,out)!=1 ||
                   fwrite(t+0x164,1,1056,out)!=1056)die("write editor output");
            }
            if(fwrite(&result,4,1,out)!=1 || fwrite(ui+0xc4de,4,1,out)!=1 || fwrite(ui+0x4a5f,4,1,out)!=1)die("write editor flags");
        }
    }
    if(fclose(in)||fclose(out))die("close bundles");
    fprintf(stderr,"completed %lu original editor sequences\n",(unsigned long)count);
    VirtualFree(image,0,MEM_RELEASE);return 0;
}
