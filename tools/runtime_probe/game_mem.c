#include <windows.h>
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
int main(int argc,char**argv){
 if(argc<2){fprintf(stderr,"usage: game_mem <pid>\n");return 1;}
 DWORD pid=strtoul(argv[1],NULL,0);
 HANDLE p=OpenProcess(PROCESS_VM_READ|PROCESS_QUERY_INFORMATION,FALSE,pid);
 if(!p){fprintf(stderr,"OpenProcess %lu\n",GetLastError());return 2;}
 uint32_t ptr=0;SIZE_T got=0;
 if(argc>=3){ptr=(uint32_t)strtoul(argv[2],NULL,0);} else if(!ReadProcessMemory(p,(LPCVOID)0x00b67a50,&ptr,4,&got)||got!=4){fprintf(stderr,"match ptr read failed\n");return 3;}
 printf("match_ptr=0x%08x\n",ptr);
 if(ptr){
  int16_t clock=0,period=0;uint8_t state=0,side=0;uint8_t home=0,away=0;
  if(!ReadProcessMemory(p,(LPCVOID)(uintptr_t)(ptr+0x8ed0),&clock,2,&got)||got!=2){printf("read +8ED0 failed\n");CloseHandle(p);return 4;}
  ReadProcessMemory(p,(LPCVOID)(uintptr_t)(ptr+0x8ed4),&period,2,&got);
  ReadProcessMemory(p,(LPCVOID)(uintptr_t)(ptr+0x8eb2),&state,1,&got);
  ReadProcessMemory(p,(LPCVOID)(uintptr_t)(ptr+0x8eae),&side,1,&got);
  ReadProcessMemory(p,(LPCVOID)(uintptr_t)(ptr+0xf5bd),&home,1,&got);
  ReadProcessMemory(p,(LPCVOID)(uintptr_t)(ptr+0xf5f3),&away,1,&got);
  printf("clock=%d period=%d state=%u side=%u score=%u-%u\n",clock,period,state,side,home,away);
 }
 CloseHandle(p);return 0;
}
