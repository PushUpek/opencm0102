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
   if(enabled && !saved[i]){if(!read_at(target_process,points[i],saved_bytes+i,1)){ok=0;break;}if(is_game){const unsigned char expected[]={0x8a,0x8d,0,0};if(saved_bytes[i]!=expected[i]){ok=0;break;}}saved[i]=1;}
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

static unsigned char before_match[0x10000],after_match[0x10000];static uint32_t captured_match;
static void le32(unsigned char *p,uint32_t v){memcpy(p,&v,4);}
static int roster_index(uint32_t match,uint32_t p,int32_t *out){if(!p){*out=-1;return 1;}uint32_t d=p-match-0x4796;if(d%0x1be || d/0x1be>=40)return 0;*out=d/0x1be;return 1;}
static void hex(FILE *out,const unsigned char *bytes,int n){for(int i=0;i<n;i++)fprintf(out,"%02x",bytes[i]);}
static int input_bytes(HANDLE process,CONTEXT *c,unsigned char *bytes,int16_t *clock) {
 uint32_t match=0;if(!read_at(process,c->Esi+0x19e,&match,4) || !match || !read_at(process,match,before_match,sizeof(before_match)))return 0;
 captured_match=match;uint32_t pointers[4];memcpy(pointers,before_match+0x8ebc,16);
 if(pointers[0]!=match+0x930f || pointers[1]!=match+0xabf2 || pointers[2]!=match+0x9330 || pointers[3]!=match+0xac13)return 0;
 int32_t index;if(!roster_index(match,c->Esi,&index) || index<0)return 0;le32(bytes,index);
 for(int side=0;side<2;side++){uint32_t p;memcpy(&p,before_match+0xf59e + side*4,4);if(!roster_index(match,p,&index))return 0;le32(bytes+4+side*4,index);memcpy(bytes+12+side*22,before_match+(side?0xabf2:0x930f),22);}
 for(int i=0;i<40;i++) {
  unsigned char *p=before_match+0x4796+i*0x1be,*b=bytes+56+i*8;uint32_t m;memcpy(&m,p+0x19e,4);
  if(p[0x27]>1 || (m && m!=match))return 0;
  b[0]=p[0x19];b[1]=p[0x1a];b[2]=p[0x20];b[3]=p[0x27];b[4]=p[0x2b];b[5]=p[0x102];b[6]=p[0x103];b[7]=m!=0;
 }
 memcpy(clock,before_match+0x8ed0,6);return 1;
}
static int output_bytes(HANDLE process,CONTEXT *c,unsigned char *bytes) {
 uint32_t scratch=1;unsigned char scratch_byte=1;
 if(!read_at(process,captured_match,after_match,sizeof(after_match)) || !read_at(process,c->Esp+0x60,bytes,4) || !read_at(process,c->Esp+0x2f,bytes+4,1) || !read_at(process,c->Esp+0x49,&scratch_byte,1) || !read_at(process,c->Esp+0x4c,&scratch,4) || scratch || scratch_byte)return 0;
 int32_t index;if(!roster_index(captured_match,c->Eax,&index))return 0;le32(bytes+5,index);
 for(int side=0;side<2;side++){uint32_t p;memcpy(&p,after_match+0xf59e + side*4,4);if(!roster_index(captured_match,p,&index))return 0;le32(bytes+9+side*4,index);}
 for(int i=0;i<40;i++){unsigned at=0x4796+i*0x1be + 0x19;memcpy(bytes+17+i*2,after_match+at,2);memcpy(before_match+at,after_match+at,2);}
 memcpy(before_match+0xf59e,after_match+0xf59e,8);return !memcmp(before_match,after_match,sizeof(before_match));
}
extern void fixture_begin(void),fixture_end(void);
__attribute__((naked,used)) static void fixture_fragment(void) {
 __asm__ volatile(".intel_syntax noprefix\n .global _fixture_begin\n _fixture_begin:\n"
 "mov bl,[esi+0x27]\n mov ecx,[esi+0x19e]\n mov [ecx+0xf59e],esi\n mov byte ptr [esi+0x19],3\n mov byte ptr [esi+0x1a],7\n"
 "mov dword ptr [esp+0x60],0x3f800000\n mov byte ptr [esp+0x2f],7\n mov byte ptr [esp+0x49],0\n mov dword ptr [esp+0x4c],0\n mov eax,esi\n"
 ".global _fixture_end\n _fixture_end:\n ret\n .att_syntax prefix");
}
__attribute__((naked)) static void fixture_bridge(void *subject __attribute__((unused))) {
 __asm__ volatile(".intel_syntax noprefix\n push esi\n push ebx\n mov esi,[esp+12]\n sub esp,0x300\n call _fixture_fragment\n add esp,0x300\n pop ebx\n pop esi\n ret\n .att_syntax prefix");
}
int main(int argc,char **argv) {
 if(argc==2 && !strcmp(argv[1],"--role-fixture")) {
  unsigned short cw=0x27f;__asm__ volatile("fldcw %0"::"m"(cw));
  unsigned char *match=calloc(1,0x10000);if(!match)return 9;
  le32(match+0x8ebc,(uint32_t)(match+0x930f));le32(match+0x8ec0,(uint32_t)(match+0xabf2));le32(match+0x8ec4,(uint32_t)(match+0x9330));le32(match+0x8ec8,(uint32_t)(match+0xac13));
  for(int n=0;n<16;n++) {
   for(int i=0;i<40;i++){unsigned char *p=match+0x4796+i*0x1be;p[0x19]=0;p[0x1a]=255;p[0x20]=255;p[0x27]=i/20;p[0x102]=4;p[0x103]=5;le32(p+0x19e,(uint32_t)match);}
   le32(match+0xf59e,0);le32(match+0xf5a2,0);fixture_bridge(match+0x4796+n*0x1be);
  }
  free(match);return 0;
 }
 int self=argc==3 && !strcmp(argv[1],"--self-test");
 if(!self && (argc!=8 || strcmp(argv[1],"--attach-role")))return 1;
 const char *arm=self?NULL:argv[4],*output=self?argv[2]:argv[5];unsigned limit=self?16:strtoul(argv[6],NULL,0);
 if(!self && (!limit || limit>1000 || strcmp(argv[7],"confirmed-isolated-copy") || GetFileAttributesA(arm)!=INVALID_FILE_ATTRIBUTES))return 2;
 software=1;is_game=0;
 STARTUPINFOA start={0};start.cb=sizeof(start);PROCESS_INFORMATION child={0};
 if(self) {
  char exe[4096],command[8192];if(!GetModuleFileNameA(NULL,exe,sizeof(exe)))return 3;
  snprintf(command,sizeof(command),"\"%s\" --role-fixture",exe);
  if(!CreateProcessA(exe,command,NULL,NULL,FALSE,CREATE_SUSPENDED,NULL,NULL,&start,&child))return 3;
  if(!DebugActiveProcess(child.dwProcessId) || ResumeThread(child.hThread)==(DWORD)-1)return 3;
  points[0]=(uint32_t)fixture_begin;points[1]=(uint32_t)fixture_end;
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
  unsigned char first;if(!read_at(child.hProcess,0x711046,&first,1) || first!=0x8a)return 4;
  points[0]=0x711046;points[1]=0x7110bb;is_game=1;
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
    if(!t || !p || p->point<0 || !GetThreadContext(t,&c) || !patch_byte(points[p->point],0xcc)){error=10;done=1;}
    else {c.EFlags&=~0x100;if(!SetThreadContext(t,&c)){error=11;done=1;}p->point=-1;}
    if(t)CloseHandle(t);
   } else if(exception==EXCEPTION_BREAKPOINT && armed) {
    HANDLE t=OpenThread(THREAD_GET_CONTEXT|THREAD_SET_CONTEXT,FALSE,e.dwThreadId);CONTEXT c={0};c.ContextFlags=CONTEXT_FULL|CONTEXT_FLOATING_POINT;
    if(!t || !GetThreadContext(t,&c)){error=12;done=1;}
    else {
     int point=c.Eip==points[0]+1?0:points[1] && c.Eip==points[1]+1?1:-1;
     if(point<0 || e.dwThreadId!=child.dwThreadId){error=13;done=1;}
     else {
      if(point==0) {
       unsigned char bytes[376];int16_t clock[3];
       if(active || !input_bytes(child.hProcess,&c,bytes,clock) || (!self && !random_state(child.hProcess,state_before))){error=18;done=1;}
       else {active=1;fprintf(out,"{\"event\":\"role_entry\",\"call\":%u,\"cw\":%lu,\"status\":%lu,\"esp\":%lu,\"match\":%lu,\"clock\":[%d,%d,%d],\"rng\":[%lu,%lu,%lu],\"input_hex\":\"",completed,c.FloatSave.ControlWord&65535,c.FloatSave.StatusWord&65535,c.Esp,(unsigned long)captured_match,clock[0],clock[1],clock[2],(unsigned long)state_before[0],(unsigned long)state_before[1],(unsigned long)state_before[2]);hex(out,bytes,376);fputs("\"}\n",out);}
      } else {
       unsigned char bytes[97];uint32_t after[3]={0};
       if(!active || !output_bytes(child.hProcess,&c,bytes) || (!self && !random_state(child.hProcess,after))){error=21;done=1;}
       else {fprintf(out,"{\"event\":\"role_exit\",\"call\":%u,\"cw\":%lu,\"status\":%lu,\"esp\":%lu,\"rng\":[%lu,%lu,%lu],\"output_hex\":\"",completed,c.FloatSave.ControlWord&65535,c.FloatSave.StatusWord&65535,c.Esp,(unsigned long)after[0],(unsigned long)after[1],(unsigned long)after[2]);hex(out,bytes,97);fputs("\"}\n",out);
        if(!self && memcmp(after,state_before,sizeof(after))){error=22;done=1;}
        active=0;completed++;if(completed==limit)done=1;
       }
      }
      Pending *p=pending_for(e.dwThreadId);
      if(!p || !patch_byte(points[point],saved_bytes[point])){error=23;done=1;}
      else {c.Eip=points[point];p->point=!done?point:-1;if(!done)c.EFlags|=0x100;else c.EFlags&=~0x100;}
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
