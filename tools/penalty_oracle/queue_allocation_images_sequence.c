static unsigned char queue_fresh_fill;static unsigned allocation_step;
#define QUEUE_ALLOCATION_FILL queue_fresh_fill
#define QUEUE_INITIAL_BYTE(offset) ((unsigned char)(queue_fresh_fill+allocation_step*17u+alloc_count*23u+(offset)*37u+((offset)>>8)))
/* Twenty-four distributions: two allocation-loss waves, fresh recovery,
 * and reuse of old and newly abandoned partitions. No arbitrary pointer aliases. */
#define QUEUE_HEAP_LATE_LIBRARY
#include "queue_heap_late.c"
#pragma pack(push,1)
typedef struct {unsigned char message[223];uint32_t out[10],parts[16][3],hashes[16],allocs[16][4];} SequenceStep;
typedef struct {uint32_t k,counter,pattern,initial;SequenceStep steps[24];} SequenceRow;
#pragma pack(pop)
int main(int argc,char**argv){if(argc!=3||sizeof(SequenceRow)!=18616)die("usage/layout");image=map_image(argv[1]);setup_crt();const uint32_t rel[][2]={
#include "parent_event_distribution_relocations.inc"
 };for(unsigned j=0;j<sizeof(rel)/sizeof(*rel);j++){if(get32(va(rel[j][0]))!=rel[j][1])die("reloc");put32(va(rel[j][0]),(uint32_t)va(rel[j][1]));}
 const uint32_t diag[]={0x944cff,0x90d130,0x944c9f,0x5e8290};for(unsigned j=0;j<4;j++)hook(diag[j],diagnostic);hook(0x784100,forbidden);patch(0x786500,enqueue);patch(0x786831,enqueue);patch(0x785fab,post);put32(va(0x967154),(uint32_t)late_alloc);put32(va(0x967160),(uint32_t)late_realloc);put32(va(0xae2364),32);put32(va(0xae23bc),(uint32_t)people);put32(va(0xdd6bec),0);uint32_t hm[]={(uint32_t)human,16};put32(va(0xb63c98),(uint32_t)hm);memset(human,0,sizeof(human));FILE*f=fopen(argv[2],"wb");if(!f)die("out");uint32_t header[]={0x3753514e,128,sizeof(SequenceRow)};fwrite(header,4,3,f);
 for(uint32_t k=0;k<128;k++){
 SequenceRow row={0};row.k=k;row.counter=k%8==0?0xffffffff:k%8==1?0:k*19731973;queue_fresh_fill=(unsigned char[]){0,1,0x5a,0xa5,0xff,0x7f,0x80,0x33}[k/16];row.pattern=k/8|((unsigned)queue_fresh_fill<<8);row.initial=k%2?100:0;allocation_step=0;alloc_count=0;
 heap=HeapCreate(0,0,0);if(!heap)die("heap");put32(va(0xde4400),(uint32_t)heap);put32(va(0xde3008),0);put32(va(0xde300c),0);owner=row.initial?HeapAlloc(heap,0,row.initial*223):NULL;allocated_total=row.initial;if(row.initial&&!owner)die("old");if(owner)for(uint32_t j=0;j<row.initial*223;j++)owner[j]=QUEUE_INITIAL_BYTE(j);
 unsigned char countries[8][160];memset(countries,0x69,sizeof(countries));memset(people,0x69,sizeof(people));memset(clubs,0x69,sizeof(clubs));
 for(unsigned j=0;j<16;j++){unsigned char*p=people+(16+j)*110;put32(p,16+j);p[0x5f]=1;put32(p+0x39,(uint32_t)clubs[j]);put32(p+0x24,0);put32(clubs[j]+0x53,(uint32_t)countries[j/2]);parts[j][0]=parts[j][1]=0xffffffff;parts[j][2]=0;}
 state[0]=(uint32_t)owner;state[1]=row.initial;state[2]=(uint32_t)parts;state[3]=0;state[4]=row.counter;
 unsigned char msg[223];for(unsigned j=0;j<223;j++)msg[j]=(unsigned char)(k+j*3);put32(msg,3013);put32(msg+214,k%8<4?0:row.counter+1);
 unsigned char*leaks[8]={0};uint32_t leak_sizes[8]={0},leak_hashes[8]={0},nleaks=0;
 for(unsigned step=0;step<24;step++){
 allocation_step=step;LateRow temp={0};current=&temp;selected_count=diagnostics=post_count=alloc_count=0;
 fail_at=((row.pattern&255)%3)!=0&&(step==6||step==14)?((row.pattern&255)%3):0;put32(va(0xb67a34),0x12345678);
 q_context_arg=state;q_message_arg=msg;q_target_arg=countries[(unsigned[]){0,1,0,2,1,3,4,5,0,1,5,0,2,5,6,7,0,6,7,1,2,3,5,0}[step]];q_entry=va(0x7863f0);q_direct_mode=q_broadcast_mode=0;q_execute();if(!q_abi_ok)die("ABI");
 SequenceStep*out=&row.steps[step];memcpy(out->message,msg,223);uint32_t values[]={selected_count,q_result,state[4],diagnostics,post_count,state[1],allocated_total,state[0]==0,get32(va(0xb67a34)),alloc_count};memcpy(out->out,values,sizeof(values));memcpy(out->parts,parts,sizeof(parts));memcpy(out->allocs,temp.journal,sizeof(out->allocs));
 for(unsigned j=0;j<16;j++)if(parts[j][0]!=0xffffffff&&parts[j][0]+100<=allocated_total&&owner)out->hashes[j]=hash(owner+parts[j][0]*223,22300);
 if(!state[0]){if(owner){leaks[nleaks]=owner;leak_sizes[nleaks]=allocated_total;leak_hashes[nleaks++]=hash(owner,allocated_total*223);}owner=NULL;allocated_total=0;}
 for(unsigned j=0;j<nleaks;j++)if(!HeapValidate(heap,0,leaks[j])||hash(leaks[j],leak_sizes[j]*223)!=leak_hashes[j])die("leaked owner changed");
 }
 PROCESS_HEAP_ENTRY e;memset(&e,0,sizeof(e));unsigned busy=0;while(HeapWalk(heap,&e))if(e.wFlags&PROCESS_HEAP_ENTRY_BUSY)busy++;if(GetLastError()!=ERROR_NO_MORE_ITEMS||busy!=nleaks+(owner!=NULL))die("ownership");if(fwrite(&row,sizeof(row),1,f)!=1)die("write");if(!HeapDestroy(heap))die("destroy");
 }if(fclose(f))die("close");return 0;}
