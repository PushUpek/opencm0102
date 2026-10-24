/* Connected419C60->66F4E0 English plain templates. Name/link/GUI boundaries
 * remain captured, but the formatter and original CRT now execute. */
#define RENDER3013_LIBRARY
#include "render3013.c"
static unsigned char captured_text[1024];
__attribute__((used)) static void *format_entry;
__attribute__((used)) static void capture_key(char*p){words[12]=(uint32_t)p-(uint32_t)image+0x400000;}
__attribute__((naked))static void observe_format(void){__asm__ volatile("pushfl\n pushal\n pushl 44(%esp)\n call _capture_key\n addl $4,%esp\n popal\n popfl\n jmp *_format_entry");}
static int __fastcall capture_text(void*self,void*unused,char*text){(void)self;(void)unused;size_t n=strlen(text);if(n>=1024)die("text too long");memcpy(captured_text,text,n+1);words[13]++;return 1;}
int main(int argc,char**argv){if(argc!=3)die("usage");image=map_image(argv[1]);const uint32_t rel[][2]={
#include "render3013_relocations.inc"
};for(unsigned j=0;j<sizeof(rel)/sizeof(*rel);j++){if(get32(va(rel[j][0]))!=rel[j][1])die("reloc");put32(va(rel[j][0]),(uint32_t)va(rel[j][1]));}
hook(0x53e140,name_api);hook(0x4ae660,capture_text);hook(0x53e990,lookup_api);hook(0x4ae8a0,link_api);
put32(va(0xae23bc),(uint32_t)staff);put32(va(0xae23b4),(uint32_t)(club_space+581));put32(va(0xae23a8),(uint32_t)(nation_space+290));
const uint32_t text_reloc[][2]={
#include "localization_relocations.inc"
#include "grammar_english_relocations.inc"
#include "diagnostic_text_relocations.inc"
#include "crt_memcpy_relocations.inc"
};for(unsigned j=0;j<sizeof(text_reloc)/sizeof(*text_reloc);j++){uint32_t old=get32(va(text_reloc[j][0]));if(old!=text_reloc[j][1]&&old!=(uint32_t)va(text_reloc[j][1]))die("text reloc");put32(va(text_reloc[j][0]),(uint32_t)va(text_reloc[j][1]));}put32(va(0xad8fd0),(uint32_t)va(get32(va(0xad8fd0))));put32(va(0x9eb2dc),0);put32(va(0xb679f4),0);format_entry=va(0x66f4e0);
const uint32_t calls[]={
#include "render3013_format_calls.inc"
};for(unsigned j=0;j<sizeof(calls)/sizeof(*calls);j++)put32(va(calls[j]+1),(uint32_t)observe_format-(uint32_t)va(calls[j]+5));
put32(va(0xde3048),0);for(unsigned j=0;j<10;j++){strcpy((char*)club_space+j*581+0x38,"Club");club_space[j*581+0x52]=1;}for(unsigned j=0;j<6;j++){strcpy((char*)nation_space+j*290+0x38,"Nation");nation_space[j*290+0x52]=1;}uint32_t count=0;
FILE*f=fopen(argv[2],"wb");if(!f)die("output");uint32_t hdr[]={0x3354524e,0,sizeof(words)+1024};fwrite(hdr,4,3,f);
for(uint32_t k=0;k<16384;k++){memset(words,0,sizeof(words));uint32_t q=k;words[0]=q%2;q/=2;words[1]=(uint32_t[]){0,1,2,5}[q%4];q/=4;words[2]=(uint32_t[]){0,1,2,3,4,5,0xffffffff,0x80000000}[q%8];q/=8;words[3]=(uint32_t[]){0xffffffff,6,7,0x7fffffff}[q%4];q/=4;words[4]=(uint32_t[]){0xffffffff,0,1,3}[q%4];q/=4;words[5]=q%4;q/=4;words[6]=q%2;q/=2;words[7]=q%2;
int plain=words[2]==0||words[2]==1||words[2]==2||words[2]==4;if(!plain)continue;memset(captured_text,0xa5,sizeof(captured_text));
unsigned char msg[223]={0},manager[110]={0},club[581]={0},output[16]={0};put32(msg+5,words[1]);put32(msg+9,11);put32(msg+13,12);put32(msg+17,13);put32(msg+21,words[6]?0xffffffff:2);put32(msg+25,1);put32(msg+29,words[2]);put32(msg+33,words[3]);put32(msg+37,words[4]);put32(club,words[5]==3?9:1);put32(manager+0x39,words[5]>=2?(uint32_t)club:0);put32(va(0xb74c26),words[5]?(uint32_t)manager:0);*(short*)va(0xb77c7a)=0;exists=words[7];strcpy(va(0xde1f64),"stale");
((void(__stdcall*)(void*,int,void*))va(0x419c60))(msg,words[0],output);words[22]=get32(msg+21);words[23]=get32(msg+25);if(words[13]!=1||words[14]!=1)die("mandatory calls");if(fwrite(words,sizeof(words),1,f)!=1||fwrite(captured_text,sizeof(captured_text),1,f)!=1)die("write");count++;}
if(count!=8192||fseek(f,4,SEEK_SET)||fwrite(&count,4,1,f)!=1||fclose(f))die("close/count");return 0;}

