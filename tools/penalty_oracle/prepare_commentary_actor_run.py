"""Real commentary2153 closure; serialize raw actor environment after each row."""
from run import ROOT
from prepare_commentary_actor import prepare as actor_prepare
from run_decision_late_step import replace_once as once

def prepare():
 actor_prepare()
 actor=(ROOT/'tools/penalty_oracle/commentary_actor.c').read_text();helpers=actor[actor.index('static unsigned actor_case;'):actor.index('#ifndef COMMENTARY_ACTOR_NO_MAIN')]
 (ROOT/'build/commentary_actor_helpers.inc').write_text(helpers)
 s=(ROOT/'tools/penalty_oracle/commentary_run.c').read_text()
 s=once(s,'#include <setjmp.h>','#include <setjmp.h>\n#include "commentary_actor_helpers.inc"\nstatic unsigned char actor_registry[64][23],actor_date[8],actor_manager[12];')
 s=once(s,'put32(va(0x6d764a),(uint32_t)run_actor_stop-(uint32_t)va(0x6d764e));','''
 const uint32_t actor_relocs[][2]={
 #include "commentary_actor_relocations.inc"
 };for(unsigned j=0;j<sizeof(actor_relocs)/sizeof(*actor_relocs);j++){uint32_t a=actor_relocs[j][0],b=actor_relocs[j][1],old=get32(va(a));if(old==b)put32(va(a),(uint32_t)va(b));else if(old!=(uint32_t)va(b))die("actor closure relocation");}
 actor_query_original=actor_hook(0x757da0,actor_query_observer,7);*(unsigned char*)va(0xae249e)|=1;*(unsigned char*)va(0xae2418)|=1;put32(actor_manager,(uint32_t)actor_registry);put32(actor_manager+8,64);put32(va(0xb6b7c8),(uint32_t)actor_manager);put32(va(0xae2364),100);
 ''')
 s=once(s,'image=map_image(argv[1]);','AddVectoredExceptionHandler(1,actor_fault);image=map_image(argv[1]);')
 s=once(s,'unsigned v=k/3;uint32_t m[24]','actor_case=k;unsigned v=k/3;uint32_t m[24]')
 s=once(s,'0x31464d52,1536','0x32464d52,1536')
 s=once(s,'0x6d1b78,0x90d06e','0x6d1b78,0x7177d8,0x717847,0x7178ab,0x717924,0x717990,0x7179c4,0x717a22,0x717a78,0x717ab8,0x717b4e,0x717b81,0x717ba6,0x717bc9,0x90d06e')
 s=once(s,'memcpy(input,match,0x10000);','''
 memset(actor_date,0,8);put16(actor_date,(unsigned[]){0,7,30,90,180,365}[v%6]);put16(actor_date+2,(unsigned[]){1900,2000,2001,2004}[v/6%4]);put32(actor_date+4,0x13579bdf);
 for(unsigned j=0;j<40;j++){unsigned char*p=match+0x4796+j*446,*staff=match+0xb000+j*110;put32(p+0x19e,(uint32_t)match);p[0x27]=j/20;put32(p+0x69,(uint32_t)staff);put32(p+0xf9,(uint32_t)match+0xe200+j*4);put32(match+0xe200+j*4,84);put32(staff,j);put16(staff+0x3e,0);put16(staff+0x40,(unsigned[]){1900,2000,2001,2004}[v/6%4]-(v/24%2));put16(p+0x35,(uint16_t[]){6500,7000,7500,8000,9000,32767}[v/16%6]);}
 unsigned selected=(m[4]*20+m[3]);for(unsigned j=0;j<64;j++){unsigned char*r=actor_registry[j];memset(r,0,23);memcpy(r,actor_date,4);put32(r+8,selected);put32(r+12,84);r[16]=v/32%3;put16(r+17,j);put32(r+19,0xffffffff);}
 memcpy(input,match,0x10000);''')
 s=once(s,'reset(m+16);','memcpy(va(0xae2c90),actor_date,8);reset(m+16);')
 s=once(s,'fwrite(replay_logs,40,replay_count,f);','fwrite(replay_logs,40,replay_count,f);fwrite(actor_date,1,8,f);uint32_t staff_count=100;fwrite(&staff_count,4,1,f);fwrite(actor_registry,23,64,f);')
 path=ROOT/'build/commentary_actor_run.c';path.write_text(s);return path
if __name__=='__main__':print(prepare())
