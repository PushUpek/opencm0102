/* Exception/exit diagnostics without software breakpoints or game memory writes. */
#define main unused_probe_main
#include "main.c"
#undef main
static LONG WINAPI fixture_handler(EXCEPTION_POINTERS*p){return p->ExceptionRecord->ExceptionCode==0xe0424242?EXCEPTION_CONTINUE_EXECUTION:EXCEPTION_CONTINUE_SEARCH;}
int main(int argc,char**argv){
 if(argc==2&&!strcmp(argv[1],"--fixture-child")){AddVectoredExceptionHandler(1,fixture_handler);Sleep(500);RaiseException(0xe0424242,0,0,NULL);return 0;}
 int self=argc==3&&!strcmp(argv[1],"--self-test");PROCESS_INFORMATION child={0};DWORD pid=0;const char*log_path;const char*stop=NULL;
 if(self){char own[MAX_PATH],command[MAX_PATH+64];GetModuleFileNameA(NULL,own,sizeof(own));snprintf(command,sizeof(command),"\"%s\" --fixture-child",own);STARTUPINFOA si={0};si.cb=sizeof(si);if(!CreateProcessA(own,command,NULL,NULL,FALSE,CREATE_SUSPENDED,NULL,NULL,&si,&child))return 1;pid=child.dwProcessId;log_path=argv[2];}
 else{if(argc!=4)return 1;pid=strtoul(argv[1],NULL,0);log_path=argv[2];stop=argv[3];}
 HANDLE p=OpenProcess(PROCESS_QUERY_INFORMATION|PROCESS_VM_READ,FALSE,pid);if(!p)return 2;char module[4096];if(!GetModuleFileNameExA(p,NULL,module,sizeof(module)))return 3;
 if(!self&&_stricmp(module,"Z:\\Users\\pushupek\\Side Projects\\cm-01-02\\build\\runtime-game\\cm0102.exe")&&_stricmp(module,"Y:\\Side Projects\\cm-01-02\\build\\runtime-game\\cm0102.exe"))return 4;
 FILE*f=fopen(log_path,"w");if(!f)return 5;if(!DebugActiveProcess(pid))return 6;if(!DebugSetProcessKillOnExit(FALSE))return 7;
 if(self){ResumeThread(child.hThread);CloseHandle(child.hThread);CloseHandle(child.hProcess);}fprintf(f,"{\"event\":\"armed\",\"pid\":%lu,\"software_breakpoints\":0}\n",pid);fflush(f);
 ULONGLONG start=GetTickCount64();unsigned initial=0,exited=0,error=0;DWORD exit_code=STILL_ACTIVE;
 while(GetTickCount64()-start<300000&&(!stop||GetFileAttributesA(stop)==INVALID_FILE_ATTRIBUTES)){
  DEBUG_EVENT e={0};if(!WaitForDebugEvent(&e,200)){if(GetLastError()==ERROR_SEM_TIMEOUT)continue;error=8;break;}DWORD status=DBG_CONTINUE;
  if(e.dwDebugEventCode==CREATE_PROCESS_DEBUG_EVENT){if(e.u.CreateProcessInfo.hFile)CloseHandle(e.u.CreateProcessInfo.hFile);if(e.u.CreateProcessInfo.hThread)CloseHandle(e.u.CreateProcessInfo.hThread);if(e.u.CreateProcessInfo.hProcess)CloseHandle(e.u.CreateProcessInfo.hProcess);}
  else if(e.dwDebugEventCode==CREATE_THREAD_DEBUG_EVENT){if(e.u.CreateThread.hThread)CloseHandle(e.u.CreateThread.hThread);}
  else if(e.dwDebugEventCode==LOAD_DLL_DEBUG_EVENT){if(e.u.LoadDll.hFile)CloseHandle(e.u.LoadDll.hFile);}
  else if(e.dwDebugEventCode==EXCEPTION_DEBUG_EVENT){DWORD code=e.u.Exception.ExceptionRecord.ExceptionCode;if(code==EXCEPTION_BREAKPOINT&&!initial)initial=1;else{fprintf(f,"{\"event\":\"exception\",\"code\":%lu,\"address\":%lu,\"first_chance\":%lu}\n",code,(DWORD)e.u.Exception.ExceptionRecord.ExceptionAddress,e.u.Exception.dwFirstChance);fflush(f);status=DBG_EXCEPTION_NOT_HANDLED;}}
  else if(e.dwDebugEventCode==EXIT_PROCESS_DEBUG_EVENT){exited=1;exit_code=e.u.ExitProcess.dwExitCode;fprintf(f,"{\"event\":\"process_exit\",\"code\":%lu}\n",exit_code);}
  if(!ContinueDebugEvent(e.dwProcessId,e.dwThreadId,status)){error=9;break;}if(exited)break;
 }
 int detached=exited?0:DebugActiveProcessStop(pid);fprintf(f,"{\"event\":\"finished\",\"process_exited\":%s,\"exit_code\":%lu,\"detached\":%s,\"error\":%u}\n",exited?"true":"false",exit_code,detached?"true":"false",error);fclose(f);CloseHandle(p);return error||(self?(!exited||exit_code):(!exited&&!detached))?10:0;
}
