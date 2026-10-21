/* Execution breakpoints in a child process launched under a debugger.
 * Software mode temporarily patches process memory and restores instructions.
 * No EXE file patching, injected thread or remote function call. */
#define main startup_probe_main
#include "main.c"
#undef main
extern void choice_fixture_ready(void);
#include "../../build/choice_fixture.inc"
#undef main
__attribute__((noinline,used)) void choice_fixture_ready(void){__asm__ volatile("nop");}
static int live_active,self_mode;static uint32_t code_base=0x400000;
static uint32_t points[32];
static int software,is_game;static HANDLE target_process;static unsigned char saved_bytes[32];static int saved[32];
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
  for(int i=0;i<32;i++)if(points[i]) {
   if(enabled && !saved[i]){if(!read_at(target_process,points[i],saved_bytes+i,1)){ok=0;break;}saved[i]=1;}
   if(saved[i] && !patch_byte(points[i],(enabled && (i==0 || i==19 || live_active))?0xcc:saved_bytes[i])){ok=0;break;}
   if(saved[i]){unsigned char observed;if(!read_at(target_process,points[i],&observed,1) || observed!=((enabled && (i==0 || i==19 || live_active))?0xcc:saved_bytes[i])){ok=0;break;}}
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
static uint32_t captured_match,choice_esp,choice_args[9],current_candidate;
static unsigned draw_count_live,rng_depth,rng_stack[8],proposal_count_live;
typedef struct {uint32_t site,depth,candidate;int32_t bound,result;uint32_t before[3],after[3];} LiveDraw;
typedef struct {uint32_t candidate,outputs;int32_t old_score,score;} LiveProposal;
static LiveDraw live_draws[1024];static LiveProposal live_proposals[40];static unsigned char entered[40];
static uint32_t at(uint32_t original){return code_base+original-0x400000;}
static void hex(FILE *out,const unsigned char *bytes,int n){for(int i=0;i<n;i++)fprintf(out,"%02x",bytes[i]);}
static int state_read(uint32_t *state){uint32_t cursor;if(!read_at(target_process,at(0xad6c30),state,4)||!read_at(target_process,at(0xde1f60),&cursor,4)||!read_at(target_process,at(0xde1f5c),state+2,4))return 0;state[1]=(cursor-at(0xaa2454))/4;return state[1]<51000;}
static int player_index(uint32_t pointer,uint32_t *index){uint32_t first=captured_match+0x4796;if(pointer<first || (pointer-first)%446 || (pointer-first)/446>=40)return 0;*index=(pointer-first)/446;return 1;}
static void configure_points(uint32_t base,int fixture){
 code_base=base;points[0]=at(0x6c6a30);points[1]=fixture?0:0x71129b;points[2]=fixture?0:0x71130e;points[3]=at(0x90cfc0);
 const uint32_t sites[]={0x6c6ac1,0x6c6ae3,0x6c7293,0x6c7474,0x6c74b8,0x6c770c,0x6c7909,0x6c825d,0x6c82c2,0x6bceec,0x6bcef5,0x6fa116,0x90d06e};
 for(unsigned i=0;i<13;i++)points[4+i]=at(sites[i]+5);
 points[17]=at(0x6c6c7e);points[18]=at(0x6c86f0);points[20]=at(0x6c6ef0);
}
static int hold_entry(const char *path,unsigned call,uint32_t match,uint32_t subject,uint32_t base){
 char ready[4200],ack[4200];snprintf(ready,sizeof(ready),"%s.%u.entry.ready",path,call);snprintf(ack,sizeof(ack),"%s.%u.entry.ack",path,call);
 if(GetFileAttributesA(ready)!=INVALID_FILE_ATTRIBUTES || GetFileAttributesA(ack)!=INVALID_FILE_ATTRIBUTES)return 0;
 FILE *f=fopen(ready,"wb");if(!f)return 0;fprintf(f,"{\"match\":%lu,\"subject\":%lu,\"code_base\":%lu}\n",(unsigned long)match,(unsigned long)subject,(unsigned long)base);if(fclose(f))return 0;
 ULONGLONG start=GetTickCount64();while(GetTickCount64()-start<120000){if(GetFileAttributesA(ack)!=INVALID_FILE_ATTRIBUTES)return 1;Sleep(50);}return 0;
}
static int capture_choice(FILE *out,CONTEXT *c,unsigned call,int exit,const char *path,int fixture){
 unsigned char match[65536],outputs[4];uint32_t rng[3],subject;int32_t score;
 if(!exit){captured_match=c->Ecx;choice_esp=c->Esp;if(!read_at(target_process,c->Esp,choice_args,sizeof(choice_args)))return 0;if(fixture){if(points[1] && points[1]!=choice_args[0])return 0;points[1]=choice_args[0];}}
 else if(c->Esp!=choice_esp+36 || rng_depth)return 0;
 if(!read_at(target_process,captured_match,match,sizeof(match))||!state_read(rng))return 0;memcpy(&subject,match+0xf582,4);
 for(unsigned i=0;i<4;i++)if(!read_at(target_process,choice_args[3+i],outputs+i,1))return 0;
 if(!read_at(target_process,choice_args[7],&score,4))return 0;
 fprintf(out,"{\"event\":\"choice_%s\",\"call\":%u,\"cw\":%lu,\"status\":%lu,\"esp\":%lu,\"match\":%lu,\"subject\":%lu,\"selected\":%lu,\"score\":%ld,\"args\":[",exit?"exit":"entry",call,c->FloatSave.ControlWord&65535,c->FloatSave.StatusWord&65535,c->Esp,(unsigned long)captured_match,(unsigned long)subject,exit?c->Eax:0,(long)score);
 for(unsigned i=0;i<9;i++)fprintf(out,"%s%lu",i?",":"",(unsigned long)choice_args[i]);fprintf(out,"],\"outputs\":[%u,%u,%u,%u],\"rng\":[%lu,%lu,%lu],\"match_hex\":\"",outputs[0],outputs[1],outputs[2],outputs[3],(unsigned long)rng[0],(unsigned long)rng[1],(unsigned long)rng[2]);hex(out,match,sizeof(match));fputs("\"",out);
 if(exit){fputs(",\"entered_hex\":\"",out);hex(out,entered,40);fputs("\",\"draws_hex\":\"",out);hex(out,(unsigned char*)live_draws,draw_count_live*sizeof(LiveDraw));fputs("\",\"proposals_hex\":\"",out);hex(out,(unsigned char*)live_proposals,proposal_count_live*sizeof(LiveProposal));fputs("\"",out);}
 fputs("}\n",out);fflush(out);
 if(!exit){draw_count_live=rng_depth=proposal_count_live=0;current_candidate=UINT32_MAX;memset(entered,0,sizeof(entered));if(!hold_entry(path,call,captured_match,subject,code_base))return 0;}
 return 1;
}
int main(int argc,char **argv) {
 if(argc==4 && !strcmp(argv[1],"--choice-fixture"))return choice_fixture_main(3,argv+1);
 int self=argc==3 && !strcmp(argv[1],"--self-test");
 if(!self && (argc!=8 || strcmp(argv[1],"--attach-choice")))return 1;
 const char *arm=self?NULL:argv[4],*output=self?argv[2]:argv[5];unsigned limit=self?6:strtoul(argv[6],NULL,0);
 if(!self && (!limit || limit>1000 || strcmp(argv[7],"confirmed-isolated-copy") || GetFileAttributesA(arm)!=INVALID_FILE_ATTRIBUTES))return 2;
 software=1;is_game=0;self_mode=self;
 STARTUPINFOA start={0};start.cb=sizeof(start);PROCESS_INFORMATION child={0};
 if(self) {
  char exe[4096],command[8192];if(!GetModuleFileNameA(NULL,exe,sizeof(exe)))return 3;
  snprintf(command,sizeof(command),"\"%s\" --choice-fixture \"Z:\\Users\\pushupek\\Side Projects\\cm-01-02\\game\\cm0102.exe\" \"Z:\\Users\\pushupek\\Side Projects\\cm-01-02\\build\\decision-tracer-fixture.bin\"",exe);
  if(!CreateProcessA(exe,command,NULL,NULL,FALSE,CREATE_SUSPENDED,NULL,NULL,&start,&child))return 3;
  if(!DebugActiveProcess(child.dwProcessId) || ResumeThread(child.hThread)==(DWORD)-1)return 3;
  points[19]=(uint32_t)choice_fixture_ready;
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
  unsigned char first;if(!read_at(child.hProcess,0x6c6a30,&first,1) || first!=0x83)return 4;
  configure_points(0x400000,0);is_game=1;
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
    if(!t || !p || p->point<0 || !GetThreadContext(t,&c) || !patch_byte(points[p->point],(p->point==0 || p->point==19 || live_active)?0xcc:saved_bytes[p->point])){error=10;done=1;}
    else {c.EFlags&=~0x100;if(!SetThreadContext(t,&c)){error=11;done=1;}p->point=-1;}
    if(t)CloseHandle(t);
   } else if(exception==EXCEPTION_BREAKPOINT && armed) {
    HANDLE t=OpenThread(THREAD_GET_CONTEXT|THREAD_SET_CONTEXT,FALSE,e.dwThreadId);CONTEXT c={0};c.ContextFlags=CONTEXT_FULL|CONTEXT_FLOATING_POINT;
    if(!t || !GetThreadContext(t,&c)){error=12;done=1;}
    else {
     int point=-1;for(int k=0;k<32;k++)if(points[k] && c.Eip==points[k]+1)point=k;
     if(point<0 || e.dwThreadId!=child.dwThreadId){if(point>=0){c.Eip=points[point];c.EFlags&=~0x100;SetThreadContext(t,&c);}error=13;done=1;}
     else {
      if(point==19){
       uint32_t image_address;if(!read_at(target_process,(uint32_t)&image,&image_address,4)){error=40;done=1;}
       else{configure_points(image_address,1);if(!debug_context(child.hThread,1,0)){error=41;done=1;}}
      }else if(point==0){
       unsigned measure=1;if(self && !read_at(target_process,(uint32_t)&choice_measure,&measure,4)){error=54;done=1;}
       if(!measure){}else if(live_active || !capture_choice(out,&c,completed,0,output,self)){error=18;done=1;}
       else{active=live_active=1;if(!debug_context(child.hThread,1,0)){error=42;done=1;}}
      }else if(point==1 || point==2){
       if(!live_active || !capture_choice(out,&c,completed,1,output,self)){error=21;done=1;}
       else{active=live_active=0;completed++;if(completed==limit)done=1;if(!debug_context(child.hThread,1,0)){error=43;done=1;}}
      }else if(point==3){
       uint32_t args[2];if(!live_active || draw_count_live>=1024 || rng_depth>=8 || !read_at(target_process,c.Esp,args,8)){error=45;done=1;}
       else{
        unsigned j;for(j=0;j<13;j++)if(args[0]==points[4+j])break;
        if(j==13){error=47;done=1;}else{
         LiveDraw *d=live_draws+draw_count_live;d->site=args[0]-code_base+0x400000-5;d->depth=rng_depth;d->candidate=current_candidate;d->bound=args[1];rng_stack[rng_depth++]=draw_count_live++;if(!state_read(d->before)){error=48;done=1;}
        }
       }
      }else if(point>=4 && point<=16){
       if(!live_active || !rng_depth){error=49;done=1;}else{LiveDraw *d=live_draws+rng_stack[--rng_depth];if(d->site!=points[point]-code_base+0x400000-5){error=51;done=1;}d->result=c.Eax;if(!state_read(d->after)){error=50;done=1;}}
      }else if(point==17){
       uint32_t pointer;if(!read_at(target_process,c.Esp+0x28,&pointer,4)||!player_index(pointer,&current_candidate)){error=52;done=1;};
      }else if(point==20){
       if(current_candidate>=40){error=55;done=1;}else entered[current_candidate]=1;
      }else if(point==18){
       unsigned char frame[0x41];int32_t old_score;if(proposal_count_live>=40 || !read_at(target_process,c.Esp,frame,sizeof(frame)) || !read_at(target_process,c.Eax,&old_score,4)){error=53;done=1;}else{
        LiveProposal *p=live_proposals+proposal_count_live++;p->candidate=current_candidate;p->outputs=(c.Edx&255)|((uint32_t)frame[0x13]<<8)|((uint32_t)frame[0x40]<<16)|((uint32_t)frame[0x2c]<<24);p->old_score=old_score;p->score=c.Ecx;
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
 fclose(out);CloseHandle(child.hThread);CloseHandle(child.hProcess);return error?error:self?(completed==6 && exit_code==0?0:31):0;
}
