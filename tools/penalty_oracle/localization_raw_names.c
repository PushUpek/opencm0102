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
#include "grammar_english_relocations.inc"
#include "grammar_languages_relocations.inc"
#include "diagnostic_text_relocations.inc"
#include "crt_memcpy_relocations.inc"
};for(unsigned j=0;j<sizeof(rel)/sizeof(*rel);j++){uint32_t old=get32(va(rel[j][0]));if(old!=rel[j][1]&&old!=(uint32_t)va(rel[j][1]))die("reloc");put32(va(rel[j][0]),(uint32_t)va(rel[j][1]));}put32(va(0xad8fd0),(uint32_t)va(get32(va(0xad8fd0))));put32(va(0xb679f4),0);put32(va(0xb647b0),0);put32(va(0xb647b4),9807);put32(va(0xb6616c),10);if(strlen(argv[3])>=256)die("ldb path");strcpy(va(0xb6586c),argv[3]);
ldb_hook(0x944cf1,ldb_new);ldb_hook(0x944c94,ldb_delete);ldb_hook(0x945b00,ldb_open);ldb_hook(0x946a22,ldb_seek);ldb_hook(0x945bfe,ldb_read);ldb_hook(0x945a09,ldb_close);

const uint32_t keys[]={0x98811c,0x988310,0x98811c};
const char*names[]={"Paris","Le Havre","La Rochelle","Les Herbiers","Lorient","L'Orient","l'Orient","le Havre","la Rochelle","les Herbiers","Liverpool","A","","  Le Havre","100% Fit","\xe9vian"};
FILE*f=fopen(argv[2],"wb");if(!f)die("out");uint32_t hdr[]={0x374d4c43,144,1248};fwrite(hdr,4,3,f);
for(unsigned k=0;k<144;k++){unsigned profile=k/48;unsigned name=k%16;unsigned meta=(k/16)%3;uint32_t metadata[2]={meta==0?100:meta==1?0xffffffff:255,meta==0?100:meta==1?0xffffffff:255};uint32_t header[]={k,keys[profile],profile==2?4:2,profile==2?3:1,0,0};char args[3][64]={{0}},out[1024];for(unsigned j=0;j<3;j++)strcpy(args[j],names[(name+j*5)%16]);memset(out,0xa5,sizeof(out));put32(va(0x9eb2dc),header[2]);put32(va(0xb65868),header[3]);unsigned before=opens;const char*key=va(header[1]);unsigned grammar=0;for(const char*p=key;*p;p++)grammar+=*p=='{';grammar/=2;void*ret;unsigned short cw0,cw1,sw0,sw1;__asm__ volatile("fnstcw %0;fnstsw %1":"=m"(cw0),"=m"(sw0));
if(grammar==0)ret=((void*(__cdecl*)(void*,const char*,...))va(0x66f4e0))(out,key,args[0],args[1],args[2]);
else if(grammar==1)ret=((void*(__cdecl*)(void*,const char*,...))va(0x66f4e0))(out,key,metadata[0],metadata[1],args[0],args[1],args[2]);
else if(grammar==2)ret=((void*(__cdecl*)(void*,const char*,...))va(0x66f4e0))(out,key,metadata[0],metadata[1],metadata[0],metadata[1],args[0],args[1],args[2]);else die("grammar count");
__asm__ volatile("fnstcw %0;fnstsw %1":"=m"(cw1),"=m"(sw1));if((char*)ret<out||(char*)ret>out+1||opens!=before+1||allocs!=frees||!memchr(out,0,sizeof(out))||cw0!=cw1||((sw0^sw1)&0x3800)){fprintf(stderr,"case=%u ret_offset=%d opens=%u before=%u alloc=%u free=%u cw=%x/%x sw=%x/%x\n",k,(int)((char*)ret-out),opens,before,allocs,frees,cw0,cw1,sw0,sw1);die("translated contract");}header[4]=strlen(out);header[5]=(uint32_t)((char*)ret-out);if(fwrite(header,sizeof(header),1,f)!=1||fwrite(metadata,sizeof(metadata),1,f)!=1||fwrite(args,sizeof(args),1,f)!=1||fwrite(out,sizeof(out),1,f)!=1)die("write");}if(fclose(f))die("close");printf("opens=%u reads=%u allocs=%u frees=%u\n",opens,reads,allocs,frees);return 0;}
