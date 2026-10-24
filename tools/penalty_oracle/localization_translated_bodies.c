/* Original66F4E0->66FBB0 file lookup, one-parameter translated headlines.
 * File I/O and new/delete are host adapters; lookup/format bytes are original. */
#define CRT_HEAP_LIBRARY
#include "crt_heap.c"
static unsigned allocs,frees,opens,reads;
static void*__cdecl ldb_new(uint32_t size){void*p=malloc(size);if(!p)die("host new");allocs++;return p;}
static void __cdecl ldb_delete(void*p){if(p){frees++;free(p);}}
static FILE*__cdecl ldb_open(const char*p,const char*m){FILE*f=fopen(p,m);if(!f)die("ldb fopen");opens++;return f;}
static int __cdecl ldb_seek(FILE*f,long off,int mode){int r=fseek(f,off,mode);if(r)die("ldb seek");return r;}
static size_t __cdecl ldb_read(void*p,size_t size,size_t n,FILE*f){size_t got=fread(p,size,n,f);if(got!=n)die("ldb read");reads++;return got;}
static int __cdecl ldb_close(FILE*f){return fclose(f);}
static void ldb_hook(uint32_t a,void*p){unsigned char*b=va(a);*b=0xe9;put32(b+1,(uint32_t)p-(uint32_t)(b+5));}
static LONG WINAPI ldb_fault(EXCEPTION_POINTERS*e){fprintf(stderr,"ldb fault va=%08lx\n",e->ContextRecord->Eip-(DWORD)image+0x400000);ExitProcess(2);return EXCEPTION_CONTINUE_SEARCH;}
int main(int argc,char**argv){if(argc!=4)die("usage");image=map_image(argv[1]);AddVectoredExceptionHandler(1,ldb_fault);const uint32_t rel[][2]={
#include "localization_relocations.inc"
#include "localization_lookup_relocations.inc"
#include "diagnostic_text_relocations.inc"
#include "crt_memcpy_relocations.inc"
};for(unsigned j=0;j<sizeof(rel)/sizeof(*rel);j++){uint32_t old=get32(va(rel[j][0]));if(old!=rel[j][1]&&old!=(uint32_t)va(rel[j][1]))die("reloc");put32(va(rel[j][0]),(uint32_t)va(rel[j][1]));}put32(va(0xad8fd0),(uint32_t)va(get32(va(0xad8fd0))));put32(va(0xb679f4),0);put32(va(0xb647b0),0);put32(va(0xb647b4),9807);put32(va(0xb6616c),10);if(strlen(argv[3])>=256)die("ldb path");strcpy(va(0xb6586c),argv[3]);
ldb_hook(0x944cf1,ldb_new);ldb_hook(0x944c94,ldb_delete);ldb_hook(0x945b00,ldb_open);ldb_hook(0x946a22,ldb_seek);ldb_hook(0x945bfe,ldb_read);ldb_hook(0x945a09,ldb_close);
const uint32_t keys[]={0x988170,0x9881a0,0x9881d4,0x988208,0x988248,0x9884cc};const char*names[]={"","A","Al","Alan Shearer","O'Brien","100% Fit","two  spaces","ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789X"};FILE*f=fopen(argv[2],"wb");if(!f)die("out");uint32_t hdr[]={0x32544c43,432,1108};fwrite(hdr,4,3,f);
for(unsigned k=0;k<432;k++){uint32_t header[]={k,keys[k/8%6],k/48+2,k/48+1,0};char name[64]={0},out[1024];strcpy(name,names[k%8]);memset(out,0xa5,sizeof(out));put32(va(0x9eb2dc),header[2]);put32(va(0xb65868),header[3]);unsigned before=opens;void*p=((void*(__cdecl*)(void*,const char*,...))va(0x66f4e0))(out,va(header[1]),name);if(p!=out||opens!=before+1||allocs!=frees||!memchr(out,0,sizeof(out)))die("translated contract");header[4]=strlen(out);if(fwrite(header,sizeof(header),1,f)!=1||fwrite(name,sizeof(name),1,f)!=1||fwrite(out,sizeof(out),1,f)!=1)die("write");}if(fclose(f))die("close");printf("opens=%u reads=%u allocs=%u frees=%u\n",opens,reads,allocs,frees);return 0;}
