/* Bounded read-only record collection. No target writes or remote execution. */
#define main startup_probe_main
#include "main.c"
#undef main
typedef struct {uint32_t address,size;unsigned char data[4096];} Record;
static Record records[128];
static int read_checked(HANDLE p,Record *r) {
 unsigned char second[4096];
 return read_at(p,r->address,r->data,r->size) && read_at(p,r->address,second,r->size) && !memcmp(r->data,second,r->size);
}
int main(int argc,char **argv) {
 if(argc==2 && !strcmp(argv[1],"--self-test")) {
  unsigned char fixture[4096];for(unsigned i=0;i<sizeof(fixture);i++)fixture[i]=(unsigned char)(i*37);
  Record *r=&records[0];r->address=(uint32_t)fixture;r->size=sizeof(fixture);
  HANDLE p=OpenProcess(PROCESS_QUERY_INFORMATION|PROCESS_VM_READ,FALSE,GetCurrentProcessId());if(!p)return 7;
  int good=read_checked(p,r) && !memcmp(r->data,fixture,sizeof(fixture));
  r->address=1;int bad=read_checked(p,r);CloseHandle(p);
  if(!good || bad)return 8;
  puts("{\"fixture_bytes\":4096,\"exact\":true,\"invalid_address_rejected\":true}");return 0;
 }
 if(argc!=3)return 1;
 FILE *plan=fopen(argv[2],"r");if(!plan)return 2;
 unsigned count=0;unsigned long address,size;char line[128],extra;
 while(fgets(line,sizeof(line),plan)) {
  if(sscanf(line,"%lu %lu %c",&address,&size,&extra)!=2){fclose(plan);return 4;}
  if(count==128 || !size || size>4096 || address<0x10000 || address>0x7fffffff-size){fclose(plan);return 3;}
  records[count].address=address;records[count++].size=size;
 }
 int failed=ferror(plan);fclose(plan);if(failed || !count)return 4;
 HANDLE p=OpenProcess(PROCESS_QUERY_INFORMATION|PROCESS_VM_READ,FALSE,strtoul(argv[1],NULL,0));if(!p)return 5;
 for(unsigned i=0;i<count;i++) {
  Record *r=&records[i];
  if(!read_checked(p,r)){CloseHandle(p);return 6;}
 }
 CloseHandle(p);printf("[");
 for(unsigned i=0;i<count;i++) {
  Record *r=&records[i];printf("%s{\"address\":%lu,\"size\":%lu,\"hex\":\"",i?",":"",(unsigned long)r->address,(unsigned long)r->size);
  for(unsigned j=0;j<r->size;j++){printf("%02x",r->data[j]);}
  printf("\"}");
 }
 printf("]\n");return 0;
}
