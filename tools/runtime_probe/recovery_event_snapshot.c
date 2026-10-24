/* Read aftermath of an entry-observed expiry in the verified isolated process. */
#define main unused_main
#include "main.c"
#undef main
int main(int argc,char**argv){if(argc!=6)return 1;DWORD pid=strtoul(argv[1],NULL,0);uint32_t manager=strtoul(argv[2],NULL,0),staff=strtoul(argv[3],NULL,0),injury=strtoul(argv[4],NULL,0);HANDLE p=OpenProcess(PROCESS_QUERY_INFORMATION|PROCESS_VM_READ,FALSE,pid);if(!p)return 2;
unsigned char m[16],s[110],row[31],in[48],history[8];uint32_t base,id,history_ptr,path_ptr;if(!read_at(p,manager,m,16)||!read_at(p,staff,s,110))return 3;memcpy(&base,m,4);memcpy(&id,s,4);memcpy(&history_ptr,m+12,4);if(id>100000||!read_at(p,base+id*31,row,31)||!read_at(p,injury,in,48)||!read_at(p,history_ptr,history,8))return 4;memcpy(&path_ptr,history,4);char name[1024];unsigned n=0;for(;n<sizeof(name)-1;n++){if(!read_at(p,path_ptr+n,name+n,1))return 5;if(!name[n])break;}if(n==sizeof(name)-1)return 6;
FILE*f=fopen(argv[5],"wb");if(!f)return 7;uint32_t hdr[]={0x31505245,id,manager,staff,injury,n};if(fwrite(hdr,sizeof(hdr),1,f)!=1||fwrite(m,16,1,f)!=1||fwrite(s,110,1,f)!=1||fwrite(row,31,1,f)!=1||fwrite(in,48,1,f)!=1||fwrite(history,8,1,f)!=1||fwrite(name,n,1,f)!=1||fclose(f))return 8;CloseHandle(p);return 0;}
