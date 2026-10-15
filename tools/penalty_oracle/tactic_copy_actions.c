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
    typedef int (__attribute__((thiscall)) *Paste)(void *);
    Paste paste=(Paste)(image+0x4a9cb0);
    unsigned char *code=VirtualAlloc(NULL,128,MEM_COMMIT|MEM_RESERVE,PAGE_EXECUTE_READWRITE);
    if(!code)die("allocate undo");
    const unsigned char prefix[]={0x55,0x56,0x57,0x8b,0x6c,0x24,0x10},suffix[]={0x5f,0x5e,0x5d,0xc3};
    memcpy(code,prefix,sizeof(prefix));memcpy(code+sizeof(prefix),image+0x4a1312,0x2a);
    memcpy(code+sizeof(prefix)+0x2a,suffix,sizeof(suffix));
    FlushInstructionCache(GetCurrentProcess(),code,128);
    void (__cdecl *undo)(void *)=(void *)code;
    /* Run original copy action bodies at their mapped addresses, keeping
       relative calls intact; replace only each exit continuation with RET. */
    image[0x4a13b8]=0xc3;image[0x4a142d]=0xc3;
    unsigned char *wrappers=VirtualAlloc(NULL,128,MEM_COMMIT|MEM_RESERVE,PAGE_EXECUTE_READWRITE);
    if(!wrappers)die("allocate copy wrappers");
    for(int j=0;j<2;j++) {
        unsigned char *w=wrappers+j*64;
        const unsigned char pre[]={0x55,0x56,0x57,0x8b,0x6c,0x24,0x10,0xbe};
        memcpy(w,pre,sizeof(pre));uint32_t target=(uint32_t)(image+(j?0x4a1401:0x4a1385));
        memcpy(w+8,&target,4);
        const unsigned char post[]={0x31,0xc0,0x31,0xd2,0xff,0xd6,0x5f,0x5e,0x5d,0xc3};
        memcpy(w+12,post,sizeof(post));
    }
    FlushInstructionCache(GetCurrentProcess(),image+0x4a1385,0xa9);
    FlushInstructionCache(GetCurrentProcess(),wrappers,128);
    void (__cdecl *copy_action[2])(void *)={(void *)wrappers,(void *)(wrappers+64)};
    FILE *in=fopen(argv[2],"rb"),*out=fopen(argv[3],"wb");if(!in||!out)die("open bundles");
    uint32_t count;if(fread(&count,4,1,in)!=1||count>1000)die("bad bundle count");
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
        uint32_t actions;if(fread(&actions,4,1,in)!=1 || actions>4096)die("bad action count");
        for(uint32_t step=0;step<actions;step++) {
            uint32_t action[4];if(fread(action,4,4,in)!=4)die("read action");
            uint32_t op=action[0];
            ui[0x2727]=action[2]&255;
            uint32_t locked=(action[2]>>8)&255;
            memcpy(ui+0xe40,&locked,4);memcpy(ui+0x2729,&action[3],4);
            unsigned char before[sizeof(ui)];memcpy(before,ui,sizeof(ui));
            uint32_t result;
            if(op==0 || op==1) {
                result=ui[0x2727]!=1;copy_action[op](ui);
                if(!result && memcmp(before,ui,sizeof(ui)))die("Overview copy changed UI");
                if(memcmp(before+0xe44,ui+0xe44,0x783e) ||
                   memcmp(before+0xc4de,ui+0xc4de,4))die("copy changed tactic or undo");
            } else if(op==3) {result=*(uint32_t *)(ui+0xc4de)!=0;undo(ui);}
            else if(op==2) {
                result=paste(ui);
                int allowed=!locked && ui[0x2727]!=1 && ui[0xc4dd]!=0;
                if(result!=(uint32_t)allowed)die("wrong callback result");
                if(!allowed && memcmp(before,ui,sizeof(ui)))die("rejected paste changed UI");
                if(allowed && memcmp(before+0xe44,ui+0x4a63,0x3c1f))die("incorrect full undo snapshot");
            } else die("unknown op");
            if(op>=2 && memcmp(before+0xc2a1,ui+0xc2a1,0x23d))die("clipboard changed");
            unsigned char *parts[2]={context,ui+0x4a63};
            for(int part=0;part<2;part++) {
                unsigned char *t=parts[part];
                if(fwrite(t+0x12d,2,11,out)!=11 || fwrite(t+0x14e,2,11,out)!=11 ||
                   fwrite(t+0x143,1,11,out)!=11 || fwrite(t+0x187b,4,1,out)!=1 ||
                   fwrite(t+0x164,1,1056,out)!=1056)die("write output");
            }
            if(fwrite(&result,4,1,out)!=1 || fwrite(ui+0xc4de,4,1,out)!=1 ||
               fwrite(ui+0x4a5f,4,1,out)!=1 || fwrite(ui+0x867e,4,1,out)!=1)die("flags");
            if(fwrite(ui+0xc2a1,1,573,out)!=573)die("write clipboard");
        }
    }
    if(fclose(in)||fclose(out))die("close bundles");
    fprintf(stderr,"completed %lu original copy action sequences\n",(unsigned long)count);
    VirtualFree(image,0,MEM_RELEASE);return 0;
}
