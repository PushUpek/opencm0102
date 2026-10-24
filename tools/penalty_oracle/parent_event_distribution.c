/* Real786780/7863F0 selection, then either controlled785D40 returns or
 * real3013 existing-ring writes with actual classification and5FD210. */
#define main unused_penalty_main
#include "main.c"
#undef main
static unsigned char*image;
static void put32(void*p,uint32_t v){memcpy(p,&v,4);}
static uint32_t get32(const void*p){uint32_t v;memcpy(&v,p,4);return v;}
__attribute__((used)) static void *entry,*message_arg,*target_arg,*context_arg;
__attribute__((used)) static uint32_t broadcast_mode,saved_sp,abi_ok,result;
__attribute__((naked)) static void execute(void){__asm__ volatile(
"pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n cmpl $0,_broadcast_mode\n jne 3f\n pushl _target_arg\n 3: pushl _message_arg\n movl _context_arg,%ecx\n call *_entry\n movl %eax,_result\n movl $0,_abi_ok\n cmpl _saved_sp,%esp\n jne 1f\n cmpl $0x12345678,%ebp\n jne 1f\n cmpl $0x23456789,%ebx\n jne 1f\n cmpl $0x3456789a,%esi\n jne 1f\n cmpl $0x456789ab,%edi\n jne 1f\n movl $1,_abi_ok\n 1: movl _saved_sp,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}

#pragma pack(push,1)
typedef struct{uint32_t in[8];unsigned char active[16],primary[16],secondary[16],before[223],after[223];uint32_t staff[16],out[5],partitions[16][3];unsigned char slots[16][223];}Row;
#pragma pack(pop)
static Row*current;static unsigned char people[32*110],clubs[16][2][581],nations[2][160],human[16*0xa6ef],ring[1600*223],ring_before[1600*223],baseline_ring[1600*223],baseline_message[223];static uint32_t queue_state[5],partitions[16][3],baseline_partitions[16][3],baseline_counter;static unsigned char people_before[32*110],clubs_before[16][2][581],nations_before[2][160];static uint32_t count,diagnostics,post_calls;static int queue_mode;
static int __cdecl diagnostic(void){diagnostics++;return 0;}
static void forbidden(void){die("formatter/allocation outside existing-ring domain");}
static void hook(uint32_t a,void*fn){unsigned char*p=image+a-0x400000;*p=0xe9;put32(p+1,(uint32_t)fn-(uint32_t)(p+5));}
static void patch(uint32_t a,void*fn){if(image[a-0x400000]!=0xe8)die("call fingerprint");put32(image+a-0x400000+1,(uint32_t)fn-(uint32_t)(image+a-0x400000+5));}
static int __attribute__((thiscall)) enqueue(void*self,void*msg,void*person,int zero){if(self!=queue_state||msg!=message_arg||zero||count>=16)die("enqueue args");uint32_t index=((uint32_t)person-(uint32_t)people)/110;if(index<16||index>=32||person!=people+index*110)die("staff pointer");current->staff[count++]=index-16;
 if(!queue_mode)return !current->in[4]||count!=current->in[4];
 return ((int(__attribute__((thiscall))*)(void*,void*,void*,int))(image+0x385d40))(self,msg,person,zero);}
static int __attribute__((thiscall)) post_observer(void*self,void*person){post_calls++;int r=((int(__attribute__((thiscall))*)(void*,void*))(image+0x1fd210))(self,person);if(r)die("post policy not suppressed by actual human flag");return r;}
int main(int argc,char**argv){
 if(argc!=4||sizeof(Row)!=4370)die("usage/layout");queue_mode=!strcmp(argv[3],"queue");if(!queue_mode&&strcmp(argv[3],"route"))die("mode");image=map_image(argv[1]);context_arg=queue_state;
 const uint32_t rel[][2]={
#include "parent_event_distribution_relocations.inc"
 };for(unsigned j=0;j<sizeof(rel)/sizeof(*rel);j++){if(get32(image+rel[j][0]-0x400000)!=rel[j][1])die("relocation");put32(image+rel[j][0]-0x400000,(uint32_t)(image+rel[j][1]-0x400000));}
 const uint32_t diag[]={0x944cff,0x90d130,0x944c9f,0x5e8290};for(unsigned j=0;j<4;j++)hook(diag[j],diagnostic);hook(0x784100,forbidden);hook(0x945667,forbidden);patch(0x786500,enqueue);patch(0x786831,enqueue);
 put32(image+0x6e2364,32);put32(image+0x6e23bc,(uint32_t)people);put32(image+0x9d6bec,0);uint32_t hm[]={(uint32_t)human,16};memset(human,0,sizeof(human));put32(image+0x763c98,(uint32_t)hm);
 FILE*f=fopen(argv[2],"wb");if(!f)die("output");uint32_t header[]={queue_mode?0x31514550:0x31504550,12800,sizeof(Row)};fwrite(header,4,3,f);
 for(unsigned k=0;k<12800;k++){
  Row row={0};current=&row;unsigned g=k/256,i=k%256,pattern=g%25;uint32_t*v=row.in;v[0]=k;v[1]=g;v[2]=g/25;v[3]=i%3;v[4]=queue_mode?0:i%17;v[5]=i%8==0?0xffffffffu:k*19731973u;v[6]=i%3;v[7]=i%2;
  for(unsigned j=0;j<16;j++){row.active[j]=pattern==0?0:pattern==1?1:pattern>=2&&pattern<=17?(j==pattern-2):pattern==18?2:pattern==19?255:pattern==20?(j%2==0):pattern==21?(j%2):pattern==22?(unsigned char[]){0,1,2,255}[(i+j)%4]:pattern==23?1:(unsigned char)(i+j);row.primary[j]=(i+j)%4;row.secondary[j]=(i/4+j*3)%4;}
  for(unsigned j=0;j<223;j++)row.before[j]=(unsigned char)(i*17+j*3);put32(row.before,3013);put32(row.before+214,i%4?v[5]+1:0);
  for(unsigned pass=0;pass<2;pass++){
   memset(people,0x69,sizeof(people));memset(clubs,0x69,sizeof(clubs));memset(nations,0x69,sizeof(nations));memset(ring,0xa5,sizeof(ring));
   for(unsigned j=0;j<16;j++){unsigned char*p=people+(16+j)*110;put32(p,16+j);p[0x5f]=row.active[j];put32(p+0x39,row.primary[j]?(uint32_t)clubs[j][0]:0);put32(p+0x24,row.secondary[j]?(uint32_t)clubs[j][1]:0);for(unsigned q=0;q<2;q++){unsigned t=q?row.secondary[j]:row.primary[j];put32(clubs[j][q]+0x53,t==1||t==2?(uint32_t)nations[t-1]:0);}
    unsigned pos=(i*13+j*7)%100,prev=pos?pos-1:99;partitions[j][0]=j*100;partitions[j][1]=j*100+pos;partitions[j][2]=k*3+j;uint32_t previous=v[6]==0?v[5]+1:v[6]==1?get32(row.before+214):v[5]^0x1234;put32(ring+(j*100+prev)*223+214,previous);put32(ring+(j*100+pos)*223+218,v[7]);}
   memcpy(people_before,people,sizeof(people));memcpy(clubs_before,clubs,sizeof(clubs));memcpy(nations_before,nations,sizeof(nations));
   memcpy(ring_before,ring,sizeof(ring));queue_state[0]=(uint32_t)ring;queue_state[1]=1600;queue_state[2]=(uint32_t)partitions;queue_state[3]=0;queue_state[4]=v[5];unsigned char message[223];memcpy(message,row.before,223);message_arg=message;target_arg=v[3]?(void*)nations[v[3]-1]:NULL;broadcast_mode=v[2];entry=image+(broadcast_mode?0x386780:0x3863f0);count=diagnostics=post_calls=0;memset(row.staff,0,sizeof(row.staff));patch(0x785fab,pass?(void*)post_observer:(void*)(image+0x1fd210));
   unsigned short cw0,cw1,sw0,sw1;uint32_t seh0,seh1;__asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw0),"=m"(sw0),"=r"(seh0));execute();__asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw1),"=m"(sw1),"=r"(seh1));if(!abi_ok||cw0!=cw1||((sw0^sw1)&0x3800)||seh0!=seh1)die("ABI/x87/SEH");
   if(memcmp(people_before,people,sizeof(people))||memcmp(clubs_before,clubs,sizeof(clubs))||memcmp(nations_before,nations,sizeof(nations)))die("recipient input buffers changed");
   for(unsigned j=0;j<16;j++){unsigned pos=(i*13+j*7)%100;memcpy(ring_before+(j*100+pos)*223,ring+(j*100+pos)*223,223);}if(memcmp(ring_before,ring,sizeof(ring)))die("other ring writes");
   if(!pass){memcpy(baseline_ring,ring,sizeof(ring));memcpy(baseline_partitions,partitions,sizeof(partitions));memcpy(baseline_message,message,223);baseline_counter=queue_state[4];}else{if(memcmp(baseline_ring,ring,sizeof(ring))||memcmp(baseline_partitions,partitions,sizeof(partitions))||memcmp(baseline_message,message,223)||baseline_counter!=queue_state[4])die("post observer changed state");memcpy(row.after,message,223);row.out[0]=count;row.out[1]=result;row.out[2]=queue_state[4];row.out[3]=diagnostics;row.out[4]=post_calls;memcpy(row.partitions,partitions,sizeof(partitions));for(unsigned j=0;j<16;j++){unsigned pos=(i*13+j*7)%100;memcpy(row.slots[j],ring+(j*100+pos)*223,223);}}
  }
  if(fwrite(&row,sizeof(row),1,f)!=1)die("write");
 }
 if(fclose(f))die("close");VirtualFree(image,0,MEM_RELEASE);return 0;
}
