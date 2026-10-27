"""Acquire active-match helper paths from the real selection dispatcher.

Only raw initial fixture state changes; selection and helper results are never
injected. The original carrier corpus remains unchanged.
"""
from run import ROOT
from prepare_decision_carrier import prepare as previous
from run_decision_late_step import replace_once as once

def prepare():
    previous()
    s=(ROOT/'build/decision_execution_carrier.inc').read_text()
    s=once(s,'put32(arena+0xf5b2,cell_pattern%2?(uint32_t)arena:0);','put32(arena+0xf5b2,(uint32_t)arena);')
    s=once(s,'put32(arena+0xf5b6,0);','put32(arena+0xf5b6,0);\n if(getenv("CM_FOLLOW_COVER")){unsigned char*p=arena+0x4796+((subject[0x27]==0)*20+19)*446;p[0x19]=19;p[0x102]=4;p[0x103]=subject[0x27]==0?11:0;}\n')
    s=once(s,'direction_stop(0x70ef39,0x6bb9a0,direction_apply_stop);','(void)direction_apply_stop;')
    s=once(s,'POST_STOP(direction_continue_stop,0x70ef71,8)','POST_STOP(direction_continue_stop,0x70ef76,0)')
    s=once(s,'static void helpers_setup(void){','''static void __attribute__((thiscall)) follow_apply(void*self,uint32_t a,uint32_t b,uint32_t c,uint32_t d,uint32_t e,uint32_t f,uint32_t g,uint32_t h){typedef void(__attribute__((thiscall))*Fn)(void*,uint32_t,uint32_t,uint32_t,uint32_t,uint32_t,uint32_t,uint32_t,uint32_t);((Fn)va(0x6cfcd0))(self,a,b,c,d,e,f,g,h);}
static void helpers_setup(void){
 const uint32_t constants[][2]={{0x6ea5da,0x968e70},{0x6ea60a,0x96d64c},{0x6ea610,0x96d648},{0x6ea6c7,0x968e70},{0x6ea6f2,0x96d64c},{0x6ea6f8,0x96d648}};for(unsigned j=0;j<6;j++)direction_rebase(constants[j][0],constants[j][1]);
''')
    s=once(s,'direction_stop(0x70ef71,0x6cfcd0,direction_continue_stop);','call_hook(0x70ef71,0x6cfcd0,follow_apply);{unsigned char bytes[5];memcpy(bytes,va(0x70ef76),5);late_stop(0x70ef76,bytes,direction_continue_stop);}')
    s=once(s,'0x70eef7,0x70fb78,','0x70eef7,0x70fb78,0x6ea582,0x6ea659,0x6ea6ac,')
    (ROOT/'build/decision_execution_follow.inc').write_text(s)
    p=(ROOT/'build/decision_execution_carrier_pipeline.inc').read_text().replace('"decision_execution_carrier.inc"','"decision_execution_follow.inc"')
    p=once(p,'uint32_t before[]={0x91ea30+variant,','uint32_t before[]={0x91ea30+variant+(getenv("CM_FOLLOW_SEED")?strtoul(getenv("CM_FOLLOW_SEED"),NULL,0):0),')
    p=once(p,'{0x8ea9,1},','{0x475a,16},{0xf5c9,1},{0xf5ff,1},{0x8ea9,1},')
    (ROOT/'build/decision_execution_follow_pipeline.inc').write_text(p)
    checker=(ROOT/'tools/check_decision_execution_carrier/main.odin').read_text()
    checker=once(checker,'carrier_input:[65536]u8;copy(carrier_input[:],input[:65536]);','carrier_input:[65536]u8;copy(carrier_input[:],input[:65536]);follow_stage,follow_ok:=g.decision_execution_follow(&comment_stage,config,carrier_input,i8(input[0x8ea9]),{match_side=input[0x8eab],commentary_context=u32le(input[0x8f7a:])},{direction={match_present=u32le(input[0xf5b2:])!=0,balance=i16(u16(input[0xf5ba])|u16(input[0xf5bb])<<8),clock=i16(u16(input[0x8ed0])|u16(input[0x8ed1])<<8),ball_y=i8(input[0x8ea8])},tactics=cw.roles,mode=input[0x8ebb]},comment_context,table[:]);if !follow_ok{fail(k,"follow domain")};if follow_stage.called{carrier_input=follow_stage.follow.match};')
    start=checker.index('for j in 0..<split{tail_draws')
    end=checker.index(';stage.random=post_stage.random',start)
    checker=checker[:start]+'if follow_stage.called{for d in follow_stage.follow.draws{tail_draws[tail_count]=d;tail_count+=1}}else{'+checker[start:end]+'}'+checker[end:]
    checker=once(checker,'p,player_ok:=g.decision_execution_commentary_player(&comment_stage,j);','p,player_ok:=g.decision_execution_follow_player(&comment_stage,&follow_stage,j);')
    checker=once(checker,'if carrier_stage.called{for b,j in carrier_stage.match','''if follow_stage.called{if !carrier_stage.called{for b,j in follow_stage.follow.match{if b!=em[21270+j]{fmt.eprintln("follow full world",k,j,b,em[21270+j]);fail(k,"follow world")}}};delete(follow_stage.follow.draws);free(follow_stage.follow)}
  if carrier_stage.called{for b,j in carrier_stage.match''')
    # The original prefix's minute and phase context also comes from the input.
    checker=checker.replace('direction={match_present=u32le(input[0xf5b2:])!=0,balance=i16(u16(input[0xf5ba])|u16(input[0xf5bb])<<8)}','direction={match_present=u32le(input[0xf5b2:])!=0,balance=i16(u16(input[0xf5ba])|u16(input[0xf5bb])<<8),clock=i16(u16(input[0x8ed0])|u16(input[0x8ed1])<<8),ball_y=i8(input[0x8ea8])}')
    package=ROOT/'build/check_decision_execution_follow_sources';package.mkdir(exist_ok=True)
    (package/'main.odin').write_text(checker)
    (package/'fixture.odin').write_text((ROOT/'tools/check_choice_caller/full_replay.odin').read_text())
    return ROOT/'build/decision_execution_follow_pipeline.inc' 
if __name__=='__main__':print(prepare())
