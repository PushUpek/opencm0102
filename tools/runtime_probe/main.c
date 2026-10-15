/* Read-only process snapshot for a deliberately launched 32-bit CM test instance.
 * No window enumeration, messages, remote calls or code injection.
 */
#include <windows.h>
#include <tlhelp32.h>
#include <psapi.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef LONG (WINAPI *QueryInfo)(HANDLE,ULONG,void *,ULONG,ULONG *);
static int read_at(HANDLE p,uintptr_t address,void *data,SIZE_T size) {
    SIZE_T got=0;return ReadProcessMemory(p,(void *)address,data,size,&got)&&got==size;
}
static void json_string(const char *s) {
    putchar('"');for(;*s;s++) {unsigned char c=(unsigned char)*s;if(c=='"'||c=='\\')printf("\\%c",c);else if(c<32)printf("\\u%04x",c);else putchar(c);}putchar('"');
}
static int unicode_at(HANDLE p,uintptr_t address,char *out,int capacity) {
    struct {uint16_t length,maximum;uint32_t buffer;} u;
    if(!read_at(p,address,&u,sizeof(u))||u.length>8190||u.length%2)return 0;
    WCHAR buffer[4096];if(!read_at(p,u.buffer,buffer,u.length))return 0;
    int n=WideCharToMultiByte(CP_UTF8,0,buffer,u.length/2,out,capacity-1,NULL,NULL);if(!n)return 0;out[n]=0;return 1;
}
int main(int argc,char **argv) {
    DWORD pid=0;
    if(argc==2)pid=strtoul(argv[1],NULL,0);
    else if(argc==1) {
        HANDLE snap=CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS,0);PROCESSENTRY32 e={0};e.dwSize=sizeof(e);unsigned count=0;
        if(Process32First(snap,&e))do{if(!_stricmp(e.szExeFile,"cm0102.exe")){pid=e.th32ProcessID;count++;}}while(Process32Next(snap,&e));
        CloseHandle(snap);if(count!=1){fprintf(stderr,"need exactly one cm0102.exe in this test bottle, got %u\n",count);return 1;}
    } else return 1;
    HANDLE p=OpenProcess(PROCESS_QUERY_INFORMATION|PROCESS_VM_READ,FALSE,pid);if(!p){fprintf(stderr,"OpenProcess failed %lu\n",GetLastError());return 1;}
    char path[4096]={0};if(!GetModuleFileNameExA(p,NULL,path,sizeof(path)-1)){fprintf(stderr,"module path failed\n");return 1;}
    uint32_t crt,bias,cursor,last;
    if(!read_at(p,0xad6c30,&crt,4)||!read_at(p,0xde1f5c,&bias,4)||!read_at(p,0xde1f60,&cursor,4)||!read_at(p,0xde2798,&last,4)){fprintf(stderr,"CM globals unreadable\n");return 1;}
    printf("{\"pid\":%lu,\"module\":",pid);json_string(path);
    FARPROC procedure=GetProcAddress(GetModuleHandleA("ntdll.dll"),"NtQueryInformationProcess");
    QueryInfo query;memcpy(&query,&procedure,sizeof(query));
    uint32_t basic[6]={0},parameters=0;
    if(query&&query(p,0,basic,sizeof(basic),NULL)==0&&read_at(p,basic[1]+0x10,&parameters,4)) {
        char text[16384];if(unicode_at(p,parameters+0x24,text,sizeof(text))){printf(",\"cwd\":");json_string(text);}
        if(unicode_at(p,parameters+0x40,text,sizeof(text))){printf(",\"command_line\":");json_string(text);}
    }
    printf(",\"random\":{\"crt\":%lu,\"bias\":%lu,\"cursor_va\":%lu,\"last_va\":%lu},\"threads\":[",(unsigned long)crt,(unsigned long)bias,(unsigned long)cursor,(unsigned long)last);
    HANDLE snap=CreateToolhelp32Snapshot(TH32CS_SNAPTHREAD,0);THREADENTRY32 e={0};e.dwSize=sizeof(e);int count=0;
    if(Thread32First(snap,&e))do {
        if(e.th32OwnerProcessID!=pid)continue;
        HANDLE t=OpenThread(THREAD_GET_CONTEXT|THREAD_SUSPEND_RESUME,FALSE,e.th32ThreadID);if(!t)continue;
        CONTEXT context={0};context.ContextFlags=CONTEXT_FULL|CONTEXT_FLOATING_POINT;
        DWORD suspended=SuspendThread(t);int ok=suspended!=(DWORD)-1&&GetThreadContext(t,&context);
        uint32_t stack[256]={0};
        int stack_ok=ok&&read_at(p,context.Esp,stack,sizeof(stack));
        if(suspended!=(DWORD)-1)ResumeThread(t);
        CloseHandle(t);
        if(!ok)continue;
        if(count++)putchar(',');
        printf("{\"tid\":%lu,\"eip\":%lu,\"x87_control_word\":%lu,\"stack_readable\":%s,\"stack_code_candidates\":[",e.th32ThreadID,context.Eip,context.FloatSave.ControlWord&65535,stack_ok?"true":"false");
        int candidates=0;
        if(stack_ok)for(unsigned k=0;k<256;k++)if(stack[k]>=0x400000&&stack[k]<0x980000){
            if(candidates++)putchar(',');
            printf("{\"offset\":%u,\"value\":%lu}",k*4,(unsigned long)stack[k]);
        }
        printf("]}");
    }while(Thread32Next(snap,&e));
    CloseHandle(snap);CloseHandle(p);printf("]}\n");
    if(!count){fprintf(stderr,"no readable thread contexts\n");return 2;}
    return 0;
}
