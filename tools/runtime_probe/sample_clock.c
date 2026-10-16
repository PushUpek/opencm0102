/* Bounded read-only sampling; no suspension, breakpoints or target writes. */
#define main unused_startup_probe_main
#include "main.c"
#undef main
int main(int argc,char **argv) {
 if(argc!=7)return 1;
 DWORD pid=strtoul(argv[1],NULL,0);uint32_t match=strtoul(argv[2],NULL,0);
 unsigned count=strtoul(argv[3],NULL,0),interval=strtoul(argv[4],NULL,0);
 if(!count || count>2400 || interval<100 || interval>1000 || strcmp(argv[6],"confirmed-isolated-copy"))return 2;
 HANDLE p=OpenProcess(PROCESS_QUERY_INFORMATION|PROCESS_VM_READ,FALSE,pid);if(!p)return 3;
 char module[4096]={0},cwd[4096]={0};uint32_t basic[6]={0},parameters=0,pointers[4];
 FARPROC proc=GetProcAddress(GetModuleHandleA("ntdll.dll"),"NtQueryInformationProcess");QueryInfo query;memcpy(&query,&proc,sizeof(query));
 if(!GetModuleFileNameExA(p,NULL,module,sizeof(module)-1) ||
    _stricmp(module,"Z:\\Users\\pushupek\\Side Projects\\cm-01-02\\build\\runtime-game\\cm0102.exe") ||
    !query || query(p,0,basic,sizeof(basic),NULL)!=0 || !read_at(p,basic[1]+0x10,&parameters,4) ||
    !unicode_at(p,parameters+0x24,cwd,sizeof(cwd)) ||
    _stricmp(cwd,"Z:\\Users\\pushupek\\Side Projects\\cm-01-02\\build\\runtime-game\\") ||
    !read_at(p,match+0x8ebc,pointers,sizeof(pointers)) || pointers[0]!=match+0x930f ||
    pointers[1]!=match+0xabf2 || pointers[2]!=match+0x9330 || pointers[3]!=match+0xac13)return 4;
 FILE *out=fopen(argv[5],"wb");if(!out)return 5;
 ULONGLONG start=GetTickCount64();int error=0;
 for(unsigned i=0;i<count;i++) {
  unsigned char fields[0x3a];uint32_t crt,cursor,bias;
  if(!read_at(p,match+0x8e9e,fields,sizeof(fields)) || !read_at(p,0xad6c30,&crt,4) ||
     !read_at(p,0xde1f60,&cursor,4) || !read_at(p,0xde1f5c,&bias,4)){error=6;break;}
  fprintf(out,"{\"sample\":%u,\"elapsed_ms\":%llu,\"fields_hex\":\"",i,(unsigned long long)(GetTickCount64()-start));
  for(unsigned j=0;j<sizeof(fields);j++)fprintf(out,"%02x",fields[j]);
  fprintf(out,"\",\"random\":[%lu,%lu,%lu]}\n",(unsigned long)crt,(unsigned long)cursor,(unsigned long)bias);fflush(out);
  if(i+1<count)Sleep(interval);
 }
 fclose(out);CloseHandle(p);return error;
}
