#define main scaling_main
#include "main.c"
#undef main
int main(int argc,char **argv) {
    if(argc!=4)die("usage: undo original.exe input output");
    unsigned char *image=map_image(argv[1]);
    unsigned char *code=VirtualAlloc(NULL,128,MEM_COMMIT|MEM_RESERVE,PAGE_EXECUTE_READWRITE);
    if(!code)die("allocate wrapper");
    /* Preserve callee-saved registers, put the UI argument in EBP. */
    const unsigned char prefix[]={0x55,0x56,0x57,0x8b,0x6c,0x24,0x10};
    const unsigned char suffix[]={0x5f,0x5e,0x5d,0xc3};
    memcpy(code,prefix,sizeof(prefix));
    memcpy(code+sizeof(prefix),image+0x4a1312,0x2a);
    memcpy(code+sizeof(prefix)+0x2a,suffix,sizeof(suffix));
    FlushInstructionCache(GetCurrentProcess(),code,128);
    void (__cdecl *undo)(void *)=(void *)code;
    FILE *in=fopen(argv[2],"rb"),*out=fopen(argv[3],"wb");if(!in||!out)die("open");
    uint32_t count;if(fread(&count,4,1,in)!=1||count>100000)die("count");
    for(uint32_t i=0;i<count;i++) {
        unsigned char ui[0xc500]={0},packed[2234];
        if(fread(packed,1,sizeof(packed),in)!=sizeof(packed))die("input");
        for(int part=0;part<2;part++) {
            unsigned char *t=ui+(part?0x4a63:0xe44),*s=packed+part*1111;
            memcpy(t+0x12d,s,22);memcpy(t+0x14e,s+22,22);memcpy(t+0x143,s+44,11);memcpy(t+0x164,s+55,1056);
        }
        memcpy(ui+0xc4de,packed+2222,4);memcpy(ui+0x4a5f,packed+2226,4);
        memcpy(ui+0x8682-4,packed+2230,4);
        undo(ui);
        unsigned char after[sizeof(ui)];memcpy(after,ui,sizeof(ui));
        undo(ui);
        if(memcmp(after,ui,sizeof(ui)))die("repeated Undo changed UI state");
        for(int part=0;part<2;part++) {
            unsigned char *t=ui+(part?0x4a63:0xe44),*s=packed+part*1111;
            memcpy(s,t+0x12d,22);memcpy(s+22,t+0x14e,22);memcpy(s+44,t+0x143,11);memcpy(s+55,t+0x164,1056);
        }
        memcpy(packed+2222,ui+0xc4de,4);memcpy(packed+2226,ui+0x4a5f,4);
        if(fwrite(packed,1,sizeof(packed),out)!=sizeof(packed))die("output");
    }
    fclose(in);fclose(out);fprintf(stderr,"completed %lu undo cases\n",(unsigned long)count);return 0;
}
