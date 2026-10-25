#include <windows.h>
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
int main(int argc,char**argv){
 if(argc<3){fprintf(stderr,"usage: game_scan <pid> <clock>\n");return 1;}
 DWORD pid=strtoul(argv[1],NULL,0);int clock=atoi(argv[2]);
 HANDLE p=OpenProcess(PROCESS_VM_READ|PROCESS_QUERY_INFORMATION,FALSE,pid);
 if(!p){fprintf(stderr,"OpenProcess %lu\n",GetLastError());return 2;}
 MEMORY_BASIC_INFORMATION mbi;unsigned char *addr=0;uint64_t scanned=0;int found=0;
 while(VirtualQueryEx(p,addr,&mbi,sizeof(mbi))==sizeof(mbi)){
  if(mbi.State==MEM_COMMIT && (mbi.Protect&(PAGE_READONLY|PAGE_READWRITE|PAGE_EXECUTE_READ|PAGE_EXECUTE_READWRITE)) && !(mbi.Protect&PAGE_GUARD)){
   size_t size=mbi.RegionSize;unsigned char *buf=malloc(size);
   if(buf && ReadProcessMemory(p,mbi.BaseAddress,buf,size,NULL)){
    for(size_t i=0;i+8<size;i+=2){
     int16_t v;memcpy(&v,buf+i,2);
     if(v!=clock)continue;
     int16_t period;memcpy(&period,buf+i+4,2);
     if(period!=990 && period!=495 && period!=0)continue;
     uint32_t base=(uint32_t)(uintptr_t)mbi.BaseAddress+i-0x8ed0;
     uint32_t meta=0;ReadProcessMemory(p,(LPCVOID)(uintptr_t)(base+0x4792),&meta,4,NULL);
     if(meta<0x00100000 || meta>0x7fffffff)continue;
     uint8_t qcount=0;ReadProcessMemory(p,(LPCVOID)(uintptr_t)(base+0x8eb8),&qcount,1,NULL);
     if(qcount>22)continue;
     uint8_t state=0,home=0,away=0,side=0;
     ReadProcessMemory(p,(LPCVOID)(uintptr_t)(base+0x8eb2),&state,1,NULL);
     ReadProcessMemory(p,(LPCVOID)(uintptr_t)(base+0x8eae),&side,1,NULL);
     ReadProcessMemory(p,(LPCVOID)(uintptr_t)(base+0xf5bd),&home,1,NULL);
     ReadProcessMemory(p,(LPCVOID)(uintptr_t)(base+0xf5f3),&away,1,NULL);
     if(state>8 || (side!=0 && side!=1 && side!=255))continue;
     uint32_t carrier=0,second=0;ReadProcessMemory(p,(LPCVOID)(uintptr_t)(base+0xf582),&carrier,4,NULL);ReadProcessMemory(p,(LPCVOID)(uintptr_t)(base+0x8f7a),&second,4,NULL);
     printf("base=0x%08x meta=0x%08x q=%u carrier=0x%08x second=0x%08x state=%u side=%u score=%u-%u\n",base,meta,qcount,carrier,second,state,side,home,away);
     found++;
    }
   }
   free(buf);
  }
  addr=(unsigned char*)mbi.BaseAddress+mbi.RegionSize;scanned+=mbi.RegionSize;
 }
 fprintf(stderr,"scanned=%llu found=%d\n",(unsigned long long)scanned,found);CloseHandle(p);return found?0:4;
}
