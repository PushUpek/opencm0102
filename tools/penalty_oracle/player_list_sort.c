/* Original 00945333/00945487 driven by the 006BD840 player comparator.
 * The image is mapped wherever VirtualAlloc places it; the three absolute
 * operands used by the comparator (DAT_00B67A64, 0x968EF0, 0x968968) are
 * rebased, everything else in the called code is relative. No game
 * entrypoint is executed. */
#include <windows.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static void die(const char *s) { fprintf(stderr,"%s (winerr=%lu)\n",s,GetLastError()); exit(1); }

static unsigned char *map_image(const char *path) {
    FILE *f=fopen(path,"rb"); if(!f) die("open EXE");
    fseek(f,0,SEEK_END); long size=ftell(f); rewind(f);
    unsigned char *raw=malloc(size); if(!raw||fread(raw,1,size,f)!=(size_t)size) die("read EXE"); fclose(f);
    if(size<64) die("short EXE");
    IMAGE_DOS_HEADER *dos=(void *)raw;
    if(dos->e_magic!=IMAGE_DOS_SIGNATURE) die("DOS header");
    IMAGE_NT_HEADERS32 *nt=(void *)(raw+dos->e_lfanew);
    if(nt->Signature!=IMAGE_NT_SIGNATURE||nt->FileHeader.Machine!=IMAGE_FILE_MACHINE_I386) die("unexpected image");
    if(nt->OptionalHeader.ImageBase!=0x400000) die("unexpected base");
    DWORD image_size=nt->OptionalHeader.SizeOfImage;
    unsigned char *base=VirtualAlloc(NULL,image_size,MEM_RESERVE|MEM_COMMIT,PAGE_EXECUTE_READWRITE);
    if(!base) die("reserve image memory");
    if(nt->OptionalHeader.SizeOfHeaders>(size_t)size) die("header range");
    memcpy(base,raw,nt->OptionalHeader.SizeOfHeaders);
    IMAGE_SECTION_HEADER *sec=IMAGE_FIRST_SECTION(nt);
    for(unsigned i=0;i<nt->FileHeader.NumberOfSections;i++) {
        if((uint64_t)sec[i].PointerToRawData+sec[i].SizeOfRawData>(uint64_t)size) die("section range");
        memcpy(base+sec[i].VirtualAddress,raw+sec[i].PointerToRawData,sec[i].SizeOfRawData);
    }
    free(raw);
    if(base[0x2bd840]!=0x8b||base[0x545333]!=0x55||base[0x545487]!=0x55) die("sort/comparator fingerprint");
    /* mov 0xb67a64,%ecx  ->  mov rebased_dat,%ecx */
    uint32_t dat=(uint32_t)(uintptr_t)(base+0x767a64); memcpy(base+0x2bd850,&dat,4);
    /* The comparator computes both weights: fmull 0x968ef0 and faddl 0x968968
     * appear once per side, so both pairs are rebased. */
    uint32_t five=(uint32_t)(uintptr_t)(base+0x568ef0); memcpy(base+0x2bd8c2,&five,4);memcpy(base+0x2bd902,&five,4);
    uint32_t half=(uint32_t)(uintptr_t)(base+0x568968); memcpy(base+0x2bd8c8,&half,4);memcpy(base+0x2bd908,&half,4);
    FlushInstructionCache(GetCurrentProcess(),base,image_size);
    return base;
}

#define PLAYERS 40
#define PLAYER_STRIDE 0x1be
#define PLAYER_BASE 0x4796
#define MATCH_FLAG 0x8eb2
#define MATCH_PRIORITY 0x91de
#define MATCH_CARRIER 0xf582
#define WORDS 205

static unsigned char arena[0x10000];

static void put32(unsigned char *p,int at,uint32_t v){memcpy(p+at,&v,4);}
static void put16(unsigned char *p,int at,uint16_t v){memcpy(p+at,&v,2);}

int main(int argc,char **argv) {
    if(argc!=3) die("usage: player_list_sort original.exe output.bin");
    unsigned char *image=map_image(argv[1]);
    typedef int(__cdecl *Compare)(void*,void*);
    typedef void(__cdecl *Sort)(void*,unsigned,unsigned,Compare);
    Compare compare=(Compare)(image+0x2bd840);
    Sort sort=(Sort)(image+0x545333);
    /* DAT_00B67A64 is the comparator's match context. */
    put32(image,0x767a64,(uint32_t)(uintptr_t)arena);

    FILE *f=fopen(argv[2],"wb");
    uint32_t header[]={0x51534c50,12288,WORDS};
    if(!f||fwrite(header,4,3,f)!=3) die("header");
    unsigned short saved; __asm__ volatile("fnstcw %0":"=m"(saved));
    for(unsigned precision=0;precision<3;precision++) {
        unsigned short cw=(unsigned short)(0x7f+(precision==0?0:precision==1?0x200:0x300));
        __asm__ volatile("fnclex;fldcw %0"::"m"(cw));
        for(unsigned j=0;j<4096;j++) {
            uint32_t row[WORDS]={precision};
            unsigned n=2+(j*7)%39;
            int carrier=(j%11==0), priority=(j%13==0);
            unsigned carrier_index=(j*5)%n, priority_index=(j*3)%n;
            row[1]=n; row[2]=(uint32_t)carrier; row[3]=carrier?carrier_index:0xffffffffu; row[4]=priority?priority_index:0xffffffffu;
            memset(arena,0,sizeof(arena));
            arena[MATCH_FLAG]=(unsigned char)(carrier||priority);
            uint32_t ptrs[PLAYERS];
            for(unsigned i=0;i<n;i++) {
                unsigned k=j*31+i*97;
                unsigned off=PLAYER_BASE+i*PLAYER_STRIDE;
                int16_t ability=(int16_t)((int)((k/3)%40)-20);
                int8_t b104=(int8_t)(k%5), b105=(int8_t)((k/5)%5);
                float energy=8000.0f+(float)(k%997)*0.25f;
                put16(arena,off+0x3b,(uint16_t)ability);
                arena[off+0x104]=(unsigned char)(uint8_t)b104;
                arena[off+0x105]=(unsigned char)(uint8_t)b105;
                memcpy(arena+off+0x4d,&energy,4);
                uint32_t energy_bits; memcpy(&energy_bits,&energy,4);
                row[5+i*4]=(uint32_t)(int32_t)ability;
                row[6+i*4]=(uint32_t)(int32_t)b104;
                row[7+i*4]=(uint32_t)(int32_t)b105;
                row[8+i*4]=energy_bits;
                ptrs[i]=(uint32_t)(uintptr_t)(arena+off);
            }
            if(carrier) put32(arena,MATCH_CARRIER,(uint32_t)(uintptr_t)(arena+PLAYER_BASE+carrier_index*PLAYER_STRIDE));
            if(priority) put32(arena,MATCH_PRIORITY,(uint32_t)(uintptr_t)(arena+PLAYER_BASE+priority_index*PLAYER_STRIDE));
            unsigned short top0,after_cw,top1;
            __asm__ volatile("fnstsw %0":"=m"(top0));
            sort(ptrs,n,4,compare);
            __asm__ volatile("fnstsw %0;fnstcw %1":"=m"(top1),"=m"(after_cw));
            if(after_cw!=cw||((top0^top1)&0x3800)) die("sort CW/TOP");
            for(unsigned i=0;i<PLAYERS;i++) {
                uint32_t slot=0xffffffffu;
                if(i<n) {
                    unsigned found=0;
                    for(unsigned k=0;k<n;k++) if(ptrs[i]==(uint32_t)(uintptr_t)(arena+PLAYER_BASE+k*PLAYER_STRIDE)) {slot=k;found=1;break;}
                    if(!found) die("sort pointer");
                }
                row[5+PLAYERS*4+i]=slot;
            }
            if(fwrite(row,4,WORDS,f)!=WORDS) die("row");
        }
    }
    __asm__ volatile("fldcw %0"::"m"(saved));
    if(fclose(f)) die("close");
    return 0;
}
