"""Continue the original action caller through carrier/apply/phase helpers."""
from run import ROOT
from prepare_action_direction_rare import prepare as previous
from run_decision_late_step import replace_once as once

def prepare():
 s=previous().read_text()
 s=once(s,'Draw draws[16];','Draw draws[16];unsigned char world[2][65536];uint32_t follow[8];')
 s=once(s,'sizeof(PostRow)!=2624','sizeof(PostRow)!=133728')
 s=once(s,'0x31525041,24576,2624','0x31464841,3072,133728').replace('k<24576','k<3072')
 s=once(s,'row.v[6]=42;','row.v[6]=(uint32_t)(int32_t)(int8_t)(unsigned char[]){42,12,19,21,33,34,41,43,44,45,46,47,48,49,50,1}[v%16];')
 s=once(s,'patch(0x70fbd3,post_switch);','patch(0x70fbd8,post_switch);')
 s=once(s,'STOP(post_switch,0x70fbd3,0)','STOP(post_switch,0x70fbd8,0)')
 s=once(s,'patch(0x70ef39,post_direction_apply);patch(0x70ef71,post_direction_continue);','patch(0x70ef76,post_direction_continue);call(0x70fbd3,follow_carrier);call(0x70ef39,follow_phase);call(0x70ef71,follow_apply);')
 s=once(s,'STOP(post_direction_continue,0x70ef71,8)','STOP(post_direction_continue,0x70ef76,0)')
 at=s.index('static unsigned char*arena;')
 hooks='''
static void __attribute__((thiscall)) follow_carrier(void*self){row.follow[0]=0x70fbd3;row.follow[1]++;((void(__attribute__((thiscall))*)(void*))va(0x6f0630))(self);}
static void __attribute__((thiscall)) follow_phase(void*self,uint32_t a,uint32_t b,uint32_t c,uint32_t d,uint32_t e,uint32_t f,uint32_t g,uint32_t h,uint32_t i){row.follow[0]=0x70ef39;row.follow[3]++;typedef void(__attribute__((thiscall))*Fn)(void*,uint32_t,uint32_t,uint32_t,uint32_t,uint32_t,uint32_t,uint32_t,uint32_t,uint32_t);((Fn)va(0x6bb9a0))(self,a,b,c,d,e,f,g,h,i);}
static void __attribute__((thiscall)) follow_apply(void*self,uint32_t a,uint32_t b,uint32_t c,uint32_t d,uint32_t e,uint32_t f,uint32_t g,uint32_t h){row.follow[0]=0x70ef71;row.follow[2]++;typedef void(__attribute__((thiscall))*Fn)(void*,uint32_t,uint32_t,uint32_t,uint32_t,uint32_t,uint32_t,uint32_t,uint32_t);((Fn)va(0x6cfcd0))(self,a,b,c,d,e,f,g,h);row.follow[4]=*(unsigned char*)c;row.follow[5]=get32((void*)g);}
'''
 s=s[:at]+hooks+s[at:]
 s=once(s,'0x70eef7,0x70fb78,','0x70eef7,0x70fb78,0x6ea582,0x6ea659,0x6ea6ac,')
 marker=' const uint32_t extra[][2]={'
 s=once(s,marker,''' const uint32_t apply_constants[][2]={{0x6ea5da,0x968e70},{0x6ea60a,0x96d64c},{0x6ea610,0x96d648},{0x6ea6c7,0x968e70},{0x6ea6f2,0x96d64c},{0x6ea6f8,0x96d648}};for(unsigned j=0;j<6;j++)rebase(apply_constants[j][0],apply_constants[j][1]);
 '''+marker)
 s=once(s,'memcpy(fixture,arena,0x10000);','memcpy(fixture,arena,0x10000);memcpy(row.world[0],fixture,65536);')
 s=once(s,'memset(row.v+20,0,30*4);','memset(row.v+20,0,30*4);memset(row.follow,0,sizeof(row.follow));')
 # Whole match is the assertion surface, rather than the old two-player footprint.
 start=s.index('  unsigned char normalized[65536]') if '  unsigned char normalized[65536]'in s else -1
 # Locate the prior footprint comparison and permit only new helper writes by
 # comparing baseline/observer complete world below instead.
 s=s.replace('if(memcmp(normalized,fixture,0x10000))die("post footprint");','(void)normalized;')
 s=s.replace('if(memcmp(normalized,fixture,0x10000))die("post match footprint");','(void)normalized;')
 start=s.index('    memcpy(s,fixture+0x4796,446);');end=s.index('die("post write footprint");',start)+len('die("post write footprint");');s=s[:start]+s[end:]
 s=once(s,'if(fwrite(&row,sizeof(row),1,f)!=1)', 'memcpy(row.world[1],arena,65536);if(fwrite(&row,sizeof(row),1,f)!=1)')
 (ROOT/'build/action_follow_helpers.c').write_text(s);return ROOT/'build/action_follow_helpers.c'
if __name__=='__main__':print(prepare())
