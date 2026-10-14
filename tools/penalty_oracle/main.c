/* Runs only the original penalty-scaling instructions, never the game entrypoint.
 * Build with i686-w64-mingw32-gcc -O2 -Wl,--image-base,0x10000000.
 * Input EXE must be checked by the caller against the research manifest.
 */
#include <windows.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static void die(const char *s) { fprintf(stderr,"%s (winerr=%lu)\n",s,GetLastError()); exit(1); }
static unsigned char *fragment;
static void *map_image(const char *path) {
    FILE *f=fopen(path,"rb"); if(!f) die("open EXE");
    fseek(f,0,SEEK_END); long size=ftell(f); rewind(f);
    unsigned char *raw=malloc(size); if(!raw || fread(raw,1,size,f)!=(size_t)size) die("read EXE"); fclose(f);
    if(size<64) die("short EXE");
    IMAGE_DOS_HEADER *dos=(void *)raw;
    if(dos->e_magic!=IMAGE_DOS_SIGNATURE || dos->e_lfanew<0 || dos->e_lfanew+sizeof(IMAGE_NT_HEADERS32)>(size_t)size) die("DOS header");
    IMAGE_NT_HEADERS32 *nt=(void *)(raw+dos->e_lfanew);
    if(nt->Signature!=IMAGE_NT_SIGNATURE || nt->FileHeader.Machine!=IMAGE_FILE_MACHINE_I386 || nt->OptionalHeader.ImageBase!=0x400000) die("unexpected image");
    unsigned char *base=VirtualAlloc(NULL,nt->OptionalHeader.SizeOfImage,MEM_RESERVE|MEM_COMMIT,PAGE_EXECUTE_READWRITE);
    if(!base) die("reserve image memory");
    if(nt->OptionalHeader.SizeOfHeaders>(size_t)size) die("header range");
    memcpy(base,raw,nt->OptionalHeader.SizeOfHeaders);
    IMAGE_SECTION_HEADER *sec=IMAGE_FIRST_SECTION(nt);
    if((unsigned char *)(sec+nt->FileHeader.NumberOfSections)>raw+size) die("section table");
    for(unsigned i=0;i<nt->FileHeader.NumberOfSections;i++) {
        if((uint64_t)sec[i].PointerToRawData+sec[i].SizeOfRawData>(uint64_t)size ||
           (uint64_t)sec[i].VirtualAddress+sec[i].SizeOfRawData>nt->OptionalHeader.SizeOfImage) die("section range");
        memcpy(base+sec[i].VirtualAddress,raw+sec[i].PointerToRawData,sec[i].SizeOfRawData);
    }
    DWORD image_size=nt->OptionalHeader.SizeOfImage;
    free(raw);
    const unsigned char expected[]={0xd9,0x86,0xed,0,0,0,0x0f,0xbf,0x4e,0x37,0xdc,0x0d,0x38,0xd7,0x96,0};
    fragment=base+0x2ef5af;
    if(memcmp(fragment,expected,sizeof(expected))) die("unexpected fragment bytes");
    /* Rebase only the two absolute constant operands. The relative helper call
     * keeps its displacement because helper and fragment move together. */
    uint32_t constant=(uint32_t)(base+0x56d738); memcpy(fragment+12,&constant,4);
    constant=(uint32_t)(base+0x56d730); memcpy(fragment+22,&constant,4);
    /* Return after the last original store. No file is patched. */
    base[0x2ef5d8]=0xc3;
    FlushInstructionCache(GetCurrentProcess(),base,image_size);
    return base;
}

static int16_t run(unsigned char *object, unsigned short cw) {
    unsigned short before,after;
    __asm__ volatile("fnstcw %0" : "=m"(before));
    __asm__ volatile("fldcw %0" :: "m"(cw));
    /* The original block uses [ESP+0x1c] as a local. Give it scratch stack space. */
    __asm__ volatile("subl $64, %%esp\n\tcall *%%edi\n\taddl $64, %%esp"
                     :: "S"(object),"D"(fragment) : "eax","ecx","edx","memory","cc","st","st(1)");
    __asm__ volatile("fnstcw %0" : "=m"(after));
    __asm__ volatile("fldcw %0" :: "m"(before));
    if(after!=cw) die("original helper did not restore control word");
    int16_t result; memcpy(&result,object+0x37,2); return result;
}

int main(int argc,char **argv) {
    if(argc!=3) { fprintf(stderr,"usage: penalty_oracle original.exe output.bin\n"); return 1; }
    void *image=map_image(argv[1]);
    FILE *out=fopen(argv[2],"wb"); if(!out) die("open output");
    unsigned char object[512]={0};
    unsigned short modes[]={0x007f,0x027f,0x037f};
    for(unsigned m=0;m<3;m++) {
        for(int v=1;v<=20;v++) {
            float versatility=(float)v; memcpy(object+0xed,&versatility,4);
            for(int p=-32768;p<=32767;p++) {
                int16_t input=(int16_t)p; memcpy(object+0x37,&input,2);
                int16_t result=run(object,modes[m]);
                if(fwrite(&result,2,1,out)!=1) die("write output");
            }
        }
        fprintf(stderr,"completed control word 0x%04x\n",modes[m]);
    }
    if(fclose(out)) die("close output");
    VirtualFree(image,0,MEM_RELEASE);
    return 0;
}
