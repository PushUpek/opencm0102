/* Read-only queue snapshot; caller verifies isolated module/CWD before use. */
#define main unused_startup_probe_main
#include "main.c"
#undef main
int main(int argc,char **argv){
 if(argc!=3)return 1;DWORD pid=strtoul(argv[1],NULL,0);HANDLE p=OpenProcess(PROCESS_QUERY_INFORMATION|PROCESS_VM_READ,FALSE,pid);if(!p)return 2;
 uint32_t ptr,state[5],hm_ptr,hm[2];if(!read_at(p,0xb7431c,&ptr,4))return 3;
 if(!ptr){printf("{\"pid\":%lu,\"phase\":\"queue_context_uninitialized\"}\n",pid);CloseHandle(p);return 3;}
 if(!read_at(p,ptr,state,20)||!read_at(p,0xb63c98,&hm_ptr,4))return 3;
 if(!hm_ptr){printf("{\"pid\":%lu,\"phase\":\"manager_context_uninitialized\"}\n",pid);CloseHandle(p);return 3;}
 if(!read_at(p,hm_ptr,hm,8))return 3;
 if(state[1]>6400||hm[1]>64)return 4;unsigned bytes=state[1]*223,part_bytes=hm[1]*12;
 unsigned char *data=malloc(bytes?bytes:1),*again=malloc(bytes?bytes:1);uint32_t *parts=malloc(part_bytes?part_bytes:4),*parts_again=malloc(part_bytes?part_bytes:4),after[5];
 if(!data||!again||!parts||!parts_again)return 5;
 if((bytes&&!read_at(p,state[0],data,bytes))||(part_bytes&&!read_at(p,state[2],parts,part_bytes))||!read_at(p,ptr,after,20)||(bytes&&!read_at(p,state[0],again,bytes))||(part_bytes&&!read_at(p,state[2],parts_again,part_bytes)))return 6;
 if(memcmp(state,after,20)||memcmp(data,again,bytes)||memcmp(parts,parts_again,part_bytes))return 7;
 unsigned active=0,messages=0;for(unsigned j=0;j<hm[1];j++){int32_t start=(int32_t)parts[j*3];if(start==-1)continue;if(start<0||(uint32_t)start+100>state[1]||parts[j*3+1]<(uint32_t)start||parts[j*3+1]>=(uint32_t)start+100)return 8;active++;for(unsigned k=0;k<100;k++){uint32_t type;memcpy(&type,data+(start+k)*223,4);if(type==2001)messages++;}}
 FILE *f=fopen(argv[2],"wb");if(!f)return 9;uint32_t header[]={0x314c514e,state[1],hm[1],state[4]};if(fwrite(header,4,4,f)!=4||fwrite(parts,1,part_bytes,f)!=part_bytes||fwrite(data,1,bytes,f)!=bytes||fclose(f))return 10;
 printf("{\"pid\":%lu,\"allocated_slots\":%u,\"manager_rows\":%u,\"active_partitions\":%u,\"message2001_slots\":%u,\"counter\":%u,\"double_read_equal\":true}\n",pid,state[1],hm[1],active,messages,state[4]);
 free(parts);free(parts_again);free(data);free(again);CloseHandle(p);return 0;
}
