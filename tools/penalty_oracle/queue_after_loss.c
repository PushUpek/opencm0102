/* Two native targeted distributions: after failure, new party realloc(NULL)
 * can recover, while an existing party reads NULL+214. Private process only. */
#define QUEUE_HEAP_LATE_LIBRARY
#include "queue_heap_late.c"
#pragma pack(push,1)
typedef struct{uint32_t in[6];LateRow steps[2];uint32_t fault[3],leaked_slots,leaked_hash,busy;}LossRow;
#pragma pack(pop)
static uint32_t fault_site,fault_address,fault_code,catch_fault;
__attribute__((naked))static void escape_fault(void){__asm__ volatile("movl _q_saved_sp,%esp\n popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
static LONG WINAPI exception_handler(EXCEPTION_POINTERS*e){if(!catch_fault||e->ExceptionRecord->ExceptionCode!=EXCEPTION_ACCESS_VIOLATION||e->ContextRecord->Eip!=(DWORD)va(0x785f43))return EXCEPTION_CONTINUE_SEARCH;fault_site=0x785f43;fault_address=e->ExceptionRecord->ExceptionInformation[1];fault_code=e->ExceptionRecord->ExceptionCode;e->ContextRecord->Eip=(DWORD)escape_fault;return EXCEPTION_CONTINUE_EXECUTION;}
int main(int argc,char**argv){
 if(argc!=3||sizeof(LossRow)!=9404)die("usage/layout");image=map_image(argv[1]);setup_crt();const uint32_t rel[][2]={
#include "parent_event_distribution_relocations.inc"
 };for(unsigned j=0;j<sizeof(rel)/sizeof(*rel);j++){if(get32(va(rel[j][0]))!=rel[j][1])die("reloc");put32(va(rel[j][0]),(uint32_t)va(rel[j][1]));}
 const uint32_t diag[]={0x944cff,0x90d130,0x944c9f,0x5e8290};for(unsigned j=0;j<4;j++)hook(diag[j],diagnostic);hook(0x784100,forbidden);patch(0x786500,enqueue);patch(0x786831,enqueue);patch(0x785fab,post);put32(va(0x967154),(uint32_t)late_alloc);put32(va(0x967160),(uint32_t)late_realloc);put32(va(0xae2364),32);put32(va(0xae23bc),(uint32_t)people);put32(va(0xdd6bec),0);uint32_t hm[]={(uint32_t)human,16};put32(va(0xb63c98),(uint32_t)hm);memset(human,0,sizeof(human));void*handler_token=AddVectoredExceptionHandler(1,exception_handler);if(!handler_token)die("VEH");
 FILE*f=fopen(argv[2],"wb");if(!f)die("out");uint32_t header[]={0x31414c51,640,sizeof(LossRow)};fwrite(header,4,3,f);
 for(uint32_t k=0;k<640;k++){
  LossRow q={0};uint32_t mode=k/320,initial=(uint32_t[]){100,200,800,1600,0}[k/64%5],ordinal=k/8%8+1,profile=k%8;if(mode&&initial==0)initial=100;q.in[0]=k;q.in[1]=mode;q.in[2]=initial;q.in[3]=ordinal;q.in[4]=profile==0?0xffffffff:profile==1?0:k*19731973;q.in[5]=profile;
  heap=HeapCreate(0,0,0);if(!heap)die("heap");put32(va(0xde4400),(uint32_t)heap);put32(va(0xde3008),0);put32(va(0xde300c),0);owner=initial?HeapAlloc(heap,0,initial*223):NULL;allocated_total=initial;if(initial&&!owner)die("old");if(initial)memset(owner,0xa5,initial*223);
  memset(people,0x69,sizeof(people));memset(clubs,0x69,sizeof(clubs));unsigned char countries[2][160];memset(countries,0x69,sizeof(countries));
  for(unsigned j=0;j<16;j++){unsigned char*p=people+(16+j)*110;put32(p,16+j);p[0x5f]=1;put32(p+0x39,(uint32_t)clubs[j]);put32(p+0x24,0);put32(clubs[j]+0x53,(uint32_t)countries[j<8?0:1]);parts[j][0]=parts[j][1]=0xffffffff;parts[j][2]=0;}if(mode){parts[8][0]=0;parts[8][1]=1;put32(owner+214,0);}
  state[0]=(uint32_t)owner;state[1]=initial;state[2]=(uint32_t)parts;state[3]=0;state[4]=q.in[4];unsigned char msg[223];for(unsigned j=0;j<223;j++)msg[j]=(unsigned char)(k+j*3);put32(msg,3013);put32(msg+214,profile<4?0:q.in[4]+1);unsigned char*leaked=NULL;uint32_t leaked_capacity=0;fault_site=fault_address=fault_code=0;
  for(unsigned step=0;step<2;step++){
   LateRow*b=&q.steps[step];current=b;memcpy(b->before,msg,223);selected_count=diagnostics=post_count=alloc_count=0;fail_at=step?0:ordinal;put32(va(0xb67a34),0x12345678);q_context_arg=state;q_message_arg=msg;q_target_arg=countries[step];q_entry=va(0x7863f0);q_direct_mode=q_broadcast_mode=0;catch_fault=step&&mode;
   uint32_t seh0=seh();unsigned short cw0,cw1,sw0,sw1;__asm__ volatile("fnstcw %0;fnstsw %1":"=m"(cw0),"=m"(sw0));q_execute();__asm__ volatile("fnstcw %0;fnstsw %1":"=m"(cw1),"=m"(sw1));if((!fault_site&&!q_abi_ok)||cw0!=cw1||((sw0^sw1)&0x3800)||seh()!=seh0)die("ABI/SEH");catch_fault=0;
   memcpy(b->after,msg,223);b->out[0]=selected_count;b->out[1]=fault_site?0:q_result;b->out[2]=state[4];b->out[3]=diagnostics;b->out[4]=post_count;b->out[5]=state[1];b->out[6]=allocated_total;b->out[7]=state[0]==0;b->out[8]=get32(va(0xb67a34));b->out[9]=alloc_count;memcpy(b->parts,parts,sizeof(parts));
   for(unsigned j=0;j<16;j++)if(parts[j][0]!=0xffffffff&&parts[j][0]+100<=allocated_total&&owner){unsigned pos=mode&&j==8?1:0;memcpy(b->slots[j],owner+(parts[j][0]+pos)*223,223);b->hashes[j]=hash(owner+parts[j][0]*223,22300);}
   if(step==0){leaked=owner;leaked_capacity=allocated_total;q.leaked_slots=leaked_capacity;q.leaked_hash=hash(leaked,leaked_capacity*223);owner=NULL;allocated_total=0;}
  }
  if(mode){if(fault_site!=0x785f43||fault_address!=214)die("expected NULL read");}else if(fault_site||state[0]==0)die("expected recovery");q.fault[0]=fault_code;q.fault[1]=fault_site;q.fault[2]=fault_address;
  if(!HeapValidate(heap,0,NULL)||(leaked&&!HeapValidate(heap,0,leaked))||hash(leaked,leaked_capacity*223)!=q.leaked_hash)die("leaked owner changed");PROCESS_HEAP_ENTRY e;memset(&e,0,sizeof(e));while(HeapWalk(heap,&e))if(e.wFlags&PROCESS_HEAP_ENTRY_BUSY){q.busy++;if(e.lpData!=owner&&e.lpData!=leaked)die("extra owner");}if(GetLastError()!=ERROR_NO_MORE_ITEMS||q.busy!=(uint32_t)((owner!=NULL)+(leaked!=NULL)))die("busy owners");if(fwrite(&q,sizeof(q),1,f)!=1)die("write");if(!HeapDestroy(heap))die("destroy");
 }
 RemoveVectoredExceptionHandler(handler_token);if(fclose(f))die("close");VirtualFree(image,0,MEM_RELEASE);return 0;
}
