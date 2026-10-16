/* Read-only match prefix capture. Controlled self-test never opens the game. */
#define main startup_probe_main
#include "main.c"
#undef main
#define MATCH_BYTES 0xc4d5u
#define PLAYER_OFFSET 0x4796u
#define PLAYER_BYTES 0x1beu
#define SCAN_CAP (256u*1024u*1024u)
static int match_valid(HANDLE p,uint32_t address,unsigned char *data) {
 if(address>0x7fffffff-MATCH_BYTES || !read_at(p,address,data,MATCH_BYTES))return 0;
 const uint32_t offsets[]={0x930f,0xabf2,0x9330,0xac13};
 for(int i=0;i<4;i++){uint32_t v;memcpy(&v,data+0x8ebc+i*4,4);if(v!=address+offsets[i])return 0;}
 /* Require a self-reference and correct side/slot in each team's first object. */
 for(unsigned side=0;side<2;side++) {
  unsigned char *o=data+PLAYER_OFFSET+side*20*PLAYER_BYTES;uint32_t v;
  memcpy(&v,o+0x19e,4);if(v!=address || o[0x27]!=side || o[0x19]!=0)return 0;
 }
 return 1;
}
typedef struct {uint32_t values[16];unsigned count,read_failures;uint64_t bytes;int truncated;} Matches;
static Matches scan_matches(HANDLE p,uintptr_t begin,uintptr_t end,uint64_t cap) {
 Matches result={0};unsigned char block[65536+12],data[MATCH_BYTES];
 for(uintptr_t at=begin;at<end;) {
  MEMORY_BASIC_INFORMATION m;if(!VirtualQueryEx(p,(void *)at,&m,sizeof(m))){result.truncated=1;break;}
  uintptr_t next=(uintptr_t)m.BaseAddress+m.RegionSize;if(next<=at)break;
  if(m.State==MEM_COMMIT && m.Type==MEM_PRIVATE && !(m.Protect&(PAGE_GUARD|PAGE_NOACCESS)) && m.Protect) {
   uintptr_t first=at,limit=next<end?next:end;
   for(uintptr_t pos=first;pos<limit;) {
    SIZE_T core=limit-pos<65536?limit-pos:65536;
    SIZE_T extra=limit-pos-core<12?limit-pos-core:12;
    if(result.bytes+core+extra>cap){result.truncated=1;return result;}
    result.bytes+=core+extra;
    if(!read_at(p,pos,block,core+extra)){result.read_failures++;pos+=core;continue;}
    for(SIZE_T j=0;j<core && j+16<=core+extra;j+=4) {
     uint32_t q[4];memcpy(q,block+j,16);uintptr_t slot=pos+j;
     if(slot<0x8ebc || slot>0x7fffffff)continue;
     uint32_t candidate=(uint32_t)(slot-0x8ebc);
     if(q[0]!=candidate+0x930f || q[1]!=candidate+0xabf2 || q[2]!=candidate+0x9330 || q[3]!=candidate+0xac13)continue;
     if(!match_valid(p,candidate,data))continue;
     if(result.count==16){result.truncated=1;return result;}
     result.values[result.count++]=candidate;
    }
    pos+=core;
   }
  }
  at=next;
 }
 return result;
}
static int self_test(const char *prefix) {
 unsigned char *arena=VirtualAlloc(NULL,0x10000,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE);
 if(!arena)return 1;
 uint32_t base=(uint32_t)arena;unsigned char snapshot[MATCH_BYTES];
 const uint32_t offsets[]={0x930f,0xabf2,0x9330,0xac13};
 for(int i=0;i<4;i++){uint32_t v=base+offsets[i];memcpy(arena+0x8ebc+i*4,&v,4);}
 for(unsigned i=0;i<40;i++) {
  unsigned char *o=arena+PLAYER_OFFSET+i*PLAYER_BYTES;o[0x27]=i/20;o[0x19]=i%20;
  memcpy(o+0x19e,&base,4);for(unsigned j=0;j<34;j++){float v=(float)(i*34+j);memcpy(o+0x71+j*4,&v,4);}
 }
 unsigned checks=0;
 if(!match_valid(GetCurrentProcess(),base,snapshot)||memcmp(snapshot,arena,MATCH_BYTES))return 2;
 checks++;
 for(unsigned i=0;i<4;i++){arena[0x8ebc+i*4]^=1;if(match_valid(GetCurrentProcess(),base,snapshot))return 3;arena[0x8ebc+i*4]^=1;checks++;}
 for(unsigned side=0;side<2;side++)for(unsigned field=0;field<3;field++) {
  unsigned off=PLAYER_OFFSET+side*20*PLAYER_BYTES+(field==0?0x19e:field==1?0x27:0x19);
  arena[off]^=1;if(match_valid(GetCurrentProcess(),base,snapshot))return 4;arena[off]^=1;checks++;
 }
 if(match_valid(GetCurrentProcess(),0xfffffff0,snapshot))return 5;
 checks++;
 Matches found=scan_matches(GetCurrentProcess(),base,base+0x10000,0x20000);
 if(found.truncated || found.read_failures || found.count!=1 || found.values[0]!=base)return 6;
 checks++;
 found=scan_matches(GetCurrentProcess(),base,base+0x10000,1);
 if(!found.truncated || found.count)return 7;
 checks++;
 char exe[MAX_PATH],command[4096],binary[2048];
 if(!GetModuleFileNameA(NULL,exe,sizeof(exe)))return 8;
 if(snprintf(command,sizeof(command),"\"%s\" %lu %lu \"%s.bin\" \"%s.json\"",exe,GetCurrentProcessId(),(unsigned long)base,prefix,prefix)>=(int)sizeof(command))return 9;
 STARTUPINFOA start={0};start.cb=sizeof(start);PROCESS_INFORMATION child={0};
 if(!CreateProcessA(exe,command,NULL,NULL,TRUE,0,NULL,NULL,&start,&child))return 10;
 DWORD wait=WaitForSingleObject(child.hProcess,10000),code=1;
 if(wait!=WAIT_OBJECT_0){TerminateProcess(child.hProcess,1);CloseHandle(child.hThread);CloseHandle(child.hProcess);return 11;}
 GetExitCodeProcess(child.hProcess,&code);CloseHandle(child.hThread);CloseHandle(child.hProcess);if(code)return 12;
 if(snprintf(binary,sizeof(binary),"%s.bin",prefix)>=(int)sizeof(binary))return 13;
 FILE *captured=fopen(binary,"rb");if(!captured)return 14;
 int exact=fread(snapshot,1,MATCH_BYTES,captured)==MATCH_BYTES && fgetc(captured)==EOF;fclose(captured);
 if(!exact || memcmp(snapshot,arena,MATCH_BYTES))return 15;
 checks++;
 VirtualFree(arena,0,MEM_RELEASE);
 printf("{\"self_test\":true,\"checks\":%u,\"match_bytes\":%u,\"players\":40}\n",checks,MATCH_BYTES);return 0;
}
int main(int argc,char **argv) {
 if(argc==3&&!strcmp(argv[1],"--self-test"))return self_test(argv[2]);
 if(argc!=3&&argc!=5){fprintf(stderr,"usage: match_snapshot PID --scan | PID ADDRESS output.bin report.json | --self-test output-prefix\n");return 1;}
 DWORD pid=strtoul(argv[1],NULL,0);
 HANDLE p=OpenProcess(PROCESS_QUERY_INFORMATION|PROCESS_VM_READ,FALSE,pid);if(!p)return 2;
 if(argc==3) {
  if(strcmp(argv[2],"--scan")){CloseHandle(p);return 3;}
  Matches found=scan_matches(p,0x10000,0x7fff0000,SCAN_CAP);CloseHandle(p);
  printf("{\"candidates\":[");for(unsigned i=0;i<found.count;i++)printf("%s%lu",i?",":"",(unsigned long)found.values[i]);
  printf("],\"scanned_bytes\":%llu,\"truncated\":%s,\"read_failures\":%u}\n",(unsigned long long)found.bytes,found.truncated?"true":"false",found.read_failures);return 0;
 }
 uint32_t address=strtoul(argv[2],NULL,0);unsigned char before[MATCH_BYTES],after[MATCH_BYTES];
 if(!match_valid(p,address,before)||!match_valid(p,address,after)){fprintf(stderr,"match fingerprint or prefix read failed\n");CloseHandle(p);return 4;}
 CloseHandle(p);FILE *out=fopen(argv[3],"wb");if(!out)return 5;
 if(fwrite(after,1,MATCH_BYTES,out)!=MATCH_BYTES || fclose(out))return 6;
 out=fopen(argv[4],"wb");if(!out)return 7;
 fprintf(out,"{\"pid\":%lu,\"address\":%lu,\"bytes\":%u,\"equal_between_reads\":%s,\"players\":[",pid,(unsigned long)address,MATCH_BYTES,!memcmp(before,after,MATCH_BYTES)?"true":"false");
 for(unsigned i=0;i<40;i++) {
  unsigned char *o=after+PLAYER_OFFSET+i*PLAYER_BYTES;uint32_t self,staff,player;memcpy(&self,o+0x19e,4);memcpy(&staff,o+0x69,4);memcpy(&player,o+0x6d,4);
  fprintf(out,"%s{\"index\":%u,\"side\":%d,\"slot\":%d,\"self_matches\":%s,\"staff_pointer\":%lu,\"player_pointer\":%lu}",i?",":"",i,(signed char)o[0x27],(signed char)o[0x19],self==address?"true":"false",(unsigned long)staff,(unsigned long)player);
 }
 fprintf(out,"]}\n");if(fclose(out))return 8;
 printf("{\"captured\":true,\"bytes\":%u}\n",MATCH_BYTES);return 0;
}
