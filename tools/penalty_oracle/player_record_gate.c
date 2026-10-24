/* Original008C5450,004CCA30,0068D1B0 and continuous player method. */
#define main unused_penalty_main
#include "main.c"
#undef main
__attribute__((used)) static void *entry,*subject,*source_arg,*output_arg;
__attribute__((used)) static uint32_t mode,saved_sp,result,abi_ok;
static unsigned char*image;
__attribute__((naked)) static void execute(void){__asm__ volatile(
"pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_saved_sp\n movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n movl _subject,%ecx\n cmpl $0,_mode\n jne 1f\n pushl _output_arg\n pushl _source_arg\n jmp 2f\n 1: pushl $0x20\n 2: call *_entry\n movl %eax,_result\n movl $0,_abi_ok\n cmpl _saved_sp,%esp\n jne 3f\n cmpl $0x12345678,%ebp\n jne 3f\n cmpl $0x23456789,%ebx\n jne 3f\n cmpl $0x3456789a,%esi\n jne 3f\n cmpl $0x456789ab,%edi\n jne 3f\n movl $1,_abi_ok\n 3: movl _saved_sp,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
static uint32_t get32(const void*p){uint32_t v;memcpy(&v,p,4);return v;}
static void put32(void*p,uint32_t v){memcpy(p,&v,4);}
static void hook(uint32_t a,void*fn){unsigned char*p=image+a-0x400000;*p=0xe9;put32(p+1,(uint32_t)fn-(uint32_t)(p+5));}
static void __cdecl forbidden(void){die("outside record gate domain");}
static void *expected_root,*expected_header,*expected_ctx,*records_base;
static uint32_t lookup_calls,iterator_calls,matched,gate_calls,gate_result;
static void*__attribute__((thiscall)) iterator_observer(void*self){if(self!=expected_header)die("iterator argument");iterator_calls++;typedef void*(__attribute__((thiscall))*Fn)(void*);return ((Fn)(image+0x28d1b0))(self);}
static void*__attribute__((thiscall)) lookup_observer(void*self,uint32_t id){if(self!=expected_root||id!=get32(source_arg))die("lookup arguments");lookup_calls++;typedef void*(__attribute__((thiscall))*Fn)(void*,uint32_t);void*p=((Fn)(image+0xcca30))(self,id);if(p){uint32_t d=(uint32_t)p-(uint32_t)records_base;if(d%96||d>=768)die("matched pointer");matched=d/96+1;}else matched=0;return p;}
static uint32_t __attribute__((thiscall)) gate_observer(void*self,void*source,void*output){if(self!=expected_ctx||source!=source_arg||output)die("caller gate arguments");gate_calls++;typedef uint32_t(__attribute__((thiscall))*Fn)(void*,void*,void*);gate_result=((Fn)(image+0x4c5450))(self,source,output);return gate_result;}
#pragma pack(push,1)
typedef struct{uint32_t in[10],nodes[8][2],records[8][3],out[14];}Row;
#pragma pack(pop)
static uint32_t token(const void*p,const void*base,unsigned stride,unsigned count){if(!p)return 0;uint32_t d=(uint32_t)p-(uint32_t)base;if(d%stride||d>=stride*count)die("pointer token");return d/stride+1;}
int main(int argc,char**argv){
 if(argc!=3||sizeof(Row)!=256)die("usage/layout");image=map_image(argv[1]);
 const uint32_t relocs[][2]={
#include "player_record_gate_relocations.inc"
#include "player_veto_relocations.inc"
#include "notify_active_player_relocations.inc"
 {0x004cf5af,0x00ae2364},{0x004cf5c5,0x00ae2d0c},
 };for(unsigned j=0;j<sizeof(relocs)/sizeof(*relocs);j++){if(get32(image+relocs[j][0]-0x400000)!=relocs[j][1])die("relocation");put32(image+relocs[j][0]-0x400000,(uint32_t)(image+relocs[j][1]-0x400000));}
 hook(0x4d9460,forbidden);hook(0x90cfc0,forbidden);
 unsigned char root[64],context[0x880],list[16],nodes[8][14],records[8][96],flags[64],staff[880],players[640],clubs[4*581],aux[80],mapping[632];
 unsigned char rb[64],ctb[0x880],lb[16],nb[112],recb[768],fb[64],sb[880],pb[640],cb[4*581],ab[80],mb[632],baseline[16+64+640+632];
 FILE*out=fopen(argv[2],"wb");if(!out)die("output");uint32_t h[]={0x31524750,10240,256};fwrite(h,4,3,out);
 for(uint32_t k=0;k<10240;k++){
  Row row={0};uint32_t*v=row.in;v[0]=k;v[1]=k/1024;v[2]=k%8;v[3]=((k*73)&255)|0x40;v[4]=1;v[6]=k%9;v[7]=k%2;v[8]=v[1]==9;v[9]=0x20;
  unsigned chain[8],length=1+k%8,step=1+2*((k/8)%4),start=(k/32)%8;
  for(unsigned j=0;j<8;j++){chain[j]=(start+j*step)%8;row.nodes[j][0]=j+1;row.records[j][0]=v[2]+100+j;row.records[j][1]=j%4;row.records[j][2]=1;}
  for(unsigned j=0;j<length;j++)row.nodes[chain[j]][1]=j+1<length?chain[j+1]+1:0;v[5]=chain[0]+1;
  if(v[1]==0)v[3]&=~0x40;
  if(v[1]==1)v[4]=0;
  if(v[1]==2)v[5]=0;
  if(v[1]==3){length=8;for(unsigned j=0;j<8;j++)row.nodes[chain[j]][1]=j<7?chain[j+1]+1:0;unsigned pos=k%4;row.nodes[chain[pos]][0]=0;row.records[chain[pos+1]][0]=v[2];row.records[chain[pos+1]][2]=2;}
  if(v[1]==4){for(unsigned j=0;j<8;j++){row.records[j][0]=j%2?v[2]+100:v[2];row.records[j][2]=j%2?2:3;}}
  if(v[1]==5||v[1]==7||v[1]==8||v[1]==9){unsigned pos=k%3==0?0:k%3==1?length/2:length-1;unsigned idx=chain[pos];row.records[idx][0]=v[2];row.records[idx][2]=2;row.records[idx][1]=(k/2)%4;if(v[1]==8){v[3]=(k*73)&255;if(k%2)row.records[idx][2]=3;}}
  if(v[1]==6){unsigned pos=(k/8)%length;for(unsigned j=0;j<8;j++){row.records[j][0]=v[2];row.records[j][2]=3;}row.records[chain[pos]][2]=2;if(pos+1<length){row.records[chain[pos+1]][2]=2;row.records[chain[pos+1]][1]=(row.records[chain[pos]][1]+1)%4;}}
  if(v[8])v[7]=0;
  uint32_t baseline_state[9]={0};
  for(unsigned pass=0;pass<2;pass++){
   memset(root,0x69,64);memset(context,0x69,sizeof(context));memset(list,0x69,16);memset(nodes,0x69,112);memset(records,0x69,768);memset(flags,0x69,64);memset(staff,0x69,880);memset(players,0,640);memset(clubs,0,4*581);memset(aux,0x69,80);memset(mapping,0x69,632);
   for(unsigned j=0;j<8;j++){put32(nodes[j],row.nodes[j][0]?(uint32_t)records[row.nodes[j][0]-1]:0);put32(nodes[j]+6,row.nodes[j][1]?(uint32_t)nodes[row.nodes[j][1]-1]:0);put32(records[j],row.records[j][0]);put32(records[j]+4,row.records[j][1]);records[j][0x50]=row.records[j][2];put32(staff+j*110,j);put32(players+j*80,j);put32(mapping+j*79,j);}
   for(unsigned j=0;j<4;j++)put32(clubs+j*581,j);
   unsigned char*s=staff+v[2]*110,*p=players+v[2]*80,*m=mapping+v[2]*79;source_arg=s;
   put32(s+0x61,(uint32_t)aux);put32(s+0x39,(uint32_t)clubs);put32(p+4,0);put32(p+0x45,0x20);p[0x4e]=8;
   put32(m+0x27,0x12340000+k);put32(m+0x37,k%2?0x20:0x999);put32(m+0x3b,0x56780000+k);put32(m+0x4b,k%3?0x20:0x888);
   flags[v[2]*8]=v[3];put32(context+0x86e,(uint32_t)flags);put32(list+2,v[5]?(uint32_t)nodes[v[5]-1]:0);put32(list+0xa,v[6]?(uint32_t)nodes[v[6]-1]:0);put32(root+0x34,v[4]?(uint32_t)list:0);put32(root,(uint32_t)players);
   expected_root=root;expected_header=list;expected_ctx=context;records_base=records;
   put32(image+0x6e1050,(uint32_t)root);put32(image+0x6e2364,8);put32(image+0x6e23bc,(uint32_t)staff);put32(image+0x6e23b4,(uint32_t)clubs);put32(image+0x6e2d0c,(uint32_t)mapping);put32(image+0x9e1f54,(uint32_t)context);put32(image+0x6e1080,0);
   uint32_t output_word=0x12345678;output_arg=v[7]?&output_word:NULL;subject=v[8]?(void*)p:(void*)context;mode=v[8];entry=image+(mode?0x4674e0:0x4c5450);
   memcpy(rb,root,64);memcpy(ctb,context,sizeof(context));memcpy(lb,list,16);memcpy(nb,nodes,112);memcpy(recb,records,768);memcpy(fb,flags,64);memcpy(sb,staff,880);memcpy(pb,players,640);memcpy(cb,clubs,4*581);memcpy(ab,aux,80);memcpy(mb,mapping,632);
   const uint32_t sites[]={0x8c546d,0x4cca44,0x4cca5e,0x867300},targets[]={0x4cca30,0x68d1b0,0x68d1b0,0x8c5450};void*obs[]={lookup_observer,iterator_observer,iterator_observer,gate_observer};
   for(unsigned j=0;j<4;j++){if(image[sites[j]-0x400000]!=0xe8)die("call fingerprint");put32(image+sites[j]-0x400000+1,(uint32_t)(pass?obs[j]:(void*)(image+targets[j]-0x400000))-(uint32_t)(image+sites[j]-0x400000+5));}
   lookup_calls=iterator_calls=matched=gate_calls=gate_result=0;
   unsigned short cw0,cw1,sw0,sw1;uint32_t seh0,seh1;__asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw0),"=m"(sw0),"=r"(seh0));execute();__asm__ volatile("fnstcw %0;fnstsw %1;movl %%fs:0,%2":"=m"(cw1),"=m"(sw1),"=r"(seh1));
   if(!abi_ok||cw0!=cw1||((sw0^sw1)&0x3800)||seh0!=seh1||memcmp(root,rb,64)||memcmp(context,ctb,sizeof(context))||memcmp(nodes,nb,112)||memcmp(records,recb,768)||memcmp(staff,sb,880)||memcmp(clubs,cb,4*581)||memcmp(aux,ab,80))die("ABI/immutable buffers");
   memcpy(lb+0xa,list+0xa,4);fb[v[2]*8]=flags[v[2]*8];if(memcmp(list,lb,16)||memcmp(flags,fb,64))die("cursor/flag guard");
   if(mode){put32(pb+v[2]*80+0x45,0);if(k%2){put32(mb+v[2]*79+0x27,0xffffffff);put32(mb+v[2]*79+0x37,0xffffffff);}else if(k%3){put32(mb+v[2]*79+0x3b,0xffffffff);put32(mb+v[2]*79+0x4b,0xffffffff);}}
   if(memcmp(players,pb,640)||memcmp(mapping,mb,632)||get32(image+0x6e1080)!=(mode?(uint32_t)p:0))die("caller state guard");
   uint32_t output_token=output_word==0x12345678?output_word:token((void*)output_word,clubs,581,4);
   uint32_t state[]={token((void*)get32(list+0xa),nodes,14,8),flags[v[2]*8],output_token,get32(p+0x45),get32(image+0x6e1080)?1:0,get32(m+0x27),get32(m+0x37),get32(m+0x3b),get32(m+0x4b)};
   if(!pass){memcpy(baseline_state,state,sizeof(state));memcpy(baseline,list,16);memcpy(baseline+16,flags,64);memcpy(baseline+80,players,640);memcpy(baseline+720,mapping,632);row.out[0]=result;}else{
    if(memcmp(baseline_state,state,sizeof(state))||memcmp(baseline,list,16)||memcmp(baseline+16,flags,64)||memcmp(baseline+80,players,640)||memcmp(baseline+720,mapping,632)||(!mode&&row.out[0]!=result))die("observer altered original");
    row.out[0]=mode?gate_result:result;row.out[1]=state[0];row.out[2]=state[1];row.out[3]=state[2];row.out[4]=matched;row.out[5]=lookup_calls;row.out[6]=iterator_calls;row.out[7]=gate_calls;memcpy(row.out+8,state+3,6*4);
   }
  }
  if(fwrite(&row,sizeof(row),1,out)!=1)die("write");
 }
 if(fclose(out))die("close");VirtualFree(image,0,MEM_RELEASE);return 0;
}
