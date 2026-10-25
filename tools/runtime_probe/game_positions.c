#include <windows.h>
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
static int rb(HANDLE p,uintptr_t a,void*b,SIZE_T n){SIZE_T g=0;return ReadProcessMemory(p,(LPCVOID)a,b,n,&g)&&g==n;}
int main(int argc,char**argv){
 if(argc<3){fprintf(stderr,"usage: game_positions <pid> <obj>\n");return 1;}
 DWORD pid=strtoul(argv[1],NULL,0);uint32_t obj=(uint32_t)strtoul(argv[2],NULL,0);
 HANDLE p=OpenProcess(PROCESS_VM_READ|PROCESS_QUERY_INFORMATION,FALSE,pid);
 if(!p){fprintf(stderr,"OpenProcess %lu\n",GetLastError());return 2;}
 int16_t clock=0;rb(p,obj+0x8ed0,&clock,2);
 printf("{\"format\":\"cm-live-positions-v1\",\"obj\":\"0x%08x\",\"clock\":%d,\"players\":[\n",obj,clock);
 for(int i=0;i<40;i++){
  uintptr_t b=(uintptr_t)obj+0x4796+(uintptr_t)i*446;
  uint8_t side=0,x=0,y=0;rb(p,b+0x27,&side,1);rb(p,b+0x102,&x,1);rb(p,b+0x103,&y,1);
  printf("%s{\"i\":%d,\"side\":%u,\"x\":%u,\"y\":%u}",i?",\n":"",i,side,x,y);
 }
 printf("\n],\n\"stats\":[");
 int first=1;
 for(uint32_t off=0xf560;off<0xf620;off++){
  uint8_t v=0; if(rb(p,(uintptr_t)obj+off,&v,1)&&v>0&&v<=100){printf("%s{\"off\":%u,\"v\":%u}",first?"":",",off,v);first=0;}
 }
 printf("]}\n");CloseHandle(p);return 0;
}
