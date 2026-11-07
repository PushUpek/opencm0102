/* Runs only the original discipline function 006EAB60 from the checked EXE.
 * The image is rebased to a free address and the absolute operands of the
 * executed functions are rewritten in the mapped copy. No file is patched.
 * Build: i686-w64-mingw32-gcc -O2 -Wl,--image-base,0x10000000
 */
#include <windows.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define IMAGE_BASE 0x400000u
#define REBASE 0x20000000u
#define TABLE_AT 0xaa2454u
#define CRT_AT 0xad6c30u
#define CURSOR_AT 0xde1f60u
#define BIAS_AT 0xde1f5cu
#define BIAS_TABLE_AT 0xde2798u
#define BIAS_TABLE2_AT 0xad4130u

static unsigned char *image;
static uint32_t image_size;
static void *at(uint32_t va){return image+(va-IMAGE_BASE);}

static void die(const char *s){fprintf(stderr,"%s (winerr=%lu)\n",s,GetLastError());exit(1);}
static void put32(void *p,uint32_t v){memcpy(p,&v,4);}
static uint32_t get32(const void *p){uint32_t v;memcpy(&v,p,4);return v;}

typedef struct {uint32_t va,value;} Patch;
static const Patch patches[]={
    /* 006EAB60: flds/fdivrs/fmuls constants */
    {0x6eacf3,0x00968e70},{0x6ead23,0x0096d64c},{0x6ead29,0x0096d648},
    /* 0090CFC0: RNG cursor, table end, table base, bias */
    {0x90cfd1,0x00de1f60},{0x90cfd6,0x00de2798},{0x90cfe1,0x00de1f60},
    {0x90cfe9,0x00de1f60},{0x90cfed,0x00aa2454},{0x90cff8,0x00de1f60},
    {0x90d002,0x00de1f5c},{0x90d009,0x00de1f5c},{0x90d048,0x00970a70},
    /* 00946A04: CRT seed global */
    {0x946a05,0x00ad6c30},{0x946a15,0x00ad6c30},
};

static void patch_code(void){
    for(unsigned i=0;i<sizeof(patches)/sizeof(patches[0]);i++){
        uint32_t va=patches[i].va,expect=patches[i].value,actual;
        memcpy(&actual,image+(va-IMAGE_BASE),4);
        if(actual!=expect){fprintf(stderr,"patch site %x has %x not %x\n",va,actual,expect);die("patch site mismatch");}
        uint32_t moved=REBASE+(expect-IMAGE_BASE);
        memcpy(image+(va-IMAGE_BASE),&moved,4);
    }
}

static void map_image(const char *path){
    FILE *f=fopen(path,"rb");if(!f)die("open EXE");
    fseek(f,0,SEEK_END);long size=ftell(f);rewind(f);
    unsigned char *raw=malloc(size);if(!raw||fread(raw,1,size,f)!=(size_t)size)die("read EXE");fclose(f);
    IMAGE_DOS_HEADER *dos=(void*)raw;
    if(dos->e_magic!=IMAGE_DOS_SIGNATURE||dos->e_lfanew<0)die("DOS header");
    IMAGE_NT_HEADERS32 *nt=(void*)(raw+dos->e_lfanew);
    if(nt->Signature!=IMAGE_NT_SIGNATURE||nt->FileHeader.Machine!=IMAGE_FILE_MACHINE_I386)die("PE header");
    if(nt->OptionalHeader.ImageBase!=IMAGE_BASE)die("unexpected image base");
    image_size=nt->OptionalHeader.SizeOfImage;
    image=VirtualAlloc((void*)(uintptr_t)REBASE,image_size,MEM_RESERVE|MEM_COMMIT,PAGE_EXECUTE_READWRITE);
    if(!image)die("reserve image");
    if(nt->OptionalHeader.SizeOfHeaders>(size_t)size)die("header range");
    memcpy(image,raw,nt->OptionalHeader.SizeOfHeaders);
    IMAGE_SECTION_HEADER *sec=IMAGE_FIRST_SECTION(nt);
    for(unsigned i=0;i<nt->FileHeader.NumberOfSections;i++){
        if((uint64_t)sec[i].PointerToRawData+sec[i].SizeOfRawData>(uint64_t)size)die("section range");
        memcpy(image+sec[i].VirtualAddress,raw+sec[i].PointerToRawData,sec[i].SizeOfRawData);
    }
    free(raw);
    /* Only the executed functions carry absolute operands on this path. */
    patch_code();
    FlushInstructionCache(GetCurrentProcess(),image,image_size);
}

static uint32_t calls;
void *g_player,*g_out,*g_thisp,*g_fn;
uint32_t g_type,g_flag;

static void run_case(void *player,uint32_t foul_type,uint32_t flag,uint16_t cw,uint8_t *out){
    unsigned short before,after;
    g_player=player;g_out=out;g_type=foul_type;g_flag=flag;
    g_thisp=(unsigned char*)player-0x3000+0xF5B2;
    g_fn=(void*)(uintptr_t)(REBASE+0x2eab60);
    __asm__ volatile("fnstcw %0":"=m"(before));
    __asm__ volatile("fldcw %0"::"m"(cw));
    *out=0xff;
    __asm__ volatile("pushl _g_flag\n\tpushl _g_type\n\tpushl _g_out\n\tpushl _g_player\n\t"
                     "movl _g_thisp,%%ecx\n\tcall *_g_fn"
                     :
                     ::"eax","ecx","edx","memory","cc","st","st(1)","st(2)","st(3)");
    __asm__ volatile("fnstcw %0":"=m"(after));
    __asm__ volatile("fldcw %0"::"m"(before));
    if(after!=cw)die("original code did not restore control word");
    calls++;
}

int main(int argc,char **argv){
    if(argc!=4){fprintf(stderr,"usage: foul_discipline original.exe rng-table.bin output.bin\n");return 1;}
    map_image(argv[1]);
    FILE *t=fopen(argv[2],"rb");
    if(!t||fread(at(TABLE_AT),1,204000,t)!=204000)die("RNG table");fclose(t);
    unsigned char *arena=VirtualAlloc(NULL,0x40000,MEM_COMMIT|MEM_RESERVE,PAGE_READWRITE);
    if(!arena)die("arena");
    void *referee=arena+0x2000,*player=arena+0x3000;
    put32(arena+0xF5B2,(uint32_t)(uintptr_t)arena);
    put32(arena+0xF5B6,(uint32_t)(uintptr_t)referee);
    FILE *out=fopen(argv[3],"wb");if(!out)die("open output");
    uint32_t header[3]={0x43534446,1,0};fwrite(header,4,3,out);
    uint32_t seeds[4][3]={{0x12345678u,1000u,12345u},{0x9e3779b9u,40000u,20000u},
                          {0xdeadbeefu,0u,0u},{0x0badf00du,25555u,32767u}};
    uint16_t modes[3]={0x007f,0x027f,0x037f};
    uint32_t clocks[5]={0,494,495,990,1015};
    uint8_t attr[10]={0,2,3,6,7,12,13,18,19,20};
    uint32_t total=0;
    for(int m=0;m<3;m++)for(int c=0;c<5;c++)for(int a=0;a<10;a++)
    for(int bookings=0;bookings<=2;bookings++)for(int second=0;second<=1;second++)
    for(int p19=0;p19<=1;p19++)for(int sev=0;sev<=6;sev++)for(int flag=0;flag<=1;flag++)
    for(int s=0;s<4;s++){
        memset(referee,0,0x1000);memset(player,0,0x1000);
        *(unsigned char*)((unsigned char*)referee+0x25)=attr[a];
        *(unsigned char*)((unsigned char*)referee+0x24)=(unsigned char)bookings;
        *(unsigned char*)((unsigned char*)player+0x14)=(unsigned char)sev;
        *(unsigned char*)((unsigned char*)player+0x23)=(unsigned char)second;
        *(unsigned char*)((unsigned char*)player+0x24)=(unsigned char)bookings;
        *(unsigned char*)((unsigned char*)player+0x19)=(unsigned char)(p19?5:0);
        *(uint16_t*)((unsigned char*)player+0x35)=0x0100;
        *(uint16_t*)((unsigned char*)arena+0x8ED0)=(uint16_t)clocks[c];
        put32(at(CRT_AT),seeds[s][0]);
        put32(at(CURSOR_AT),(uint32_t)(uintptr_t)at(TABLE_AT)+seeds[s][1]*4);
        put32(at(BIAS_AT),seeds[s][2]);
        put32(at(BIAS_TABLE_AT),(uint32_t)(uintptr_t)at(BIAS_TABLE2_AT));
        uint8_t code=0;
        run_case(player,6,flag,modes[m],&code);
        unsigned char rec[52];memset(rec,0,sizeof rec);
        put32(rec+0,modes[m]);put32(rec+4,clocks[c]);put32(rec+8,sev);
        rec[12]=attr[a];rec[13]=(unsigned char)bookings;rec[14]=(unsigned char)bookings;rec[15]=(unsigned char)second;
        rec[16]=(unsigned char)(p19?5:0);rec[17]=6;rec[18]=(unsigned char)flag;
        put32(rec+20,seeds[s][0]);put32(rec+24,seeds[s][1]);put32(rec+28,seeds[s][2]);
        rec[32]=code;rec[33]=*(unsigned char*)((unsigned char*)player+0x24);
        rec[34]=*(unsigned char*)((unsigned char*)player+0x25);rec[35]=*(unsigned char*)((unsigned char*)player+0x26);
        rec[36]=*(unsigned char*)((unsigned char*)player+0x19);
        uint16_t rating=*(uint16_t*)((unsigned char*)player+0x35);memcpy(rec+38,&rating,2);
        put32(rec+40,get32(at(CRT_AT)));
        uint32_t cursor=get32(at(CURSOR_AT));
        uint32_t base_cursor=(uint32_t)(uintptr_t)at(TABLE_AT);
        put32(rec+44,(cursor-base_cursor)/4);
        put32(rec+48,get32(at(BIAS_AT)));
        fwrite(rec,1,52,out);total++;
    }
    fseek(out,8,SEEK_SET);fwrite(&total,4,1,out);
    fclose(out);
    fprintf(stderr,"cases %u\n",total);
    VirtualFree(arena,0,MEM_RELEASE);
    return 0;
}
