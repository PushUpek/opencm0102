#include <windows.h>
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>

static int rd(HANDLE p, uintptr_t a, void *b, SIZE_T n){SIZE_T g=0;return ReadProcessMemory(p,(LPCVOID)a,b,n,&g)&&g==n;}
int main(int argc,char**argv){
 if(argc<5){fprintf(stderr,"usage: game_live <pid> <obj> <samples> <interval_ms>\n");return 1;}
 DWORD pid=strtoul(argv[1],NULL,0);uint32_t obj=(uint32_t)strtoul(argv[2],NULL,0);
 int n=atoi(argv[3]);int ms=atoi(argv[4]);
 HANDLE p=OpenProcess(PROCESS_VM_READ|PROCESS_QUERY_INFORMATION,FALSE,pid);
 if(!p){fprintf(stderr,"OpenProcess %lu\n",GetLastError());return 2;}
 printf("{\"format\":\"cm-live-raw-v1\",\"obj\":\"0x%08x\",\"samples\":[\n",obj);
 for(int i=0;i<n;i++){
  int16_t clock=0,period=0;uint8_t state=0,side=0,home=0,away=0;
  uint32_t cur=0,bias=0,end=0;
  rd(p,obj+0x8ed0,&clock,2);rd(p,obj+0x8ed4,&period,2);rd(p,obj+0x8eb2,&state,1);
  rd(p,obj+0x8eae,&side,1);rd(p,obj+0xf5bd,&home,1);rd(p,obj+0xf5f3,&away,1);
  rd(p,0x00de1f60,&cur,4);rd(p,0x00de1f5c,&bias,4);rd(p,0x00de2798,&end,4);
  long index=(long)(((int32_t)cur-(int32_t)0x00aa2454)/4);
  printf("%s{\"i\":%d,\"clock\":%d,\"period\":%d,\"state\":%u,\"side\":%u,\"score\":[%u,%u],\"rng\":{\"cursor\":\"0x%08x\",\"bias\":%u,\"index\":%ld,\"end\":\"0x%08x\"}}",
    i?",\n":"",i,clock,period,state,side,home,away,cur,bias,index,end);
  fflush(stdout);
  if(i+1<n)Sleep(ms);
 }
 printf("\n]}\n");
 CloseHandle(p);return 0;
}
