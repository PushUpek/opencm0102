#define main unused_penalty_main
#include "main.c"
#undef main
static unsigned char *image;
static void *va(uint32_t a){return image+a-0x400000;}
static uint32_t get32(const void *p){uint32_t v;memcpy(&v,p,4);return v;}
static void put32(void *p,uint32_t v){memcpy(p,&v,4);}
static void put16(void *p,uint16_t v){memcpy(p,&v,2);}
#include "event_registration.inc"
#pragma pack(push,1)
typedef struct {uint32_t id,code_in,severity_in,code_out,severity_out,record_id,steps,new_count,heap_count,free_count;RegSnap before,after;RegAlloc allocs[3];uint32_t heap_sizes[3],frees[19];} RegRow;
#pragma pack(pop)
__attribute__((used)) static void *reg_manager,*reg_record,*reg_code,*reg_severity,*reg_entry;
__attribute__((used)) static uint32_t reg_sp,reg_abi;
__attribute__((naked)) static void reg_execute(void){__asm__ volatile(
 "pushl %ebp\n pushl %ebx\n pushl %esi\n pushl %edi\n movl %esp,_reg_sp\n"
 "movl $0x12345678,%ebp\n movl $0x23456789,%ebx\n movl $0x3456789a,%esi\n movl $0x456789ab,%edi\n"
 "pushl _reg_severity\n pushl _reg_code\n pushl _reg_record\n movl _reg_manager,%ecx\n call *_reg_entry\n"
 "movl $0,_reg_abi\n cmpl _reg_sp,%esp\n jne 1f\n cmpl $0x12345678,%ebp\n jne 1f\n cmpl $0x23456789,%ebx\n jne 1f\n cmpl $0x3456789a,%esi\n jne 1f\n cmpl $0x456789ab,%edi\n jne 1f\n movl $1,_reg_abi\n"
 "1: popl %edi\n popl %esi\n popl %ebx\n popl %ebp\n ret");}
int main(int argc,char **argv){
 if(argc!=3||sizeof(RegSnap)!=258||sizeof(RegRow)!=680)die("usage/layout");image=map_image(argv[1]);reg_init_image();reg_entry=va(0x62be00);
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x31524745,16384,680};fwrite(header,4,3,out);
 for(uint32_t k=0;k<16384;k++){
  RegRow row;memset(&row,0,sizeof(row));row.id=k;reg_fixture(&row.before,k);unsigned v=k/256,n=row.before.n,mode=v/9%4;
  row.record_id=mode==0||!n?0x80000000:mode==1?get32(row.before.nodes[0].data):mode==2?get32(row.before.nodes[n-1].data):777;
  row.code_in=mode&&n?(v/5%2?(uint8_t)(row.before.nodes[mode==2?n-1:0].data[4]+1):row.before.nodes[mode==2?n-1:0].data[4]):(k*17)&255;row.severity_in=k%256;
  RegSnap baseline;uint32_t baseline_code=0,baseline_severity=0,baseline_heap_count=0;
  for(int pass=0;pass<2;pass++){
   reg_seed(&row.before);reg_hooks(pass);unsigned char manager[64],saved_manager[64],record[16],saved_record[16],args[16],saved_args[16];memset(manager,0xa5,64);put32(manager+0x28,(uint32_t)reg_header);memcpy(saved_manager,manager,64);
   memset(record,0x5a,16);put32(record+4,row.record_id);memcpy(saved_record,record,16);memset(args,0x83,16);args[4]=(unsigned char)row.code_in;args[8]=(unsigned char)row.severity_in;memcpy(saved_args,args,16);
   reg_manager=manager;reg_record=record+4;reg_code=args+4;reg_severity=args+8;
   unsigned short cw0,cw1,sw0,sw1;uint32_t seh0,seh1;__asm__ volatile("fnstcw %0; fnstsw %1; movl %%fs:0,%2":"=m"(cw0),"=m"(sw0),"=r"(seh0));reg_execute();__asm__ volatile("fnstcw %0; fnstsw %1; movl %%fs:0,%2":"=m"(cw1),"=m"(sw1),"=r"(seh1));
   if(!reg_abi||cw0!=cw1||((sw0^sw1)&0x3800)||seh0!=seh1)die("registration ABI/x87/SEH");
   RegSnap snap;reg_snapshot(&snap,(void*)get32(manager+0x28));memcpy(saved_manager+0x28,manager+0x28,4);saved_args[4]=args[4];saved_args[8]=args[8];
   if(memcmp(manager,saved_manager,64)||memcmp(record,saved_record,16)||memcmp(args,saved_args,16))die("unauthorized manager/record/argument writes");
   if(!pass){baseline=snap;baseline_code=args[4];baseline_severity=args[8];baseline_heap_count=reg_api_count;}
   else{
    if(memcmp(&baseline,&snap,sizeof(snap))||baseline_code!=args[4]||baseline_severity!=args[8]||baseline_heap_count!=reg_api_count)die("observer changed registration");
    row.after=snap;row.code_out=args[4];row.severity_out=args[8];row.steps=reg_steps;row.new_count=reg_new_count;row.heap_count=reg_api_count;memcpy(row.allocs,reg_allocs,sizeof(row.allocs));memcpy(row.heap_sizes,reg_api_sizes,sizeof(row.heap_sizes));
   }
   reg_cleanup();if(pass){row.free_count=reg_free_count;memcpy(row.frees,reg_free_tokens,sizeof(row.frees));}
  }
  if(fwrite(&row,sizeof(row),1,out)!=1)die("write");
 }
 if(fclose(out))die("close");return 0;
}
