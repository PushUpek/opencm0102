static uint32_t action_image_base=0x400000;static uint32_t action_va(uint32_t a){return action_image_base+a-0x400000;}
#pragma pack(push,1)
typedef struct {uint32_t site,depth;int32_t bound,result;uint32_t before[3],after[3];}FlagsDraw;
typedef struct {uint32_t id,pc;unsigned char candidate[446];uint8_t cover,ahead,flag_before,keeper_present;int8_t keeper_y;uint8_t pad;uint32_t role,before[3],after[3],flag_after,wide_calls,deep_calls;FlagsDraw draws[8];uint32_t draw_count;}FlagsRow;
typedef struct {FlagsRow row;uint32_t flag_pointer,kind;} ActionRow;
#pragma pack(pop)
static FILE*action_binary;static uint32_t action_completed,action_active,action_depth,action_index;static ActionRow action_row;static unsigned char action_table[204000];static int action_have_table;static char action_table_path[4096];
static int action_state(uint32_t*v){uint32_t cursor;if(!read_at(process,action_va(0xad6c30),v,4)||!read_at(process,action_va(0xde1f60),&cursor,4)||!read_at(process,action_va(0xde1f5c),v+2,4)||cursor<action_va(0xaa2454)||(cursor-action_va(0xaa2454))%4)return 0;v[1]=(cursor-action_va(0xaa2454))/4;return v[1]<51000;}
static int action_read_inputs(CONTEXT*c){
 if(action_active)return 0;memset(&action_row,0,sizeof(action_row));FlagsRow*r=&action_row.row;uint32_t match,keeper,roles;uint16_t role=0;
 if(!read_at(process,c->Esp+0x2c,&match,4)||!read_at(process,c->Esi,r->candidate,446)||!read_at(process,c->Esp+0x33,&r->cover,1)||!read_at(process,c->Esp+0x32,&r->ahead,1)||!read_at(process,c->Esp+0x26c,&action_row.flag_pointer,4)||!read_at(process,action_row.flag_pointer,&r->flag_before,1)||!read_at(process,c->Esp+0x258,&action_row.kind,4))return 0;
 action_row.kind=(uint32_t)(int32_t)(int8_t)action_row.kind;unsigned side=r->candidate[0x27];int slot=(int8_t)r->candidate[0x19];if(side>1)return 0;
 if(!read_at(process,match+0xf58e +side*4,&keeper,4))return 0;r->keeper_present=keeper!=0;if(keeper&&!read_at(process,keeper+0x103,&r->keeper_y,1))return 0;
 if(slot>=0&&slot<=10){if(!read_at(process,match+0x8ebc+side*4,&roles,4)||!read_at(process,roles+slot*2,&role,2))return 0;}r->role=role;
 unsigned pc=(c->FloatSave.ControlWord>>8)&3;if(pc==1||((c->FloatSave.ControlWord>>10)&3)!=0||!action_state(r->before))return 0;r->pc=pc==0?24:pc==2?53:64;r->id=action_completed;
 unsigned char table[204000];if(!read_at(process,action_va(0xaa2454),table,sizeof(table)))return 0;if(action_have_table){if(memcmp(action_table,table,sizeof(table)))return 0;}else{memcpy(action_table,table,sizeof(table));FILE*f=fopen(action_table_path,"wb");if(!f||fwrite(table,sizeof(table),1,f)!=1||fclose(f))return 0;action_have_table=1;}
 action_active=1;action_depth=0;return write_byte(sites[2],0xcc)&&write_byte(sites[5],0xcc)&&write_byte(sites[6],0xcc);
}
static int action_hit(unsigned point,CONTEXT*c){
 if(point==0)return action_read_inputs(c);if(!action_active)return 1;FlagsRow*r=&action_row.row;
 if(point==1){uint8_t flag;if(action_depth||!read_at(process,action_row.flag_pointer,&flag,1)||!action_state(r->after))return 0;r->flag_after=flag;if(fwrite(&action_row,sizeof(action_row),1,action_binary)!=1||fflush(action_binary))return 0;action_completed++;action_active=0;return write_byte(sites[2],originals[2])&&write_byte(sites[5],originals[5])&&write_byte(sites[6],originals[6]);}
 if(point==2){uint32_t args[2];if(action_depth||r->draw_count>=8||!read_at(process,c->Esp,args,8))return 0;uint32_t site=args[0]-5-action_image_base+0x400000;if((site!=0x6c94fb||args[1]!=10)&&(site!=0x6c9529||args[1]!=2))return 0;action_index=r->draw_count++;FlagsDraw*d=r->draws+action_index;d->site=site;d->bound=(int32_t)args[1];action_depth=1;return action_state(d->before);}
 if(point==3||point==4){if(action_depth!=1)return 0;FlagsDraw*d=r->draws+action_index;if(action_va(d->site+5)!=sites[point])return 0;d->result=(int32_t)c->Eax;action_depth=0;return action_state(d->after);}
 if(point==5){r->wide_calls++;return 1;}if(point==6){r->deep_calls++;return 1;}return 0;
}
