static uint32_t action_image_base=0x400000;static uint32_t action_va(uint32_t a){return action_image_base+a-0x400000;}
typedef struct {uint32_t site,depth;int32_t bound,result;uint32_t before[3],after[3];}RiskDraw;
#pragma pack(push,1)
typedef struct {uint32_t id,pc,match_token,args[5],before[3],after[3],values[6],count;RiskDraw draws[11];unsigned char player[446],staff[110],info[64],recovery_info[64],row_before[31],row_after[31],current[8],scratch_before[8],scratch_after[8];uint32_t record_count,index_limit,injury_count,lookup_token,hint,hint_calls,lookup_calls;}ActionRow;
#pragma pack(pop)
static FILE*action_binary,*action_inputs;static uint32_t action_completed,action_active,action_depth,action_skipped,action_row_address,action_injuries;static ActionRow action_row;static unsigned char action_table[204000];static int action_have_table;static char action_table_path[4096],action_inputs_path[4096];
static uint32_t risk_u32(const void*p){uint32_t v;memcpy(&v,p,4);return v;}
static int action_state(uint32_t*v){uint32_t cursor;if(!read_at(process,action_va(0xad6c30),v,4)||!read_at(process,action_va(0xde1f60),&cursor,4)||!read_at(process,action_va(0xde1f5c),v+2,4)||cursor<action_va(0xaa2454)||(cursor-action_va(0xaa2454))%4)return 0;v[1]=(cursor-action_va(0xaa2454))/4;return v[1]<51000;}
static int action_hit(unsigned point,CONTEXT*c){
 ActionRow*r=&action_row;
 if(point==0){if(action_active)return 0;memset(r,0,sizeof(*r));if(!read_at(process,c->Esp+4,r->args,20))return 0;
 if(!r->args[0]){action_skipped++;return 1;}
 if(!read_at(process,r->args[0],r->player,446))return 0;uint32_t staff=risk_u32(r->player+0x69),info=risk_u32(r->player+0x6d),manager,rm[3];if(!staff||!info){action_skipped++;return 1;}
 if(!read_at(process,staff,r->staff,110)||!read_at(process,info,r->info,64)||!read_at(process,action_va(0xb63d28),&manager,4)||!manager||!read_at(process,manager,rm,12)||!read_at(process,action_va(0xae2364),&r->record_count,4)||!read_at(process,action_va(0xae2c90),r->current,8)||!read_at(process,action_va(0xae2428),r->scratch_before,8))return 0;
 int32_t id=(int32_t)risk_u32(r->staff);if(id<0||r->record_count>1000000||rm[2]>32768){action_skipped++;return 1;}r->index_limit=rm[2];r->injury_count=rm[1]?rm[2]+1:0;action_injuries=rm[1];action_row_address=0;
 if((uint32_t)id<r->record_count){action_row_address=rm[0]+id*31;if(!read_at(process,action_row_address,r->row_before,31))return 0;}uint32_t ri=risk_u32(r->staff+0x61);if(ri&&!read_at(process,ri,r->recovery_info,64))return 0;
 int32_t ix=(int32_t)risk_u32(r->row_before+14);if((uint32_t)id<r->record_count&&ri&&memcmp(r->row_before,r->current,4)&&(risk_u32(r->staff+0x24)||risk_u32(r->staff+0x39)||(ix>=0&&ix<=(int32_t)r->index_limit))){action_skipped++;return 1;}
 uint32_t field=risk_u32(r->player+0x4d)&0x7fffffff;if(field&&(field<0x2f800000||field>0x47000000)){action_skipped++;return 1;}
 if(!action_state(r->before))return 0;r->match_token=c->Ecx;unsigned pc=(c->FloatSave.ControlWord>>8)&3;if(pc==1||((c->FloatSave.ControlWord>>10)&3)!=0)return 0;r->pc=pc==0?24:pc==2?53:64;r->id=action_completed;
 unsigned char table[204000];if(!read_at(process,action_va(0xaa2454),table,sizeof(table)))return 0;if(action_have_table){if(memcmp(action_table,table,sizeof(table)))return 0;}else{memcpy(action_table,table,sizeof(table));FILE*f=fopen(action_table_path,"wb");if(!f||fwrite(table,sizeof(table),1,f)!=1||fclose(f))return 0;action_have_table=1;}
 size_t size=(size_t)r->injury_count*48;unsigned char*injuries=malloc(size?size:1),classes[3328];if(!injuries||(size&&!read_at(process,action_injuries,injuries,size))||!read_at(process,action_va(0x9e7459),classes,sizeof(classes))){free(injuries);return 0;}uint32_t header[]={r->id,r->injury_count};int written=fwrite(header,8,1,action_inputs)==1&&(!size||fwrite(injuries,size,1,action_inputs)==1)&&fwrite(classes,sizeof(classes),1,action_inputs)==1&&!fflush(action_inputs);free(injuries);if(!written)return 0;
 action_active=1;action_depth=0;return write_byte(sites[2],0xcc);}
 if(!action_active)return 1;
 if(point==1){unsigned char frame[32];if(action_depth||!read_at(process,c->Esp,frame,32)||!action_state(r->after)||!read_at(process,action_va(0xae2428),r->scratch_after,8))return 0;if(action_row_address&&!read_at(process,action_row_address,r->row_after,31))return 0;r->values[0]=(uint32_t)(int32_t)(int8_t)frame[0x14];r->values[1]=(uint32_t)(int32_t)(int8_t)frame[0x15];r->values[2]=(uint32_t)(int32_t)(int8_t)frame[0x12];r->values[3]=(uint32_t)(int32_t)(int8_t)frame[0x13];memcpy(r->values+4,frame+0x18,8);if(fwrite(r,sizeof(*r),1,action_binary)!=1||fflush(action_binary))return 0;action_completed++;action_active=0;return write_byte(sites[2],originals[2]);}
 if(point==2){uint32_t args[2];if(action_depth||r->count>=11||!read_at(process,c->Esp,args,8))return 0;uint32_t site=args[0]-5-action_image_base+0x400000;unsigned found=0;for(unsigned j=3;j<=13;j++)found|=action_va(site+5)==sites[j];if(!found)return 0;RiskDraw*d=&r->draws[r->count++];d->site=site;d->bound=(int32_t)args[1];action_depth=1;return action_state(d->before);}
 if(point>=3&&point<=13){if(!action_depth||r->count==0)return 0;RiskDraw*d=&r->draws[r->count-1];if(action_va(d->site+5)!=sites[point])return 0;d->result=(int32_t)c->Eax;action_depth=0;return action_state(d->after);}
 if(point==14){r->lookup_calls++;if(c->Eax){if(c->Eax<action_injuries||(c->Eax-action_injuries)%48||(c->Eax-action_injuries)/48>=r->injury_count)return 0;r->lookup_token=(c->Eax-action_injuries)/48+1;}return 1;}
 if(point==15||point==16){r->hint_calls++;r->hint=c->Eax&255;return 1;}return 0;
}
