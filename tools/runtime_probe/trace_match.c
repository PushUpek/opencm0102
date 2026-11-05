/* Execution breakpoints in a child process launched under a debugger.
 * Software mode temporarily patches process memory and restores instructions.
 * No EXE file patching, injected thread or remote function call. */
#define main startup_probe_main
#include "main.c"
#undef main
static volatile unsigned fixture_total;
__attribute__((noinline)) unsigned fixture_inner(unsigned bound){fixture_total+=bound;return bound+7;}
__attribute__((noinline)) unsigned fixture_outer(unsigned value){unsigned a=fixture_inner(50),b=fixture_inner(20),c=fixture_inner(25);return value+a+b+c;}
#ifndef CM_TRACE_POINT_COUNT
#define CM_TRACE_POINT_COUNT 4
#endif
static uint32_t points[CM_TRACE_POINT_COUNT];
static int software,is_game;static HANDLE target_process;
static unsigned char saved_bytes[CM_TRACE_POINT_COUNT];static int saved[CM_TRACE_POINT_COUNT];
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
  for(int i=0;i<CM_TRACE_POINT_COUNT;i++)if(points[i]) {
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
#ifndef CM_CAPTURE_OBSERVER
#define CM_CAPTURE_OBSERVER(phase, object, match) 1
#endif

static int dump_player(FILE *out,const char *phase,unsigned call,uint32_t object) {
 unsigned char player[0x1a2];if(!read_at(target_process,object,player,sizeof(player)))return 0;
 fprintf(out,"{\"event\":\"player_bytes\",\"phase\":\"%s\",\"call\":%u,\"hex\":\"",phase,call);
 for(unsigned i=0;i<sizeof(player);i++)fprintf(out,"%02x",player[i]);
 fputs("\"}\n",out);return 1;
}
#ifndef CM_TRACE_MAIN
#define CM_TRACE_MAIN main
#endif
int CM_TRACE_MAIN(int argc,char **argv) {
 if(argc==2 && !strcmp(argv[1],"--fixture-child")) {
  unsigned short cw=0x027f;__asm__ volatile("fldcw %0"::"m"(cw));
  unsigned sum=0;for(unsigned i=1;i<=4;i++)sum+=fixture_outer(i);
  return sum==474 && fixture_total==380?0:9;
 }
 int attach_self=argc==3 && !strcmp(argv[1],"--self-test-software-attach");
 int attach_game=argc==8 && !strcmp(argv[1],"--attach-software");
 int detach_self=(argc==3 && !strcmp(argv[1],"--self-test-software-detach")) || attach_self;
 int self=argc==3 && (!strcmp(argv[1],"--self-test") || !strcmp(argv[1],"--self-test-software") || detach_self);
 software=(self && strcmp(argv[1],"--self-test")) || attach_game || (!self && argc==8 && !strcmp(argv[1],"--launch-software"));
 is_game=!self;
 if(!self && !attach_game && (argc!=8 || (strcmp(argv[1],"--launch") && strcmp(argv[1],"--launch-software"))))return 1;
 char exe[4096],command[8192];const char *cwd=NULL,*arm=NULL,*output;unsigned limit=0;
 if(self) {
  if(!GetModuleFileNameA(NULL,exe,sizeof(exe)))return 2;
  snprintf(command,sizeof(command),"\"%s\" --fixture-child",exe);output=argv[2];
  points[0]=(uint32_t)fixture_outer;points[1]=(uint32_t)fixture_inner;
 } else if(attach_game) {
  arm=argv[4];output=argv[5];limit=strtoul(argv[6],NULL,0);
  if(!limit || limit>200 || strcmp(argv[7],"confirmed-isolated-copy") || GetFileAttributesA(arm)!=INVALID_FILE_ATTRIBUTES)return 2;
  points[0]=0x6eecb0;points[1]=0x6ec010;points[2]=0x90cfc0;points[3]=0x6f05be;
 } else {
  if(strlen(argv[2])>=sizeof(exe))return 2;
  strcpy(exe,argv[2]);cwd=argv[3];arm=argv[4];output=argv[5];
  limit=strtoul(argv[6],NULL,0);if(!limit || limit>200 || strcmp(argv[7],"confirmed-isolated-copy"))return 2;
  if(GetFileAttributesA(arm)!=INVALID_FILE_ATTRIBUTES){fprintf(stderr,"stale arm file\n");return 2;}
  snprintf(command,sizeof(command),"\"%s\" -windowed -seed 12345 -nonetwork",exe);
  points[0]=0x6eecb0;points[1]=0x6ec010;points[2]=0x90cfc0;points[3]=0x6f05be;
 }
 FILE *out=fopen(output,"wb");if(!out)return 3;
 STARTUPINFOA start={0};start.cb=sizeof(start);PROCESS_INFORMATION child={0};
 if(attach_game) {
  child.dwProcessId=strtoul(argv[2],NULL,0);child.dwThreadId=strtoul(argv[3],NULL,0);
  child.hProcess=OpenProcess(PROCESS_QUERY_INFORMATION|PROCESS_VM_READ|PROCESS_VM_WRITE|PROCESS_VM_OPERATION,FALSE,child.dwProcessId);
  child.hThread=OpenThread(THREAD_GET_CONTEXT|THREAD_SET_CONTEXT|THREAD_SUSPEND_RESUME|THREAD_QUERY_INFORMATION,FALSE,child.dwThreadId);
  char module[4096]={0},directory[4096]={0};uint32_t basic[6]={0},parameters=0;
  FARPROC procedure=GetProcAddress(GetModuleHandleA("ntdll.dll"),"NtQueryInformationProcess");QueryInfo query;memcpy(&query,&procedure,sizeof(query));
  const char *expected="Z:\\Users\\pushupek\\Side Projects\\cm-01-02\\build\\runtime-game\\cm0102.exe";
  const char *expected_cwd="Z:\\Users\\pushupek\\Side Projects\\cm-01-02\\build\\runtime-game\\";
  if(!child.hProcess || !child.hThread || GetProcessIdOfThread(child.hThread)!=child.dwProcessId ||
     !GetModuleFileNameExA(child.hProcess,NULL,module,sizeof(module)-1) || _stricmp(module,expected) ||
     !query || query(child.hProcess,0,basic,sizeof(basic),NULL)!=0 || !read_at(child.hProcess,basic[1]+0x10,&parameters,4) ||
     !unicode_at(child.hProcess,parameters+0x24,directory,sizeof(directory)) || _stricmp(directory,expected_cwd) ||
     !DebugActiveProcess(child.dwProcessId)){fclose(out);return 4;}
 } else {
  if(!CreateProcessA(exe,command,NULL,NULL,FALSE,attach_self?CREATE_SUSPENDED:DEBUG_ONLY_THIS_PROCESS,NULL,cwd,&start,&child)){fclose(out);return 4;}
  if(attach_self && (!DebugActiveProcess(child.dwProcessId) || ResumeThread(child.hThread)==(DWORD)-1)){TerminateProcess(child.hProcess,4);fclose(out);return 4;}
 }
 target_process=child.hProcess;
 DebugSetProcessKillOnExit(FALSE);
 fprintf(out,"{\"event\":\"started\",\"pid\":%lu,\"tid\":%lu,\"self_test\":%s}\n",child.dwProcessId,child.dwThreadId,self?"true":"false");fflush(out);
 int armed=self,initial_break=0,done=0,error=0,active=0;unsigned hits=0,completed=0;DWORD exit_code=0;
 uint32_t object=0,match=0;ULONGLONG begin=GetTickCount64();
 while(!done && GetTickCount64()-begin<1800000) {
  DEBUG_EVENT event={0};
  if(!WaitForDebugEvent(&event,250)) {
   if(GetLastError()!=ERROR_SEM_TIMEOUT){error=5;break;}
   if(!armed && GetFileAttributesA(arm)!=INVALID_FILE_ATTRIBUTES) {
    if(!debug_context(child.hThread,1,1)){error=6;break;}
    armed=1;fprintf(out,"{\"event\":\"armed\"}\n");fflush(out);
   }
   continue;
  }
  DWORD continuation=DBG_CONTINUE;
  if(event.dwDebugEventCode==CREATE_PROCESS_DEBUG_EVENT) {
   if(event.u.CreateProcessInfo.hFile)CloseHandle(event.u.CreateProcessInfo.hFile);
   if(self && event.u.CreateProcessInfo.lpBaseOfImage!=GetModuleHandleA(NULL)){error=7;done=1;}
   if(armed && !debug_context(child.hThread,1,0)){error=8;done=1;}
  } else if(event.dwDebugEventCode==LOAD_DLL_DEBUG_EVENT) {
   if(event.u.LoadDll.hFile)CloseHandle(event.u.LoadDll.hFile);
  } else if(event.dwDebugEventCode==EXIT_PROCESS_DEBUG_EVENT) {
   exit_code=event.u.ExitProcess.dwExitCode;done=1;
  } else if(event.dwDebugEventCode==EXCEPTION_DEBUG_EVENT) {
   DWORD code=event.u.Exception.ExceptionRecord.ExceptionCode;
   if(code==EXCEPTION_BREAKPOINT && (!initial_break ||
      ((attach_self || attach_game) && event.u.Exception.ExceptionRecord.ExceptionAddress==
       (void *)GetProcAddress(GetModuleHandleA("ntdll.dll"),"DbgBreakPoint")))) {
    initial_break=1;if(armed && !debug_context(child.hThread,1,0)){error=22;done=1;}
   }
   else if(software && code==EXCEPTION_SINGLE_STEP && armed) {
    Pending *p=pending_for(event.dwThreadId);HANDLE thread=OpenThread(THREAD_GET_CONTEXT|THREAD_SET_CONTEXT,FALSE,event.dwThreadId);
    CONTEXT c={0};c.ContextFlags=CONTEXT_CONTROL;
    if(!p || p->point<0 || !thread || !GetThreadContext(thread,&c) || !patch_byte(points[p->point],0xcc)){error=23;done=1;}
    else {c.EFlags&=~0x100;if(!SetThreadContext(thread,&c)){error=24;done=1;}p->point=-1;}
    if(thread)CloseHandle(thread);
   }
   else if(((software && code==EXCEPTION_BREAKPOINT) || (!software && code==EXCEPTION_SINGLE_STEP)) && armed) {
    HANDLE thread=event.dwThreadId==child.dwThreadId?child.hThread:OpenThread(THREAD_GET_CONTEXT|THREAD_SET_CONTEXT,FALSE,event.dwThreadId);
    CONTEXT c={0};c.ContextFlags=CONTEXT_FULL|CONTEXT_FLOATING_POINT|CONTEXT_DEBUG_REGISTERS;
    if(!thread || !GetThreadContext(thread,&c)){error=9;done=1;}
    else {
     int point=-1;for(int i=0;i<4;i++)if(points[i] && c.Eip==points[i]+(software?1:0))point=i;
     if(point<0 || (!software && !(c.Dr6&15))){fprintf(out,"{\"event\":\"unexpected_break\",\"tid\":%lu,\"eip\":%lu,\"code\":%lu}\n",event.dwThreadId,c.Eip,code);error=10;done=1;}
     else {
      uint32_t stack[2]={0};int readable=read_at(child.hProcess,c.Esp,stack,sizeof(stack));
      if(self) {
       if(!readable){error=11;done=1;}
       else {fprintf(out,"{\"event\":\"fixture_hit\",\"point\":%d,\"arg\":%lu,\"cw\":%lu}\n",point,(unsigned long)stack[1],c.FloatSave.ControlWord&65535);hits++;if(detach_self && hits==16)done=1;}
      } else if(event.dwThreadId==child.dwThreadId) {
       uint32_t state[3];if(!random_state(child.hProcess,state)){error=12;done=1;}
       else if(point==0) {
        if(active){error=13;done=1;}
        object=c.Ecx;unsigned char player[0x1a2];
        if(!readable || !read_at(child.hProcess,object,player,sizeof(player))){error=14;done=1;}
        else {
         memcpy(&match,player+0x19e,4);uint32_t pointers[4];
         if(player[0x27]>1 || !read_at(child.hProcess,match+0x8ebc,pointers,sizeof(pointers)) || pointers[0]!=match+0x930f || pointers[1]!=match+0xabf2 || pointers[2]!=match+0x9330 || pointers[3]!=match+0xac13){error=15;done=1;}
         else if(player[0x19]>10){fprintf(out,"{\"event\":\"caller_skipped\",\"slot\":%d}\n",(signed char)player[0x19]);}
         else {active=1;fprintf(out,"{\"event\":\"caller_entry\",\"call\":%u,\"return\":%lu,\"object\":%lu,\"match\":%lu,\"side\":%u,\"slot\":%u,\"update\":%lu,\"cw\":%lu,\"state\":[%lu,%lu,%lu]}\n",completed,(unsigned long)stack[0],(unsigned long)object,(unsigned long)match,player[0x27],player[0x19],(unsigned long)(stack[1]&255),c.FloatSave.ControlWord&65535,(unsigned long)state[0],(unsigned long)state[1],(unsigned long)state[2]);if(attach_game && !dump_player(out,"entry",completed,object)){error=28;done=1;}fflush(out);if(attach_game && !CM_CAPTURE_OBSERVER("entry",object,match)){error=29;done=1;}}
        }
       } else if(active) {
        if(point==1)fprintf(out,"{\"event\":\"refresh_entry\",\"call\":%u,\"object\":%lu,\"cw\":%lu}\n",completed,(unsigned long)c.Ecx,c.FloatSave.ControlWord&65535);
        if(point==2 && readable)fprintf(out,"{\"event\":\"bounded_entry\",\"call\":%u,\"return\":%lu,\"bound\":%ld,\"cw\":%lu,\"state\":[%lu,%lu,%lu]}\n",completed,(unsigned long)stack[0],(long)(int32_t)stack[1],c.FloatSave.ControlWord&65535,(unsigned long)state[0],(unsigned long)state[1],(unsigned long)state[2]);
        if(point==3){if(attach_game && !dump_player(out,"exit",completed,object)){error=28;done=1;}fflush(out);if(attach_game && !CM_CAPTURE_OBSERVER("exit",object,match)){error=29;done=1;}fprintf(out,"{\"event\":\"caller_exit\",\"call\":%u,\"cw\":%lu,\"state\":[%lu,%lu,%lu]}\n",completed,c.FloatSave.ControlWord&65535,(unsigned long)state[0],(unsigned long)state[1],(unsigned long)state[2]);active=0;completed++;if(completed==limit)done=1;}
       }
      }
      if(software) {
       Pending *p=pending_for(event.dwThreadId);
       if(!p || !patch_byte(points[point],saved_bytes[point])){error=25;done=1;}
       else {p->point=point;c.Eip=points[point];if(!done)c.EFlags|=0x100;else c.EFlags&=~0x100;}
      } else {c.EFlags|=0x10000;c.Dr6=0;}
      if(!SetThreadContext(thread,&c)){error=16;done=1;}
     }
    }
    fflush(out);
    if(thread && thread!=child.hThread)CloseHandle(thread);
   } else {
    continuation=DBG_EXCEPTION_NOT_HANDLED;
    if(!event.u.Exception.dwFirstChance){fprintf(out,"{\"event\":\"unhandled_exception\",\"code\":%lu}\n",code);error=17;done=1;}
   }
  }
  if(done && event.dwDebugEventCode!=EXIT_PROCESS_DEBUG_EVENT){debug_context(child.hThread,0,0);clear_pending();}
  if(!ContinueDebugEvent(event.dwProcessId,event.dwThreadId,continuation)){error=18;break;}
 }
 if(!done && !error)error=19;
 if(!self || detach_self){debug_context(child.hThread,0,1);if(!DebugActiveProcessStop(child.dwProcessId) && !error)error=26;}
 if(detach_self){if(WaitForSingleObject(child.hProcess,10000)!=WAIT_OBJECT_0)error=27;else GetExitCodeProcess(child.hProcess,&exit_code);}
 fprintf(out,"{\"event\":\"finished\",\"error\":%d,\"fixture_hits\":%u,\"completed\":%u,\"exit_code\":%lu}\n",error,hits,completed,exit_code);fclose(out);
 CloseHandle(child.hThread);CloseHandle(child.hProcess);
 return error?error:self?(hits==16 && exit_code==0?0:20):(completed==limit?0:21);
}
