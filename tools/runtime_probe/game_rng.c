#include <windows.h>
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
int main(int argc,char**argv){
 if(argc<2){fprintf(stderr,"usage: game_rng <pid>\n");return 1;}
 DWORD pid=strtoul(argv[1],NULL,0);
 HANDLE p=OpenProcess(PROCESS_VM_READ|PROCESS_QUERY_INFORMATION,FALSE,pid);
 if(!p){fprintf(stderr,"OpenProcess %lu\n",GetLastError());return 2;}
 uint32_t cur=0,bias=0,base=0,end=0;SIZE_T got=0;
 if(!ReadProcessMemory(p,(LPCVOID)0x00de1f60,&cur,4,&got)||got!=4){fprintf(stderr,"cur fail\n");return 3;}
 if(!ReadProcessMemory(p,(LPCVOID)0x00de1f5c,&bias,4,&got)||got!=4){fprintf(stderr,"bias fail\n");return 3;}
 if(!ReadProcessMemory(p,(LPCVOID)0x00aa2454,&base,4,&got)||got!=4){fprintf(stderr,"base fail\n");return 3;}
 if(!ReadProcessMemory(p,(LPCVOID)0x00de2798,&end,4,&got)||got!=4){fprintf(stderr,"end fail\n");return 3;}
 printf("cur=0x%08x bias=0x%08x base=0x%08x end=0x%08x index=%ld\n",cur,bias,base,end,(long)((int32_t)(cur-base)/4));
 CloseHandle(p);return 0;
}
