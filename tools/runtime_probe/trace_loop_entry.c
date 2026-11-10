/* Hold the actual loop entry and the first link-preparation call. Uses the
 * tested breakpoint engine, restores bytes and TF before detaching. */
#define CM_TRACE_MAIN unused_match_trace
#define CM_TRACE_POINT_COUNT 7
#include "trace_match.c"
enum { WIDTH_P1 = 5, WIDTH_P2 = 6, FULL_MATCH_MAX_ROOTS = 1200 };
static int cancelled(const char *path){char name[4200];snprintf(name,sizeof(name),"%s.cancel",path);return GetFileAttributesA(name)!=INVALID_FILE_ATTRIBUTES;}
static int gate(const char *path,const char *phase,CONTEXT *c,uint32_t match,ULONGLONG timeout_ms){
 char ready[4200],ack[4200];snprintf(ready,sizeof(ready),"%s.%s.ready",path,phase);snprintf(ack,sizeof(ack),"%s.%s.ack",path,phase);
 if(GetFileAttributesA(ready)!=INVALID_FILE_ATTRIBUTES||GetFileAttributesA(ack)!=INVALID_FILE_ATTRIBUTES)return 0;
 uint32_t state[3],stack[2];if(!random_state(target_process,state)||!read_at(target_process,c->Esp,stack,8))return 0;
 FILE*f=fopen(ready,"wb");if(!f)return 0;
 fprintf(f,"{\"match\":%lu,\"cw\":%lu,\"state\":[%lu,%lu,%lu],\"return\":%lu,\"argument\":%lu}\n",(unsigned long)match,c->FloatSave.ControlWord&65535,(unsigned long)state[0],(unsigned long)state[1],(unsigned long)state[2],(unsigned long)stack[0],(unsigned long)stack[1]);if(fclose(f))return 0;
 ULONGLONG start=GetTickCount64();while(GetTickCount64()-start<timeout_ms){if(cancelled(path))return 0;if(GetFileAttributesA(ack)!=INVALID_FILE_ATTRIBUTES)return 1;Sleep(50);}return 0;
}
static unsigned char digest_players[40*0x1be];
static unsigned char digest_cells[108*0x5a];
static int series_event(FILE *out,const char *kind,unsigned root,CONTEXT *c,uint32_t match,unsigned value){
 uint32_t state[3],carrier,queue;
 unsigned char ring[0xd8];
 int16_t clock,period;
 if(!random_state(target_process,state)||!read_at(target_process,match+0x8ed0,&clock,2)||
    !read_at(target_process,match+0x8ed4,&period,2)||!read_at(target_process,match+0xf582,&carrier,4)||
    !read_at(target_process,match+0x8f7a,&queue,4)||!queue||
    !read_at(target_process,queue,ring,sizeof(ring)))return 0;
 if(fprintf(out,"{\"event\":\"%s\",\"root\":%u,\"clock\":%d,\"period\":%d,\"carrier\":%u,\"value\":%u,\"cw\":%u,\"state\":[%u,%u,%u],\"queue_ring\":\"",
  kind,root,clock,period,carrier,value,(unsigned)(c->FloatSave.ControlWord&65535),state[0],state[1],state[2])<0)return 0;
 for(size_t i=0;i<sizeof(ring);i++)if(fprintf(out,"%02x",(unsigned)ring[i])<0)return 0;
 if(!read_at(target_process,match+0x4796,digest_players,sizeof(digest_players))||
    !read_at(target_process,match+0x215e,digest_cells,sizeof(digest_cells)))return 0;
 if(fputs("\",\"p10a\":\"",out)<0)return 0;
 for(size_t i=0;i<40;i++)if(fprintf(out,"%02x",(unsigned)digest_players[(i*0x1be)+0x10a])<0)return 0;
 if(fputs("\",\"cellcounts\":\"",out)<0)return 0;
 for(size_t i=0;i<108;i++)for(int side=0;side<2;side++)
  if(fprintf(out,"%02x",(unsigned)digest_cells[i*0x5a+0x58+side])<0)return 0;
 // Preserve the already-read complete records. The earlier one-byte digest
 // cannot locate a divergence in energy, arrival score or choice inputs.
 if(fputs("\",\"players\":\"",out)<0)return 0;
 static char encoded_players[2*sizeof(digest_players)];
 static const char hex[]="0123456789abcdef";
 for(size_t i=0;i<sizeof(digest_players);i++){
  encoded_players[2*i]=hex[digest_players[i]>>4];
  encoded_players[2*i+1]=hex[digest_players[i]&15];
 }
 if(fwrite(encoded_players,1,sizeof(encoded_players),out)!=sizeof(encoded_players))return 0;
 return fputs("\"}\n",out)>=0;
}

static int series_rng(FILE *out,CONTEXT *c,int outside){
 uint32_t stack[2],state[3];
 if(!read_at(target_process,c->Esp,stack,sizeof(stack))||!random_state(target_process,state))return 0;
 uint32_t site=stack[0]-5;
 if(fprintf(out,"{\"event\":\"%s\",\"site\":%u,\"bound\":%d,\"cw\":%u,\"state\":[%u,%u,%u]",
  outside?"outside_rng":"rng",site,(int32_t)stack[1],(unsigned)(c->FloatSave.ControlWord&65535),state[0],state[1],state[2])<0)return 0;
 if(outside&&site==0x6db2e8){
  // RNG return and bound, four saved registers and 0x258 bytes of formatter locals.
  uint32_t caller;
  if(!read_at(target_process,c->Esp+0x270,&caller,sizeof(caller))||
     fprintf(out,",\"formatter_return\":%u",caller)<0)return 0;
  if(caller==0x6d7db4||caller==0x6d7f2f){
   // 006DB2D0 saved the 006D7B00 queue entry in EBX.
   uint32_t queue_entry, renderer_return;
   int16_t token_offset;
   unsigned char entry[14];
   // Formatter return, its eight arguments, and the 006D7B00 frame.
   if(!read_at(target_process,c->Esp+0x14,&queue_entry,sizeof(queue_entry))||
      !read_at(target_process,c->Esp+0x2a8,&token_offset,sizeof(token_offset))||
      !read_at(target_process,c->Esp+0x28bc,&renderer_return,sizeof(renderer_return))||
      !read_at(target_process,queue_entry,entry,sizeof(entry)))return 0;
   uint16_t code,variant;
   memcpy(&code,entry,2);
   memcpy(&variant,entry+2,2);
   if(fprintf(out,",\"renderer_return\":%u,\"rendered_code\":%u,\"rendered_variant\":%d,"
                 "\"rendered_fragment\":%d,\"rendered_actor\":%u,\"rendered_side\":%u,"
                 "\"rendered_other_actor\":%u,\"rendered_other_side\":%u,\"template_token_offset\":%d",
      renderer_return,code&0x7fff,(int16_t)variant,(int8_t)entry[13],entry[5],entry[6],
      entry[7],entry[8],token_offset)<0)return 0;
  }
 }
 return fputs("}\n",out)>=0;
}

static int foreign_rng(FILE *out,CONTEXT *c,DWORD tid){
 uint32_t stack[2],state[3];
 if(!read_at(target_process,c->Esp,stack,sizeof(stack))||!random_state(target_process,state))return 0;
 uint32_t site=stack[0]-5;
 return fprintf(out,"{\"event\":\"foreign_rng\",\"tid\":%lu,\"site\":%u,\"bound\":%d,\"state\":[%u,%u,%u]}\n",
  (unsigned long)tid,site,(int32_t)stack[1],state[0],state[1],state[2])>=0;
}

static int formatter_width(FILE *out,CONTEXT *c,int point,unsigned roots){
 uint32_t args[2],renderer_return;
 int16_t token_offset;
 unsigned char entry[14],text[512];
 // The width call has returned. Its two arguments and the two following
 // formatter arguments are still below the renderer's local frame.
 if(!read_at(target_process,c->Esp,args,sizeof(args))||
    !read_at(target_process,c->Esp+0x24,&token_offset,sizeof(token_offset))||
    !read_at(target_process,c->Esp+0x2638,&renderer_return,sizeof(renderer_return))||
    !read_at(target_process,c->Ebx,entry,sizeof(entry))||
    !read_at(target_process,args[1],text,sizeof(text)))return 0;
 const unsigned char *end=memchr(text,0,sizeof(text));
 if(!end)return 0;
 uint16_t code,variant;
 memcpy(&code,entry,2);memcpy(&variant,entry+2,2);
 if(fprintf(out,"{\"event\":\"formatter_width\",\"after_root\":%u,\"formatter_return\":%u,"
                "\"renderer_return\":%u,\"rendered_code\":%u,\"rendered_variant\":%d,"
                "\"rendered_fragment\":%d,\"rendered_actor\":%u,\"rendered_side\":%u,"
                "\"rendered_other_actor\":%u,\"rendered_other_side\":%u,"
                "\"template_token_offset\":%d,\"font\":%d,\"width\":%d,\"text_hex\":\"",
    roots,point==WIDTH_P1?0x6d7db4u:0x6d7f2fu,renderer_return,code&0x7fff,
    (int16_t)variant,(int8_t)entry[13],entry[5],entry[6],entry[7],entry[8],
    token_offset,(int16_t)args[0],(int16_t)c->Eax)<0)return 0;
 for(const unsigned char *p=text;p!=end;p++)if(fprintf(out,"%02x",(unsigned)*p)<0)return 0;
 return fputs("\"}\n",out)>=0;
}

typedef struct {uint32_t stack,actor;unsigned serial;} Watched_Action;
static int action_entry(FILE *out,unsigned root,unsigned serial,CONTEXT *c,uint32_t match,Watched_Action *watch){
 uint32_t abi[8],carrier,actor_match;
 if(!read_at(target_process,c->Ecx+0x19e,&actor_match,4)||actor_match!=match||
    !read_at(target_process,c->Esp,abi,sizeof(abi))||!read_at(target_process,match+0xf582,&carrier,4))return 0;
 if((abi[3]&255)==11&&!watch->stack){
  if(abi[0]<0x401000||abi[0]>=0x945000||!read_at(target_process,abi[0],saved_bytes+4,1)||
     saved_bytes[4]==0xcc)return 0;
  points[4]=abi[0];saved[4]=1;
  if(!patch_byte(points[4],0xcc))return 0;
  *watch=(Watched_Action){c->Esp,c->Ecx,serial};
 }
 return fprintf(out,"{\"event\":\"action_entry\",\"root\":%u,\"serial\":%u,\"actor\":%u,\"carrier\":%u,\"caller\":%u,\"command\":%u,\"target\":%u,\"from\":[%d,%d],\"to\":[%d,%d]}\n",
  root,serial,(unsigned)c->Ecx,carrier,abi[0],abi[3]&255,abi[5],(int8_t)abi[1],(int8_t)abi[2],(int8_t)abi[6],(int8_t)abi[7])>0;
}
static int action_return(FILE *out,unsigned root,CONTEXT *c,uint32_t match,const Watched_Action *watch){
 uint32_t carrier;int8_t ball[2];unsigned char restored;
 if(!read_at(target_process,match+0xf582,&carrier,4)||!read_at(target_process,match+0x8ea7,ball,2)||
    !patch_byte(points[4],saved_bytes[4])||!read_at(target_process,points[4],&restored,1)||restored!=saved_bytes[4])return 0;
 return fprintf(out,"{\"event\":\"action_return\",\"root\":%u,\"serial\":%u,\"actor\":%u,\"result\":%u,\"carrier\":%u,\"ball\":[%d,%d]}\n",
  root,watch->serial,watch->actor,(unsigned)c->Eax&255,carrier,ball[0],ball[1])>0;
}
int main(int argc,char**argv){
 if(argc==2&&!strcmp(argv[1],"--fixture-child"))return unused_match_trace(argc,argv);
 if(argc==3&&!strcmp(argv[1],"--self-test")){argv[1]="--self-test-software-attach";return unused_match_trace(argc,argv);}
 if((argc!=7&&argc!=8&&argc!=10&&argc!=11&&argc!=12)||strcmp(argv[1],"--attach")||strcmp(argv[6],"confirmed-isolated-copy"))return 1;
 unsigned budget=0;
 int16_t start_clock=0;
 int through_half=0, half_entry=0, full_match=0, half_seen=0;
 if(argc>=10){
  if(strcmp(argv[8],"--series")||strcmp(argv[7],"0x7103e0"))return 1;
  char *end=NULL;unsigned long parsed=strtoul(argv[9],&end,10);
  if(!end||*end||parsed<1||parsed>FULL_MATCH_MAX_ROOTS)return 1;
  budget=(unsigned)parsed;
  if(argc>=11){
   parsed=strtoul(argv[10],&end,10);
   if(!*argv[10]||*end||parsed>1100)return 1;
   start_clock=(int16_t)parsed;
  }
  if(argc==12){
   half_entry=!strcmp(argv[11],"--half-time-entry");
   full_match=!strcmp(argv[11],"--full-match");
   if((!half_entry&&!full_match&&strcmp(argv[11],"--through-half-time"))||budget<2)return 1;
   if(full_match&&(start_clock!=0||budget<990))return 1;
   through_half=1;
  }
 }
 if(!full_match&&budget>165)return 1;
 // A half-time series snapshots the full choice graph and event registry.
 /* Large series graphs can exceed three minutes before the initial ACK. */
 const ULONGLONG hold_timeout_ms=(through_half||budget)?600000:180000;
 DWORD pid=strtoul(argv[2],NULL,0),tid=strtoul(argv[3],NULL,0);const char*arm=argv[4],*path=argv[5];
 if(GetFileAttributesA(arm)!=INVALID_FILE_ATTRIBUTES)return 2;
 target_process=OpenProcess(PROCESS_QUERY_INFORMATION|PROCESS_VM_READ|PROCESS_VM_WRITE|PROCESS_VM_OPERATION,FALSE,pid);
 HANDLE thread=OpenThread(THREAD_GET_CONTEXT|THREAD_SET_CONTEXT|THREAD_SUSPEND_RESUME|THREAD_QUERY_INFORMATION,FALSE,tid);
 char module[MAX_PATH];
 if(!target_process||!thread||GetProcessIdOfThread(thread)!=pid||!GetModuleFileNameExA(target_process,NULL,module,sizeof(module))||
 (_stricmp(module,"Y:\\Side Projects\\cm-01-02\\build\\runtime-game\\cm0102.exe")&&_stricmp(module,"Z:\\Users\\pushupek\\Side Projects\\cm-01-02\\build\\runtime-game\\cm0102.exe")))return 3;
 points[0]=0x6b98c0;points[1]=0x5b57c0;points[2]=0x90cfc0;points[3]=0;
 if(argc==8){points[1]=strtoul(argv[7],NULL,0);if(points[1]!=0x6bc030&&points[1]!=0x7103e0)return 4;}
 if(budget){
  unsigned char caller[7];
  if(!read_at(target_process,0x6b5736,caller,sizeof(caller))||
     memcmp(caller,"\xe8\x85\x41\x00\x00\x3c\x02",sizeof(caller)))return 4;
  points[1]=0x6b573b;points[3]=0x6fad40;
 }
 const unsigned char expected[]={0x81,budget?0x3c:points[1]==0x5b57c0?0x0f:0x83,0x51,0x81};unsigned char byte;
 for(int j=0;j<4;j++)if(points[j]&&(!read_at(target_process,points[j],&byte,1)||byte!=expected[j]))return 4;
 /* Only the root is armed during pre-match preparation. Thousands of unrelated
  * RNG calls must not incur software-breakpoint/single-step round trips. */
 const uint32_t deferred_exit=points[1],deferred_rng=points[2],deferred_action=points[3];
 if(budget){
  const uint32_t sites[]={0x6d7d91,0x6d7f0c};
  const unsigned char cleanup[]={0x83,0xc4,0x08,0x66,0x3d,0x2c,0x01};
  unsigned char observed[sizeof(cleanup)];
  for(int j=0;j<2;j++)if(!read_at(target_process,sites[j],observed,sizeof(observed))||
    memcmp(observed,cleanup,sizeof(observed)))return 4;
 }
 points[1]=points[2]=points[3]=0;
 if(!DebugActiveProcess(pid))return 5;DebugSetProcessKillOnExit(FALSE);software=1;is_game=0;
 FILE*out=fopen(path,"wb");if(!out){DebugActiveProcessStop(pid);return 6;}
 fprintf(out,"{\"event\":\"started\",\"pid\":%lu,\"tid\":%lu}\n",pid,tid);fflush(out);
 int armed=0,initial=0,done=0,error=0,active=0;uint32_t match=0;unsigned draws=0;ULONGLONG begin=GetTickCount64();
 unsigned roots=0,actions=0;uint32_t root_stack=0;Watched_Action watched={0};
 while(!done&&GetTickCount64()-begin<(full_match?7200000:600000)){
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
    HANDLE t=OpenThread(THREAD_GET_CONTEXT|THREAD_SET_CONTEXT,FALSE,e.dwThreadId);CONTEXT c={0};c.ContextFlags=CONTEXT_FULL|CONTEXT_FLOATING_POINT;int point=-1,retire=0;
    if(!t||!GetThreadContext(t,&c)){error=12;done=1;}else{
     for(int j=0;j<CM_TRACE_POINT_COUNT;j++)if(points[j]&&c.Eip==points[j]+1)point=j;
     if(point<0){error=13;done=1;}else{
      if(e.dwThreadId==tid){
       if(point==0&&!active){unsigned char flags[6];uint32_t abi[2];int16_t timing[3]={0};
        if(!read_at(target_process,c.Ecx+0x8eb2,flags,5)||!read_at(target_process,c.Esp,abi,sizeof(abi))||
           ((start_clock||through_half)&&!read_at(target_process,c.Ecx+0x8ed0,timing,sizeof(timing)))||
           (half_entry&&!read_at(target_process,c.Ecx+0x8eb7,&flags[5],1))){error=14;done=1;}
        else if((full_match?timing[0]==0:timing[0]>=start_clock)&&(!through_half||timing[2]==495)&&
                (!half_entry||timing[0]>=495+(int8_t)flags[5])&&
                (flags[0]==0||(full_match&&flags[0]==8))&&flags[1]==0&&flags[2]==0&&(!budget||(abi[0]==deferred_exit&&abi[1]==1))){
         match=c.Ecx;active=1;root_stack=c.Esp;
         if((budget&&!series_event(out,"root_entry",roots,&c,match,abi[1]))||!gate(path,"entry",&c,match,hold_timeout_ms)){error=15;done=1;}
         else{points[1]=deferred_exit;points[2]=deferred_rng;points[3]=deferred_action;
          if(budget){points[WIDTH_P1]=0x6d7d91;points[WIDTH_P2]=0x6d7f0c;}
          if(!debug_context(thread,1,0)){error=28;done=1;}
          else{fputs("{\"event\":\"scope_armed\",\"after_entry\":true}\n",out);fflush(out);}}}
       }else if(point==0&&budget&&active){
        uint32_t abi[2];if(root_stack||c.Ecx!=match||!read_at(target_process,c.Esp,abi,sizeof(abi))||
           abi[0]!=deferred_exit||abi[1]!=1||!series_event(out,"root_entry",roots,&c,match,abi[1])){error=29;done=1;}
        else root_stack=c.Esp;
       }else if(point==1&&active){
        if(!budget){if(!gate(path,"exit",&c,match,hold_timeout_ms))error=16;done=1;}
        else if(!root_stack||watched.stack||c.Esp!=root_stack+8||!series_event(out,"root_return",roots,&c,match,c.Eax&255)){error=30;done=1;}
        else{
         root_stack=0;roots++;
         unsigned status=c.Eax&255;
         if(roots==budget||(half_seen&&!full_match)||(status!=1&&!(through_half&&!half_seen&&status==4))){
          if(!gate(path,"exit",&c,match,hold_timeout_ms))error=16;
          done=1;
         }else if(status==4){half_seen=1;fflush(out);}
        }
       }else if(point==3&&active&&root_stack){
        if(!action_entry(out,roots,actions++,&c,match,&watched)){error=31;done=1;}
       }else if(point==4&&watched.stack&&c.Esp==watched.stack+32){
        if(!action_return(out,roots,&c,match,&watched)){error=32;done=1;}
        else{watched.stack=0;retire=1;}
       }else if((point==WIDTH_P1||point==WIDTH_P2)&&active&&!root_stack){
        if(!formatter_width(out,&c,point,roots)){error=33;done=1;}
       }else if(point==2&&active){
        if(!series_rng(out,&c,budget&&!root_stack)){error=17;done=1;}else draws++;
       }
      }else if(point==2&&active){
       if(!foreign_rng(out,&c,e.dwThreadId)){error=34;done=1;}
      }
      Pending*p=pending_for(e.dwThreadId);if(!p||!patch_byte(points[point],saved_bytes[point])){error=18;done=1;}
      else{
       p->point=retire?-1:point;c.Eip=points[point];
       if(done||retire)c.EFlags&=~0x100;else c.EFlags|=0x100;
       if(!SetThreadContext(t,&c)){error=19;done=1;}
       if(retire){points[point]=0;saved[point]=0;}
      }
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
