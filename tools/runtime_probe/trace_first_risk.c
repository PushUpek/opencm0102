/* Entry-only software-breakpoint observation in the verified test process.
 * Restores every changed instruction before detach. No remote function calls. */
#define main unused_probe_main
#include "main.c"
#undef main
static uint32_t sites[17]={0x6cfe10,0x6cffbe,0x90cfc0,0x6cfe3a,0x6cfe40,0x6cfe55,0x6cfe63,0x6cfe69,0x6cfe79,0x6cfe7f,0x6cfe91,0x6cfe9f,0x6cfea5,0x6cfeec,0x6cfec7,0x6cff77,0x6cff8a};static unsigned char originals[17];static unsigned site_count=17;static HANDLE process;
static int write_byte(uint32_t a,unsigned char b){DWORD old,ignored;SIZE_T wrote;if(!VirtualProtectEx(process,(void*)a,1,PAGE_EXECUTE_READWRITE,&old))return 0;int ok=WriteProcessMemory(process,(void*)a,&b,1,&wrote)&&wrote==1&&FlushInstructionCache(process,(void*)a,1);if(!VirtualProtectEx(process,(void*)a,1,old,&ignored))ok=0;return ok;}
#include "first_risk_live_capture.inc"
static unsigned restore_points(void){unsigned n=0;for(unsigned j=0;j<site_count;j++){unsigned char byte;if(write_byte(sites[j],originals[j])&&read_at(process,sites[j],&byte,1)&&byte==originals[j])n++;}return n;}
static void dump(FILE*f,const char*key,uint32_t address,unsigned count){unsigned char bytes[256];fprintf(f,",\"%s_address\":%u,\"%s_hex\":",key,address,key);if(!address||count>256||!read_at(process,address,bytes,count)){fputs("null",f);return;}fputc('"',f);for(unsigned j=0;j<count;j++)fprintf(f,"%02x",bytes[j]);fputc('"',f);}
static volatile unsigned fixture_value;
__attribute__((noinline)) static void fixture_a(void){fixture_value+=1;}
__attribute__((noinline)) static void fixture_b(void){fixture_value+=2;}
__attribute__((noinline)) static void fixture_c(void){fixture_value+=3;}
__attribute__((noinline)) static void fixture_d(void){fixture_value+=4;}
int main(int argc,char**argv){
if(argc==2&&!strcmp(argv[1],"--fixture-child")){Sleep(500);for(unsigned j=0;j<10;j++){fixture_a();fixture_b();fixture_c();fixture_d();}return fixture_value==100?0:1;}
int self=argc==3&&!strcmp(argv[1],"--self-test");char pid_text[32],tid_text[32];char*args[5];PROCESS_INFORMATION child={0};
if(self){site_count=4;char own[MAX_PATH],command[MAX_PATH+64];GetModuleFileNameA(NULL,own,sizeof(own));snprintf(command,sizeof(command),"\"%s\" --fixture-child",own);STARTUPINFOA startup={0};startup.cb=sizeof(startup);if(!CreateProcessA(own,command,NULL,NULL,FALSE,CREATE_SUSPENDED,NULL,NULL,&startup,&child))return 20;snprintf(pid_text,sizeof(pid_text),"%lu",child.dwProcessId);snprintf(tid_text,sizeof(tid_text),"%lu",child.dwThreadId);args[0]=argv[0];args[1]=pid_text;args[2]=tid_text;args[3]=argv[2];args[4]="Z:\\tmp\\cm-recovery-self-stop-unused";argv=args;argc=5;sites[0]=(uint32_t)fixture_a;sites[1]=(uint32_t)fixture_b;sites[2]=(uint32_t)fixture_c;sites[3]=(uint32_t)fixture_d;}
int fixture=argc==7&&!strcmp(argv[5],"--original-fixture");if(argc!=5&&!fixture)return 1;DWORD pid=strtoul(argv[1],NULL,0),tid=strtoul(argv[2],NULL,0);if(fixture&&tid==0){HANDLE snap=CreateToolhelp32Snapshot(TH32CS_SNAPTHREAD,0);THREADENTRY32 item={0};item.dwSize=sizeof(item);if(Thread32First(snap,&item))do{if(item.th32OwnerProcessID==pid){tid=item.th32ThreadID;break;}}while(Thread32Next(snap,&item));CloseHandle(snap);if(!tid)return 26;}
process=OpenProcess(PROCESS_ALL_ACCESS,FALSE,pid);if(!process)return 2;
char path[4096]={0};if(!GetModuleFileNameExA(process,NULL,path,sizeof(path)-1)||(!self&&!fixture&&_stricmp(path,"Z:\\Users\\pushupek\\Side Projects\\cm-01-02\\build\\runtime-game\\cm0102.exe")&&_stricmp(path,"Y:\\Side Projects\\cm-01-02\\build\\runtime-game\\cm0102.exe")))return 3;
unsigned char expected[]={0x83,0x8b,0x51,0x50,0x8a,0x83,0x50,0x8a,0x50,0x83,0x83,0x50,0x83,0x83,0x85,0x84,0xf};if(fixture){action_image_base=strtoul(argv[6],NULL,0);for(unsigned j=0;j<site_count;j++)sites[j]=action_va(sites[j]);if(!strstr(path,"first_risk_fixture.exe"))return 25;expected[1]=0xe9;}if(self)for(unsigned j=0;j<site_count;j++)expected[j]=*(unsigned char*)sites[j];for(unsigned j=0;j<site_count;j++)if(!read_at(process,sites[j],originals+j,1)||originals[j]!=expected[j]){fprintf(stderr,"fingerprint %x byte %x\n",sites[j],originals[j]);return 4;}
if(!self){char binary[4096];snprintf(binary,sizeof(binary),"%s.cases.bin",argv[3]);snprintf(action_table_path,sizeof(action_table_path),"%s.table.bin",argv[3]);snprintf(action_inputs_path,sizeof(action_inputs_path),"%s.inputs.bin",argv[3]);action_inputs=fopen(action_inputs_path,"wb");if(!action_inputs)return 31;action_binary=fopen(binary,"wb");if(!action_binary||sizeof(ActionRow)!=1322)return 21;uint32_t hdr[]={0x314c5246,0,1322};if(fwrite(hdr,sizeof(hdr),1,action_binary)!=1)return 22;}
FILE*f=fopen(argv[3],"w");if(!f)return 5;if(!DebugActiveProcess(pid)){fprintf(stderr,"attach %lu\n",GetLastError());return 6;}DebugSetProcessKillOnExit(FALSE);if(self){ResumeThread(child.hThread);CloseHandle(child.hThread);CloseHandle(child.hProcess);}
int error=0,armed=0,initial=0,pending=-1;unsigned hits=0;ULONGLONG start=GetTickCount64();
int stopping=0;unsigned restored=0,exceptions_seen=0;
int stop_break_requested=0;
while(1){
if(GetTickCount64()-start>=180000||GetFileAttributesA(argv[4])!=INVALID_FILE_ATTRIBUTES)stopping=1;
/* Acquire a debug event before touching executable pages on a running target. */
if(stopping&&restored!=site_count&&!stop_break_requested){if(!DebugBreakProcess(process)){error=33;break;}stop_break_requested=1;}
DEBUG_EVENT event={0};if(!WaitForDebugEvent(&event,200)){if(GetLastError()!=ERROR_SEM_TIMEOUT){error=7;break;}if(stopping&&restored==site_count)break;continue;}DWORD continuation=DBG_CONTINUE;
if(event.dwDebugEventCode==CREATE_PROCESS_DEBUG_EVENT){if(event.u.CreateProcessInfo.hFile)CloseHandle(event.u.CreateProcessInfo.hFile);if(event.u.CreateProcessInfo.hThread)CloseHandle(event.u.CreateProcessInfo.hThread);if(event.u.CreateProcessInfo.hProcess)CloseHandle(event.u.CreateProcessInfo.hProcess);}
else if(event.dwDebugEventCode==CREATE_THREAD_DEBUG_EVENT){if(event.u.CreateThread.hThread)CloseHandle(event.u.CreateThread.hThread);}
else if(event.dwDebugEventCode==LOAD_DLL_DEBUG_EVENT){if(event.u.LoadDll.hFile)CloseHandle(event.u.LoadDll.hFile);}
else if(event.dwDebugEventCode==EXIT_PROCESS_DEBUG_EVENT){fprintf(f,"{\"event\":\"process_exit\",\"code\":%lu,\"pending\":%d,\"active\":%u}\n",event.u.ExitProcess.dwExitCode,pending,action_active);fflush(f);error=self?0:8;ContinueDebugEvent(event.dwProcessId,event.dwThreadId,DBG_CONTINUE);break;}
else if(event.dwDebugEventCode==EXCEPTION_DEBUG_EVENT){DWORD code=event.u.Exception.ExceptionRecord.ExceptionCode;uint32_t addr=(uint32_t)event.u.Exception.ExceptionRecord.ExceptionAddress;int point=-1;for(unsigned j=0;j<site_count;j++)if(addr==sites[j])point=j;
HANDLE thread=OpenThread(THREAD_GET_CONTEXT|THREAD_SET_CONTEXT,FALSE,event.dwThreadId);CONTEXT c={0};c.ContextFlags=CONTEXT_FULL|CONTEXT_FLOATING_POINT;
if(stopping&&code==EXCEPTION_BREAKPOINT&&point>=0){if(!thread||!GetThreadContext(thread,&c))error=27;else{c.Eip=sites[point];c.EFlags&=~0x100;if(!SetThreadContext(thread,&c))error=28;}pending=-1;}
else if(stopping&&code==EXCEPTION_BREAKPOINT&&point<0){/* Requested wake-up, no new instrumentation. */}
else if(code==EXCEPTION_BREAKPOINT&&!initial&&point<0){initial=1;for(unsigned j=0;j<site_count;j++)if((self||j!=2)&&!write_byte(sites[j],0xcc))error=9;armed=!error;fputs("{\"event\":\"armed\"}\n",f);fflush(f);}
else if(code==EXCEPTION_BREAKPOINT&&point>=0&&armed){if(event.dwThreadId!=tid||pending>=0||!thread||!GetThreadContext(thread,&c)){error=10;if(thread&&GetThreadContext(thread,&c)){c.Eip=sites[point];c.EFlags&=~0x100;SetThreadContext(thread,&c);}}else{
if(!self&&!action_hit(point,&c))error=23;
fprintf(f,"{\"event\":\"entry\",\"sequence\":%u,\"site\":%u,\"completed\":%u}\n",hits++,sites[point],action_completed);fflush(f);
if(!write_byte(sites[point],originals[point]))error=12;c.Eip=sites[point];c.EFlags|=0x100;if(!SetThreadContext(thread,&c))error=13;pending=point;
}}
else if(code==EXCEPTION_SINGLE_STEP&&pending>=0&&event.dwThreadId==tid){if(!thread||!GetThreadContext(thread,&c))error=14;else{c.EFlags&=~0x100;if(!SetThreadContext(thread,&c)||(!stopping&&!write_byte(sites[pending],0xcc)))error=15;pending=-1;}}
else {
exceptions_seen++;
EXCEPTION_RECORD *record=&event.u.Exception.ExceptionRecord;
MEMORY_BASIC_INFORMATION memory={0};
SIZE_T queried=VirtualQueryEx(process,(void*)addr,&memory,sizeof(memory));
int context_ok=thread&&GetThreadContext(thread,&c);
fprintf(f,"{\"event\":\"exception\",\"code\":%lu,\"address\":%u,\"first_chance\":%lu,\"thread\":%lu,\"pending\":%d,\"operation\":%lu,\"fault_address\":%lu,\"page_query_ok\":%s,\"page_base\":%lu,\"page_protect\":%lu,\"page_state\":%lu,\"context_ok\":%s,\"eip\":%lu,\"esp\":%lu,\"eflags\":%lu",code,addr,event.u.Exception.dwFirstChance,event.dwThreadId,pending,record->NumberParameters>0?(DWORD)record->ExceptionInformation[0]:0,record->NumberParameters>1?(DWORD)record->ExceptionInformation[1]:0,queried?"true":"false",(DWORD)memory.BaseAddress,memory.Protect,memory.State,context_ok?"true":"false",c.Eip,c.Esp,c.EFlags);
dump(f,"fault_bytes",addr,16);if(context_ok)dump(f,"fault_stack",c.Esp,64);
fputs("}\n",f);fflush(f);
if(!event.u.Exception.dwFirstChance)error=32;
continuation=DBG_EXCEPTION_NOT_HANDLED;
}if(thread)CloseHandle(thread);}
if(error||(self&&hits==40)||(!self&&action_completed>=32))stopping=1;
if(stopping){restored=restore_points();if(pending>=0){HANDLE t=OpenThread(THREAD_GET_CONTEXT|THREAD_SET_CONTEXT,FALSE,tid);CONTEXT control={0};control.ContextFlags=CONTEXT_CONTROL;if(!t||!GetThreadContext(t,&control))error=29;else{control.EFlags&=~0x100;if(!SetThreadContext(t,&control))error=30;}if(t)CloseHandle(t);pending=-1;}}
if(!ContinueDebugEvent(event.dwProcessId,event.dwThreadId,continuation)){error=16;break;}
}
/* Instructions are restored while the final event is still held. A quiet
 * debug wait drains any already queued breakpoint before detach. */
int detached=DebugActiveProcessStop(pid);fprintf(f,"{\"event\":\"finished\",\"hits\":%u,\"restored\":%u,\"detached\":%s,\"error\":%d,\"skipped_contexts\":%u,\"exceptions_seen\":%u}\n",hits,restored,detached?"true":"false",error,action_skipped,exceptions_seen);fclose(f);if(!self){if(fseek(action_binary,4,SEEK_SET)||fwrite(&action_completed,4,1,action_binary)!=1||fclose(action_binary)||fclose(action_inputs))error=24;}CloseHandle(process);return error||restored!=site_count||!detached?19:0;}
