static uint32_t action_image_base=0x400000;static uint32_t action_va(uint32_t a){return action_image_base+a-0x400000;}
typedef struct {uint32_t site,depth;int32_t bound,result;uint32_t before[3],after[3];}FlagsDraw;
#pragma pack(push,1)
typedef struct {uint32_t id,pc;unsigned char candidate[446],source[446];uint8_t present,matches,flag;int8_t command;int16_t relation;uint16_t pad;uint32_t before[3],after[3];int32_t factor,score;uint32_t command_after,factor_calls,zone_calls,relation_calls;FlagsDraw draws[8];uint32_t draw_count;}ActionRow;
#pragma pack(pop)
static FILE*action_binary;static uint32_t action_completed,action_active,action_depth,action_index;static ActionRow action_row;static unsigned char action_table[204000];static int action_have_table;static char action_table_path[4096];
static int action_state(uint32_t*v){uint32_t cursor;if(!read_at(process,action_va(0xad6c30),v,4)||!read_at(process,action_va(0xde1f60),&cursor,4)||!read_at(process,action_va(0xde1f5c),v+2,4)||cursor<action_va(0xaa2454)||(cursor-action_va(0xaa2454))%4)return 0;v[1]=(cursor-action_va(0xaa2454))/4;return v[1]<51000;}
static int action_read_inputs(CONTEXT*c){
 if(action_active)return 0;memset(&action_row,0,sizeof(action_row));ActionRow*r=&action_row;uint32_t flag_pointer;
 if(!read_at(process,c->Esi,r->candidate,446)||!read_at(process,c->Esp+0x26c,&flag_pointer,4)||!read_at(process,flag_pointer,&r->flag,1)||!read_at(process,c->Esp+0x12,&r->command,1))return 0;
 r->present=c->Ebp!=0;if(r->present&&!read_at(process,c->Ebp,r->source,446))return 0;uint32_t linked;memcpy(&linked,r->candidate+0x1a6,4);r->matches=r->present&&linked==c->Ebp;
 unsigned pc=(c->FloatSave.ControlWord>>8)&3;if(pc==1||((c->FloatSave.ControlWord>>10)&3)!=0||!action_state(r->before))return 0;r->pc=pc==0?24:pc==2?53:64;r->id=action_completed;
 unsigned char table[204000];if(!read_at(process,action_va(0xaa2454),table,sizeof(table)))return 0;if(action_have_table){if(memcmp(action_table,table,sizeof(table)))return 0;}else{memcpy(action_table,table,sizeof(table));FILE*f=fopen(action_table_path,"wb");if(!f||fwrite(table,sizeof(table),1,f)!=1||fclose(f))return 0;action_have_table=1;}
 action_active=1;action_depth=0;return write_byte(sites[2],0xcc)&&write_byte(sites[9],0xcc)&&write_byte(sites[10],0xcc);
}
static int action_hit(unsigned point,CONTEXT*c){
 if(point==0)return action_read_inputs(c);if(!action_active)return 1;ActionRow*r=&action_row;
 if(point==1){uint8_t command;if(action_depth||!read_at(process,c->Esp+0x12,&command,1)||!action_state(r->after))return 0;r->score=c->Edi;r->command_after=command;if(fwrite(r,sizeof(*r),1,action_binary)!=1||fflush(action_binary))return 0;action_completed++;action_active=0;return write_byte(sites[2],originals[2])&&write_byte(sites[9],originals[9])&&write_byte(sites[10],originals[10]);}
 if(point==2){uint32_t args[2];if(action_depth||r->draw_count>=8||!read_at(process,c->Esp,args,8))return 0;uint32_t site=args[0]-5-action_image_base+0x400000;const uint32_t allowed[]={0x6c9569,0x6c95a6,0x6c95af,0x6c95c0,0x6c95ec,0x6c95fa};unsigned found=0;for(unsigned j=0;j<6;j++)found|=site==allowed[j];if(!found)return 0;action_index=r->draw_count++;FlagsDraw*d=r->draws+action_index;d->site=site;d->bound=(int32_t)args[1];if(site==0x6c9569){/* The full factor return is captured at the first RNG return site below. */}action_depth=1;return action_state(d->before);}
 if(point>=3&&point<=8){if(action_depth!=1)return 0;FlagsDraw*d=r->draws+action_index;if(action_va(d->site+5)!=sites[point])return 0;d->result=(int32_t)c->Eax;action_depth=0;return action_state(d->after);}
 if(point==9){r->factor_calls++;r->factor=(int32_t)c->Eax;return 1;}if(point==10){r->zone_calls++;return 1;}if(point==11){r->relation_calls++;r->relation=(int16_t)c->Eax;return 1;}return 0;
}
