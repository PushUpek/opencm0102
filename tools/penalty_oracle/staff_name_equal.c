#define main unused_main
#include "late_player_publication.c"
#undef main
#include <stdarg.h>
static int format(char*out,const char*fmt,...){va_list args;va_start(args,fmt);int n=vsprintf(out,fmt,args);va_end(args);return n;}
#pragma pack(push,1)
typedef struct{uint32_t v[8];char names[3][64],literal[64],formatted[500];}NameRow;
#pragma pack(pop)
int main(int argc,char**argv){
 if(argc!=3||sizeof(NameRow)!=788)die("name layout");map_image(argv[1]);
 const Patch reloc[]={
#include "staff-name-equal-relocations.inc"
 };for(unsigned j=0;j<sizeof(reloc)/sizeof(*reloc);j++){if(get32(at(reloc[j].site))!=reloc[j].value)die("name operand");put32(at(reloc[j].site),(uint32_t)at(reloc[j].value));}
 struct{uint32_t address;unsigned char bytes[5];}hooks[]={
#include "staff-name-equal-hooks.inc"
 };unsigned char*p=at(hooks[0].address);if(memcmp(p,hooks[0].bytes,5))die("name CRT fingerprint");p[0]=0xe9;put32(p+1,(uint32_t)format-(uint32_t)(p+5));
 unsigned char*states=calloc(1,42735);uint32_t header[2]={(uint32_t)states,1},human=84;put32(at(0xae2364),100);w16(at(0xb77c7a),0);put32(at(0xb74c26),(uint32_t)&human);
 const char*names[]={"","Sam","Allardyce","Ruud","Gullit","Ruud Gullit","ruud Gullit","\xe9"," A","A "};
 FILE*f=fopen(argv[2],"wb");uint32_t head[]={0x31454e53,8192,788};if(!f||fwrite(head,4,3,f)!=3)die("name header");unsigned short saved;__asm__ volatile("fnstcw %0":"=m"(saved));
 for(unsigned j=0;j<8192;j++){
  NameRow row={0};row.v[0]=j%16!=0;row.v[1]=(j/16)%8;row.v[2]=(j/128)%2;row.v[3]=(j/256)%2;row.v[4]=j%3;
  for(unsigned k=0;k<3;k++)strcpy(row.names[k],names[(j/(k*3+1)+k)%10]);strcpy(row.literal,names[(j/3)%10]);
  unsigned char staff[110]={0};put32(staff,7);for(unsigned k=0;k<3;k++)if(row.v[1]&(1<<k))put32(staff+4+k*4,(uint32_t)row.names[k]);put32(at(0xb63c98),row.v[2]?(uint32_t)header:0);put32(at(0xb74c26),row.v[3]?(uint32_t)&human:0);
  unsigned short mode=(unsigned short[]){0x7f,0x27f,0x37f}[j%3],before,after,top0,top1;__asm__ volatile("fnclex;fldcw %2;fnstcw %0;fnstsw %1":"=m"(before),"=m"(top0):"m"(mode));
  typedef int(*Compare)(void*,const char*);row.v[5]=((Compare)at(0x84b8b0))(row.v[0]?staff:0,row.literal);
  if(row.v[0]){typedef int(*Name)(void*,void*,short,unsigned char);if(!((Name)at(0x53dba0))(staff,row.formatted,500,1))die("name format");}
  __asm__ volatile("fnstcw %0;fnstsw %1":"=m"(after),"=m"(top1));if(before!=mode||after!=mode||((top0^top1)&0x3800))die("name CW/TOP");row.v[6]=strlen(row.formatted);row.v[7]=mode;
  if(fwrite(&row,sizeof(row),1,f)!=1)die("name row");
 }
 __asm__ volatile("fldcw %0"::"m"(saved));free(states);if(fclose(f))die("name close");return 0;
}
