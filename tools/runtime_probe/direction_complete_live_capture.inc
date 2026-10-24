/* Raw full helper inputs; no observed helper answer is used as an input. */
static uint32_t action_image_base=0x400000;static uint32_t action_va(uint32_t a){return action_image_base+a-0x400000;}
typedef struct{uint32_t site,depth;int32_t bound,result;uint32_t before[3],after[3];}DirectionDraw;
#pragma pack(push,1)
typedef struct{uint32_t v[40];unsigned char players[4][446],match[2][65536],staff[110],referee[64],tactics[44];DirectionDraw draws[16];}ActionRow;
#pragma pack(pop)
static FILE*action_binary;static uint32_t action_completed,action_active,action_skipped,action_depth,action_stack[16],action_entry_sp;static ActionRow action_row;static unsigned char action_table[204000];static int action_have_table;static char action_table_path[4096];
static uint32_t live_u32(const void*p){uint32_t v;memcpy(&v,p,4);return v;}
static int action_state(uint32_t*v){uint32_t cursor;if(!read_at(process,action_va(0xad6c30),v,4)||!read_at(process,action_va(0xde1f60),&cursor,4)||!read_at(process,action_va(0xde1f5c),v+2,4)||cursor<action_va(0xaa2454)||(cursor-action_va(0xaa2454))%4)return 0;v[1]=(cursor-action_va(0xaa2454))/4;return v[1]<51000;}
static int action_hit(unsigned point,CONTEXT*c){
 ActionRow*r=&action_row;uint32_t*v=r->v;
 if(point==0){
  if(action_active)return 0;memset(r,0,sizeof(*r));v[0]=action_completed;v[2]=c->Ecx;uint32_t args[7];if(!read_at(process,c->Esp+4,args,28))return 0;
  if(!args[0]||!args[1]){action_skipped++;return 1;}v[5]=args[0];v[6]=args[1];v[7]=args[2];v[8]=args[3];for(unsigned j=0;j<3;j++){v[9+j]=args[4+j];unsigned char b;if(!v[9+j]||!read_at(process,v[9+j],&b,1))return 0;v[12+j]=b;}
  if(!read_at(process,v[5],r->players[0],446)||!read_at(process,v[6],r->players[1],446))return 0;
  uint32_t staff=live_u32(r->players[1]+0x69);if(!staff||r->players[0][0x27]>1||r->players[1][0x27]>1){action_skipped++;return 1;}if(!read_at(process,staff,r->staff,110))return 0;
  if(!read_at(process,v[2]+0xf5b2,v+3,4))return 0;v[4]=v[3]?v[3]:v[2];if(!read_at(process,v[4],r->match[0],65536))return 0;
  uint32_t ref;int16_t balance;if(!read_at(process,v[2]+0xf5b6,&ref,4)||!read_at(process,v[2]+0xf5ba,&balance,2))return 0;v[19]=(uint32_t)(int32_t)balance;v[28]=ref?2:0;if(ref&&!read_at(process,ref,r->referee,64))return 0;
  if(r->match[0][0x475a]&&live_u32(r->match[0]+0x4761)){
   unsigned char side;if(!read_at(process,live_u32(r->match[0]+0x4761)+0x27,&side,1))return 0;v[27]=(uint32_t)(int32_t)(int8_t)side;
   uint32_t carrier=live_u32(r->match[0]+0xf582);v[28]|=carrier!=0;if(carrier){if(!read_at(process,carrier+0x27,&side,1))return 0;v[29]=(uint32_t)(int32_t)(int8_t)side;}
  }
  if(!read_at(process,action_va(0xae2c74),v+30,4)||!read_at(process,action_va(0xae2378),v+34,4))return 0;
  if(v[30]&&!read_at(process,v[30]+4,v+31,4))return 0;
  uint32_t fixture=live_u32(r->match[0]+0x4792);if(fixture&&!read_at(process,fixture+0x14,v+32,4))return 0;if(v[32]&&!read_at(process,v[32],v+33,4))return 0;
  for(unsigned side=0;side<2;side++){uint32_t tactic=live_u32(r->match[0]+0x8ebc+side*4);if(tactic&&!read_at(process,tactic,r->tactics+side*22,22))return 0;}
  unsigned pc=(c->FloatSave.ControlWord>>8)&3;if(pc==1||((c->FloatSave.ControlWord>>10)&3)!=0)return 0;v[1]=pc==0?24:pc==2?53:64;v[38]=c->FloatSave.ControlWord;v[36]=c->FloatSave.StatusWord;
  if(!action_state(v+21))return 0;unsigned char table[204000];if(!read_at(process,action_va(0xaa2454),table,sizeof(table)))return 0;if(action_have_table){if(memcmp(action_table,table,sizeof(table)))return 0;}else{memcpy(action_table,table,sizeof(table));FILE*f=fopen(action_table_path,"wb");if(!f||fwrite(table,sizeof(table),1,f)!=1||fclose(f))return 0;action_have_table=1;}
  action_entry_sp=c->Esp;action_depth=0;action_active=1;return write_byte(sites[2],0xcc);
 }
 if(!action_active)return 1;
 if(point==1){
  if(action_depth||c->Esp!=action_entry_sp)return 0;v[18]=c->Eax&255;v[39]=c->FloatSave.ControlWord;v[37]=c->FloatSave.StatusWord;if(v[38]!=v[39]||((v[36]^v[37])&0x3800))return 0;
  for(unsigned j=0;j<3;j++){unsigned char b;if(!read_at(process,v[9+j],&b,1))return 0;v[15+j]=b;}
  int16_t balance;if(!read_at(process,v[2]+0xf5ba,&balance,2))return 0;v[20]=(uint32_t)(int32_t)balance;
  if(!read_at(process,v[5],r->players[2],446)||!read_at(process,v[6],r->players[3],446)||!read_at(process,v[4],r->match[1],65536)||!action_state(v+24))return 0;
  if(fwrite(r,sizeof(*r),1,action_binary)!=1||fflush(action_binary))return 0;action_completed++;action_active=0;return write_byte(sites[2],originals[2]);
 }
 if(point==2){
  uint32_t args[2];if(action_depth>=16||v[35]>=16||!read_at(process,c->Esp,args,8))return 0;uint32_t site=args[0]-action_image_base+0x400000-5;int found=0;for(unsigned j=3;j<site_count;j++)found|=action_va(site+5)==sites[j];if(!found)return 0;
  unsigned index=v[35]++;DirectionDraw*d=r->draws+index;d->site=site;d->depth=action_depth;d->bound=(int32_t)args[1];action_stack[action_depth++]=index;return action_state(d->before);
 }
 if(point>=3){if(!action_depth)return 0;DirectionDraw*d=r->draws+action_stack[action_depth-1];if(action_va(d->site+5)!=sites[point])return 0;d->result=(int32_t)c->Eax;action_depth--;return action_state(d->after);}
 return 0;
}
