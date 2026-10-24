#include "action_target_factor_support.inc"
#pragma pack(push,1)
typedef struct {uint32_t player,raw_score,command,after_player,after_score,after_command;}WinnerStep;
typedef struct {uint32_t id,player,score,command;WinnerStep steps[32];}WinnerRow;
#pragma pack(pop)
__attribute__((used))static uint32_t winner_sp,winner_player,winner_candidate,winner_raw,winner_command;
__attribute__((used))static uint16_t winner_score;
__attribute__((used))static uint8_t winner_action;
__attribute__((used))static void*winner_entry;
__attribute__((naked))static void winner_done(void){__asm__ volatile("movl 0x38(%esp),%eax\n movl %eax,_winner_player\n movl _winner_sp,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
__attribute__((naked))static void winner_run(void){__asm__ volatile("pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_winner_sp\n subl $0x300,%esp\n movl _winner_player,%eax\n movl %eax,0x38(%esp)\n movl $_winner_score,0x264(%esp)\n movl $_winner_action,0x268(%esp)\n movl _winner_command,%eax\n movb %al,0x1a(%esp)\n movl _winner_candidate,%esi\n movl _winner_raw,%edi\n jmp *_winner_entry");}
int main(int argc,char**argv){if(argc!=3||sizeof(WinnerRow)!=784)die("winner args/layout");image=map_image(argv[1]);if(memcmp(va(0x6c986b),"\x8b\x7c\x24\x3c\x8b",5))die("winner boundary");*(unsigned char*)va(0x6c986b)=0xe9;put32(va(0x6c986c),(uint32_t)winner_done-(uint32_t)va(0x6c9870));winner_entry=va(0x6c983c);FILE*f=fopen(argv[2],"wb");if(!f)die("out");uint32_t hdr[]={0x31525754,1024,sizeof(WinnerRow)};fwrite(hdr,4,3,f);
for(unsigned k=0;k<1024;k++){WinnerRow row={0};row.id=k;winner_player=row.player=k%2?0:0x12345678;winner_score=(uint16_t)(k*1973);row.score=(uint32_t)(int32_t)(int16_t)winner_score;winner_action=row.command=(uint8_t)(k*17);
for(unsigned j=0;j<32;j++){WinnerStep*s=row.steps+j;s->player=winner_candidate=0x30000100+j*16;s->raw_score=winner_raw=j%4==0?(0x12340000|winner_score):(uint32_t[]){0xffff8000,0x0000ffff,0x12340000,0x98760001,0xaaaa7fff,k*379+j*1973}[j%6];s->command=winner_command=(uint8_t)(k+j*19);unsigned short cw0,cw1,sw0,sw1;__asm__ volatile("fnstcw %0;fnstsw %1":"=m"(cw0),"=m"(sw0));winner_run();__asm__ volatile("fnstcw %0;fnstsw %1":"=m"(cw1),"=m"(sw1));if(cw0!=cw1||((sw0^sw1)&0x3800))die("winner CW/TOP");s->after_player=winner_player;s->after_score=(uint32_t)(int32_t)(int16_t)winner_score;s->after_command=winner_action;}
if(fwrite(&row,sizeof(row),1,f)!=1)die("write");}if(fclose(f))die("close");return 0;}
