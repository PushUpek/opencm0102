/* Actual6701F0 English/default grammar; original sprintf/toupper. */
#define CRT_HEAP_LIBRARY
#include "crt_heap.c"
static LONG WINAPI grammar_fault(EXCEPTION_POINTERS*e){fprintf(stderr,"grammar fault va=%08lx\n",e->ContextRecord->Eip-(DWORD)image+0x400000);ExitProcess(2);return EXCEPTION_CONTINUE_SEARCH;}
int main(int argc,char**argv){if(argc!=3)die("usage");image=map_image(argv[1]);AddVectoredExceptionHandler(1,grammar_fault);const uint32_t rel[][2]={
#include "grammar_english_relocations.inc"
#include "grammar_languages_relocations.inc"
#include "diagnostic_text_relocations.inc"
#include "crt_memcpy_relocations.inc"
};for(unsigned j=0;j<sizeof(rel)/sizeof(*rel);j++){uint32_t old=get32(va(rel[j][0]));if(old!=rel[j][1]&&old!=(uint32_t)va(rel[j][1]))die("reloc");put32(va(rel[j][0]),(uint32_t)va(rel[j][1]));}put32(va(0xad8fd0),(uint32_t)va(get32(va(0xad8fd0))));put32(va(0xde3048),0);
for(unsigned j=0;j<6;j++){put32(va(0x680190+j*4),(uint32_t)va(get32(va(0x680190+j*4))));put32(va(0x67ffd4+j*4),(uint32_t)va(get32(va(0x67ffd4+j*4))));}put32(va(0x672909),(uint32_t)va(0x680190));put32(va(0x6720ee),(uint32_t)va(0x67ffd4));
const char*words[]={"","Paris","Le Havre","La Rochelle","Les Herbiers","L'Orient","l'Orient","apple","123","100% Fit","A","  Le Havre"};const char*prefix[]={"la","La"};const char*suffix[]={""};FILE*f=fopen(argv[2],"wb");if(!f)die("output");uint32_t hdr[]={0x31464745,384,2148};fwrite(hdr,4,3,f);
for(unsigned k=0;k<384;k++){uint32_t head[]={k,2,0,0};char word[64]={0},pre[8]={0},post[4]={0},out[2048];strcpy(word,words[k%12]);strcpy(pre,prefix[k/12%2]);strcpy(post,suffix[0]);memset(out,0xa5,sizeof(out));put32(va(0x9eb2dc),head[1]);int32_t metadata[2]={(int32_t[]){0,1,2,3,4,5,100,-1}[k/24%8],k/192?255:0};metadata[0]+=k/192?256:0;char*ret=((char*(__cdecl*)(char*,char*,char*,int,int))va(0x6701f0))(word,pre,post,metadata[0],metadata[1]);head[2]=ret!=NULL;if(ret){head[3]=strlen(ret);if(head[3]>=2048)die("length");memcpy(out,ret,head[3]+1);}if(fwrite(head,sizeof(head),1,f)!=1||fwrite(metadata,sizeof(metadata),1,f)!=1||fwrite(word,sizeof(word),1,f)!=1||fwrite(pre,sizeof(pre),1,f)!=1||fwrite(post,sizeof(post),1,f)!=1||fwrite(out,sizeof(out),1,f)!=1)die("write");}if(fclose(f))die("close");return 0;}
