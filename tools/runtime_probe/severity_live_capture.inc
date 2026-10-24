static uint32_t action_image_base=0x400000;static uint32_t action_va(uint32_t a){return action_image_base+a-0x400000;}
typedef struct {uint32_t site,depth;int32_t bound,result;uint32_t before[3],after[3];}SeverityDraw;
#pragma pack(push,1)
typedef struct {uint32_t id,pc,match_token,args[5],before[3],after[3],values[6],count;SeverityDraw draws[10];}ActionRow;
#pragma pack(pop)
static FILE*action_binary;static uint32_t action_completed,action_active,action_depth;static ActionRow action_row;static unsigned char action_table[204000];static int action_have_table;static char action_table_path[4096];
static int action_state(uint32_t*v){uint32_t cursor;if(!read_at(process,action_va(0xad6c30),v,4)||!read_at(process,action_va(0xde1f60),&cursor,4)||!read_at(process,action_va(0xde1f5c),v+2,4)||cursor<action_va(0xaa2454)||(cursor-action_va(0xaa2454))%4)return 0;v[1]=(cursor-action_va(0xaa2454))/4;return v[1]<51000;}
static int action_hit(unsigned point,CONTEXT*c){
 ActionRow*r=&action_row;
 if(point==0){if(action_active)return 0;memset(r,0,sizeof(*r));if(!read_at(process,c->Esp+4,r->args,20)||!action_state(r->before))return 0;r->match_token=c->Ecx;unsigned pc=(c->FloatSave.ControlWord>>8)&3;if(pc==1||((c->FloatSave.ControlWord>>10)&3)!=0)return 0;r->pc=pc==0?24:pc==2?53:64;r->id=action_completed;unsigned char table[204000];if(!read_at(process,action_va(0xaa2454),table,sizeof(table)))return 0;if(action_have_table){if(memcmp(action_table,table,sizeof(table)))return 0;}else{memcpy(action_table,table,sizeof(table));FILE*f=fopen(action_table_path,"wb");if(!f||fwrite(table,sizeof(table),1,f)!=1||fclose(f))return 0;action_have_table=1;}action_active=1;action_depth=0;return write_byte(sites[2],0xcc);}
 if(!action_active)return 1;
 if(point==1){unsigned char frame[32];if(action_depth||!read_at(process,c->Esp,frame,32)||!action_state(r->after))return 0;r->values[0]=(uint32_t)(int32_t)(int8_t)frame[0x14];r->values[1]=(uint32_t)(int32_t)(int8_t)frame[0x15];r->values[2]=(uint32_t)(int32_t)(int8_t)frame[0x12];r->values[3]=(uint32_t)(int32_t)(int8_t)frame[0x13];memcpy(r->values+4,frame+0x18,8);if(fwrite(r,sizeof(*r),1,action_binary)!=1||fflush(action_binary))return 0;action_completed++;action_active=0;return write_byte(sites[2],originals[2]);}
 if(point==2){uint32_t args[2];if(action_depth||r->count>=10||!read_at(process,c->Esp,args,8))return 0;uint32_t site=args[0]-5-action_image_base+0x400000;unsigned found=0;for(unsigned j=3;j<13;j++)found|=action_va(site+5)==sites[j];if(!found)return 0;SeverityDraw*d=&r->draws[r->count++];d->site=site;d->bound=(int32_t)args[1];action_depth=1;return action_state(d->before);}
 if(point>=3&&point<13){if(!action_depth||r->count==0)return 0;SeverityDraw*d=&r->draws[r->count-1];if(action_va(d->site+5)!=sites[point])return 0;d->result=(int32_t)c->Eax;action_depth=0;return action_state(d->after);}return 0;
}
