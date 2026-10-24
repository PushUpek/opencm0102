static uint32_t action_image_base=0x400000;static uint32_t action_va(uint32_t a){return action_image_base+a-0x400000;}
#pragma pack(push,1)
typedef struct {uint32_t id,pc,before,attribute,amount;int32_t command;uint32_t after,before_rng[3],after_rng[3];unsigned char before_player[446],after_player[446];}ActionRow;
#pragma pack(pop)
static FILE*action_binary;static uint32_t action_completed,action_active,action_player,action_sp,action_cw;static ActionRow action_row;static char action_table_path[4096];
static int action_state(uint32_t*v){uint32_t cursor;if(!read_at(process,action_va(0xad6c30),v,4)||!read_at(process,action_va(0xde1f60),&cursor,4)||!read_at(process,action_va(0xde1f5c),v+2,4)||cursor<action_va(0xaa2454)||(cursor-action_va(0xaa2454))%4)return 0;v[1]=(cursor-action_va(0xaa2454))/4;return v[1]<51000;}
static int action_hit(unsigned point,CONTEXT*c){
 ActionRow*r=&action_row;
 if(point==0){if(action_active)return 0;memset(r,0,sizeof(*r));uint32_t args[3];if(!read_at(process,c->Esp,args,12)||!read_at(process,c->Ecx,r->before_player,446)||!action_state(r->before_rng))return 0;action_player=c->Ecx;action_sp=c->Esp;action_cw=c->FloatSave.ControlWord;unsigned pc=(action_cw>>8)&3;if(pc==1||((action_cw>>10)&3)!=0)return 0;r->pc=pc==0?24:pc==2?53:64;r->id=action_completed;memcpy(&r->before,r->before_player+0x4d,4);memcpy(&r->attribute,r->before_player+0xd5,4);r->amount=args[1];r->command=(int16_t)args[2];action_active=1;return 1;}
 if(!action_active)return 1;
 if(point==1||point==2){if(c->Esp!=action_sp||c->FloatSave.ControlWord!=action_cw||!read_at(process,action_player,r->after_player,446)||!action_state(r->after_rng))return 0;memcpy(&r->after,r->after_player+0x4d,4);if(fwrite(r,sizeof(*r),1,action_binary)!=1||fflush(action_binary))return 0;action_completed++;action_active=0;return 1;}return 0;
}
