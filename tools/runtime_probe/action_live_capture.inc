static uint32_t action_image_base=0x400000;static uint32_t action_va(uint32_t a){return action_image_base+a-0x400000;}
/* Captures action input/output in the already suspended debug event. */
#pragma pack(push,1)
typedef struct {uint32_t site,depth;int32_t bound,result;uint32_t before[3],after[3];} ActionDraw;
typedef struct {
 uint32_t id,precision,active,argument,side,field4d,mask[2],before_rng[3],after_rng[3];unsigned char counters_before[2],counters_after[2];uint32_t before[40];int8_t staff[40];uint32_t after[40],calls,continuation;int32_t delta;uint32_t ebx,ebp,edi;unsigned char frame[56];ActionDraw draws[8];uint32_t draw_count;int16_t field13a,field19c;int8_t match8ea9;unsigned char pad[3];
}ActionRow;
#pragma pack(pop)
static FILE *action_binary;static uint32_t action_completed,action_active,action_match,action_source,action_sp,action_depth,action_indices[8];static ActionRow action_row;static unsigned char action_table[204000];static int action_have_table;static char action_table_path[4096];
static int action_state(uint32_t*v){uint32_t cursor;if(!read_at(process,action_va(0xad6c30),v,4)||!read_at(process,action_va(0xde1f60),&cursor,4)||!read_at(process,action_va(0xde1f5c),v+2,4)||cursor<action_va(0xaa2454)||(cursor-action_va(0xaa2454))%4)return 0;v[1]=(cursor-action_va(0xaa2454))/4;return v[1]<51000;}
static int action_read_inputs(CONTEXT*c){
 memset(&action_row,0,sizeof(action_row));action_source=c->Ecx;action_sp=c->Esp;unsigned char source[446],players[40*446];uint32_t current;
 if(!read_at(process,action_source,source,sizeof(source)))return 0;memcpy(&action_match,source+0x19e,4);
 if(!action_match||!read_at(process,action_match+0xf582,&current,4)||!read_at(process,c->Esp+4,&action_row.argument,4)||!read_at(process,action_match+0x4796,players,sizeof(players)))return 0;
 action_row.id=action_completed;action_row.active=current==action_source;action_row.side=source[0x27];memcpy(&action_row.field4d,source+0x4d,4);memcpy(&action_row.field13a,source+0x13a,2);memcpy(&action_row.field19c,source+0x19c,2);
 if(!read_at(process,action_match+0x8ea9,&action_row.match8ea9,1)||!read_at(process,action_match+0x8d46,action_row.counters_before,2)||!action_state(action_row.before_rng))return 0;
 unsigned pc=(c->FloatSave.ControlWord>>8)&3;if(pc==1||((c->FloatSave.ControlWord>>10)&3)!=0)return 0;action_row.precision=pc==0?24:pc==2?53:64;
 for(unsigned j=0;j<40;j++){unsigned char*p=players+j*446;uint32_t record;memcpy(&action_row.before[j],p+0x1a2,4);memcpy(&record,p+0x69,4);if(record){action_row.mask[j/20]|=1u<<(j%20);if(!read_at(process,record+0x5d,action_row.staff+j,1))return 0;}}
 unsigned char table[204000];if(!read_at(process,action_va(0xaa2454),table,sizeof(table)))return 0;if(action_have_table){if(memcmp(action_table,table,sizeof(table)))return 0;}else{memcpy(action_table,table,sizeof(table));FILE*f=fopen(action_table_path,"wb");if(!f||fwrite(table,sizeof(table),1,f)!=1||fclose(f))return 0;action_have_table=1;}
 action_depth=0;action_active=1;return 1;
}
static int action_finish(CONTEXT*c,int continuation){
 if(action_depth)return 0;action_row.continuation=continuation;action_row.delta=continuation?(int32_t)(c->Esp-action_sp):8;
 if(continuation){action_row.ebx=c->Ebx;action_row.ebp=c->Ebp;action_row.edi=c->Edi;if(c->Esi!=action_source||!read_at(process,c->Esp,action_row.frame,56))return 0;}
 if(!read_at(process,action_match+0x8d46,action_row.counters_after,2)||!action_state(action_row.after_rng))return 0;
 for(unsigned j=0;j<40;j++)if(!read_at(process,action_match+0x4796+j*446+0x1a2,action_row.after+j,4))return 0;
 if(fwrite(&action_row,sizeof(action_row),1,action_binary)!=1||fflush(action_binary))return 0;action_completed++;action_active=0;return 1;
}
static int action_hit(unsigned point,CONTEXT*c){
 if(point==0){if(action_active)return 0;return action_read_inputs(c);}
 if(!action_active)return 1;
 if(point==1)return action_finish(c,1);
 if(point==2)return action_finish(c,0);
 if(point==3){uint32_t ret;if(!read_at(process,c->Esp,&ret,4)||ret!=action_va(0x70ed09))return 0;action_row.calls++;return 1;}
 if(point==4){if(action_depth>=8||action_row.draw_count>=8)return 0;unsigned index=action_row.draw_count++;ActionDraw*d=action_row.draws+index;uint32_t args[2];if(!read_at(process,c->Esp,args,8))return 0;d->site=args[0]-5-action_image_base+0x400000;d->depth=action_depth;d->bound=(int32_t)args[1];if(d->site!=0x70ecb8&&d->site!=0x70ed3c&&d->site!=0x70ed55&&d->site!=0x90d06e)return 0;action_indices[action_depth++]=index;return action_state(d->before);}
 if(point>=5){if(!action_depth)return 0;ActionDraw*d=action_row.draws+action_indices[--action_depth];if(action_va(d->site+5)!=sites[point])return 0;d->result=c->Eax;return action_state(d->after);}
 return 0;
}
