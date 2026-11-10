/* Real006E3623..006E3C0E, real006E86D0 and raw database/link lookup. */
#define main unused_penalty_main
#include "main.c"
#undef main
void*ability_entry;unsigned char ability_staff[110],ability_info[70],ability_player[446],ability_match[65536],ability_clubs[2][581];
uint32_t ability_policy,ability_relation,ability_live,ability_role,ability_result[4];
void ability_invoke(void);void ability_finish(void);
__asm__(".text\n.globl _ability_invoke\n_ability_invoke:\n"
 "push %ebx\npush %ebp\npush %esi\npush %edi\nsub $0xb0,%esp\n"
 "xor %edi,%edi\nmovl $0,0x1c(%esp)\nmovw $0,0x12(%esp)\n"
 "mov _ability_relation,%eax\nmov %eax,0x28(%esp)\nmov _ability_role,%eax\nmov %eax,0x24(%esp)\n"
 "movl $0,0x2c(%esp)\nmovl $-1,0x34(%esp)\nmovl $0,0x80(%esp)\n"
 "mov $_ability_staff,%ebp\nmov %ebp,0x64(%esp)\nmov $_ability_info,%esi\n"
 "mov _ability_live,%eax\nmov %eax,0x6c(%esp)\nmov _ability_policy,%ebx\nmov %ebx,0x74(%esp)\n"
 "movl $_ability_clubs,0x78(%esp)\njmp *_ability_entry\n"
 ".globl _ability_finish\n_ability_finish:\n"
 "mov 0x1c(%esp),%eax\nmov %eax,_ability_result\nmovsbl 0x12(%esp),%eax\nmov %eax,_ability_result+4\n"
 "mov 0x28(%esp),%eax\nmov %eax,_ability_result+8\nmovswl 0x34(%esp),%eax\nmov %eax,_ability_result+12\n"
 "add $0xb0,%esp\npop %edi\npop %esi\npop %ebp\npop %ebx\nret\n");
static void wr(void*p,uint32_t v){memcpy(p,&v,4);}
static void w16(void*p,uint16_t v){memcpy(p,&v,2);}
int main(int argc,char**argv){
 if(argc!=3)die("usage: coach ability original output");unsigned char*image=map_image(argv[1]);
 const uint32_t constants[]={0xae2364,0xae1050,0xae1080,0xae23b4,0xae2d0c,0xdd7120,0x967898,0x96afb0,0x968968};
 const uint32_t spans[][2]={{0x6e3623,0x6e3c0e},{0x6e86d0,0x6e8903},{0x4cf5a0,0x4cf5f0}};unsigned rewritten=0;
 for(unsigned span=0;span<3;span++)for(unsigned at=spans[span][0]-0x400000;at+4<=spans[span][1]-0x400000;at++){
  uint32_t v;memcpy(&v,image+at,4);for(unsigned k=0;k<sizeof(constants)/sizeof(constants[0]);k++)if(v==constants[k]){wr(image+at,(uint32_t)(image+v-0x400000));rewritten++;at+=3;break;}
 }
 if(rewritten!=12)die("ability operand count");
 image[0x2e3c0e]=0xe9;wr(image+0x2e3c0f,(uint32_t)((unsigned char*)ability_finish-image-0x2e3c13));ability_entry=image+0x2e3623;
 unsigned char database[32*79]={0},links[80]={0};uint32_t link_manager=(uint32_t)links;
 wr(image+0x6e1050,(uint32_t)&link_manager);wr(image+0x6e2364,32);wr(image+0x6e2d0c,(uint32_t)database);wr(image+0x6e23b4,(uint32_t)ability_clubs);
 wr(ability_staff+0x39,(uint32_t)ability_clubs);wr(ability_staff+0x61,(uint32_t)ability_info);wr(ability_player+0x19e,(uint32_t)ability_match);
 FILE*f=fopen(argv[2],"wb");uint32_t header[]={0x31415343,196608,176},rng=0x6e3623;if(!f||fwrite(header,4,3,f)!=3)die("ability header");
 unsigned short saved;__asm__ volatile("fnstcw %0":"=m"(saved));
 for(unsigned pc=0;pc<3;pc++){
  unsigned short cw=(unsigned short)(0x7f+(pc==0?0:pc==1?0x200:0x300));__asm__ volatile("fnclex;fldcw %0"::"m"(cw));
  for(unsigned j=0;j<65536;j++){
   uint32_t data[]={pc,(j&1?1:0)|(j&2?0x20:0)|(j&4?0x40:0)|(j&8?0x80:0)|(j&16?0x100:0),j%3==0?0x80000000u:j*733,j%21,50+j%151,70+(j/7)%131,(uint16_t)((int)(j*97%11001)-500),(uint16_t)((int)(j*113%11001)-500),(unsigned char)(17+j%30),j%7!=0,j%20,(unsigned char)((j/5)%15-2),(unsigned char)(j*37),(uint16_t)((int)(j*31%14001)-2000),j%1101,(j/9)%3==0?495:(j/9)%3==1?990:0,j%5!=0,j%2,0,0,0,0};
   unsigned char row[176]={0};memcpy(row,data,88);for(unsigned k=0;k<70;k++){rng=rng*1664525+1013904223;row[88+k]=(unsigned char)((rng>>16)%21);}
   row[88+0x1b]=(unsigned char)(j*73);row[88+0x36]=(unsigned char)(j*29);memcpy(ability_info,row+88,70);
   w16(ability_info+5,(uint16_t)data[4]);w16(ability_info+7,(uint16_t)data[5]);w16(ability_info+11,(uint16_t)data[6]);w16(ability_info+13,(uint16_t)data[7]);memcpy(row+88,ability_info,70);
   wr(ability_staff,data[3]);ability_staff[0x18]=(unsigned char)data[8];wr(image+0x9d7120,data[2]);wr(database+data[3]*79,data[16]?0:(uint32_t)-1);wr(links+4,data[17]);
   ability_player[0]=(unsigned char)data[10];ability_player[0x19]=(unsigned char)data[11];ability_player[0x1f]=(unsigned char)data[12];w16(ability_player+0x35,(uint16_t)data[13]);w16(ability_match+0x8ed0,(uint16_t)data[14]);w16(ability_match+0x8ed4,(uint16_t)data[15]);
   ability_policy=data[1];ability_relation=(uint32_t)(int32_t)(int16_t)data[7];ability_live=data[9]?(uint32_t)ability_player:0;typedef unsigned(__cdecl*Role)(void*);ability_role=((Role)(image+0x1b7d20))(ability_info);
   unsigned short top0,top1,after;__asm__ volatile("fnstsw %0":"=m"(top0));ability_invoke();__asm__ volatile("fnstsw %0;fnstcw %1":"=m"(top1),"=m"(after));if(after!=cw||((top0^top1)&0x3800))die("ability CW/TOP");
   memcpy(row+160,ability_result,16);if(fwrite(row,1,176,f)!=176)die("ability row");
  }
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(f))die("ability close");return 0;
}
