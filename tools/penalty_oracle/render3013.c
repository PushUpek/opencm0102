/* Native419C60 and field accessor; capture template/name/link boundaries.
 * Does NOT execute localization66F4E0 or GUI text construction. */
#define CRT_HEAP_LIBRARY
#include "crt_heap.c"
static uint32_t words[24],exists;static unsigned char staff[8*110],club_space[10*581],nation_space[6*290];
static void hook(uint32_t a,void*fn){unsigned char*p=va(a);*p=0xe9;put32(p+1,(uint32_t)fn-(uint32_t)(p+5));}
static int __cdecl name_api(int a,int b,int c,char*out,int cap,int style,int id){if(a!=11||b!=12||c!=13||cap!=400)die("name args");strcpy(out,"Player");words[10]=style;words[11]=id;return 1;}
static uint32_t __cdecl format_api(void*out,char*text,...){words[12]=(uint32_t)text-(uint32_t)image+0x400000;strcpy(out,"captured");return (uint32_t)out;}
static int __fastcall text_api(void*self,void*unused,char*text){(void)self;(void)unused;if(strcmp(text,"captured")&&strcmp(text,"stale"))die("text");words[13]++;return 1;}
static int __cdecl lookup_api(void*p,int a,int b,int c,void*unused){(void)unused;if(a!=11||b!=12||c!=13||p!=staff+words[1]*110)die("lookup args");words[14]++;return exists;}
static int __fastcall link_api(void*self,void*unused,char*text,uint32_t type,void*p){(void)self;(void)unused;if(words[15]>=3)die("links");unsigned j=16+words[15]*2;words[j]=type;words[j+1]=type==0x7da?((unsigned char*)p-staff)/110:((unsigned char*)p-(club_space+581))/581;if(!text)die("link text");words[15]++;return 1;}
#ifndef RENDER3013_LIBRARY
int main(int argc,char**argv){if(argc!=3)die("usage");image=map_image(argv[1]);const uint32_t rel[][2]={
#include "render3013_relocations.inc"
};for(unsigned j=0;j<sizeof(rel)/sizeof(*rel);j++){if(get32(va(rel[j][0]))!=rel[j][1])die("reloc");put32(va(rel[j][0]),(uint32_t)va(rel[j][1]));}
hook(0x53e140,name_api);hook(0x66f4e0,format_api);hook(0x4ae660,text_api);hook(0x53e990,lookup_api);hook(0x4ae8a0,link_api);
put32(va(0xae23bc),(uint32_t)staff);put32(va(0xae23b4),(uint32_t)(club_space+581));put32(va(0xae23a8),(uint32_t)(nation_space+290));
FILE*f=fopen(argv[2],"wb");if(!f)die("output");uint32_t hdr[]={0x3152334e,16384,sizeof(words)};fwrite(hdr,4,3,f);
for(uint32_t k=0;k<16384;k++){memset(words,0,sizeof(words));uint32_t q=k;words[0]=q%2;q/=2;words[1]=(uint32_t[]){0,1,2,5}[q%4];q/=4;words[2]=(uint32_t[]){0,1,2,3,4,5,0xffffffff,0x80000000}[q%8];q/=8;words[3]=(uint32_t[]){0xffffffff,6,7,0x7fffffff}[q%4];q/=4;words[4]=(uint32_t[]){0xffffffff,0,1,3}[q%4];q/=4;words[5]=q%4;q/=4;words[6]=q%2;q/=2;words[7]=q%2;
unsigned char msg[223]={0},manager[110]={0},club[581]={0},output[16]={0};put32(msg+5,words[1]);put32(msg+9,11);put32(msg+13,12);put32(msg+17,13);put32(msg+21,words[6]?0xffffffff:2);put32(msg+25,1);put32(msg+29,words[2]);put32(msg+33,words[3]);put32(msg+37,words[4]);put32(club,words[5]==3?9:1);put32(manager+0x39,words[5]>=2?(uint32_t)club:0);put32(va(0xb74c26),words[5]?(uint32_t)manager:0);*(short*)va(0xb77c7a)=0;exists=words[7];strcpy(va(0xde1f64),"stale");
((void(__stdcall*)(void*,int,void*))va(0x419c60))(msg,words[0],output);words[22]=get32(msg+21);words[23]=get32(msg+25);if(words[13]!=1||words[14]!=1)die("mandatory calls");if(fwrite(words,sizeof(words),1,f)!=1)die("write");}
if(fclose(f))die("close");return 0;}

#endif
