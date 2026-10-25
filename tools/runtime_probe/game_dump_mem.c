#include <windows.h>
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
int main(int argc,char**argv){
 if(argc<5){fprintf(stderr,"usage: game_dump_mem <pid> <addr> <len> <out>\n");return 1;}
 DWORD pid=strtoul(argv[1],NULL,0);uintptr_t a=(uintptr_t)strtoul(argv[2],NULL,0);int n=atoi(argv[3]);
 HANDLE p=OpenProcess(PROCESS_VM_READ|PROCESS_QUERY_INFORMATION,FALSE,pid);
 if(!p){fprintf(stderr,"OpenProcess %lu\n",GetLastError());return 2;}
 FILE*f=fopen(argv[4],"wb");if(!f){fprintf(stderr,"open out\\n");return 3;}
 unsigned char*b=malloc(1<<20);int total=0;
 while(total<n){int chunk=n-total;if(chunk>(1<<20))chunk=1<<20;SIZE_T g=0;
  if(!ReadProcessMemory(p,(LPCVOID)(a+total),b,chunk,&g)||g==0){fprintf(stderr,"read fail at %d\\n",total);fclose(f);return 4;}
  fwrite(b,1,g,f);total+=g;}
 fclose(f);printf("wrote %d bytes from 0x%08lx to %s\\n",total,(unsigned long)a,argv[4]);CloseHandle(p);return 0;
}
