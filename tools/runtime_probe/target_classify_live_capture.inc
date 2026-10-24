static uint32_t action_image_base=0x400000;static uint32_t action_va(uint32_t a){return action_image_base+a-0x400000;}
typedef struct {uint32_t site,depth;int32_t bound,result;uint32_t before[3],after[3];}ClassDraw;
#pragma pack(push,1)
typedef struct {uint32_t id,pc;unsigned char candidate[446];int32_t score;uint8_t context,side,first,second,fallback;int8_t bonus;uint8_t flag,match_state;int8_t staff5c;uint8_t pad;uint16_t role;uint32_t distance,before[3],after[3],score_after,command,skipped,boxes,roles;ClassDraw draws[8];uint32_t draw_count;}ActionRow;
#pragma pack(pop)
static FILE*action_binary;static uint32_t action_completed,action_active,action_depth,action_indices[8];static ActionRow action_row;static unsigned char action_table[204000];static int action_have_table;static char action_table_path[4096];
static int action_state(uint32_t*v){uint32_t cursor;if(!read_at(process,action_va(0xad6c30),v,4)||!read_at(process,action_va(0xde1f60),&cursor,4)||!read_at(process,action_va(0xde1f5c),v+2,4)||cursor<action_va(0xaa2454)||(cursor-action_va(0xaa2454))%4)return 0;v[1]=(cursor-action_va(0xaa2454))/4;return v[1]<51000;}
static int action_read_inputs(CONTEXT*c){
 if(action_active)return 0;memset(&action_row,0,sizeof(action_row));ActionRow*r=&action_row;uint32_t flag,match,staff,tactics;
 if(!read_at(process,c->Esi,r->candidate,446)||!read_at(process,c->Esp+0x26c,&flag,4)||!read_at(process,flag,&r->flag,1)||!read_at(process,c->Esp+0x2c,&match,4)||!read_at(process,match+0x8ea9,&r->match_state,1)||!read_at(process,c->Esp+0x258,&r->context,1)||!read_at(process,c->Esp+0x34,&r->side,1)||!read_at(process,c->Esp+0x11,&r->first,1)||!read_at(process,c->Esp+0x12,&r->bonus,1)||!read_at(process,c->Esp+0x13,&r->fallback,1)||!read_at(process,c->Esp+0x1a,&r->second,1)||!read_at(process,c->Esp+0x28,&r->distance,4))return 0;
 r->score=c->Edi;memcpy(&staff,r->candidate+0x69,4);if(staff&&!read_at(process,staff+0x5c,&r->staff5c,1))return 0;
 uint32_t ownmatch;memcpy(&ownmatch,r->candidate+0x19e,4);int slot=(int8_t)r->candidate[0x19],side=(int8_t)r->candidate[0x27];if(ownmatch&&slot>=0&&slot<=10){if(side<0||side>1||!read_at(process,ownmatch+0x8ebc+side*4,&tactics,4)||!read_at(process,tactics+slot*2,&r->role,2))return 0;}
 unsigned pc=(c->FloatSave.ControlWord>>8)&3;if(pc==1||((c->FloatSave.ControlWord>>10)&3)!=0||!action_state(r->before))return 0;r->pc=pc==0?24:pc==2?53:64;r->id=action_completed;
 unsigned char table[204000];if(!read_at(process,action_va(0xaa2454),table,sizeof(table)))return 0;if(action_have_table){if(memcmp(action_table,table,sizeof(table)))return 0;}else{memcpy(action_table,table,sizeof(table));FILE*f=fopen(action_table_path,"wb");if(!f||fwrite(table,sizeof(table),1,f)!=1||fclose(f))return 0;action_have_table=1;}
 action_active=1;action_depth=0;return write_byte(sites[3],0xcc)&&write_byte(sites[8],0xcc)&&write_byte(sites[9],0xcc);
}
static int action_hit(unsigned point,CONTEXT*c){
 if(point==0)return action_read_inputs(c);if(!action_active)return 1;ActionRow*r=&action_row;
 if(point==1||point==2){uint8_t command;if(action_depth||!read_at(process,c->Esp+0x1a,&command,1)||!action_state(r->after))return 0;r->score_after=c->Edi;r->command=command;r->skipped=point==2;if(fwrite(r,sizeof(*r),1,action_binary)!=1||fflush(action_binary))return 0;action_completed++;action_active=0;return write_byte(sites[3],originals[3])&&write_byte(sites[8],originals[8])&&write_byte(sites[9],originals[9]);}
 if(point==3){uint32_t args[2];if(action_depth>=8||r->draw_count>=8||!read_at(process,c->Esp,args,8))return 0;uint32_t site=args[0]-5-action_image_base+0x400000;const uint32_t allowed[]={0x6c9651,0x6c96bc,0x6c9729,0x90d06e};unsigned found=0;for(unsigned j=0;j<4;j++)found|=site==allowed[j];if(!found)return 0;unsigned index=r->draw_count++;action_indices[action_depth]=index;ClassDraw*d=r->draws+index;d->site=site;d->bound=(int32_t)args[1];d->depth=action_depth++;return action_state(d->before);}
 if(point>=4&&point<=7){if(!action_depth)return 0;ClassDraw*d=r->draws+action_indices[action_depth-1];if(action_va(d->site+5)!=sites[point])return 0;d->result=(int32_t)c->Eax;action_depth--;return action_state(d->after);}
 if(point==8){r->boxes++;return 1;}if(point==9){r->roles++;return 1;}return 0;
}
