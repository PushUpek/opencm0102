static uint32_t action_image_base=0x400000;static uint32_t action_va(uint32_t a){return action_image_base+a-0x400000;}
#pragma pack(push,1)
typedef struct {uint32_t id,pc,factor,distance;int32_t base,a,b;uint32_t before[3],after[3],threshold;int32_t bound,result;uint32_t accepted,kind,index,commands,variant_after[3];} ActionRow;
#pragma pack(pop)
static FILE*action_binary;static uint32_t action_completed,action_active,action_depth;static ActionRow action_row;static unsigned char action_table[204000];static int action_have_table;static char action_table_path[4096];
static int action_state(uint32_t*v){uint32_t cursor;if(!read_at(process,action_va(0xad6c30),v,4)||!read_at(process,action_va(0xde1f60),&cursor,4)||!read_at(process,action_va(0xde1f5c),v+2,4)||cursor<action_va(0xaa2454)||(cursor-action_va(0xaa2454))%4)return 0;v[1]=(cursor-action_va(0xaa2454))/4;return v[1]<51000;}
static int action_read_inputs(CONTEXT*c){
 if(action_active)return 0;memset(&action_row,0,sizeof(action_row));ActionRow*r=&action_row;int8_t a,b;r->id=action_completed;if(!read_at(process,c->Esp+0x258,&r->kind,4))return 0;r->kind=(uint32_t)(int32_t)(int8_t)r->kind;if(r->kind!=15&&r->kind!=16&&r->kind!=103)return 0;r->base=(int16_t)c->Eax;
 if(!read_at(process,c->Esp+0x1c,&r->factor,4)||!read_at(process,c->Esp+0x28,&r->distance,4)||!read_at(process,c->Esi+0x10a,&a,1)||!read_at(process,c->Esi+0x10d,&b,1)||!action_state(r->before))return 0;r->a=a;r->b=b;
 if((r->base!=3&&r->base!=5&&r->base!=10)||r->factor<0x3d4ccccd||r->factor>=0x7f800000||r->distance>=0x7f800000)return 0;
 unsigned pc=(c->FloatSave.ControlWord>>8)&3;if(pc==1||((c->FloatSave.ControlWord>>10)&3)!=0)return 0;r->pc=pc==0?24:pc==2?53:64;
 unsigned char table[204000];if(!read_at(process,action_va(0xaa2454),table,sizeof(table)))return 0;if(action_have_table){if(memcmp(action_table,table,sizeof(table)))return 0;}else{memcpy(action_table,table,sizeof(table));FILE*f=fopen(action_table_path,"wb");if(!f||fwrite(table,sizeof(table),1,f)!=1||fclose(f))return 0;action_have_table=1;}
 action_depth=0;action_active=1;return write_byte(sites[3],0xcc);
}
static int action_finish(void){if(fwrite(&action_row,sizeof(action_row),1,action_binary)!=1||fflush(action_binary))return 0;action_completed++;action_active=0;return write_byte(sites[3],originals[3]);}
static int action_hit(unsigned point,CONTEXT*c){
 if(point==0)return action_read_inputs(c);if(!action_active)return 1;ActionRow*r=&action_row;
 if(point==1||point==2){if(action_depth)return 0;r->accepted=point==1;if(!read_at(process,c->Esp+0x14,&r->threshold,4)||!action_state(r->after))return 0;if(point==1)return 1;memcpy(r->variant_after,r->after,12);return action_finish();}
 if(point==3){uint32_t args[2];if(action_depth||!read_at(process,c->Esp,args,8))return 0;if(r->accepted){if(args[0]!=action_va(0x6c8df1)||args[1]!=4)return 0;}else{if(args[0]!=action_va(0x6c8dcb))return 0;r->bound=(int32_t)args[1];}action_depth=1;return 1;}
 if(point==4){if(action_depth!=1||r->accepted)return 0;action_depth=0;r->result=(int32_t)c->Eax;return 1;}
 if(point==5){if(action_depth!=1||!r->accepted||c->Eax>3)return 0;action_depth=0;r->index=c->Eax;return 1;}
 if(point==6){if(action_depth||!r->accepted||!read_at(process,c->Esp+0x11,&r->commands,3)||!action_state(r->variant_after))return 0;return action_finish();}return 0;
}
