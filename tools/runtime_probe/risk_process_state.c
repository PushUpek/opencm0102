/* Read-only diagnostics for a stalled isolated test game. No debugger attach. */
#define main unused_probe_main
#include "main.c"
#undef main
int main(int argc,char**argv){
 if(argc!=2)return 1;DWORD pid=strtoul(argv[1],NULL,0);
 HANDLE p=OpenProcess(PROCESS_QUERY_INFORMATION|PROCESS_VM_READ,FALSE,pid);if(!p)return 2;
 char path[4096]={0};BOOL debugger=FALSE;DWORD exit_code=0;
 if(!GetModuleFileNameExA(p,NULL,path,sizeof(path)-1)||
 (_stricmp(path,"Y:\\Side Projects\\cm-01-02\\build\\runtime-game\\cm0102.exe")&&
 _stricmp(path,"Z:\\Users\\pushupek\\Side Projects\\cm-01-02\\build\\runtime-game\\cm0102.exe")))return 3;
 if(!CheckRemoteDebuggerPresent(p,&debugger)||!GetExitCodeProcess(p,&exit_code))return 4;
 const uint32_t sites[]={0x90c510,0x6cfe10,0x6cffbe,0x90cfc0,0x6cfe3a,0x6cfe40,0x6cfe55,0x6cfe63,0x6cfe69,0x6cfe79,0x6cfe7f,0x6cfe91,0x6cfe9f,0x6cfea5,0x6cfeec,0x6cfec7,0x6cff77,0x6cff8a};
 printf("{\"pid\":%lu,\"debugger_present\":%s,\"exit_code\":%lu,\"bytes\":[",pid,debugger?"true":"false",exit_code);
 for(unsigned j=0;j<sizeof(sites)/sizeof(*sites);j++){unsigned char b[8];if(!read_at(p,sites[j],b,8))return 5;printf("%s{\"address\":%u,\"hex\":\"",j?",":"",sites[j]);for(unsigned n=0;n<8;n++)printf("%02x",b[n]);printf("\"}");}
 puts("]}");CloseHandle(p);return 0;
}
