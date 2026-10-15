#define main scaling_main
#include "main.c"
#undef main

typedef int (__attribute__((thiscall)) *Cell)(void *,int,uint32_t,void *);
typedef int (__attribute__((thiscall)) *Grid)(void *,int,void *);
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
    Cell copy_cell=(Cell)(image+0x1b3f90),paste_cell=(Cell)(image+0x1b3de0);
    Grid copy_grid=(Grid)(image+0x1b42a0),paste_grid=(Grid)(image+0x1b4120);
    Summarize summarize=(Summarize)(image+0x1b59a0);
    FILE *in=fopen(argv[2],"rb"),*out=fopen(argv[3],"wb");if(!in||!out)die("open bundles");
    uint32_t count;if(fread(&count,4,1,in)!=1||count>1000)die("bad bundle count");
    for(uint32_t i=0;i<count;i++) {
        uint32_t size;if(fread(&size,4,1,in)!=1||size>4096||size<1373)die("bad tactic length");
        unsigned char data[4096],context[0x18e3]={0};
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
        uint32_t actions;if(fread(&actions,4,1,in)!=1 || actions>4096)die("bad action count");
        for(uint32_t step=0;step<actions;step++) {
            uint32_t action[4];if(fread(action,4,4,in)!=4)die("read action");
            int source=action[0]&1,state=action[2];uint32_t buffer[132];
            int full=(action[0]&2)!=0;
            if(full){if(!copy_grid(context,source,buffer))die("copy grid");}
            else {if(!copy_cell(context,source,action[1],buffer))die("copy cell");}
            uint32_t dirty=0xdeadbeef;memcpy(context+0x187f,&dirty,4);
            if(!(full?paste_grid(context,state,buffer):paste_cell(context,state,action[3],buffer)))die("original setter rejected action");
            memcpy(&dirty,context+0x187f,4);if(dirty)die("runtime field not cleared");
            if(fwrite(context+0x12d,2,11,out)!=11 || fwrite(context+0x14e,2,11,out)!=11 ||
               fwrite(context+0x143,1,11,out)!=11 || fwrite(context+0x187b,4,1,out)!=1 ||
               fwrite(context+0x164,1,1056,out)!=1056)die("write output");
        }
    }
    if(fclose(in)||fclose(out))die("close bundles");
    fprintf(stderr,"completed %lu original clipboard sequences\n",(unsigned long)count);
    VirtualFree(image,0,MEM_RELEASE);return 0;
}
