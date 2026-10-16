/* Execution breakpoints in a child process launched under a debugger.
 * Software mode temporarily patches process memory and restores instructions.
 * No EXE file patching, injected thread or remote function call. */
#define main startup_probe_main
#include "main.c"
#undef main
extern void decision_fixture_ready(void);
#include "../../build/decision_fixture.inc"
#undef main
__attribute__((noinline,used)) void decision_fixture_ready(void){__asm__ volatile("nop");}
static int live_active,self_mode;static uint32_t code_base=0x400000;
static uint32_t points[8];
static int software,is_game;static HANDLE target_process;static unsigned char saved_bytes[8];static int saved[8];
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
  for(int i=0;i<8;i++)if(points[i]) {
   if(enabled && !saved[i]){if(!read_at(target_process,points[i],saved_bytes+i,1)){ok=0;break;}saved[i]=1;}
   if(saved[i] && !patch_byte(points[i],(enabled && (i<4 || i==7 || live_active))?0xcc:saved_bytes[i])){ok=0;break;}
   if(saved[i]){unsigned char observed;if(!read_at(target_process,points[i],&observed,1) || observed!=((enabled && (i<4 || i==7 || live_active))?0xcc:saved_bytes[i])){ok=0;break;}}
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
static uint32_t captured_match,entry_esp,entry_subject;
static unsigned char before_match[65536],after_match[65536];
static unsigned live_draw_count,live_depth,live_stack[8];static Draw live_draws[8];
static int live_pressure_called;static signed char live_pressure_count;static int16_t live_pressure_sum;
static uint32_t at(uint32_t original){return code_base+original-0x400000;}
static void hex(FILE *out,const unsigned char *bytes,int n){for(int i=0;i<n;i++)fprintf(out,"%02x",bytes[i]);}
static uint32_t word32(const unsigned char *p){uint32_t v;memcpy(&v,p,4);return v;}
static int state_read(uint32_t *state){uint32_t cursor;if(!read_at(target_process,at(0xad6c30),state,4)||!read_at(target_process,at(0xde1f60),&cursor,4)||!read_at(target_process,at(0xde1f5c),state+2,4))return 0;state[1]=(cursor-at(0xaa2454))/4;return state[1]<51000;}
static int dump_list(FILE *out,const unsigned char *frame){
 int16_t count;memcpy(&count,frame+0x78,2);if(count<0 || count>64)return 0;
 uint32_t node=word32(frame+0x7a),previous=0;fputs("[",out);
 for(int i=0;i<count;i++){unsigned char h[14],payload[446];if(!node || !read_at(target_process,node,h,14) || h[4]!=0xbe || h[5]!=1 || word32(h+10)!=previous || !read_at(target_process,word32(h),payload,446))return 0;if(i)fputc(',',out);fputc('"',out);hex(out,payload,446);fputc('"',out);previous=node;node=word32(h+6);}
 fputs("]",out);return !node && word32(frame+0x7e)==previous;
}
static int capture(FILE *out,CONTEXT *c,unsigned completed,int exit_id){
 unsigned char frame[768],fixture[80],tactics[44];uint32_t rng[3];
 if(!read_at(target_process,c->Esp,frame,768)||!state_read(rng))return 0;
 if(exit_id<0){
  if(!read_at(target_process,c->Esi+0x19e,&captured_match,4)||!captured_match)return 0;
  entry_esp=c->Esp;entry_subject=c->Esi;
  if(!read_at(target_process,captured_match,before_match,65536))return 0;
  if(!self_mode && (word32(before_match+0x8ebc)!=captured_match+0x930f || word32(before_match+0x8ec0)!=captured_match+0xabf2 || word32(before_match+0x8ec4)!=captured_match+0x9330 || word32(before_match+0x8ec8)!=captured_match+0xac13))return 0;
  live_draw_count=live_depth=0;memset(live_draws,0,sizeof(live_draws));live_pressure_called=0;live_pressure_count=0;live_pressure_sum=0;
 }else if(c->Esp!=entry_esp || c->Esi!=entry_subject || live_depth)return 0;
 unsigned char *match=exit_id<0?before_match:after_match;
 if(exit_id>=0 && !read_at(target_process,captured_match,after_match,65536))return 0;
 if(!read_at(target_process,word32(match+0x4792),fixture,80)||!read_at(target_process,word32(match+0x8ebc),tactics,22)||!read_at(target_process,word32(match+0x8ec0),tactics+22,22))return 0;
 fprintf(out,"{\"event\":\"decision_%s\",\"call\":%u,\"exit_id\":%d,\"cw\":%lu,\"status\":%lu,\"esp\":%lu,\"subject\":%lu,\"match\":%lu,\"cached\":%lu,\"bl\":%lu,\"rng\":[%lu,%lu,%lu],\"frame_hex\":\"",exit_id<0?"entry":"exit",completed,exit_id,c->FloatSave.ControlWord&65535,c->FloatSave.StatusWord&65535,c->Esp,(unsigned long)entry_subject,(unsigned long)captured_match,exit_id<0?c->Eax:c->Ebp,c->Ebx&255,(unsigned long)rng[0],(unsigned long)rng[1],(unsigned long)rng[2]);hex(out,frame,768);
 fputs("\",\"match_hex\":\"",out);hex(out,match,65536);fputs("\",\"fixture_hex\":\"",out);hex(out,fixture,80);fputs("\",\"tactics_hex\":\"",out);hex(out,tactics,44);fputs("\",\"list\":",out);if(!dump_list(out,frame))return 0;
 fprintf(out,",\"pressure_called\":%s,\"pressure_count\":%d,\"pressure_sum\":%d,\"draw_count\":%u,\"draws_hex\":\"",live_pressure_called?"true":"false",live_pressure_count,live_pressure_sum,live_draw_count);hex(out,(unsigned char *)live_draws,sizeof(live_draws));fputs("\"}\n",out);return 1;
}
int main(int argc,char **argv) {
 if(argc==4 && !strcmp(argv[1],"--decision-fixture"))return decision_fixture_main(3,argv+1);
 int self=argc==3 && !strcmp(argv[1],"--self-test");
 if(!self && (argc!=8 || strcmp(argv[1],"--attach-decision")))return 1;
 const char *arm=self?NULL:argv[4],*output=self?argv[2]:argv[5];unsigned limit=self?64:strtoul(argv[6],NULL,0);
 if(!self && (!limit || limit>1000 || strcmp(argv[7],"confirmed-isolated-copy") || GetFileAttributesA(arm)!=INVALID_FILE_ATTRIBUTES))return 2;
 software=1;is_game=0;self_mode=self;
 STARTUPINFOA start={0};start.cb=sizeof(start);PROCESS_INFORMATION child={0};
 if(self) {
  char exe[4096],command[8192];if(!GetModuleFileNameA(NULL,exe,sizeof(exe)))return 3;
  snprintf(command,sizeof(command),"\"%s\" --decision-fixture \"Z:\\Users\\pushupek\\Side Projects\\cm-01-02\\game\\cm0102.exe\" \"Z:\\Users\\pushupek\\Side Projects\\cm-01-02\\build\\decision-tracer-fixture.bin\"",exe);
  if(!CreateProcessA(exe,command,NULL,NULL,FALSE,CREATE_SUSPENDED,NULL,NULL,&start,&child))return 3;
  if(!DebugActiveProcess(child.dwProcessId) || ResumeThread(child.hThread)==(DWORD)-1)return 3;
  points[7]=(uint32_t)decision_fixture_ready;
 } else {
  child.dwProcessId=strtoul(argv[2],NULL,0);child.dwThreadId=strtoul(argv[3],NULL,0);
  child.hProcess=OpenProcess(PROCESS_QUERY_INFORMATION|PROCESS_VM_READ|PROCESS_VM_WRITE|PROCESS_VM_OPERATION,FALSE,child.dwProcessId);
  child.hThread=OpenThread(THREAD_GET_CONTEXT|THREAD_SET_CONTEXT|THREAD_SUSPEND_RESUME|THREAD_QUERY_INFORMATION,FALSE,child.dwThreadId);
  char module[4096]={0},directory[4096]={0};uint32_t basic[6]={0},parameters=0;
  FARPROC procedure=GetProcAddress(GetModuleHandleA("ntdll.dll"),"NtQueryInformationProcess");QueryInfo query;memcpy(&query,&procedure,sizeof(query));
  if(!child.hProcess || !child.hThread || GetProcessIdOfThread(child.hThread)!=child.dwProcessId ||
    !GetModuleFileNameExA(child.hProcess,NULL,module,sizeof(module)-1) ||
    (_stricmp(module,"Z:\\Users\\pushupek\\Side Projects\\cm-01-02\\build\\runtime-game\\cm0102.exe") && _stricmp(module,"Y:\\Side Projects\\cm-01-02\\build\\runtime-game\\cm0102.exe")) ||
    !query || query(child.hProcess,0,basic,sizeof(basic),NULL)!=0 || !read_at(child.hProcess,basic[1]+0x10,&parameters,4) ||
    !unicode_at(child.hProcess,parameters+0x24,directory,sizeof(directory)) ||
    _stricmp(directory,"Z:\\Users\\pushupek\\Side Projects\\cm-01-02\\build\\runtime-game\\"))return 4;
  unsigned char first;if(!read_at(child.hProcess,0x7110bb,&first,1) || first!=0x8d)return 4;
  points[0]=0x7110bb;points[1]=0x7111f9;points[2]=0x711339;points[3]=0x711118;points[4]=0x90cfc0;points[5]=0x7111ae;points[6]=0x90d073;is_game=1;
  if(!DebugActiveProcess(child.dwProcessId))return 4;
 }
 target_process=child.hProcess;DebugSetProcessKillOnExit(FALSE);
 FILE *out=fopen(output,"wb");if(!out)return 5;
 fprintf(out,"{\"event\":\"started\",\"pid\":%lu,\"tid\":%lu,\"self_test\":%s}\n",child.dwProcessId,child.dwThreadId,self?"true":"false");fflush(out);
 int armed=self,initial=0,done=0,error=0,active=0;unsigned completed=0;DWORD exit_code=0;
 ULONGLONG begin=GetTickCount64();char stop[4200]={0};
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
    if(!t || !p || p->point<0 || !GetThreadContext(t,&c) || !patch_byte(points[p->point],(p->point<4 || p->point==7 || live_active)?0xcc:saved_bytes[p->point])){error=10;done=1;}
    else {c.EFlags&=~0x100;if(!SetThreadContext(t,&c)){error=11;done=1;}p->point=-1;}
    if(t)CloseHandle(t);
   } else if(exception==EXCEPTION_BREAKPOINT && armed) {
    HANDLE t=OpenThread(THREAD_GET_CONTEXT|THREAD_SET_CONTEXT,FALSE,e.dwThreadId);CONTEXT c={0};c.ContextFlags=CONTEXT_FULL|CONTEXT_FLOATING_POINT;
    if(!t || !GetThreadContext(t,&c)){error=12;done=1;}
    else {
     int point=-1;for(int k=0;k<8;k++)if(points[k] && c.Eip==points[k]+1)point=k;
     if(point<0 || e.dwThreadId!=child.dwThreadId){if(point>=0){c.Eip=points[point];c.EFlags&=~0x100;SetThreadContext(t,&c);}error=13;done=1;}
     else {
      if(point==7){
       uint32_t image;if(!read_at(target_process,(uint32_t)&step_image,&image,4)){error=40;done=1;}
       else{code_base=image;const uint32_t original[]={0x7110bb,0x7111f9,0x711339,0x711118,0x90cfc0};for(int k=0;k<5;k++)points[k]=at(original[k]);if(!debug_context(child.hThread,1,0)){error=41;done=1;}}
      }else if(point==0){
       if(live_active || !capture(out,&c,completed,-1)){error=18;done=1;}
       else{active=live_active=1;if(!debug_context(child.hThread,1,0)){error=42;done=1;}}
      }else if(point==1 || point==2){
       if(!live_active || !capture(out,&c,completed,point-1)){error=21;done=1;}
       else{active=live_active=0;completed++;if(completed==limit)done=1;if(!debug_context(child.hThread,1,0)){error=43;done=1;}}
      }else if(point==3){
       live_pressure_called=1;live_pressure_count=c.Eax&255;if(!live_active || !read_at(target_process,entry_esp+0x70,&live_pressure_sum,2)){error=44;done=1;}
      }else if(point==4){
       uint32_t args[2];if(!live_active || live_draw_count>=8 || live_depth>=8 || !read_at(target_process,c.Esp,args,8)){error=45;done=1;}
       else{
        if(self && !points[5]){points[5]=args[0];if(!debug_context(child.hThread,1,0)){error=46;done=1;}}
        if(args[0]!=(self?points[5]:live_depth?points[6]:points[5])){error=47;done=1;}
        Draw *d=live_draws+live_draw_count;d->site=live_depth?0x90d06e:0x7111a9;d->depth=live_depth;d->bound=args[1];live_stack[live_depth++]=live_draw_count++;if(!state_read(d->before)){error=48;done=1;}
       }
      }else if(point==5 || point==6){
       if(!live_active || !live_depth){error=49;done=1;}else{Draw *d=live_draws+live_stack[--live_depth];d->result=c.Eax;if(!state_read(d->after)){error=50;done=1;}}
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
 fclose(out);CloseHandle(child.hThread);CloseHandle(child.hProcess);return error?error:self?(completed==64 && exit_code==0?0:31):0;
}
