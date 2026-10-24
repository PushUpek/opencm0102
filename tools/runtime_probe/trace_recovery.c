/* Entry-only software-breakpoint observation in the verified test process.
 * Restores every changed instruction before detach. No remote function calls. */
#define main unused_probe_main
#include "main.c"
#undef main
static uint32_t sites[4]={0x62e700,0x58e340,0x630ee0,0x786090};static unsigned char originals[4];static HANDLE process;
static int write_byte(uint32_t a,unsigned char b){DWORD old,ignored;SIZE_T wrote;if(!VirtualProtectEx(process,(void*)a,1,PAGE_EXECUTE_READWRITE,&old))return 0;int ok=WriteProcessMemory(process,(void*)a,&b,1,&wrote)&&wrote==1&&FlushInstructionCache(process,(void*)a,1);if(!VirtualProtectEx(process,(void*)a,1,old,&ignored))ok=0;return ok;}
static void dump(FILE*f,const char*key,uint32_t address,unsigned count){unsigned char bytes[256];fprintf(f,",\"%s_address\":%u,\"%s_hex\":",key,address,key);if(!address||count>256||!read_at(process,address,bytes,count)){fputs("null",f);return;}fputc('"',f);for(unsigned j=0;j<count;j++)fprintf(f,"%02x",bytes[j]);fputc('"',f);}
static volatile unsigned fixture_value;
__attribute__((noinline)) static void fixture_a(void){fixture_value+=1;}
__attribute__((noinline)) static void fixture_b(void){fixture_value+=2;}
__attribute__((noinline)) static void fixture_c(void){fixture_value+=3;}
__attribute__((noinline)) static void fixture_d(void){fixture_value+=4;}
int main(int argc,char**argv){
if(argc==2&&!strcmp(argv[1],"--fixture-child")){Sleep(500);for(unsigned j=0;j<10;j++){fixture_a();fixture_b();fixture_c();fixture_d();}return fixture_value==100?0:1;}
int self=argc==3&&!strcmp(argv[1],"--self-test");char pid_text[32],tid_text[32];char*args[5];PROCESS_INFORMATION child={0};
if(self){char own[MAX_PATH],command[MAX_PATH+64];GetModuleFileNameA(NULL,own,sizeof(own));snprintf(command,sizeof(command),"\"%s\" --fixture-child",own);STARTUPINFOA startup={0};startup.cb=sizeof(startup);if(!CreateProcessA(own,command,NULL,NULL,FALSE,CREATE_SUSPENDED,NULL,NULL,&startup,&child))return 20;snprintf(pid_text,sizeof(pid_text),"%lu",child.dwProcessId);snprintf(tid_text,sizeof(tid_text),"%lu",child.dwThreadId);args[0]=argv[0];args[1]=pid_text;args[2]=tid_text;args[3]=argv[2];args[4]="Z:\\tmp\\cm-recovery-self-stop-unused";argv=args;argc=5;sites[0]=(uint32_t)fixture_a;sites[1]=(uint32_t)fixture_b;sites[2]=(uint32_t)fixture_c;sites[3]=(uint32_t)fixture_d;}
if(argc!=5)return 1;DWORD pid=strtoul(argv[1],NULL,0),tid=strtoul(argv[2],NULL,0);process=OpenProcess(PROCESS_QUERY_INFORMATION|PROCESS_VM_READ|PROCESS_VM_WRITE|PROCESS_VM_OPERATION,FALSE,pid);if(!process)return 2;
char path[4096]={0};if(!GetModuleFileNameExA(process,NULL,path,sizeof(path)-1)||(!self&&_stricmp(path,"Z:\\Users\\pushupek\\Side Projects\\cm-01-02\\build\\runtime-game\\cm0102.exe")&&_stricmp(path,"Y:\\Side Projects\\cm-01-02\\build\\runtime-game\\cm0102.exe")))return 3;
unsigned char expected[]={0x81,0x81,0x64,0x0f};if(self)for(unsigned j=0;j<4;j++)expected[j]=*(unsigned char*)sites[j];for(unsigned j=0;j<4;j++)if(!read_at(process,sites[j],originals+j,1)||originals[j]!=expected[j]){fprintf(stderr,"fingerprint %x byte %x\n",sites[j],originals[j]);return 4;}
FILE*f=fopen(argv[3],"w");if(!f)return 5;if(!DebugActiveProcess(pid)){fprintf(stderr,"attach %lu\n",GetLastError());return 6;}DebugSetProcessKillOnExit(FALSE);if(self){ResumeThread(child.hThread);CloseHandle(child.hThread);CloseHandle(child.hProcess);}
int error=0,armed=0,initial=0,pending=-1;unsigned hits=0;ULONGLONG start=GetTickCount64();
while(GetTickCount64()-start<180000&&GetFileAttributesA(argv[4])==INVALID_FILE_ATTRIBUTES){DEBUG_EVENT event={0};if(!WaitForDebugEvent(&event,200)){if(GetLastError()!=ERROR_SEM_TIMEOUT){error=7;break;}continue;}DWORD continuation=DBG_CONTINUE;
if(event.dwDebugEventCode==CREATE_PROCESS_DEBUG_EVENT){if(event.u.CreateProcessInfo.hFile)CloseHandle(event.u.CreateProcessInfo.hFile);if(event.u.CreateProcessInfo.hThread)CloseHandle(event.u.CreateProcessInfo.hThread);if(event.u.CreateProcessInfo.hProcess)CloseHandle(event.u.CreateProcessInfo.hProcess);}
else if(event.dwDebugEventCode==CREATE_THREAD_DEBUG_EVENT){if(event.u.CreateThread.hThread)CloseHandle(event.u.CreateThread.hThread);}
else if(event.dwDebugEventCode==LOAD_DLL_DEBUG_EVENT){if(event.u.LoadDll.hFile)CloseHandle(event.u.LoadDll.hFile);}
else if(event.dwDebugEventCode==EXIT_PROCESS_DEBUG_EVENT){error=self?0:8;ContinueDebugEvent(event.dwProcessId,event.dwThreadId,DBG_CONTINUE);break;}
else if(event.dwDebugEventCode==EXCEPTION_DEBUG_EVENT){DWORD code=event.u.Exception.ExceptionRecord.ExceptionCode;uint32_t addr=(uint32_t)event.u.Exception.ExceptionRecord.ExceptionAddress;int point=-1;for(unsigned j=0;j<4;j++)if(addr==sites[j])point=j;
HANDLE thread=OpenThread(THREAD_GET_CONTEXT|THREAD_SET_CONTEXT,FALSE,event.dwThreadId);CONTEXT c={0};c.ContextFlags=CONTEXT_FULL;
if(code==EXCEPTION_BREAKPOINT&&!initial&&point<0){initial=1;for(unsigned j=0;j<4;j++)if(!write_byte(sites[j],0xcc))error=9;armed=!error;fputs("{\"event\":\"armed\"}\n",f);fflush(f);}
else if(code==EXCEPTION_BREAKPOINT&&point>=0&&armed){if(event.dwThreadId!=tid||pending>=0||!thread||!GetThreadContext(thread,&c)){error=10;}else{
uint32_t stack[16]={0};if(!read_at(process,c.Esp,stack,sizeof(stack)))error=11;
fprintf(f,"{\"event\":\"entry\",\"sequence\":%u,\"tid\":%lu,\"site\":%u,\"ecx\":%lu,\"return\":%u",hits++,event.dwThreadId,sites[point],c.Ecx,stack[0]);dump(f,"stack",c.Esp,64);dump(f,"this",c.Ecx,64);dump(f,"arg1",stack[1],point==3?223:64);dump(f,"arg2",stack[2],64);fputs("}\n",f);fflush(f);
if(!write_byte(sites[point],originals[point]))error=12;c.Eip=sites[point];c.EFlags|=0x100;if(!SetThreadContext(thread,&c))error=13;pending=point;
}}
else if(code==EXCEPTION_SINGLE_STEP&&pending>=0&&event.dwThreadId==tid){if(!thread||!GetThreadContext(thread,&c))error=14;else{c.EFlags&=~0x100;if(!SetThreadContext(thread,&c)||!write_byte(sites[pending],0xcc))error=15;pending=-1;}}
else continuation=DBG_EXCEPTION_NOT_HANDLED;if(thread)CloseHandle(thread);}
if(!ContinueDebugEvent(event.dwProcessId,event.dwThreadId,continuation)){error=16;break;}if(error||(self&&hits==40&&pending<0))break;
}
/* Hold the observed thread while removing breakpoints and any pending TF. */
HANDLE thread=OpenThread(THREAD_GET_CONTEXT|THREAD_SET_CONTEXT|THREAD_SUSPEND_RESUME,FALSE,tid);int held=thread&&SuspendThread(thread)!=(DWORD)-1;unsigned restored=0;
for(unsigned j=0;j<4;j++){unsigned char b;if(write_byte(sites[j],originals[j])&&read_at(process,sites[j],&b,1)&&b==originals[j])restored++;}
if(held){CONTEXT c={0};c.ContextFlags=CONTEXT_CONTROL;if(GetThreadContext(thread,&c)){c.EFlags&=~0x100;if(!SetThreadContext(thread,&c))error=17;}else error=18;ResumeThread(thread);}if(thread)CloseHandle(thread);
int detached=DebugActiveProcessStop(pid);fprintf(f,"{\"event\":\"finished\",\"hits\":%u,\"restored\":%u,\"detached\":%s,\"error\":%d}\n",hits,restored,detached?"true":"false",error);fclose(f);CloseHandle(process);return error||restored!=4||!detached?19:0;}
