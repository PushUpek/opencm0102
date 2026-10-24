#include "action_target_factor_support.inc"
#pragma pack(push,1)
typedef struct {uint32_t id,pc,before,attribute,amount;int32_t command;uint32_t after;}EffectRow;
#pragma pack(pop)
__attribute__((used))static void*effect_entry,*effect_player;
__attribute__((used))static uint32_t effect_amount,effect_command,effect_delta;
__attribute__((naked))static void effect_run(void){__asm__ volatile("pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,%ebp\n pushl _effect_command\n pushl _effect_amount\n movl _effect_player,%ecx\n call *_effect_entry\n movl %esp,%eax\n subl %ebp,%eax\n movl %eax,_effect_delta\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
int main(int argc,char**argv){if(argc!=3||sizeof(EffectRow)!=28)die("effect layout");image=map_image(argv[1]);effect_entry=va(0x6f56c0);
 const uint32_t reloc[][2]={
#include "action_selection_effect_relocations.inc"
 };for(unsigned j=0;j<sizeof(reloc)/sizeof(*reloc);j++){if(get32(va(reloc[j][0]))!=reloc[j][1])die("effect reloc fingerprint");put32(va(reloc[j][0]),(uint32_t)va(reloc[j][1]));}
 for(unsigned j=0;j<3;j++)put32(va(0x6f57dc+j*4),(uint32_t)va(get32(va(0x6f57dc+j*4))));
 unsigned char player[446],expected[446];effect_player=player;FILE*f=fopen(argv[2],"wb");if(!f)die("out");uint32_t hdr[]={0x31454653,49152,sizeof(EffectRow)};fwrite(hdr,4,3,f);unsigned short saved,modes[]={0x7f,0x27f,0x37f};__asm__ volatile("fnstcw %0":"=m"(saved));
 for(unsigned k=0;k<49152;k++){unsigned v=k/3;EffectRow row={0};row.id=k;row.pc=(unsigned[]){24,53,64}[k%3];
 const uint32_t fields[]={0,0x80000000,0x3f800000,0x42c80000,0x45f22fff,0x45f23000,0x45f23001,0x4608b7ff,0x4608b800,0x4608b801,0x46146fff,0x46147000,0x46147001,0x461c4000,0xbf800000,0x47000000};
 row.before=fields[v%16];row.attribute=(uint32_t[]){0,0x3f800000,0x41200000,0x41a00000,0x41bc0000,0x41bc4b4b,0x41c00000,0x42c80000,0xbf800000}[v/16%9];row.amount=(uint32_t[]){0,0x80000000,0xbf800000,0x3f800000,0x41200000,0x42c80000,0x47000000}[v/31%7];row.command=v<8192?(int16_t)((int)(v/144%57)-5):(int16_t)(v*1973);
 if(v%7==0)row.command=-1;
 memset(player,0xa5,sizeof(player));put32(player+0x4d,row.before);put32(player+0xd5,row.attribute);memcpy(expected,player,sizeof(player));effect_amount=row.amount;effect_command=(uint16_t)row.command|0x5a5a0000;
 unsigned short cw,sw0,sw1;__asm__ volatile("fnclex\n fldcw %1\n fnstsw %0":"=m"(sw0):"m"(modes[k%3]));effect_run();__asm__ volatile("":::"memory");__asm__ volatile("fnstcw %0\n fnstsw %1":"=m"(cw),"=m"(sw1));row.after=get32(player+0x4d);put32(expected+0x4d,row.after);if(memcmp(expected,player,sizeof(player))||effect_delta||cw!=modes[k%3]||((sw0^sw1)&0x3800)){for(unsigned t=0;t<446;t++)if(expected[t]!=player[t])fprintf(stderr,"diff offset=%x expected=%x actual=%x\n",t,expected[t],player[t]);fprintf(stderr,"case=%u delta=%u cw=%x want=%x sw=%x/%x mem=%d\n",k,effect_delta,cw,modes[k%3],sw0,sw1,memcmp(expected,player,sizeof(player)));die("effect write/CW/TOP/stack");}fwrite(&row,sizeof(row),1,f);
 }__asm__ volatile("fldcw %0"::"m"(saved));if(fclose(f))die("close");return 0;}
