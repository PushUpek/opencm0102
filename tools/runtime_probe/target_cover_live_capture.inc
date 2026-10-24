static uint32_t action_image_base=0x400000;static uint32_t action_va(uint32_t a){return action_image_base+a-0x400000;}
#pragma pack(push,1)
typedef struct {int8_t slot,side,x,y;uint32_t match;} CoverPlayer;
typedef struct {uint32_t id,pc;unsigned char source[446];CoverPlayer players[40];uint16_t roles[2][11];int16_t angle;int8_t bucket;uint8_t pad;uint32_t threshold,value,threshold_hit,role_calls,distance_calls;}CoverRow;
typedef struct {CoverRow row;uint32_t before[3],after[3],caller;}ActionRow;
#pragma pack(pop)
static FILE*action_binary;static uint32_t action_completed,action_active,action_skipped;static ActionRow action_row;static char action_table_path[4096];
static int action_state(uint32_t*v){uint32_t cursor;if(!read_at(process,action_va(0xad6c30),v,4)||!read_at(process,action_va(0xde1f60),&cursor,4)||!read_at(process,action_va(0xde1f5c),v+2,4)||cursor<action_va(0xaa2454)||(cursor-action_va(0xaa2454))%4)return 0;v[1]=(cursor-action_va(0xaa2454))/4;return v[1]<51000;}
static uint32_t cover_word(const void*p){uint32_t v;memcpy(&v,p,4);return v;}
static int action_read_inputs(CONTEXT*c){
 if(action_active)return 0;memset(&action_row,0,sizeof(action_row));CoverRow*r=&action_row.row;uint32_t args[2],match=c->Ecx;if(!read_at(process,c->Esp,args,8)||!read_at(process,args[1],r->source,446))return 0;
 int side=r->source[0x27],x=(int8_t)r->source[0x102],y=(int8_t)r->source[0x103];if(!match||side>1||x<0||x>8||y<0||y>11){action_skipped++;return 1;}
 unsigned char players[40*446];if(!read_at(process,match+0x4796,players,sizeof(players)))return 0;
 for(unsigned j=0;j<40;j++){CoverPlayer*p=r->players+j;unsigned char*b=players+j*446;p->slot=b[0x19];p->side=b[0x27];p->x=b[0x102];p->y=b[0x103];uint32_t context=cover_word(b+0x19e);if(p->slot>=0&&p->slot<=10&&context&&context!=match){action_skipped++;return 1;}p->match=context!=0;}
 for(unsigned s=0;s<2;s++){uint32_t roles;if(!read_at(process,match+0x8ebc+s*4,&roles,4)||!roles||!read_at(process,roles,r->roles[s],22))return 0;}
 if(!read_at(process,match+0x215e +(y+x*12)*90+0x58+(side==0),&r->bucket,1)||!read_at(process,action_va(0xb67c30+((4-x)*24+((side==0?11:0)-y))*2),&r->angle,2)||!action_state(action_row.before))return 0;
 unsigned pc=(c->FloatSave.ControlWord>>8)&3;if(pc==1||((c->FloatSave.ControlWord>>10)&3)!=0)return 0;r->pc=pc==0?24:pc==2?53:64;r->id=action_completed;action_row.caller=args[0]-5-action_image_base+0x400000;action_active=1;return write_byte(sites[5],0xcc)&&write_byte(sites[6],0xcc);
}
static int action_hit(unsigned point,CONTEXT*c){
 if(point==0)return action_read_inputs(c);if(!action_active)return 1;CoverRow*r=&action_row.row;
 if(point>=1&&point<=3){r->value=point==1?1:point==2?2:0;if(!action_state(action_row.after)||memcmp(action_row.before,action_row.after,12)||fwrite(&action_row,sizeof(action_row),1,action_binary)!=1||fflush(action_binary))return 0;action_completed++;action_active=0;return write_byte(sites[5],originals[5])&&write_byte(sites[6],originals[6]);}
 if(point==4){r->threshold_hit++;return read_at(process,c->Esp+0x14,&r->threshold,4);}
 if(point==5){r->role_calls++;return 1;}if(point==6){r->distance_calls++;return 1;}return 0;
}
