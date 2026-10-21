/* Full normal-continuation block, original role query and numeric converter. */
#define main unused_penalty_main
#include "main.c"
#undef main
static unsigned char *image;
static void *va(uint32_t a){return image+a-0x400000;}
static void put32(void *p,uint32_t v){memcpy(p,&v,4);}static uint32_t get32(const void *p){uint32_t v;memcpy(&v,p,4);return v;}
__attribute__((used)) static void *entry,*role_entry,*ftol_entry,*source;
__attribute__((used)) static unsigned char before[768],after[768],observed[10];
__attribute__((used)) static uint32_t role_calls,numeric_calls,regs[4];
__attribute__((naked)) static void observe_role(void){__asm__ volatile("pushfl\n incl _role_calls\n popfl\n jmp *_role_entry");}
__attribute__((naked)) static void observe_numeric(void){__asm__ volatile("pushfl\n incl _numeric_calls\n popfl\n fstpt _observed\n fldt _observed\n jmp *_ftol_entry");}
__attribute__((naked)) static void execute(void){__asm__ volatile(
 "pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n subl $768,%esp\n movl %esp,%edi\n movl $_before+4,%esi\n movl $764,%ecx\n rep movsb\n"
 "movl _source,%esi\n movl $0xa1b2c3d4,%ebx\n movl $0x55443322,%ebp\n movl $0x8899aabb,%edi\n call *_entry\n"
 "movl %ebx,_regs\n movl %ebp,_regs+4\n movl %esi,_regs+8\n movl %edi,_regs+12\n"
 "movl %esp,%esi\n movl $_after+4,%edi\n movl $764,%ecx\n rep movsb\n addl $768,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
#pragma pack(push,1)
typedef struct {uint32_t id,precision;unsigned char source[446];uint16_t tactics[2][11];unsigned char before[768],after[768];uint32_t role_calls,numeric_calls;unsigned char numeric_raw[10];} Row;
#pragma pack(pop)
int main(int argc,char **argv){
 if(argc!=3||sizeof(Row)!=2052)die("usage/layout");image=map_image(argv[1]);
 const uint32_t relocs[][2]={{0x711a8d,0x968930},{0x711ae2,0x96d210},{0x711ae8,0x968db0}};
 for(unsigned i=0;i<3;i++){if(get32(va(relocs[i][0]))!=relocs[i][1])die("normal constant fingerprint");put32(va(relocs[i][0]),(uint32_t)va(relocs[i][1]));}
 if(memcmp(va(0x711b1a),"\x85\xed",2))die("normal stop fingerprint");*(unsigned char*)va(0x711b1a)=0xc3;
 if(*(unsigned char*)va(0x711ac5)!=0xe8||0x711aca+get32(va(0x711ac6))!=0x6c38c0||*(unsigned char*)va(0x711aec)!=0xe8||0x711af1+get32(va(0x711aed))!=0x945640)die("normal call fingerprint");
 entry=va(0x711a87);role_entry=va(0x6c38c0);ftol_entry=va(0x945640);
 unsigned char *arena=VirtualAlloc((void*)0x20000000,65536,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE),*snapshot=malloc(65536);if(arena!=(void*)0x20000000||!snapshot)die("normal arena");source=arena+0x4796;
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x31434e44,24576,sizeof(Row)};fwrite(header,4,3,out);
 unsigned short old,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(old));
 for(unsigned k=0;k<24576;k++){
  unsigned v=k/3,pc=k%3,side=v%2;Row row={0};row.id=k;row.precision=(uint32_t[]){24,53,64}[pc];memset(arena,0,65536);unsigned char *p=source;
  p[0x19]=(unsigned char[]){128,255,0,1,10,11,127}[(v/6)%7];p[0x27]=side;p[0x103]=(unsigned char[]){128,255,0,5,6,11,127}[(v/23)%7];p[0x10a]=(unsigned char[]){0,1,128,255}[(v/168)%4];put32(p+0x19e,(v/2)%3?(uint32_t)arena:0);
  uint32_t f9d=(uint32_t[]){0,0x80000000,0x37800000,0xb7800000,0x3e00d1b6,0xbe00d1b6,0x419fffff,0x41a00000,0x41a00001,0x459c4000,0xc59c4000,0x3f7fffff}[(v/13)%12];if(!p[0x10a]&&v%3==0)f9d=0x7fc00001;put32(p+0x9d,f9d);
  for(unsigned s=0;s<2;s++){put32(arena+0x8ebc+s*4,(uint32_t)arena+0x930f+s*22);for(unsigned j=0;j<11;j++){uint16_t role=(uint16_t[]){0,1,2,0xffff}[(v/42)%4];memcpy(arena+0x930f+s*22+j*2,&role,2);row.tactics[s][j]=role;}}
  for(unsigned j=4;j<768;j++)before[j]=(unsigned char)(v*31+j*17);
  put32(before+0x18,(uint32_t[]){0,0x80000000,0x403fffff,0x40400000,0x40400001,0xc0400000,0x7f800000,0xff800000,0x7fc00001,0x7f800001,0xffc00001,0x3f800000}[(v/672)%12]);
  put32(before+0x10,(uint32_t[]){0x80000000,0xffffffff,0,1,4,5,6,0x7fffffff}[(v/19)%8]);put32(before+0x14,(uint32_t[]){0,0x7fffffff,0x80000000,0xffffffff}[(v/17)%4]);put32(before+0x44,(uint32_t[]){0,0x80000000,0xffffffff,0x7fffffff}[(v/11)%4]);
  memcpy(row.source,p,446);memcpy(row.before,before,768);memcpy(snapshot,arena,65536);unsigned char expected[768];
  for(unsigned pass=0;pass<2;pass++){
   role_calls=numeric_calls=0;memset(observed,0,10);memset(after,0,768);
   put32(va(0x711ac6),(uint32_t)(pass?(void*)observe_role:role_entry)-(uint32_t)va(0x711aca));put32(va(0x711aed),(uint32_t)(pass?(void*)observe_numeric:ftol_entry)-(uint32_t)va(0x711af1));
   unsigned short sw0,sw1,cw;__asm__ volatile("fnclex\n fldcw %1\n fnstsw %0":"=m"(sw0):"m"(modes[pc]));execute();__asm__ volatile("fnstsw %0\n fnstcw %1":"=m"(sw1),"=m"(cw));
   if(cw!=modes[pc]||((sw0^sw1)&0x3800)||memcmp(snapshot,arena,65536)||regs[0]!=0xa1b2c3d4||regs[1]!=0x55443322||regs[2]!=(uint32_t)source||regs[3]!=0x8899aabb)die("normal state/control");
   if(!pass)memcpy(expected,after,768);else if(memcmp(expected,after,768))die("normal observer changed frame");
  }
  memcpy(row.after,after,768);row.role_calls=role_calls;row.numeric_calls=numeric_calls;memcpy(row.numeric_raw,observed,10);fwrite(&row,sizeof(row),1,out);
 }
 __asm__ volatile("fldcw %0"::"m"(old));if(ferror(out)||fclose(out))die("normal close");return 0;
}
