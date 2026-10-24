/* Read-only candidate inventory. Manager address must come from a verified
 * current expiry trace in this same process, never guessed from the disk EXE. */
#define main unused_main
#include "main.c"
#undef main
int main(int argc,char**argv){if(argc!=3)return 1;DWORD pid=strtoul(argv[1],NULL,0);uint32_t address=strtoul(argv[2],NULL,0);HANDLE p=OpenProcess(PROCESS_QUERY_INFORMATION|PROCESS_VM_READ,FALSE,pid);if(!p)return 2;uint32_t manager[4],count,staff_base,global_gate;if(!read_at(p,address,manager,16)||!read_at(p,0xae2364,&count,4)||!read_at(p,0xae23bc,&staff_base,4)||!read_at(p,0xad9c6c,&global_gate,4)||!manager[0]||!manager[1]||count>100000||manager[2]>100000)return 3;
unsigned char*rows=malloc(count*31),*injuries=malloc(manager[2]*48);if(!rows||!injuries||!read_at(p,manager[0],rows,count*31)||!read_at(p,manager[1],injuries,manager[2]*48))return 4;
unsigned active=0,candidates=0;printf("{\"pid\":%lu,\"manager\":%u,\"staff_count\":%u,\"pool_capacity\":%u,\"global_ad9c6c\":%u,\"candidates\":[",pid,address,count,manager[2],global_gate);
for(unsigned j=0;j<count;j++){uint32_t index;memcpy(&index,rows+j*31+14,4);if(index==0xffffffff)continue;if(index>=manager[2])return 5;active++;if(injuries[index*48]!=81)continue;unsigned char source[110],player35=0;uint32_t player,club;if(!read_at(p,staff_base+j*110,source,110))return 6;memcpy(&player,source+0x61,4);memcpy(&club,source+0x39,4);if(player&&!read_at(p,player+0x35,&player35,1))return 7;if(candidates++)putchar(',');printf("{\"staff_id\":%u,\"index\":%u,\"club_present\":%s,\"player_present\":%s,\"player35_low6\":%u,\"row_hex\":\"",j,index,club?"true":"false",player?"true":"false",player35&63);for(unsigned z=0;z<31;z++)printf("%02x",rows[j*31+z]);printf("\",\"injury_hex\":\"");for(unsigned z=0;z<48;z++)printf("%02x",injuries[index*48+z]);fputs("\"}",stdout);}
printf("],\"active_records\":%u,\"candidate_count\":%u}\n",active,candidates);free(rows);free(injuries);CloseHandle(p);return 0;}
