/* Connected419C60->66F4E0 English plain templates. Name/link/GUI boundaries
 * remain captured, but the formatter and original CRT now execute. */
#define RENDER3013_LIBRARY
#include "render3013.c"
static unsigned allocs,frees,opens,reads;
static void*__cdecl ldb_new(uint32_t size){void*p=malloc(size);if(!p)die("host new");allocs++;return p;}
static void __cdecl ldb_delete(void*p){if(p){frees++;free(p);}}
static FILE*__cdecl ldb_open(const char*p,const char*m){FILE*f=fopen(p,m);if(!f)die("ldb fopen");opens++;return f;}
static int __cdecl ldb_seek(FILE*f,long off,int mode){int r=fseek(f,off,mode);if(r)die("ldb seek");return r;}
static size_t __cdecl ldb_read(void*p,size_t size,size_t n,FILE*f){size_t got=fread(p,size,n,f);if(got!=n)die("ldb read");reads++;return got;}
static int __cdecl ldb_close(FILE*f){return fclose(f);}
static void ldb_hook(uint32_t a,void*p){unsigned char*b=va(a);*b=0xe9;put32(b+1,(uint32_t)p-(uint32_t)(b+5));}
static LONG WINAPI ldb_fault(EXCEPTION_POINTERS*e){fprintf(stderr,"ldb fault va=%08lx\n",e->ContextRecord->Eip-(DWORD)image+0x400000);ExitProcess(2);return EXCEPTION_CONTINUE_SEARCH;}

static unsigned char captured_text[1024];
__attribute__((used)) static void *format_entry;
__attribute__((used)) static void capture_key(char*p){words[12]=(uint32_t)p-(uint32_t)image+0x400000;}
__attribute__((naked))static void observe_format(void){__asm__ volatile("pushfl\n pushal\n pushl 44(%esp)\n call _capture_key\n addl $4,%esp\n popal\n popfl\n jmp *_format_entry");}
static int __fastcall capture_text(void*self,void*unused,char*text){(void)self;(void)unused;size_t n=strlen(text);if(n>=1024)die("text too long");memcpy(captured_text,text,n+1);words[13]++;return 1;}
int main(int argc,char**argv){if(argc!=4)die("usage");image=map_image(argv[1]);const uint32_t rel[][2]={
#include "render3013_relocations.inc"
};for(unsigned j=0;j<sizeof(rel)/sizeof(*rel);j++){if(get32(va(rel[j][0]))!=rel[j][1])die("reloc");put32(va(rel[j][0]),(uint32_t)va(rel[j][1]));}
hook(0x53e140,name_api);hook(0x4ae660,capture_text);hook(0x53e990,lookup_api);hook(0x4ae8a0,link_api);
put32(va(0xae23bc),(uint32_t)staff);put32(va(0xae23b4),(uint32_t)(club_space+581));put32(va(0xae23a8),(uint32_t)(nation_space+290));
const uint32_t text_reloc[][2]={
#include "localization_relocations.inc"
#include "localization_lookup_relocations.inc"
#include "diagnostic_text_relocations.inc"
#include "crt_memcpy_relocations.inc"
};for(unsigned j=0;j<sizeof(text_reloc)/sizeof(*text_reloc);j++){uint32_t old=get32(va(text_reloc[j][0]));if(old!=text_reloc[j][1]&&old!=(uint32_t)va(text_reloc[j][1]))die("text reloc");put32(va(text_reloc[j][0]),(uint32_t)va(text_reloc[j][1]));}put32(va(0xad8fd0),(uint32_t)va(get32(va(0xad8fd0))));put32(va(0x9eb2dc),0xffffffff);put32(va(0xb679f4),0);format_entry=va(0x66f4e0);
const uint32_t calls[]={
#include "render3013_format_calls.inc"
};for(unsigned j=0;j<sizeof(calls)/sizeof(*calls);j++)put32(va(calls[j]+1),(uint32_t)observe_format-(uint32_t)va(calls[j]+5));
put32(va(0xb647b0),0);put32(va(0xb647b4),9807);put32(va(0xb6616c),10);if(strlen(argv[3])>=256)die("path");strcpy(va(0xb6586c),argv[3]);
ldb_hook(0x944cf1,ldb_new);ldb_hook(0x944c94,ldb_delete);ldb_hook(0x945b00,ldb_open);ldb_hook(0x946a22,ldb_seek);ldb_hook(0x945bfe,ldb_read);ldb_hook(0x945a09,ldb_close);
uint32_t count=0;
FILE*f=fopen(argv[2],"wb");if(!f)die("output");uint32_t hdr[]={0x3254524e,0,sizeof(words)+1024};fwrite(hdr,4,3,f);
for(unsigned language=1;language<=9;language++){unsigned seen[6]={0};for(uint32_t k=0;k<16384;k++){memset(words,0,sizeof(words));uint32_t q=k;words[0]=q%2;q/=2;words[1]=(uint32_t[]){0,1,2,5}[q%4];q/=4;words[2]=(uint32_t[]){0,1,2,3,4,5,0xffffffff,0x80000000}[q%8];q/=8;words[3]=(uint32_t[]){0xffffffff,6,7,0x7fffffff}[q%4];q/=4;words[4]=(uint32_t[]){0xffffffff,0,1,3}[q%4];q/=4;words[5]=q%4;q/=4;words[6]=q%2;q/=2;words[7]=q%2;
int plain=words[0]==0?(words[2]==1||words[2]==2||words[2]==4):(words[5]==2&&(words[2]==0||(words[2]==4&&(int32_t)words[3]>=7&&words[4]==0xffffffff)));if(!plain)continue;
unsigned selector=words[0]?(words[2]==0?4:5):words[2]==4?3:words[2]==1?(words[1]%3==0?2:0):words[1]%3==0?1:words[1]%3==1?2:0;
if(seen[selector]>=3)continue;seen[selector]++;words[8]=language+1;words[9]=language;put32(va(0x9eb2dc),language+1);put32(va(0xb65868),language);memset(captured_text,0xa5,sizeof(captured_text));
unsigned char msg[223]={0},manager[110]={0},club[581]={0},output[16]={0};put32(msg+5,words[1]);put32(msg+9,11);put32(msg+13,12);put32(msg+17,13);put32(msg+21,words[6]?0xffffffff:2);put32(msg+25,1);put32(msg+29,words[2]);put32(msg+33,words[3]);put32(msg+37,words[4]);put32(club,words[5]==3?9:1);put32(manager+0x39,words[5]>=2?(uint32_t)club:0);put32(va(0xb74c26),words[5]?(uint32_t)manager:0);*(short*)va(0xb77c7a)=0;exists=words[7];strcpy(va(0xde1f64),"stale");
((void(__stdcall*)(void*,int,void*))va(0x419c60))(msg,words[0],output);words[22]=get32(msg+21);words[23]=get32(msg+25);if(words[13]!=1||words[14]!=1||allocs!=frees)die("mandatory calls");if(fwrite(words,sizeof(words),1,f)!=1||fwrite(captured_text,sizeof(captured_text),1,f)!=1)die("write");count++;}
}if(count!=162||fseek(f,4,SEEK_SET)||fwrite(&count,4,1,f)!=1||fclose(f))die("close/count");return 0;}

