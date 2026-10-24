/* Original419AD0; downstream786780/7863F0 are call-capture boundaries. */
#define main unused_penalty_main
#include "main.c"
#undef main
static unsigned char *image;
static void put32(void*p,uint32_t v){memcpy(p,&v,4);}
static uint32_t get32(void*p){uint32_t v;memcpy(&v,p,4);return v;}
__attribute__((used)) static void *entry,*source,*club_arg,*context_arg;
__attribute__((used)) static uint32_t route,extra,saved_sp,abi_ok,result;
__attribute__((naked)) static void execute(void){__asm__ volatile(
"pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n pushl _extra\n pushl _route\n pushl _club_arg\n pushl _source\n movl _context_arg,%ecx\n call *_entry\n movl %eax,_result\n movl $0,_abi_ok\n cmpl _saved_sp,%esp\n jne 1f\n cmpl $0x12345678,%ebp\n jne 1f\n cmpl $0x23456789,%ebx\n jne 1f\n cmpl $0x3456789a,%esi\n jne 1f\n cmpl $0x456789ab,%edi\n jne 1f\n movl $1,_abi_ok\n 1: movl _saved_sp,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}

#pragma pack(push,1)
typedef struct{uint32_t in[20];unsigned char message[222];uint32_t calls[2][3],count;}Row;
#pragma pack(pop)
static Row*current;static unsigned char nations[2][160];static uint32_t manager[4];
static uint32_t nation_token(void*p){if(!p)return 0;for(unsigned j=0;j<2;j++)if(p==nations[j])return j+1;die("nation identity");return 0;}
static int record(void*self,void*msg,uint32_t site,uint32_t kind,void*target){if(self!=manager||current->count>=2)die("capture contract");if(current->count&&memcmp(current->message,msg,222))die("messages differ");memcpy(current->message,msg,222);unsigned i=current->count++;current->calls[i][0]=site;current->calls[i][1]=kind;current->calls[i][2]=nation_token(target);return 1;}
static int __attribute__((thiscall)) broadcast(void*self,void*msg){return record(self,msg,0x419c05,1,NULL);}
static int __attribute__((thiscall)) targeted(void*self,void*msg,void*target){uint32_t site=(uint32_t)__builtin_return_address(0)-(uint32_t)image+0x400000-5;return record(self,msg,site,2,target);}
static int __attribute__((thiscall)) final_slot(void*self,int slot,int value){if(slot!=8)die("final slot");int result=((int(__attribute__((thiscall))*)(void*,int,int))(image+0x385790))(self,slot,value);memcpy(current->message,self,222);return result;}
static void hook(uint32_t site,void*fn){unsigned char*p=image+site-0x400000;*p=0xe9;put32(p+1,(uint32_t)fn-(uint32_t)(p+5));}
int main(int argc,char**argv){
 if(argc!=3||sizeof(Row)!=330)die("usage/layout");image=map_image(argv[1]);entry=image+0x19ad0;context_arg=manager;
 const uint32_t rel[][2]={
#include "parent_event_followup_relocations.inc"
 };for(unsigned j=0;j<sizeof(rel)/sizeof(*rel);j++){if(get32(image+rel[j][0]-0x400000)!=rel[j][1])die("relocation");put32(image+rel[j][0]-0x400000,(uint32_t)(image+rel[j][1]-0x400000));}
 put32(image+0x19beb,(uint32_t)final_slot-(uint32_t)(image+0x19bef));hook(0x786780,broadcast);hook(0x7863f0,targeted);put32(image+0x77431c,(uint32_t)manager);
 FILE*f=fopen(argv[2],"wb");if(!f)die("output");uint32_t header[]={0x31464550,12800,sizeof(Row)};fwrite(header,4,3,f);
 const int16_t words[]={-32768,-1,0,7499,7500,7501,10000,32767,-2,7502};
 for(unsigned k=0;k<12800;k++){
  Row row={0};current=&row;unsigned g=k/256,i=k%256,profile=g%5,guard=i%16;uint32_t*v=row.in;v[0]=k;v[1]=g;v[2]=guard!=0;v[3]=guard!=1;v[4]=guard!=2;v[5]=guard!=3;v[6]=k*7919;for(unsigned j=0;j<3;j++)v[7+j]=k*0x9e3779b9u+j*0x1020305u;v[10]=k*73;v[11]=k*131;v[12]=k*0x19731900u+i;v[13]=k*0x1234500u+i*313;v[14]=profile==0?0:profile==1?1:profile==2?2:i%3;v[15]=profile==4?0:profile==0?0:profile==1?1:profile==2?1:(i/3)%3;v[16]=(uint16_t)words[g/5];v[17]=k*0x1234567;v[18]=0xabcdef00^k;v[19]=i;
  unsigned char staff[110],club[581],argclub[581],aux[80],names[3][64],before[110];memset(staff,0x69,110);memset(club,0x69,581);memset(argclub,0x69,581);memset(aux,0x69,80);memset(names,0x69,sizeof(names));memset(nations,0x69,sizeof(nations));
  put32(staff,v[6]);for(unsigned j=0;j<3;j++){put32(staff+4+j*4,(uint32_t)names[j]);put32(names[j]+0x33,v[7+j]);}put32(staff+0x39,v[3]?(uint32_t)club:0);put32(staff+0x61,v[4]?(uint32_t)aux:0);put32(staff+0x1a,v[15]?(uint32_t)nations[v[15]-1]:0);put32(club,v[11]);put32(argclub,v[10]);put32(club+0x53,v[14]?(uint32_t)nations[v[14]-1]:0);for(unsigned j=0;j<2;j++)put32(nations[j],0x12340000u+k+j);memcpy(aux+0xd,v+16,2);memcpy(before,staff,110);unsigned char other_before[1754];void*buffers[]={club,argclub,aux,names,nations};unsigned lengths[]={581,581,80,192,320},offset=0;for(unsigned j=0;j<5;j++){memcpy(other_before+offset,buffers[j],lengths[j]);offset+=lengths[j];}
  put32(image+0x6e2c90,v[17]);put32(image+0x6e2c94,v[18]);image[0x6e2c88]=v[19];source=v[2]?(void*)staff:NULL;club_arg=v[5]?(void*)argclub:NULL;route=v[12];extra=v[13];
  unsigned short cw0,cw1,sw0,sw1;uint32_t seh0,seh1;__asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw0),"=m"(sw0),"=r"(seh0));execute();__asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw1),"=m"(sw1),"=r"(seh1));if(!abi_ok||cw0!=cw1||((sw0^sw1)&0x3800)||seh0!=seh1||memcmp(before,staff,110))die("ABI/x87/SEH/source");
  offset=0;for(unsigned j=0;j<5;j++){if(memcmp(other_before+offset,buffers[j],lengths[j]))die("input buffers changed");offset+=lengths[j];}
  if(fwrite(&row,sizeof(row),1,f)!=1)die("write");
 }
 if(fclose(f))die("close");VirtualFree(image,0,MEM_RELEASE);return 0;
}
