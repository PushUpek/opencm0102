/* Hold the actual loop entry and the first link-preparation call. Uses the
 * tested breakpoint engine, restores bytes and TF before detaching. */
#define CM_TRACE_MAIN unused_match_trace
#include "trace_match.c"
static int cancelled(const char *path){char name[4200];snprintf(name,sizeof(name),"%s.cancel",path);return GetFileAttributesA(name)!=INVALID_FILE_ATTRIBUTES;}
static int gate(const char *path,const char *phase,CONTEXT *c,uint32_t match){
 char ready[4200],ack[4200];snprintf(ready,sizeof(ready),"%s.%s.ready",path,phase);snprintf(ack,sizeof(ack),"%s.%s.ack",path,phase);
 if(GetFileAttributesA(ready)!=INVALID_FILE_ATTRIBUTES||GetFileAttributesA(ack)!=INVALID_FILE_ATTRIBUTES)return 0;
 uint32_t state[3],stack[2];if(!random_state(target_process,state)||!read_at(target_process,c->Esp,stack,8))return 0;
 FILE*f=fopen(ready,"wb");if(!f)return 0;
 fprintf(f,"{\"match\":%lu,\"cw\":%lu,\"state\":[%lu,%lu,%lu],\"return\":%lu,\"argument\":%lu}\n",(unsigned long)match,c->FloatSave.ControlWord&65535,(unsigned long)state[0],(unsigned long)state[1],(unsigned long)state[2],(unsigned long)stack[0],(unsigned long)stack[1]);if(fclose(f))return 0;
 ULONGLONG start=GetTickCount64();while(GetTickCount64()-start<180000){if(cancelled(path))return 0;if(GetFileAttributesA(ack)!=INVALID_FILE_ATTRIBUTES)return 1;Sleep(50);}return 0;
}
int main(int argc,char**argv){
 if(argc==2&&!strcmp(argv[1],"--fixture-child"))return unused_match_trace(argc,argv);
 if(argc==3&&!strcmp(argv[1],"--self-test")){argv[1]="--self-test-software-attach";return unused_match_trace(argc,argv);}
 if((argc!=7&&argc!=8)||strcmp(argv[1],"--attach")||strcmp(argv[6],"confirmed-isolated-copy"))return 1;
 DWORD pid=strtoul(argv[2],NULL,0),tid=strtoul(argv[3],NULL,0);const char*arm=argv[4],*path=argv[5];
 if(GetFileAttributesA(arm)!=INVALID_FILE_ATTRIBUTES)return 2;
 target_process=OpenProcess(PROCESS_QUERY_INFORMATION|PROCESS_VM_READ|PROCESS_VM_WRITE|PROCESS_VM_OPERATION,FALSE,pid);
 HANDLE thread=OpenThread(THREAD_GET_CONTEXT|THREAD_SET_CONTEXT|THREAD_SUSPEND_RESUME|THREAD_QUERY_INFORMATION,FALSE,tid);
 char module[MAX_PATH];
 if(!target_process||!thread||GetProcessIdOfThread(thread)!=pid||!GetModuleFileNameExA(target_process,NULL,module,sizeof(module))||
 (_stricmp(module,"Y:\\Side Projects\\cm-01-02\\build\\runtime-game\\cm0102.exe")&&_stricmp(module,"Z:\\Users\\pushupek\\Side Projects\\cm-01-02\\build\\runtime-game\\cm0102.exe")))return 3;
 points[0]=0x6b98c0;points[1]=0x5b57c0;points[2]=0x90cfc0;points[3]=0;
 if(argc==8){points[1]=strtoul(argv[7],NULL,0);if(points[1]!=0x6bc030&&points[1]!=0x7103e0)return 4;}
 const unsigned char expected[]={0x81,points[1]==0x5b57c0?0x0f:0x83,0x51};unsigned char byte;
 for(int j=0;j<3;j++)if(!read_at(target_process,points[j],&byte,1)||byte!=expected[j])return 4;
 if(!DebugActiveProcess(pid))return 5;DebugSetProcessKillOnExit(FALSE);software=1;is_game=0;
 FILE*out=fopen(path,"wb");if(!out){DebugActiveProcessStop(pid);return 6;}
 fprintf(out,"{\"event\":\"started\",\"pid\":%lu,\"tid\":%lu}\n",pid,tid);fflush(out);
 int armed=0,initial=0,done=0,error=0,active=0;uint32_t match=0;unsigned draws=0;ULONGLONG begin=GetTickCount64();
 while(!done&&GetTickCount64()-begin<600000){
  if(cancelled(path)){error=27;break;}
  DEBUG_EVENT e={0};if(!WaitForDebugEvent(&e,250)){
   if(GetLastError()!=ERROR_SEM_TIMEOUT){error=7;break;}
   if(!armed&&GetFileAttributesA(arm)!=INVALID_FILE_ATTRIBUTES){if(!debug_context(thread,1,1)){error=8;break;}armed=1;fputs("{\"event\":\"armed\"}\n",out);fflush(out);}continue;
  }
  DWORD continuation=DBG_CONTINUE;
  if(e.dwDebugEventCode==CREATE_PROCESS_DEBUG_EVENT){if(e.u.CreateProcessInfo.hFile)CloseHandle(e.u.CreateProcessInfo.hFile);}
  else if(e.dwDebugEventCode==LOAD_DLL_DEBUG_EVENT){if(e.u.LoadDll.hFile)CloseHandle(e.u.LoadDll.hFile);}
  else if(e.dwDebugEventCode==EXIT_PROCESS_DEBUG_EVENT){error=9;done=1;}
  else if(e.dwDebugEventCode==EXCEPTION_DEBUG_EVENT){
   DWORD exception=e.u.Exception.ExceptionRecord.ExceptionCode;
   if(exception==EXCEPTION_BREAKPOINT&&!initial){initial=1;}
   else if(exception==EXCEPTION_SINGLE_STEP&&armed){
    HANDLE t=OpenThread(THREAD_GET_CONTEXT|THREAD_SET_CONTEXT,FALSE,e.dwThreadId);Pending*p=pending_for(e.dwThreadId);CONTEXT c={0};c.ContextFlags=CONTEXT_CONTROL;
    if(!t||!p||p->point<0||!GetThreadContext(t,&c)||!patch_byte(points[p->point],0xcc)){error=10;done=1;}
    else{c.EFlags&=~0x100;if(!SetThreadContext(t,&c)){error=11;done=1;}p->point=-1;}if(t)CloseHandle(t);
   }else if(exception==EXCEPTION_BREAKPOINT&&armed){
    HANDLE t=OpenThread(THREAD_GET_CONTEXT|THREAD_SET_CONTEXT,FALSE,e.dwThreadId);CONTEXT c={0};c.ContextFlags=CONTEXT_FULL|CONTEXT_FLOATING_POINT;int point=-1;
    if(!t||!GetThreadContext(t,&c)){error=12;done=1;}else{
     for(int j=0;j<3;j++)if(c.Eip==points[j]+1)point=j;
     if(point<0){error=13;done=1;}else{
      if(e.dwThreadId==tid){
       if(point==0&&!active){unsigned char flags[5];if(!read_at(target_process,c.Ecx+0x8eb2,flags,5)){error=14;done=1;}
        else if(flags[0]==0&&flags[1]==0&&flags[2]==0){match=c.Ecx;active=1;if(!gate(path,"entry",&c,match)){error=15;done=1;}}
       }else if(point==1&&active){if(!gate(path,"exit",&c,match))error=16;done=1;
       }else if(point==2&&active){uint32_t stack[2],state[3];if(!read_at(target_process,c.Esp,stack,8)||!random_state(target_process,state)){error=17;done=1;}
        else{fprintf(out,"{\"event\":\"rng\",\"site\":%lu,\"bound\":%ld,\"cw\":%lu,\"state\":[%lu,%lu,%lu]}\n",(unsigned long)(stack[0]-5),(long)(int32_t)stack[1],c.FloatSave.ControlWord&65535,(unsigned long)state[0],(unsigned long)state[1],(unsigned long)state[2]);draws++;}
       }
      }
      Pending*p=pending_for(e.dwThreadId);if(!p||!patch_byte(points[point],saved_bytes[point])){error=18;done=1;}
      else{p->point=point;c.Eip=points[point];if(done)c.EFlags&=~0x100;else c.EFlags|=0x100;if(!SetThreadContext(t,&c)){error=19;done=1;}}
     }
    }if(t)CloseHandle(t);fflush(out);
   }else{continuation=DBG_EXCEPTION_NOT_HANDLED;if(!e.u.Exception.dwFirstChance){error=20;done=1;}}
  }
  if(done&&e.dwDebugEventCode!=EXIT_PROCESS_DEBUG_EVENT){debug_context(thread,0,0);clear_pending();}
  if(!ContinueDebugEvent(e.dwProcessId,e.dwThreadId,continuation)){error=21;break;}
 }
 if(!done&&!error)error=22;
 if(!debug_context(thread,0,1)&&!error)error=23;clear_pending();
 if(!DebugActiveProcessStop(pid)&&!error)error=24;
 fprintf(out,"{\"event\":\"finished\",\"error\":%d,\"draws\":%u}\n",error,draws);fclose(out);CloseHandle(thread);CloseHandle(target_process);return error;
}
