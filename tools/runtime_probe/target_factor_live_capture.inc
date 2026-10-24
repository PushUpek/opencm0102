static uint32_t action_image_base=0x400000;static uint32_t action_va(uint32_t a){return action_image_base+a-0x400000;}
#pragma pack(push,1)
typedef struct {uint32_t site,depth;int32_t bound,result;uint32_t before[3],after[3];} FactorDraw;
typedef struct{uint32_t id,precision;unsigned char source[446],candidate[446];int8_t x,y,phase;uint8_t match_byte;uint32_t flags[2],team_flags,tactic,before[3],after[3],factor,distance,hit,flags_calls;FactorDraw draws[8];uint32_t draw_count;}FactorRow;
typedef struct{FactorRow row;uint32_t source_token;}ActionRow;
#pragma pack(pop)
static FILE*action_binary;static uint32_t action_completed,action_active,action_skipped,action_depth,action_indices[8];static ActionRow action_row;static unsigned char action_table[204000];static int action_have_table;static char action_table_path[4096];
static int action_state(uint32_t*v){uint32_t cursor;if(!read_at(process,action_va(0xad6c30),v,4)||!read_at(process,action_va(0xde1f60),&cursor,4)||!read_at(process,action_va(0xde1f5c),v+2,4)||cursor<action_va(0xaa2454)||(cursor-action_va(0xaa2454))%4)return 0;v[1]=(cursor-action_va(0xaa2454))/4;return v[1]<51000;}
static uint32_t factor_word(const void*p){uint32_t v;memcpy(&v,p,4);return v;}
static int factor_field(uint32_t v){v&=0x7fffffff;return !v||(v>=0x2f800000&&v<=0x47000000);}
static int action_read_inputs(CONTEXT*c){
 if(action_active)return 0;memset(&action_row,0,sizeof(action_row));FactorRow*r=&action_row.row;uint32_t match;
 if(!c->Ebp){action_skipped++;return 1;}if(!read_at(process,c->Esp+0x2c,&match,4)||!read_at(process,c->Ebp,r->source,446)||!read_at(process,c->Esi,r->candidate,446)||!read_at(process,match+0x8ea7,&r->x,3))return 0;
 if(r->source[0x27]>1||r->candidate[0x27]>1||r->x<0||r->x>8||r->y<0||r->y>11||!factor_field(factor_word(r->candidate+0x75))||!factor_field(factor_word(r->candidate+0x4d))){action_skipped++;return 1;}
 action_row.source_token=c->Ebp;r->id=action_completed;unsigned side=r->candidate[0x27],slot=r->candidate[0x19],other=r->source[0x27]==0;uint32_t roles;
 if(!read_at(process,match+0xaa6d+side*0x18e3+slot*8,r->flags,8)||!read_at(process,match+0x9766+other*0x18e3,&r->team_flags,4)||!read_at(process,match+0x1ab+other,&r->match_byte,1)||!action_state(r->before))return 0;
 if(slot<=10){if(!read_at(process,match+0x8ebc+side*4,&roles,4)||!roles||!read_at(process,roles+slot*2,&r->tactic,2))return 0;}
 unsigned pc=(c->FloatSave.ControlWord>>8)&3;if(pc==1||((c->FloatSave.ControlWord>>10)&3)!=0)return 0;r->precision=pc==0?24:pc==2?53:64;
 unsigned char table[204000];if(!read_at(process,action_va(0xaa2454),table,sizeof(table)))return 0;if(action_have_table){if(memcmp(action_table,table,sizeof(table)))return 0;}else{memcpy(action_table,table,sizeof(table));FILE*f=fopen(action_table_path,"wb");if(!f||fwrite(table,sizeof(table),1,f)!=1||fclose(f))return 0;action_have_table=1;}
 action_depth=0;action_active=1;if(!write_byte(sites[2],0xcc)||!write_byte(sites[3],0xcc))return 0;return 1;
}
static int action_finish(CONTEXT*c){if(action_depth)return 0;FactorRow*r=&action_row.row;if(!read_at(process,c->Esp+0x1c,&r->factor,4)||!read_at(process,c->Esp+0x28,&r->distance,4)||!action_state(r->after))return 0;r->hit=1;if(fwrite(&action_row,sizeof(action_row),1,action_binary)!=1||fflush(action_binary))return 0;action_completed++;action_active=0;return write_byte(sites[2],originals[2])&&write_byte(sites[3],originals[3]);}
static int action_hit(unsigned point,CONTEXT*c){
 if(point==0)return action_read_inputs(c);if(!action_active)return 1;FactorRow*r=&action_row.row;if(point==1)return action_finish(c);if(point==2){r->flags_calls++;return 1;}
 if(point==3){if(action_depth>=8||r->draw_count>=8)return 0;unsigned index=r->draw_count++;FactorDraw*d=r->draws+index;uint32_t args[2];if(!read_at(process,c->Esp,args,8))return 0;d->site=args[0]-5-action_image_base+0x400000;d->depth=action_depth;d->bound=(int32_t)args[1];if(d->site!=0x6c8a66&&d->site!=0x6c8a7c&&d->site!=0x90d06e)return 0;action_indices[action_depth++]=index;return action_state(d->before);}
 if(point>=4){if(!action_depth)return 0;FactorDraw*d=r->draws+action_indices[--action_depth];if(action_va(d->site+5)!=sites[point])return 0;d->result=c->Eax;return action_state(d->after);}return 0;
}
