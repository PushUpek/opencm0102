/* WIP oracle for the original final-publication function 006D26B0.
 * The rebased image and the 90 rewritten operands work, but the function
 * still faults because it dereferences match globals (0xB74350 weather,
 * 0xB74318 and the 007172D0 helper state) that must be synthesized first.
 * Keep this file out of the audit manifest until those are supplied.
 * Runs only the original function; no file is patched. The image is rebased and every absolute operand used by the
 * function is rewritten; no file is patched.
 * Build: i686-w64-mingw32-gcc -O2 -Wl,--image-base,0x10000000
 */
#include <windows.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <setjmp.h>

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

typedef struct {uint32_t site,value;} Patch;
static const Patch patches[]={
    {0x6d2726,0xb74318},
    {0x53b97c,0xae2350},
    {0x53b988,0xae235c},
    {0x5447e2,0xae1050},
    {0x4cf610,0xae2364},
    {0x4cf625,0xae2d0c},
    {0x90cfd1,0x00de1f60},{0x90cfd6,0x00de2798},{0x90cfe1,0x00de1f60},
    {0x90cfe9,0x00de1f60},{0x90cfed,0x00aa2454},{0x90cff8,0x00de1f60},
    {0x90d002,0x00de1f5c},{0x90d009,0x00de1f5c},{0x90d048,0x00970a70},
    {0x946a05,0x00ad6c30},{0x946a15,0x00ad6c30},
    {0x6d2770,0x968f10},
    {0x6d2788,0x96d48c},
    {0x6d279d,0x96d488},
    {0x6d27b9,0x96d488},
    {0x6d27ce,0x96d48c},
    {0x6d2926,0xb74318},
    {0x6d2957,0x968988},
    {0x6d29fb,0x96af90},
    {0x6d2a03,0x9690b8},
    {0x6d2a12,0x9690b8},
    {0x6d2a34,0x96af90},
    {0x6d2a3c,0x96d480},
    {0x6d2a4b,0x96d480},
    {0x6d2a6e,0x96af90},
    {0x6d2a76,0x968dc8},
    {0x6d2a85,0x968dc8},
    {0x6d2ac0,0x969000},
    {0x6d2ac8,0x96d478},
    {0x6d2ad7,0x96d478},
    {0x6d2af3,0x968988},
    {0x6d2afb,0x96d470},
    {0x6d2b0c,0x96d470},
    {0x6d2b23,0x96d470},
    {0x6d2b34,0x96d470},
    {0x6d2b3e,0x96a670},
    {0x6d2b44,0x96d468},
    {0x6d2b53,0x96d468},
    {0x6d2b5e,0x96a670},
    {0x6d2b68,0x96d468},
    {0x6d2ca4,0x968eb0},
    {0x6d2cf5,0x968988},
    {0x6d2cfd,0x96d470},
    {0x6d2d0e,0x96d470},
    {0x6d2d25,0x96d470},
    {0x6d2d36,0x96d470},
    {0x6d2d40,0x96a670},
    {0x6d2d46,0x96d468},
    {0x6d2d55,0x96d468},
    {0x6d2d60,0x96a670},
    {0x6d2d6a,0x96d468},
    {0x6d2d79,0x96d468},
    {0x6d2db3,0x968f10},
    {0x6d2df1,0x968f10},
    {0x6d2dfb,0x96afd8},
    {0x6d2e14,0x968a80},
    {0x6d2e1f,0x968a80},
    {0x6d2e4a,0xb74350},
    {0x6d2e57,0x9689a0},
    {0x6d2e6f,0x9689a0},
    {0x6d2e84,0x968998},
    {0x6d2e8e,0x968970},
    {0x6d2eb5,0x968968},
    {0x6d2ebf,0x9688a0},
    {0x6d2ecd,0x968ff8},
    {0x6d2f1f,0xb74350},
    {0x6d2f2c,0x9689a0},
    {0x6d2f44,0x9689a0},
    {0x6d2f59,0x968998},
    {0x6d2f83,0x968970},
    {0x6d2f96,0xb74350},
    {0x6d2fa3,0x9689a0},
    {0x6d2fbb,0x9689a0},
    {0x6d2fd0,0x968998},
    {0x6d3081,0x96a6b0},
    {0x6d308f,0x967890},
    {0x6d3095,0x968968},
    {0x6d30cf,0x968940},
    {0x6d3149,0x9689e0},
    {0x6d31b9,0x96a5c0},
    {0x6d31cb,0x968950},
    {0x6d31dc,0x96a5c0},
    {0x6d31ea,0x968950},
    {0x6d31fb,0x96a5c0},
    {0x6d3204,0x968950},
    {0x6d3271,0x96d210},
    {0x6d3298,0x96d20c},
    {0x6d3303,0x96d210},
    {0x6d332a,0x96d208},
    {0x6d339e,0x96d1a8},
    {0x6d341a,0xae1050},
    {0x6d3441,0x96d460},
    {0x6d345e,0x96a578},
    {0x6d3464,0x968930},
    {0x6d3472,0x968968},
    {0x6d34a6,0x968978},
    {0x6d34c6,0x9689c0},
    {0x6d3500,0x9689b0},
    {0x6d3540,0x967880},
    {0x6d354e,0x9689d8},
};
static void patch_code(void){
    for(unsigned i=0;i<sizeof(patches)/sizeof(patches[0]);i++){
        uint32_t actual;memcpy(&actual,image+(patches[i].site-IMAGE_BASE),4);
        if(actual!=patches[i].value){fprintf(stderr,"patch %x has %x not %x\n",patches[i].site,actual,patches[i].value);die("patch mismatch");}
        uint32_t moved=REBASE+(patches[i].value-IMAGE_BASE);
        memcpy(image+(patches[i].site-IMAGE_BASE),&moved,4);
    }
}
static void map_image(const char *path){
    FILE *f=fopen(path,"rb");if(!f)die("open EXE");
    fseek(f,0,SEEK_END);long size=ftell(f);rewind(f);
    unsigned char *raw=malloc(size);if(!raw||fread(raw,1,size,f)!=(size_t)size)die("read EXE");fclose(f);
    IMAGE_DOS_HEADER *dos=(void*)raw;if(dos->e_magic!=IMAGE_DOS_SIGNATURE)die("DOS");
    IMAGE_NT_HEADERS32 *nt=(void*)(raw+dos->e_lfanew);
    if(nt->Signature!=IMAGE_NT_SIGNATURE||nt->OptionalHeader.ImageBase!=IMAGE_BASE)die("PE");
    image_size=nt->OptionalHeader.SizeOfImage;
    image=VirtualAlloc((void*)(uintptr_t)REBASE,image_size,MEM_RESERVE|MEM_COMMIT,PAGE_EXECUTE_READWRITE);
    if(!image)die("reserve image");
    memcpy(image,raw,nt->OptionalHeader.SizeOfHeaders);
    IMAGE_SECTION_HEADER *sec=IMAGE_FIRST_SECTION(nt);
    for(unsigned i=0;i<nt->FileHeader.NumberOfSections;i++) memcpy(image+sec[i].VirtualAddress,raw+sec[i].PointerToRawData,sec[i].SizeOfRawData);
    free(raw);
    patch_code();
    FlushInstructionCache(GetCurrentProcess(),image,image_size);
}
static jmp_buf escape;
static int faulted;static uint32_t fault_eip, fault_code, fault_access;
static uint32_t fault_ecx;
static LONG WINAPI fault(EXCEPTION_POINTERS *p){faulted=1;fault_eip=(uint32_t)(uintptr_t)p->ExceptionRecord->ExceptionAddress;fault_code=(uint32_t)p->ExceptionRecord->ExceptionCode;fault_access=(uint32_t)(uintptr_t)p->ExceptionRecord->ExceptionInformation[1];
#if defined(_M_IX86) || defined(__i386__)
fault_ecx=((CONTEXT*)p->ContextRecord)->Ecx;
#endif
longjmp(escape,1);return EXCEPTION_EXECUTE_HANDLER;}

int main(int argc,char **argv){
    if(argc!=4){fprintf(stderr,"usage: full_time_publication original.exe rng-table.bin output.bin\n");return 1;}
    map_image(argv[1]);
    FILE *t=fopen(argv[2],"rb");if(!t||fread(at(TABLE_AT),1,204000,t)!=204000)die("RNG table");fclose(t);
    AddVectoredExceptionHandler(1,fault);
    unsigned char *mem=VirtualAlloc(NULL,0x40000,MEM_COMMIT|MEM_RESERVE,PAGE_READWRITE);
    if(!mem)die("records");
    void *flags=mem+0x0000,*team=mem+0x1000,*score=mem+0x2000,*fixture=mem+0x3000,*staff=mem+0x4000,*player=mem+0x6000,*person=mem+0x7000;
    {
        double *weather=(double*)((unsigned char*)mem+0x8000);
        weather[2]=10.0;weather[3]=20.0;weather[4]=0.5;weather[5]=1.0;
        put32(at(0xb74350),(uint32_t)(uintptr_t)weather);
        unsigned char *world=(unsigned char*)mem+0x10000;
        unsigned char *clubs=(unsigned char*)mem+0x11000;
        put32(world,0);
        put32(clubs,0);
        put32(at(0xae1050),(uint32_t)(uintptr_t)world);
        put32(at(0xae2364),1);
        put32(at(0xae2d0c),(uint32_t)(uintptr_t)clubs);
        unsigned char *match=(unsigned char*)mem+0x9000;
        put32(match+0x477A,0xFFFFFFFFu);
        put32((unsigned char*)team+0x19E,(uint32_t)(uintptr_t)match);
    }
    put32((unsigned char*)team+0x61,(uint32_t)(uintptr_t)score);
    put32((unsigned char*)player+0x14,(uint32_t)(uintptr_t)person);
    FILE *out=fopen(argv[3],"wb");if(!out)die("output");
    uint32_t header[3]={0x46545042,1,0};fwrite(header,4,3,out);
    uint32_t seeds[4][3]={{0x12345678u,1000u,12345u},{0x9e3779b9u,40000u,20000u},{0xdeadbeefu,0u,0u},{0x0badf00du,25555u,32767u}};
    float scores[6]={0.0f,6.0f,7.0f,7.5f,8.0f,10.0f};
    int16_t score_vals[3]={0,1000,5000};
    int16_t person69[3]={0,0x10,0x14};
    uint32_t total=0;
    for(int flags_null=1;flags_null>=0;flags_null--)
    for(int bit=0;bit<5;bit++)for(int bitv=0;bitv<2;bitv++)
    for(int s=0;s<6;s++)for(int sv=0;sv<3;sv++)for(int p69=0;p69<3;p69++)
    for(int side=0;side<2;side++)for(int p16=0;p16<2;p16++)for(int pflag=0;pflag<2;pflag++)
    for(int seed=0;seed<4;seed++){
        memset(mem,0,0x8000);
        put32((unsigned char*)team+0x61,(uint32_t)(uintptr_t)score);
        put32((unsigned char*)team+0x19E,(uint32_t)(uintptr_t)((unsigned char*)mem+0x9000));
        put32((unsigned char*)flags+0x19E,(uint32_t)(uintptr_t)((unsigned char*)mem+0x9000));
        put32((unsigned char*)player+0x14,(uint32_t)(uintptr_t)person);
        if(!flags_null) *(unsigned char*)((unsigned char*)flags+0xc+bit)=bitv?1:0;
        *(int16_t*)((unsigned char*)score+9)=score_vals[sv];
        *(int16_t*)((unsigned char*)score+0xb)=score_vals[(sv+1)%3];
        *(int16_t*)((unsigned char*)score+0xd)=score_vals[(sv+2)%3];
        *(int16_t*)((unsigned char*)person+0x69)=person69[p69];
        *(unsigned char*)((unsigned char*)player+0x10)=p16?0:1;
        *(unsigned char*)((unsigned char*)player+0x27)=side;
        *(unsigned char*)((unsigned char*)player+0x3a)=10;
        put32((unsigned char*)player+0,0xFFFFFFFF); /* *player == -2 */
        put32(at(CRT_AT),seeds[seed][0]);
        put32(at(CURSOR_AT),(uint32_t)(uintptr_t)at(TABLE_AT)+seeds[seed][1]*4);
        put32(at(BIAS_AT),seeds[seed][2]);
        put32(at(BIAS_TABLE_AT),(uint32_t)(uintptr_t)at(BIAS_TABLE2_AT));
        faulted=0;
        if(setjmp(escape)==0){
            typedef void (*Fn)(void*,void*,void*,void*,void*,float,uint32_t,uint8_t);
            Fn fn=(Fn)(uintptr_t)(REBASE+0x2d26b0);
            fn(flags_null?NULL:flags,team,fixture,staff,player,scores[s],0,pflag);
        }
        unsigned char rec[40];memset(rec,0,sizeof rec);
        rec[0]=flags_null?0:1;rec[1]=bit;rec[2]=bitv;rec[3]=(unsigned char)s;rec[4]=(unsigned char)sv;rec[5]=(unsigned char)p69;
        rec[6]=(unsigned char)side;rec[7]=(unsigned char)p16;rec[8]=(unsigned char)pflag;rec[9]=(unsigned char)seed;rec[10]=(unsigned char)faulted;
        int16_t a,b,c;
        if(flags_null){
            a=(int16_t)*(int16_t*)((unsigned char*)score+9);b=(int16_t)*(int16_t*)((unsigned char*)score+0xb);c=(int16_t)*(int16_t*)((unsigned char*)score+0xd);
        }else{
            a=(int16_t)*(int16_t*)((unsigned char*)flags+0x47);b=(int16_t)*(int16_t*)((unsigned char*)flags+0x49);c=(int16_t)*(int16_t*)((unsigned char*)flags+0x4b);
        }
        memcpy(rec+12,&a,2);memcpy(rec+14,&b,2);memcpy(rec+16,&c,2);
        put32(rec+20,get32(at(CRT_AT)));put32(rec+24,get32(at(CURSOR_AT)));put32(rec+28,get32(at(BIAS_AT)));
        fwrite(rec,1,32,out);
        if(faulted){static int printed=0;if(printed<4){fprintf(stderr,"fault eip=%x access=%x ecx=%x membase=%x total=%u\n",fault_eip-REBASE,fault_access,fault_ecx,(uint32_t)(uintptr_t)mem,total);printed++;}}
        total++;
    }
    fseek(out,8,SEEK_SET);fwrite(&total,4,1,out);fclose(out);
    fprintf(stderr,"cases %u\n",total);
    return 0;
}
