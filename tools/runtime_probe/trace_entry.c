/* Hold the debug event while an external reader captures the dependency graph. */
#include <windows.h>
#include <stdint.h>
#include <stdio.h>
static char capture_gate[4096];
static int capture_observer(const char *phase,uint32_t object,uint32_t match) {
 char ready[4200],ack[4200];
 snprintf(ready,sizeof(ready),"%s.%s.ready",capture_gate,phase);
 snprintf(ack,sizeof(ack),"%s.%s.ack",capture_gate,phase);
 if(GetFileAttributesA(ready)!=INVALID_FILE_ATTRIBUTES || GetFileAttributesA(ack)!=INVALID_FILE_ATTRIBUTES)return 0;
 FILE *f=fopen(ready,"wb");if(!f)return 0;
 fprintf(f,"{\"phase\":\"%s\",\"object\":%lu,\"match\":%lu}\n",phase,(unsigned long)object,(unsigned long)match);
 if(fclose(f))return 0;
 ULONGLONG start=GetTickCount64();
 while(GetTickCount64()-start<120000) {
  if(GetFileAttributesA(ack)!=INVALID_FILE_ATTRIBUTES)return 1;
  Sleep(50);
 }
 return 0;
}
#define CM_CAPTURE_OBSERVER(phase, object, match) capture_observer(phase, object, match)
#define CM_TRACE_MAIN traced_main
#include "trace_match.c"
int main(int argc,char **argv) {
 if(argc==3 && !strcmp(argv[1],"--gate-self-test")) {
  snprintf(capture_gate,sizeof(capture_gate),"%s",argv[2]);
  return capture_observer("entry",123,456) && capture_observer("exit",123,456)?0:30;
 }
 if(argc==8)snprintf(capture_gate,sizeof(capture_gate),"%s.gate",argv[5]);
 return traced_main(argc,argv);
}
