#define main scaling_main
#include "main.c"
#undef main

static void *derived_entry;
static void run_derived(unsigned char *object,unsigned short cw,unsigned steps) {
    unsigned short before,after;
    void *target=object+0x11a;
    __asm__ volatile("fnstcw %0" : "=m"(before));
    __asm__ volatile("fldcw %0" :: "m"(cw));
    __asm__ volatile("subl $64, %%esp\n\tpushl %%ebp\n\tmovl %%eax, %%ebp\n\txorl %%ebx, %%ebx\n\tcall *%3\n\tpopl %%ebp\n\taddl $64, %%esp"
        : "+a"(steps),"+D"(target) : "S"(object),"m"(derived_entry)
        : "ebx","ecx","edx","memory","cc","st","st(1)");
    __asm__ volatile("fnstcw %0" : "=m"(after));
    __asm__ volatile("fldcw %0" :: "m"(before));
    if(after!=cw)die("derived fragment changed control word");
}

int main(int argc,char **argv) {
    if(argc!=3){fprintf(stderr,"usage: derived_oracle original.exe output.bin\n");return 1;}
    unsigned char *image=map_image(argv[1]);
    const uint32_t sites[]={0x6f045d,0x6f0495,0x6f04c0,0x6f04ca,0x6f04fe,0x6f0526,
                           0x6f0545,0x6f054f,0x6f0557,0x6f0572,0x6f0578,0x6f0593};
    for(unsigned i=0;i<sizeof(sites)/sizeof(*sites);i++) {
        uint32_t address;memcpy(&address,image+sites[i]-0x400000+2,4);
        if(address<0x960000 || address>0x970000)die("unexpected derived constant");
        address=(uint32_t)image+address-0x400000;
        memcpy(image+sites[i]-0x400000+2,&address,4);
    }
    uint32_t address=(uint32_t)(image+0x2f05e8);memcpy(image+0x2f0433+2,&address,4);
    address=(uint32_t)(image+0x2f05c8);memcpy(image+0x2f0439+3,&address,4);
    uint32_t entries[8];
    for(int i=0;i<8;i++) {
        memcpy(&address,image+0x2f05c8+i*4,4);
        if(address<0x6f0440 || address>0x6f0593)die("unexpected jump-table target");
        entries[i]=(uint32_t)image+address-0x400000;
        memcpy(image+0x2f05c8+i*4,&entries[i],4);
    }
    image[0x2f05b7]=0xc3;
    FlushInstructionCache(GetCurrentProcess(),image+0x2f0426,0x210);
    const int16_t penalties[]={-32768,-32767,-1000,-255,-128,-127,-100,-80,-60,-40,-20,-1,0,1,20,255,32767};
    const unsigned short modes[]={0x007f,0x027f,0x037f};
    unsigned char object[512]={0};
    FILE *out=fopen(argv[2],"wb");if(!out)die("open output");
    /* First: all int16 inputs for each category, penalty and precision. */
    for(int mode=0;mode<3;mode++) {
        for(unsigned p=0;p<17;p++) {
            memcpy(object+0x37,&penalties[p],2);
            for(int category=0;category<8;category++) {
                derived_entry=(void *)entries[category];
                for(int old=-32768;old<=32767;old++) {
                    int16_t input=old;memcpy(object+0x11a,&input,2);
                    run_derived(object,modes[mode],1);
                    if(fwrite(object+0x11a,2,1,out)!=1)die("write category output");
                }
            }
        }
        fprintf(stderr,"completed derived categories 0x%04x\n",modes[mode]);
    }
    /* Then: execute the real 63-field dispatcher to verify the mapping too. */
    derived_entry=image+0x2f0426;
    for(int mode=0;mode<3;mode++) {
        for(unsigned p=0;p<17;p++) {
            memcpy(object+0x37,&penalties[p],2);
            for(int seed=0;seed<256;seed++) {
                for(int i=0;i<63;i++) {
                    uint16_t input=(uint16_t)(seed*257+i*911);
                    memcpy(object+0x11a+i*2,&input,2);
                }
                run_derived(object,modes[mode],63);
                if(fwrite(object+0x11a,2,63,out)!=63)die("write dispatcher output");
            }
        }
        fprintf(stderr,"completed derived dispatcher 0x%04x\n",modes[mode]);
    }
    if(fclose(out))die("close output");
    VirtualFree(image,0,MEM_RELEASE);return 0;
}
