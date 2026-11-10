/* Real006E3DCF..006E4321 with real007C1E30/007C3920/007C2150. */
#define main unused_penalty_main
#include "main.c"
#undef main
void*coach_score_entry;unsigned char coach_score_staff[110],coach_score_info[70],coach_score_clubs[2][0xd3];
uint32_t coach_score_total,coach_score_count,coach_score_relation,coach_score_age,coach_score_policy,coach_score_club,coach_score_result[2];
void coach_score_invoke(void);void coach_score_finish(void);
__asm__(".text\n.globl _coach_score_invoke\n_coach_score_invoke:\n"
 "push %ebx\npush %ebp\npush %esi\npush %edi\nsub $0xb0,%esp\n"
 "mov _coach_score_total,%edi\nmov %edi,0x1c(%esp)\n"
 "mov _coach_score_count,%eax\nmov %al,0x12(%esp)\n"
 "mov _coach_score_relation,%eax\nmov %eax,0x28(%esp)\n"
 "mov _coach_score_age,%eax\nmov %eax,0x68(%esp)\n"
 "mov _coach_score_policy,%ebx\nmov %ebx,0x74(%esp)\n"
 "mov _coach_score_club,%eax\nmov %eax,0x78(%esp)\n"
 "movl $0,0x80(%esp)\nmovl $0,0x14(%esp)\n"
 "mov $_coach_score_staff,%ebp\nmov %ebp,0x64(%esp)\nmov $_coach_score_info,%esi\n"
 "jmp *_coach_score_entry\n"
 ".globl _coach_score_finish\n_coach_score_finish:\n"
 "mov 0x1c(%esp),%eax\nmov %eax,_coach_score_result\n"
 "mov 0x14(%esp),%eax\nmov %eax,_coach_score_result+4\n"
 "add $0xb0,%esp\npop %edi\npop %esi\npop %ebp\npop %ebx\nret\n");
static void wr(void*p,uint32_t v){memcpy(p,&v,4);}
static void rebase(unsigned char*image,unsigned at,unsigned expected){uint32_t v;memcpy(&v,image+at-0x400000,4);if(v!=expected)die("history score relocation");wr(image+at-0x400000,(uint32_t)(image+expected-0x400000));}
int main(int argc,char**argv){
 if(argc!=3)die("usage: history score original output");unsigned char*image=map_image(argv[1]);
 rebase(image,0x7c1ec1,0xae236c);rebase(image,0x7c21a9,0x7c254c);rebase(image,0x7c3983,0x7c3a28);
 for(unsigned i=0;i<22;i++){uint32_t v;memcpy(&v,image+0x3c254c+i*4,4);if(v<0x7c21ad||v>0x7c253c)die("history score value jump table");rebase(image,0x7c254c+i*4,v);}
 for(unsigned i=0;i<6;i++)rebase(image,0x7c3a28+i*4,0x7c3987+(i==0?0:i*5-1));
 const unsigned constants[]={0x968960,0x968970,0x96d61c,0x96b004,0x968940,0xae2364,0xb74350,0x96d618,0x96d610,0x9689a0,0x968998,0x968fd0,0xae2c90,0xae2c92,0x969070,0x968eb0,0x968e10,0x968f18,0x968f10,0x96af88,0x96d608,0x96afc8,0x96d510,0x9689d8,0x96d628,0x96d600,0x96d5f8,0x968e30,0x96d5f0,0x968f50,0x9689b0};
 unsigned rewritten=0;
 for(unsigned span=0;span<2;span++){
  unsigned start=span?0x2e3dcf:0x3c1e30,end=span?0x2e4321:0x3c254c;
  for(unsigned at=start;at+4<=end;at++){
   uint32_t v;memcpy(&v,image+at,4);
   for(unsigned k=0;k<sizeof(constants)/sizeof(constants[0]);k++)if(v==constants[k]){wr(image+at,(uint32_t)(image+v-0x400000));rewritten++;at+=3;break;}
  }
 }
 if(rewritten!=65)die("history score absolute operand count");
 image[0x2e4321]=0xe9;wr(image+0x2e4322,(uint32_t)((unsigned char*)coach_score_finish-image-0x2e4326));coach_score_entry=image+0x2e3dcf;
 unsigned char manager[0x34]={0},records[64],indices[39];wr(manager+4,(uint32_t)records);wr(image+0x774350,(uint32_t)manager);
 FILE*f=fopen(argv[2],"wb");uint32_t header[]={0x31485343,196608,160},rng=0x6e3dcf;if(!f||fwrite(header,4,3,f)!=3)die("history score header");
 unsigned short saved;__asm__ volatile("fnstcw %0":"=m"(saved));
 for(unsigned pc=0;pc<3;pc++){
  unsigned short cw=(unsigned short)(0x7f+(pc==0?0:pc==1?0x200:0x300));__asm__ volatile("fnclex;fldcw %0"::"m"(cw));
  for(unsigned j=0;j<65536;j++){
   unsigned char row[160]={0};uint32_t data[]={pc,(j&1?2:0)|(j&2?8:0),j%8,6,j%5,4,(uint32_t)((int)(j*733%2601)-600),(j/4)%8,(uint16_t)(j*37),16+(j/17)%31,j%5!=0,j%3==0,j%3==1,(unsigned char)(j*31)};memcpy(row,data,56);
   double aggregate_count=j%7==0?0.0:100.0,aggregate_sum=aggregate_count*(5.0+(j%30)*0.1);memcpy(row+56,&aggregate_sum,8);memcpy(row+64,&aggregate_count,8);
   uint32_t mask=(j%11!=0?1:0)|(j%13!=0?2:0);memcpy(row+72,&mask,4);
   for(unsigned k=0;k<64;k++){rng=rng*1664525+1013904223;row[76+k]=(unsigned char)(rng>>16);}
   for(unsigned k=0;k<2;k++){unsigned char*r=row+76+k*32;if(j%8==0)r[0]=0;else if(j%8==1)r[0]=19;else if(j%8==2)r[0]=20;uint16_t rating=(uint16_t)((j*97+k*733)%32768);memcpy(r+14,&rating,2);}
   memset(coach_score_staff,0,110);memset(coach_score_info,0,70);memset(indices,0xff,sizeof(indices));
   wr(coach_score_staff,data[2]);wr(coach_score_info,data[4]);wr(coach_score_staff+0x61,(uint32_t)coach_score_info);coach_score_info[0x45]=(unsigned char)data[13];
   wr(image+0x6e2364,data[3]);wr(image+0x6e236c,data[5]);wr(manager+0x30,(uint32_t)indices-data[4]*39);memcpy(manager+0x10,row+56,16);memcpy(records,row+76,64);wr(indices,mask&1?0:(uint32_t)-1);wr(indices+20,mask&2?1:(uint32_t)-1);
   wr(coach_score_staff+0x39,(uint32_t)coach_score_clubs[0]);wr(coach_score_clubs[0]+0x53,0x11111111);wr(coach_score_clubs[1]+0x53,data[12]?0x11111111:0x22222222);
   coach_score_club=data[10]?(uint32_t)coach_score_clubs[data[11]?0:1]:0;
   coach_score_total=data[6];coach_score_count=data[7];coach_score_relation=(uint32_t)(int32_t)(int16_t)data[8];coach_score_age=data[9];coach_score_policy=data[1];
   unsigned short top0,top1,after;__asm__ volatile("fnstsw %0":"=m"(top0));coach_score_invoke();__asm__ volatile("fnstsw %0;fnstcw %1":"=m"(top1),"=m"(after));
   if(after!=cw||((top0^top1)&0x3800))die("history score CW/TOP");if(memcmp(records,row+76,64))die("history score changed rows");
   memcpy(row+140,coach_score_result,8);if(fwrite(row,1,160,f)!=160)die("history score row");
  }
 }
 __asm__ volatile("fldcw %0"::"m"(saved));if(fclose(f))die("history score close");return 0;
}
