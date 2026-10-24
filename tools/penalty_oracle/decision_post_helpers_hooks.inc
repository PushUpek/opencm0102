/* Observers forward the real original calls; no supplied helper outcomes. */
static uint32_t helper_values[8];
static unsigned char __attribute__((thiscall)) helper_direction(void*self,uint32_t a,uint32_t b,uint32_t c,uint32_t d,uint32_t e,uint32_t f,uint32_t g){
 typedef unsigned char (__attribute__((thiscall))*Fn)(void*,uint32_t,uint32_t,uint32_t,uint32_t,uint32_t,uint32_t,uint32_t);
 helper_values[0]++;helper_values[5]=get32((unsigned char*)self+0xf5b2);helper_values[6]=(uint32_t)(int32_t)*(int16_t*)((unsigned char*)self+0xf5ba);
 unsigned char result=((Fn)va(0x6cfc60))(self,a,b,c,d,e,f,g);
 helper_values[3]=result;helper_values[4]=get32((void*)f);helper_values[7]=(uint32_t)(int32_t)*(int16_t*)((unsigned char*)self+0xf5ba);return result;
}
static uint16_t __attribute__((thiscall)) helper_role(void*self,void*player){
 typedef uint16_t (__attribute__((thiscall))*Fn)(void*,void*);uint16_t value=((Fn)va(0x6c38c0))(self,player);helper_values[1]++;helper_values[2]=value;return value;
}
POST_STOP(helper_switch_stop,0x70f85b,0)
POST_STOP(helper_box_switch_stop,0x70f8b8,0)
POST_STOP(helper_comment_stop,0x70eee4,7)
static void helpers_setup(void){
 call_hook(0x70ee2e,0x6cfc60,helper_direction);call_hook(0x70f7d4,0x6c38c0,helper_role);call_hook(0x70f7e4,0x6c38c0,helper_role);
 apply_extra(0x6cb661,0x6cb680);apply_extra(0x6cb668,0x6cb678);apply_extra(0x6cb678,0x6cb66c);apply_extra(0x6cb67c,0x6cb671);
 late_stop(0x70f85b,(unsigned char[]){0x0f,0xbe,0x44,0x24,0x18},helper_switch_stop);
 late_stop(0x70f8b8,(unsigned char[]){0x0f,0xbe,0x44,0x24,0x18},helper_box_switch_stop);
 late_stop(0x70eee4,(unsigned char[]){0xe8,0x87,0x80,0xfc,0xff},helper_comment_stop);
 const uint32_t sites[]={0x70eea9,0x70eeb8,0x70f82b,0x70f8ac};for(unsigned j=0;j<4;j++)call_hook(sites[j],0x90cfc0,observe_tactic_rng);
}
