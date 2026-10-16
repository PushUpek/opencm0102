/* Execution breakpoints in a child process launched under a debugger.
 * Software mode temporarily patches process memory and restores instructions.
 * No EXE file patching, injected thread or remote function call. */
#define main startup_probe_main
#include "main.c"
#undef main
static volatile unsigned fixture_total;
__attribute__((noinline)) unsigned fixture_inner(unsigned bound){fixture_total+=bound;return bound+7;}
__attribute__((noinline)) unsigned fixture_outer(unsigned value){unsigned a=fixture_inner(50),b=fixture_inner(20),c=fixture_inner(25);return value+a+b+c;}
static uint32_t points[4];
static int software,is_game;static HANDLE target_process;static unsigned char saved_bytes[4];static int saved[4];
typedef struct {DWORD tid;int point;} Pending;
static Pending pending[64];
static int patch_byte(uint32_t address,unsigned char value) {
 DWORD old,ignored;SIZE_T wrote=0;
 if(!VirtualProtectEx(target_process,(void *)address,1,PAGE_EXECUTE_READWRITE,&old))return 0;
 int ok=WriteProcessMemory(target_process,(void *)address,&value,1,&wrote)&&wrote==1;
 if(!FlushInstructionCache(target_process,(void *)address,1))ok=0;
 if(!VirtualProtectEx(target_process,(void *)address,1,old,&ignored))ok=0;
 return ok;
}
static Pending *pending_for(DWORD tid){for(int i=0;i<64;i++)if(pending[i].tid==tid)return &pending[i];for(int i=0;i<64;i++)if(!pending[i].tid){pending[i].tid=tid;pending[i].point=-1;return &pending[i];}return NULL;}
static void clear_pending(void) {
 for(int i=0;i<64;i++)if(pending[i].tid && pending[i].point>=0) {
  HANDLE thread=OpenThread(THREAD_GET_CONTEXT|THREAD_SET_CONTEXT,FALSE,pending[i].tid);
  if(thread){CONTEXT c={0};c.ContextFlags=CONTEXT_CONTROL;if(GetThreadContext(thread,&c)){c.EFlags&=~0x100;SetThreadContext(thread,&c);}CloseHandle(thread);}
  pending[i].point=-1;
 }
}
static int debug_context(HANDLE thread,int enabled,int suspended) {
 if(suspended && SuspendThread(thread)==(DWORD)-1)return 0;
 if(software) {
  int ok=1;
  for(int i=0;i<4;i++)if(points[i]) {
   if(enabled && !saved[i]){if(!read_at(target_process,points[i],saved_bytes+i,1)){ok=0;break;}if(is_game){const unsigned char expected[]={0x83,0x83,0x51,0x5f};if(saved_bytes[i]!=expected[i]){ok=0;break;}}saved[i]=1;}
   if(saved[i] && !patch_byte(points[i],enabled?0xcc:saved_bytes[i])){ok=0;break;}
   if(saved[i]){unsigned char observed;if(!read_at(target_process,points[i],&observed,1) || observed!=(enabled?0xcc:saved_bytes[i])){ok=0;break;}}
  }
  if(suspended && ResumeThread(thread)==(DWORD)-1)ok=0;
  return ok;
 }
 CONTEXT c={0};c.ContextFlags=CONTEXT_DEBUG_REGISTERS;
 int ok=GetThreadContext(thread,&c);
 if(ok){c.Dr0=enabled?points[0]:0;c.Dr1=enabled?points[1]:0;c.Dr2=enabled?points[2]:0;c.Dr3=enabled?points[3]:0;c.Dr6=0;c.Dr7=enabled?0x55:0;ok=SetThreadContext(thread,&c);}
 if(suspended && ResumeThread(thread)==(DWORD)-1)ok=0;
 return ok;
}
static int random_state(HANDLE process,uint32_t *state){return read_at(process,0xad6c30,state,4)&&read_at(process,0xde1f60,state+1,4)&&read_at(process,0xde1f5c,state+2,4);}

__attribute__((noinline)) int fixture_period(int result) {
 fixture_inner(50);fixture_outer(1);return result;
}
static int period_fields(FILE *out,HANDLE process,uint32_t match) {
 unsigned char b[0x3a];if(!read_at(process,match+0x8e9e,b,sizeof(b)))return 0;
 fputs(",\"fields_hex\":\"",out);for(unsigned i=0;i<sizeof(b);i++)fprintf(out,"%02x",b[i]);fputs("\"",out);return 1;
}
int main(int argc,char **argv) {
 if(argc==2 && !strcmp(argv[1],"--period-fixture")) {
  unsigned short cw=0x27f;__asm__ volatile("fldcw %0"::"m"(cw));
  int sum=0;for(int i=0;i<3;i++)sum+=fixture_period(i==2);
  return sum==1 && fixture_total==435?0:9;
 }
 int self=argc==3 && !strcmp(argv[1],"--self-test");
 if(!self && (argc!=8 || strcmp(argv[1],"--attach-period")))return 1;
 const char *arm=self?NULL:argv[4],*output=self?argv[2]:argv[5];
 unsigned boundary=self?0:strtoul(argv[6],NULL,0);
 if(!self && ((boundary!=495 && boundary!=990) || strcmp(argv[7],"confirmed-isolated-copy") || GetFileAttributesA(arm)!=INVALID_FILE_ATTRIBUTES))return 2;
 software=1;is_game=0; /* Separate exact expected-byte checks below. */
 STARTUPINFOA start={0};start.cb=sizeof(start);PROCESS_INFORMATION child={0};
 if(self) {
  char exe[4096],command[8192];if(!GetModuleFileNameA(NULL,exe,sizeof(exe)))return 3;
  snprintf(command,sizeof(command),"\"%s\" --period-fixture",exe);
  if(!CreateProcessA(exe,command,NULL,NULL,FALSE,CREATE_SUSPENDED,NULL,NULL,&start,&child))return 3;
  if(!DebugActiveProcess(child.dwProcessId) || ResumeThread(child.hThread)==(DWORD)-1)return 3;
  points[0]=(uint32_t)fixture_period;points[1]=(uint32_t)fixture_inner;points[2]=(uint32_t)fixture_outer;points[3]=0;
 } else {
  child.dwProcessId=strtoul(argv[2],NULL,0);child.dwThreadId=strtoul(argv[3],NULL,0);
  child.hProcess=OpenProcess(PROCESS_QUERY_INFORMATION|PROCESS_VM_READ|PROCESS_VM_WRITE|PROCESS_VM_OPERATION,FALSE,child.dwProcessId);
  child.hThread=OpenThread(THREAD_GET_CONTEXT|THREAD_SET_CONTEXT|THREAD_SUSPEND_RESUME|THREAD_QUERY_INFORMATION,FALSE,child.dwThreadId);
  char module[4096]={0},directory[4096]={0};uint32_t basic[6]={0},parameters=0;
  FARPROC procedure=GetProcAddress(GetModuleHandleA("ntdll.dll"),"NtQueryInformationProcess");QueryInfo query;memcpy(&query,&procedure,sizeof(query));
  if(!child.hProcess || !child.hThread || GetProcessIdOfThread(child.hThread)!=child.dwProcessId ||
    !GetModuleFileNameExA(child.hProcess,NULL,module,sizeof(module)-1) ||
    _stricmp(module,"Z:\\Users\\pushupek\\Side Projects\\cm-01-02\\build\\runtime-game\\cm0102.exe") ||
    !query || query(child.hProcess,0,basic,sizeof(basic),NULL)!=0 || !read_at(child.hProcess,basic[1]+0x10,&parameters,4) ||
    !unicode_at(child.hProcess,parameters+0x24,directory,sizeof(directory)) ||
    _stricmp(directory,"Z:\\Users\\pushupek\\Side Projects\\cm-01-02\\build\\runtime-game\\"))return 4;
  points[0]=0x6bd930;points[1]=0x90cfc0;points[2]=0x6eecb0;points[3]=0x6b9eed;
  unsigned char expected[4]={0x51,0x51,0x83,0x0f},observed;
  for(int i=0;i<4;i++)if(!read_at(child.hProcess,points[i],&observed,1) || observed!=expected[i])return 4;
  if(!DebugActiveProcess(child.dwProcessId))return 4;
 }
 target_process=child.hProcess;DebugSetProcessKillOnExit(FALSE);
 FILE *out=fopen(output,"wb");if(!out)return 5;
 fprintf(out,"{\"event\":\"started\",\"pid\":%lu,\"tid\":%lu,\"self_test\":%s,\"boundary\":%u}\n",child.dwProcessId,child.dwThreadId,self?"true":"false",boundary);fflush(out);
 int armed=self,initial=0,done=0,error=0,active=0;unsigned completed=0,entry_boundary=0,hits=0;uint32_t match=0;
 ULONGLONG begin=GetTickCount64();DWORD exit_code=0;
 char stop[4096]={0};if(!self)snprintf(stop,sizeof(stop),"%s.stop",arm);
 while(!done && GetTickCount64()-begin<1200000) {
  DEBUG_EVENT e={0};
  if(!WaitForDebugEvent(&e,250)) {
   if(GetLastError()!=ERROR_SEM_TIMEOUT){error=6;break;}
   if(!self && !active && GetFileAttributesA(stop)!=INVALID_FILE_ATTRIBUTES){done=1;break;}
   if(!armed && GetFileAttributesA(arm)!=INVALID_FILE_ATTRIBUTES) {
    if(!debug_context(child.hThread,1,1)){error=7;break;}
    armed=1;fputs("{\"event\":\"armed\"}\n",out);fflush(out);
   }
   continue;
  }
  DWORD continuation=DBG_CONTINUE;
  if(e.dwDebugEventCode==CREATE_PROCESS_DEBUG_EVENT) {
   if(e.u.CreateProcessInfo.hFile)CloseHandle(e.u.CreateProcessInfo.hFile);
   if(armed && !debug_context(child.hThread,1,0)){error=8;done=1;}
  } else if(e.dwDebugEventCode==LOAD_DLL_DEBUG_EVENT) {
   if(e.u.LoadDll.hFile)CloseHandle(e.u.LoadDll.hFile);
  } else if(e.dwDebugEventCode==EXIT_PROCESS_DEBUG_EVENT) {
   exit_code=e.u.ExitProcess.dwExitCode;done=1;
  } else if(e.dwDebugEventCode==EXCEPTION_DEBUG_EVENT) {
   DWORD exception=e.u.Exception.ExceptionRecord.ExceptionCode;
   if(exception==EXCEPTION_BREAKPOINT && (!initial || e.u.Exception.ExceptionRecord.ExceptionAddress==
     (void *)GetProcAddress(GetModuleHandleA("ntdll.dll"),"DbgBreakPoint"))) {
    initial=1;if(armed && !debug_context(child.hThread,1,0)){error=9;done=1;}
   } else if(exception==EXCEPTION_SINGLE_STEP && armed) {
    HANDLE t=OpenThread(THREAD_GET_CONTEXT|THREAD_SET_CONTEXT,FALSE,e.dwThreadId);Pending *p=pending_for(e.dwThreadId);
    CONTEXT c={0};c.ContextFlags=CONTEXT_CONTROL;
    if(!t || !p || p->point<0 || !GetThreadContext(t,&c) || !patch_byte(points[p->point],0xcc)){error=10;done=1;}
    else {c.EFlags&=~0x100;if(!SetThreadContext(t,&c)){error=11;done=1;}p->point=-1;}
    if(t)CloseHandle(t);
   } else if(exception==EXCEPTION_BREAKPOINT && armed) {
    HANDLE t=OpenThread(THREAD_GET_CONTEXT|THREAD_SET_CONTEXT,FALSE,e.dwThreadId);CONTEXT c={0};c.ContextFlags=CONTEXT_FULL|CONTEXT_FLOATING_POINT;
    if(!t || !GetThreadContext(t,&c)){error=12;done=1;}
    else {
     int point=-1;for(int i=0;i<4;i++)if(points[i] && c.Eip==points[i]+1)point=i;
     if(point<0){error=13;done=1;}
     else {
      uint32_t stack[3]={0};if(!read_at(child.hProcess,c.Esp,stack,sizeof(stack))){error=14;done=1;}
      else if(e.dwThreadId==child.dwThreadId) {
       uint32_t state[3]={0};
       if(!self && !random_state(child.hProcess,state)){error=15;done=1;}
       else if(point==0) {
        if(active){error=16;done=1;}
        else {
         if(self && !points[3]) {points[3]=stack[0];if(!debug_context(child.hThread,1,0)){error=17;done=1;}}
         if(stack[0]!=points[3]){error=18;done=1;}
         else {
          active=1;match=c.Ecx;int16_t fields[3]={0};
          if(!self && !read_at(child.hProcess,match+0x8ed0,fields,sizeof(fields))){error=19;done=1;}
          else {
           entry_boundary=self?0:(unsigned)(uint16_t)fields[2];
           fprintf(out,"{\"event\":\"period_entry\",\"call\":%u,\"match\":%lu,\"cw\":%lu,\"state\":[%lu,%lu,%lu]",completed,(unsigned long)match,c.FloatSave.ControlWord&65535,(unsigned long)state[0],(unsigned long)state[1],(unsigned long)state[2]);
           if(!self && !period_fields(out,child.hProcess,match)){error=20;done=1;}fputs("}\n",out);
          }
         }
        }
       } else if(active && point==1) {
        fprintf(out,"{\"event\":\"bounded_entry\",\"call\":%u,\"return\":%lu,\"bound\":%ld,\"cw\":%lu,\"state\":[%lu,%lu,%lu]}\n",completed,(unsigned long)stack[0],(long)(int32_t)stack[1],c.FloatSave.ControlWord&65535,(unsigned long)state[0],(unsigned long)state[1],(unsigned long)state[2]);hits++;
       } else if(active && point==2) {
        fprintf(out,"{\"event\":\"refresh_entry\",\"call\":%u,\"object\":%lu,\"update\":%lu,\"cw\":%lu}\n",completed,(unsigned long)c.Ecx,(unsigned long)(stack[1]&255),c.FloatSave.ControlWord&65535);
       } else if(active && point==3) {
        unsigned result=c.Eax&255;
        fprintf(out,"{\"event\":\"period_exit\",\"call\":%u,\"result\":%u,\"cw\":%lu,\"state\":[%lu,%lu,%lu]",completed,result,c.FloatSave.ControlWord&65535,(unsigned long)state[0],(unsigned long)state[1],(unsigned long)state[2]);
        if(!self && !period_fields(out,child.hProcess,match)){error=20;done=1;}fputs("}\n",out);
        active=0;completed++;if((self && result==1) || (!self && entry_boundary==boundary && result!=0))done=1;
       }
      }
      Pending *p=pending_for(e.dwThreadId);
      if(!p || !patch_byte(points[point],saved_bytes[point])){error=21;done=1;}
      else {p->point=point;c.Eip=points[point];if(!done)c.EFlags|=0x100;else c.EFlags&=~0x100;}
      if(!SetThreadContext(t,&c)){error=22;done=1;}
     }
    }
    if(t)CloseHandle(t);
    fflush(out);
   } else {continuation=DBG_EXCEPTION_NOT_HANDLED;if(!e.u.Exception.dwFirstChance){error=23;done=1;}}
  }
  if(done && e.dwDebugEventCode!=EXIT_PROCESS_DEBUG_EVENT){debug_context(child.hThread,0,0);clear_pending();}
  if(!ContinueDebugEvent(e.dwProcessId,e.dwThreadId,continuation)){error=24;break;}
 }
 if(!done && !error)error=25;
 if(!debug_context(child.hThread,0,1) && !error)error=26;
 if(!DebugActiveProcessStop(child.dwProcessId) && !error)error=27;
 if(self){if(WaitForSingleObject(child.hProcess,10000)!=WAIT_OBJECT_0)error=28;else GetExitCodeProcess(child.hProcess,&exit_code);}
 fprintf(out,"{\"event\":\"finished\",\"error\":%d,\"completed\":%u,\"bounded_hits\":%u,\"exit_code\":%lu}\n",error,completed,hits,exit_code);
 fclose(out);CloseHandle(child.hThread);CloseHandle(child.hProcess);return error?error:self?(completed==3 && hits==12 && exit_code==0?0:29):0;
}
