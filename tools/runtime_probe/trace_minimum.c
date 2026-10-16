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

__attribute__((noinline,thiscall)) long double minimum_fixture(void *p,int side,int x,int y,int busy){
 (void)p;(void)side;(void)y;(void)busy;fixture_total++;const float values[]={0.0f,5000.0f,1.41f,13.6f};return values[x%4];
}
__attribute__((noinline)) long double fixture_site_a(int i){return minimum_fixture(NULL,0,i,0,0);}
__attribute__((noinline)) long double fixture_site_b(int i){return minimum_fixture(NULL,1,i,0,1);}
static int player_fields(FILE *out,HANDLE process,uint32_t pointer) {
 unsigned char p[0x1a2];if(!read_at(process,pointer,p,sizeof(p)))return 0;
 uint32_t match=0,tactic=0;uint16_t word=0;int slot=(signed char)p[0x19];memcpy(&match,p+0x19e,4);
 if(match && slot>=0 && slot<=10) {
  if(p[0x27]>1 || !read_at(process,match+0x8ebc+p[0x27]*4,&tactic,4) || !read_at(process,tactic+slot*2,&word,2))return 0;
 }
 fprintf(out,"{\"identity\":%lu,\"slot\":%d,\"busy\":%u,\"x\":%d,\"y\":%d,\"tactical_word\":%u}",(unsigned long)pointer,slot,p[0x2b],(signed char)p[0x102],(signed char)p[0x103],word);return 1;
}

int main(int argc,char **argv) {
 if(argc==2 && !strcmp(argv[1],"--minimum-fixture")) {
  unsigned short cw=0x27f;__asm__ volatile("fldcw %0"::"m"(cw));
  volatile long double value=0;for(int i=0;i<16;i++){if(i>=8)__asm__ volatile("fld1");value=i&1?fixture_site_a(i):fixture_site_b(i);if(i>=8)__asm__ volatile("fstp %%st(0)":::"st");}
  (void)value;return fixture_total==16?0:9;
 }
 int self=argc==3 && !strcmp(argv[1],"--self-test");
 if(!self && (argc!=8 || strcmp(argv[1],"--attach-minimum")))return 1;
 const char *arm=self?NULL:argv[4],*output=self?argv[2]:argv[5];unsigned limit=self?16:strtoul(argv[6],NULL,0);
 if(!self && (!limit || limit>1000 || strcmp(argv[7],"confirmed-isolated-copy") || GetFileAttributesA(arm)!=INVALID_FILE_ATTRIBUTES))return 2;
 software=1;is_game=0;
 STARTUPINFOA start={0};start.cb=sizeof(start);PROCESS_INFORMATION child={0};
 if(self) {
  char exe[4096],command[8192];if(!GetModuleFileNameA(NULL,exe,sizeof(exe)))return 3;
  snprintf(command,sizeof(command),"\"%s\" --minimum-fixture",exe);
  if(!CreateProcessA(exe,command,NULL,NULL,FALSE,CREATE_SUSPENDED,NULL,NULL,&start,&child))return 3;
  if(!DebugActiveProcess(child.dwProcessId) || ResumeThread(child.hThread)==(DWORD)-1)return 3;
  points[0]=(uint32_t)minimum_fixture;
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
  unsigned char first;if(!read_at(child.hProcess,0x6c3950,&first,1) || first!=0x51)return 4;
  points[0]=0x6c3950;
  if(!DebugActiveProcess(child.dwProcessId))return 4;
 }
 target_process=child.hProcess;DebugSetProcessKillOnExit(FALSE);
 FILE *out=fopen(output,"wb");if(!out)return 5;
 fprintf(out,"{\"event\":\"started\",\"pid\":%lu,\"tid\":%lu,\"self_test\":%s}\n",child.dwProcessId,child.dwThreadId,self?"true":"false");fflush(out);
 int armed=self,initial=0,done=0,error=0,active=0;unsigned completed=0;DWORD exit_code=0;
 uint32_t state_before[3]={0};ULONGLONG begin=GetTickCount64();char stop[4200]={0};
 if(!self)snprintf(stop,sizeof(stop),"%s.stop",arm);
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
  } else if(e.dwDebugEventCode==EXIT_PROCESS_DEBUG_EVENT) {exit_code=e.u.ExitProcess.dwExitCode;done=1;
  } else if(e.dwDebugEventCode==EXCEPTION_DEBUG_EVENT) {
   DWORD exception=e.u.Exception.ExceptionRecord.ExceptionCode;
   if(exception==EXCEPTION_BREAKPOINT && (!initial || e.u.Exception.ExceptionRecord.ExceptionAddress==(void *)GetProcAddress(GetModuleHandleA("ntdll.dll"),"DbgBreakPoint"))) {
    initial=1;if(armed && !debug_context(child.hThread,1,0)){error=9;done=1;}
   } else if(exception==EXCEPTION_SINGLE_STEP && armed) {
    HANDLE t=OpenThread(THREAD_GET_CONTEXT|THREAD_SET_CONTEXT,FALSE,e.dwThreadId);Pending *p=pending_for(e.dwThreadId);CONTEXT c={0};c.ContextFlags=CONTEXT_CONTROL;
    if(!t || !p || p->point!=0 || !GetThreadContext(t,&c) || !patch_byte(points[0],0xcc)){error=10;done=1;}
    else {c.EFlags&=~0x100;if(!SetThreadContext(t,&c)){error=11;done=1;}p->point=-1;}
    if(t)CloseHandle(t);
   } else if(exception==EXCEPTION_BREAKPOINT && armed) {
    HANDLE t=OpenThread(THREAD_GET_CONTEXT|THREAD_SET_CONTEXT,FALSE,e.dwThreadId);CONTEXT c={0};c.ContextFlags=CONTEXT_FULL|CONTEXT_FLOATING_POINT;
    if(!t || !GetThreadContext(t,&c)){error=12;done=1;}
    else {
     int point=c.Eip==points[0]+1?0:points[1] && c.Eip==points[1]+1?1:-1;
     if(point<0 || e.dwThreadId!=child.dwThreadId){error=13;done=1;}
     else {
      uint32_t stack[5]={0};if(!read_at(child.hProcess,c.Esp,stack,sizeof(stack))){error=14;done=1;}
      else if(point==0) {
       if(active){error=15;done=1;}
       else {
        uint32_t allowed[]={0x71106e,0x6f2e0b,0x6f341a,0x6f34a7,0x715b63};int permitted=self;
        for(int i=0;i<5;i++)if(stack[0]==allowed[i])permitted=1;
        if(!permitted){error=16;done=1;}
        else {
         points[1]=stack[0];saved[1]=0;
         if(!debug_context(child.hThread,1,0)){error=17;done=1;}
         else {
          active=1;
          fprintf(out,"{\"event\":\"selection_entry\",\"call\":%u,\"return\":%lu,\"cw\":%lu,\"target_x\":%d,\"target_y\":%d",completed,(unsigned long)stack[0],c.FloatSave.ControlWord&65535,(signed char)stack[2],(signed char)stack[3]);
          if(!self) {
           uint32_t match=c.Ecx,pointers[4]={0};unsigned side=stack[1]&255;int16_t clock[3]={0};
           if(side>1 || !read_at(child.hProcess,match+0x8ebc,pointers,sizeof(pointers)) ||
             pointers[0]!=match+0x930f || pointers[1]!=match+0xabf2 || pointers[2]!=match+0x9330 || pointers[3]!=match+0xac13 ||
             !random_state(child.hProcess,state_before) || !read_at(child.hProcess,match+0x8ed0,clock,sizeof(clock))){error=18;done=1;}
           else {
            fprintf(out,",\"match\":%lu,\"side\":%u,\"include_busy\":%u,\"clock\":[%d,%d,%d],\"state\":[%lu,%lu,%lu],\"candidates\":[",(unsigned long)match,side,stack[4]&255,clock[0],clock[1],clock[2],(unsigned long)state_before[0],(unsigned long)state_before[1],(unsigned long)state_before[2]);
            for(int i=0;i<20;i++){if(i)fputc(',',out);if(!player_fields(out,child.hProcess,match+0x4796+side*0x22d8+i*0x1be)){error=20;done=1;}}
            fputc(']',out);
           }
          }
          fputs("}\n",out);
         }
        }
       }
      } else {
       uint32_t after[3]={0};if(!active || (!self && !random_state(child.hProcess,after))){error=21;done=1;}
       else {
        fprintf(out,"{\"event\":\"selection_exit\",\"call\":%u,\"cw\":%lu,\"status\":%lu,\"tag\":%lu,\"registers_hex\":\"",completed,c.FloatSave.ControlWord&65535,c.FloatSave.StatusWord&65535,c.FloatSave.TagWord&65535);
        for(int i=0;i<80;i++)fprintf(out,"%02x",c.FloatSave.RegisterArea[i]);
        fprintf(out,"\",\"state\":[%lu,%lu,%lu]}\n",(unsigned long)after[0],(unsigned long)after[1],(unsigned long)after[2]);
        if(!self && memcmp(after,state_before,sizeof(after))){error=22;done=1;}
        active=0;completed++;if(completed==limit)done=1;
       }
      }
      Pending *p=pending_for(e.dwThreadId);
      if(!p || !patch_byte(points[point],saved_bytes[point])){error=23;done=1;}
      else {c.Eip=points[point];p->point=point==0 && !done?0:-1;if(point==0 && !done)c.EFlags|=0x100;else c.EFlags&=~0x100;}
      if(!SetThreadContext(t,&c)){error=24;done=1;}
     }
    }
    if(t)CloseHandle(t);
    fflush(out);
   } else {continuation=DBG_EXCEPTION_NOT_HANDLED;if(!e.u.Exception.dwFirstChance){error=25;done=1;}}
  }
  if(done && e.dwDebugEventCode!=EXIT_PROCESS_DEBUG_EVENT){debug_context(child.hThread,0,0);clear_pending();}
  if(!ContinueDebugEvent(e.dwProcessId,e.dwThreadId,continuation)){error=26;break;}
 }
 if(!done && !error)error=27;
 if(!debug_context(child.hThread,0,1) && !error)error=28;
 if(!DebugActiveProcessStop(child.dwProcessId) && !error)error=29;
 if(self){if(WaitForSingleObject(child.hProcess,10000)!=WAIT_OBJECT_0)error=30;else GetExitCodeProcess(child.hProcess,&exit_code);}
 fprintf(out,"{\"event\":\"finished\",\"error\":%d,\"completed\":%u,\"exit_code\":%lu}\n",error,completed,exit_code);
 fclose(out);CloseHandle(child.hThread);CloseHandle(child.hProcess);return error?error:self?(completed==16 && exit_code==0?0:31):0;
}
