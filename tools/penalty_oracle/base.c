/* Extend the proven PE mapper; run the base penalty before arrow additions. */
#define main scaling_main
#include "main.c"
#undef main

#ifndef CM_BASE_NO_MAIN
static int16_t run_base(unsigned char *object, unsigned short cw) {
    unsigned short before,after;
    __asm__ volatile("fnstcw %0" : "=m"(before));
    __asm__ volatile("fldcw %0" :: "m"(cw));
    __asm__ volatile("subl $64, %%esp\n\tcall *%%edi\n\taddl $64, %%esp"
        :: "S"(object),"D"(fragment) : "eax","ebx","ecx","edx","memory","cc","st","st(1)");
    __asm__ volatile("fnstcw %0" : "=m"(after));
    __asm__ volatile("fldcw %0" :: "m"(before));
    if(after!=cw) die("base fragment changed control word");
    int16_t result;memcpy(&result,object+0x37,2);return result;
}

int main(int argc,char **argv) {
    if(argc!=3) {fprintf(stderr,"usage: base_oracle original.exe output.bin\n");return 1;}
    unsigned char *image=map_image(argv[1]);
    fragment=image+0x2eecbe;
    /* Verified absolute operands from Ghidra, full list in base-penalty-static.json. */
    uint32_t sites[]={0x6eecd7,0x6eecdd,0x6ef036,0x6ef03c,0x6ef042,0x6ef08a};
    for(unsigned i=0;i<sizeof(sites)/sizeof(*sites);i++) {
        uint32_t address;memcpy(&address,image+sites[i]-0x400000+2,4);
        if(address<0x960000 || address>0x970000) die("unexpected base constant address");
        address=(uint32_t)image+address-0x400000;
        memcpy(image+sites[i]-0x400000+2,&address,4);
    }
    image[0x2ef1b5]=0xc3;
    FlushInstructionCache(GetCurrentProcess(),image+0x2eecbe,0x900);
    unsigned char object[512]={0},attributes[128]={0};
    unsigned char *match=calloc(1,0x10000);if(!match)die("allocate context");
    uint32_t ptr=(uint32_t)attributes;memcpy(object+0x6d,&ptr,4);
    ptr=(uint32_t)match;memcpy(object+0x19e,&ptr,4);
    for(int side=0;side<2;side++) {
        ptr=(uint32_t)(match+0x930f+side*0x18e3);memcpy(match+0x8ebc+side*4,&ptr,4);
        ptr=(uint32_t)(match+0x9330+side*0x18e3);memcpy(match+0x8ec4+side*4,&ptr,4);
    }
    const uint16_t arrows[]={0,0x808,0x804,0x810,0x840,0x88,0x82,0x101};
    const unsigned short modes[]={0x007f,0x027f,0x037f};
    FILE *out=fopen(argv[2],"wb");if(!out)die("open output");
    for(int mode=0;mode<3;mode++) {
        for(int profile=0;profile<16;profile++) {
            int side=profile%2,slot=profile%11;
            object[0x27]=side;object[0x19]=slot;
            for(int j=0;j<12;j++) attributes[0xf+j]=profile==0?0:profile==1?20:(profile*7+j*11+profile*j*3)%21;
            for(unsigned arrow=0;arrow<8;arrow++) {
                memcpy(match+0x9330+side*0x18e3+slot*2,&arrows[arrow],2);
                for(int flag=0;flag<2;flag++) {
                    uint64_t tactical_flag=flag?0x200000:0;
                    memcpy(match+0xaa6d+side*0x18e3+slot*8,&tactical_flag,8);
                    for(uint16_t mask=0;mask<8192;mask++) {
                        memcpy(match+0x930f+side*0x18e3+slot*2,&mask,2);
                        int16_t result=run_base(object,modes[mode]);
                        if(fwrite(&result,2,1,out)!=1)die("write output");
                    }
                }
            }
        }
        fprintf(stderr,"completed base control word 0x%04x\n",modes[mode]);
    }
    if(fclose(out))die("close output");
    free(match);VirtualFree(image,0,MEM_RELEASE);return 0;
}
#endif
