/* Real419AD0 propagation through original distributors/queue/CRT. Second
 * routes after failure are restricted to NULL or no matching recipient. */
#define QUEUE_HEAP_LATE_LIBRARY
#include "queue_heap_late.c"
__attribute__((used)) static void *p_entry,*p_source,*p_club_arg,*p_context_arg;
__attribute__((used)) static uint32_t p_route,p_extra,p_saved_sp,p_abi_ok,p_result;
__attribute__((naked)) static void p_execute(void){__asm__ volatile(
"pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_p_saved_sp\n movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n pushl _p_extra\n pushl _p_route\n pushl _p_club_arg\n pushl _p_source\n movl _p_context_arg,%ecx\n call *_p_entry\n movl %eax,_p_result\n movl $0,_p_abi_ok\n cmpl _p_saved_sp,%esp\n jne 1f\n cmpl $0x12345678,%ebp\n jne 1f\n cmpl $0x23456789,%ebx\n jne 1f\n cmpl $0x3456789a,%esi\n jne 1f\n cmpl $0x456789ab,%edi\n jne 1f\n movl $1,_p_abi_ok\n 1: movl _p_saved_sp,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}

#pragma pack(push,1)
typedef struct{LateRow base;uint32_t input[20];unsigned char prepared[222];uint32_t calls[2][6],call_count,completed;}ParentRow;
#pragma pack(pop)
static ParentRow *parent_current;static unsigned char parent_nations[2][160];
static uint32_t nation_token(void*p){if(!p)return 0;for(unsigned j=0;j<2;j++)if(p==parent_nations[j])return j+1;die("country identity");return 0;}
static int dispatch(void*self,void*msg,uint32_t site,int broadcast_mode,void*target){
 if(self!=state||parent_current->call_count>=2)die("parent dispatch args");unsigned a=parent_current->call_count++;uint32_t*c=parent_current->calls[a];c[0]=site;c[1]=broadcast_mode?1:2;c[2]=nation_token(target);q_message_arg=msg;
 unsigned before_selected=selected_count,before_post=post_count;
 int r=broadcast_mode?((int(__attribute__((thiscall))*)(void*,void*))va(0x786780))(self,msg):((int(__attribute__((thiscall))*)(void*,void*,void*))va(0x7863f0))(self,msg,target);
 c[3]=r;c[4]=selected_count-before_selected;c[5]=post_count-before_post;memcpy(current->after,msg,223);return r;
}
static int __attribute__((thiscall)) broadcast(void*self,void*msg){return dispatch(self,msg,0x419c05,1,NULL);}
static int __attribute__((thiscall)) targeted(void*self,void*msg,void*target){uint32_t site=(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5;return dispatch(self,msg,site,0,target);}
static int __attribute__((thiscall)) final_slot(void*self,int slot,int value){if(slot!=8)die("last field");int r=((int(__attribute__((thiscall))*)(void*,int,int))va(0x785790))(self,slot,value);memcpy(parent_current->prepared,self,222);memcpy(current->before,self,222);current->before[222]=0;return r;}
int main(int argc,char**argv){
 if(argc!=3||sizeof(ParentRow)!=5036)die("usage/layout");image=map_image(argv[1]);setup_crt();
 const uint32_t rel[][2]={
#include "parent_event_followup_relocations.inc"
#include "parent_event_distribution_relocations.inc"
 };for(unsigned j=0;j<sizeof(rel)/sizeof(*rel);j++){uint32_t operand=get32(va(rel[j][0]));if(operand!=rel[j][1]&&operand!=(uint32_t)va(rel[j][1]))die("parent relocation");put32(va(rel[j][0]),(uint32_t)va(rel[j][1]));}
 const uint32_t diag[]={0x944cff,0x90d130,0x944c9f,0x5e8290};for(unsigned j=0;j<4;j++)hook(diag[j],diagnostic);hook(0x784100,forbidden);patch(0x786500,enqueue);patch(0x786831,enqueue);patch(0x785fab,post);patch(0x419c05,broadcast);patch(0x419c26,targeted);patch(0x419c42,targeted);patch(0x419bea,final_slot);
 put32(va(0x967154),(uint32_t)late_alloc);put32(va(0x967160),(uint32_t)late_realloc);put32(va(0xae2364),32);put32(va(0xae23bc),(uint32_t)people);put32(va(0xdd6bec),0);uint32_t hm[]={(uint32_t)human,16};memset(human,0,sizeof(human));put32(va(0xb63c98),(uint32_t)hm);put32(va(0xb7431c),(uint32_t)state);
 FILE*f=fopen(argv[2],"wb");if(!f)die("output");uint32_t header[]={0x31465051,4080,sizeof(ParentRow)};fwrite(header,4,3,f);
 for(uint32_t k=0;k<4080;k++){
  ParentRow q={0};parent_current=&q;current=&q.base;uint32_t*in=q.input,*v=q.base.in;uint32_t profile=k%8,route_profile=k/8%6,total=(uint32_t[]){0,100,200,800,1600}[k/48%5];fail_at=k/240+1;
  v[0]=k;v[1]=route_profile==0;v[2]=fail_at;v[3]=total;v[4]=route_profile;v[5]=profile==0?0xffffffff:profile==1?0:k*19731973;v[9]=profile==1?0xffffffff:k;v[11]=profile;
  heap=HeapCreate(0,0,0);if(!heap)die("heap");put32(va(0xde4400),(uint32_t)heap);put32(va(0xde3008),0);put32(va(0xde300c),0);allocated_total=total;owner=total?HeapAlloc(heap,0,total*223):NULL;if(total&&!owner)die("old allocation");if(total)memset(owner,0xa5,total*223);alloc_count=diagnostics=selected_count=post_count=0;
  memset(parent_nations,0x69,sizeof(parent_nations));for(unsigned j=0;j<2;j++)put32(parent_nations[j],0x12340000+k+j);
  unsigned recipient_nation=route_profile==5?2:1;
  memset(people,0x69,sizeof(people));memset(clubs,0x69,sizeof(clubs));for(unsigned j=0;j<16;j++){unsigned char*p=people+(16+j)*110;put32(p,16+j);p[0x5f]=1;put32(p+0x39,(uint32_t)clubs[j]);put32(p+0x24,0);put32(clubs[j]+0x53,(uint32_t)parent_nations[recipient_nation-1]);parts[j][0]=parts[j][1]=0xffffffff;parts[j][2]=0;}
  unsigned char staff[110],club[581],argclub[581],aux[80],names[3][64];memset(staff,0x69,sizeof(staff));memset(club,0x69,sizeof(club));memset(argclub,0x69,sizeof(argclub));memset(aux,0x69,sizeof(aux));memset(names,0x69,sizeof(names));
  in[0]=k;in[1]=route_profile;in[2]=in[3]=in[4]=in[5]=1;in[6]=k*7919;for(unsigned j=0;j<3;j++)in[7+j]=k*0x9e3779b9u+j*0x1020305u;in[10]=k*73;in[11]=k*131;in[12]=k*0x19731900u+profile;in[13]=k*0x1234500u+profile*313;
  in[14]=route_profile==4?0:route_profile==5?2:1;in[15]=route_profile==2?0:route_profile==3?2:1;in[16]=route_profile==0?7501:7500;in[17]=k*0x1234567;in[18]=0xabcdef00^k;in[19]=profile;
  put32(staff,in[6]);for(unsigned j=0;j<3;j++){put32(staff+4+j*4,(uint32_t)names[j]);put32(names[j]+0x33,in[7+j]);}put32(staff+0x39,(uint32_t)club);put32(staff+0x61,(uint32_t)aux);put32(staff+0x1a,in[15]?(uint32_t)parent_nations[in[15]-1]:0);put32(club,in[11]);put32(argclub,in[10]);put32(club+0x53,in[14]?(uint32_t)parent_nations[in[14]-1]:0);memcpy(aux+0xd,in+16,2);
  unsigned char input_before[14680];unsigned offset=0;void*buffers[]={staff,club,argclub,aux,names,parent_nations,people,clubs};unsigned lengths[]={110,581,581,80,192,320,sizeof(people),sizeof(clubs)};for(unsigned j=0;j<8;j++){memcpy(input_before+offset,buffers[j],lengths[j]);offset+=lengths[j];}
  state[0]=(uint32_t)owner;state[1]=total;state[2]=(uint32_t)parts;state[3]=0;state[4]=v[5];put32(va(0xb67a34),0x12345678);put32(va(0xae2c90),in[17]);put32(va(0xae2c94),in[18]);*(unsigned char*)va(0xae2c88)=in[19];p_context_arg=state;p_entry=va(0x419ad0);p_source=staff;p_club_arg=argclub;p_route=in[12];p_extra=in[13];
  unsigned short cw0,cw1,sw0,sw1;uint32_t seh0=seh();__asm__ volatile("fnstcw %0;fnstsw %1":"=m"(cw0),"=m"(sw0));p_execute();__asm__ volatile("fnstcw %0;fnstsw %1":"=m"(cw1),"=m"(sw1));if(!p_abi_ok||cw0!=cw1||((sw0^sw1)&0x3800)||seh()!=seh0)die("parent ABI/CW/TOP/SEH");q.completed=1;
  offset=0;for(unsigned j=0;j<8;j++){if(memcmp(input_before+offset,buffers[j],lengths[j]))die("parent inputs changed");offset+=lengths[j];}
  int lost=state[0]==0;if(lost!=(alloc_count==fail_at)||!HeapValidate(heap,0,NULL)||(owner&&!HeapValidate(heap,0,owner)))die("parent ownership/loss");
  for(unsigned j=0;j<16;j++){unsigned start=parts[j][0];if(start!=0xffffffff&&start+100<=allocated_total){memcpy(q.base.slots[j],owner+start*223,223);q.base.hashes[j]=hash(owner+start*223,22300);for(unsigned n=1;n<100;n++){unsigned char expected[223];memset(expected,0xa5,223);put32(expected+214,0);put32(expected+218,1);if(memcmp(expected,owner+(start+n)*223,223))die("parent untouched slots");}}}
  if(total)for(unsigned j=0;j<total*223;j++)if(owner[j]!=0xa5)die("parent orphan bytes");
  q.base.out[0]=selected_count;q.base.out[1]=q.calls[q.call_count-1][3];q.base.out[2]=state[4];q.base.out[3]=diagnostics;q.base.out[4]=post_count;q.base.out[5]=state[1];q.base.out[6]=allocated_total;q.base.out[7]=lost;q.base.out[8]=get32(va(0xb67a34));q.base.out[9]=alloc_count;memcpy(q.base.parts,parts,sizeof(parts));
  if(fwrite(&q,sizeof(q),1,f)!=1)die("write");if(!HeapDestroy(heap))die("destroy");
 }
 if(fclose(f))die("close");VirtualFree(image,0,MEM_RELEASE);return 0;
}
