#define QUEUE_HEAP_LATE_LIBRARY
#include "queue_heap_late.c"
#pragma pack(push,1)
typedef struct {uint32_t in[8];unsigned char before[223],after[223];uint32_t out[10],parts[16][3],hashes[16],staff[16];}AliasRow;
#pragma pack(pop)
int main(int argc,char**argv){if(argc!=3||sizeof(AliasRow)!=838)die("usage/layout");image=map_image(argv[1]);setup_crt();const uint32_t rel[][2]={
#include "parent_event_distribution_relocations.inc"
 };for(unsigned j=0;j<sizeof(rel)/sizeof(*rel);j++){if(get32(va(rel[j][0]))!=rel[j][1])die("reloc");put32(va(rel[j][0]),(uint32_t)va(rel[j][1]));}
 const uint32_t diag[]={0x944cff,0x90d130,0x944c9f,0x5e8290};for(unsigned j=0;j<4;j++)hook(diag[j],diagnostic);hook(0x784100,forbidden);patch(0x786500,enqueue);patch(0x786831,enqueue);patch(0x785fab,post);put32(va(0x967154),(uint32_t)late_alloc);put32(va(0x967160),(uint32_t)late_realloc);put32(va(0xae2364),32);put32(va(0xae23bc),(uint32_t)people);put32(va(0xdd6bec),0);uint32_t hm[]={(uint32_t)human,16};put32(va(0xb63c98),(uint32_t)hm);memset(human,0,sizeof(human));FILE*f=fopen(argv[2],"wb");if(!f)die("out");uint32_t hdr[]={0x32524151,256,sizeof(AliasRow)};fwrite(hdr,4,3,f);
for(unsigned k=0;k<256;k++){
 AliasRow row={0};LateRow temp={0};current=&temp;unsigned mode=k%3,part=k/4%16;uint32_t counter=k%8==0?0xffffffff:k*19731973;uint32_t head=(k*13+part*7)%100;uint32_t offset=(unsigned[]){head,head?head-1:99,(head+1)%100,99}[k%4],slot=part*100+offset;
 uint32_t inputs[]={k,counter,slot,mode,part,0,0,0};memcpy(row.in,inputs,sizeof(inputs));
 heap=HeapCreate(0,0,0);if(!heap)die("heap");put32(va(0xde4400),(uint32_t)heap);put32(va(0xde3008),0);put32(va(0xde300c),0);allocated_total=1600;owner=HeapAlloc(heap,0,2000*223);if(!owner)die("owner");for(unsigned j=0;j<1600*223;j++)owner[j]=(unsigned char)(k+j*37+(j>>8));
 unsigned char countries[8][160];memset(countries,0x69,sizeof(countries));memset(people,0x69,sizeof(people));memset(clubs,0x69,sizeof(clubs));
 for(unsigned j=0;j<16;j++){unsigned char*p=people+(16+j)*110;put32(p,16+j);p[0x5f]=j==part?1:0;put32(p+0x39,(uint32_t)clubs[j]);put32(p+0x24,0);put32(clubs[j]+0x53,(uint32_t)countries[j/2]);unsigned pos=(k*13+j*7)%100;parts[j][0]=j*100;parts[j][1]=j*100+pos;parts[j][2]=k+j;put32(owner+(j*100+(pos?pos-1:99))*223+214,(uint32_t[]){counter+1,counter,counter^0x1234,0}[k/8%4]);put32(owner+(j*100+pos)*223+218,k%2);}
 unsigned char*msg=owner+slot*223;put32(msg,3013);put32(msg+214,k%8<4?0:counter+1);memcpy(row.before,msg,223);
 parts[part][0]=parts[part][1]=0xffffffff;parts[part][2]=0;unsigned char*old_owner=owner;state[0]=(uint32_t)owner;state[1]=1600;state[2]=(uint32_t)parts;state[3]=0;state[4]=counter;selected_count=diagnostics=post_count=alloc_count=0;fail_at=0;put32(va(0xb67a34),0x12345678);
 q_context_arg=state;q_message_arg=msg;q_target_arg=mode==2?NULL:countries[part/2];q_broadcast_mode=mode==1;q_direct_mode=1;q_direct_staff_arg=people+(16+part)*110;q_entry=va(0x785d40);
 unsigned short cw0,cw1,sw0,sw1;uint32_t seh0=seh();__asm__ volatile("fnstcw %0;fnstsw %1":"=m"(cw0),"=m"(sw0));q_execute();__asm__ volatile("fnstcw %0;fnstsw %1":"=m"(cw1),"=m"(sw1));if(!q_abi_ok||cw0!=cw1||((sw0^sw1)&0x3800)||seh()!=seh0||alloc_count!=1||owner!=old_owner||!HeapValidate(heap,0,owner))die("alias ABI/heap");
 memcpy(row.after,msg,223);uint32_t values[]={selected_count,q_result,state[4],diagnostics,post_count,state[1],allocated_total,state[0]==0,get32(va(0xb67a34)),alloc_count};memcpy(row.out,values,sizeof(values));memcpy(row.parts,parts,sizeof(parts));memcpy(row.staff,temp.staff,sizeof(row.staff));for(unsigned j=0;j<16;j++)row.hashes[j]=hash(owner+parts[j][0]*223,22300);
 if(fwrite(&row,sizeof(row),1,f)!=1||!HeapDestroy(heap))die("write/destroy");
}if(fclose(f))die("close");return 0;}
