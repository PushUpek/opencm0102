package match
import g "../geometry"
import r "../random"

//006BB19A: delayed two-player foul. Card/penalty/protest branches stop
// at their actual first unsupported instruction; raw slot positions are used.
loop_pending_pair :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];token:=read_u32(a,0x4765)
 if token<FIXTURE_BASE+PLAYERS||token>=FIXTURE_BASE+PLAYERS+40*STRIDE{return {subject=p}}
 q:=int(token-FIXTURE_BASE);if (q-PLAYERS)%STRIDE!=0{return {subject=p}}
 input:=g.Action_Direction_Apply_Input{tokens={FIXTURE_BASE+u32(p),token},flag=a[0x475A],kind=a[0x475D],score=i8(a[0x475E]),special=a[0x4769],extra=0,
  match_present=read_u32(a,0xF5B2)!=0,match_mode=a[0x8EB3],clock=i16(read_u16(a,0x8ED0)),counters={a[0xF5C9],a[0xF5FF]},random=s.model.random,precision=s.model.precision}
 copy(input.players[0][:],a[p:p+STRIDE]);copy(input.players[1][:],a[q:q+STRIDE])
 result,valid:=g.action_direction_apply(input,table);if !valid{return {subject=p}}
 copy(a[p:p+STRIDE],result.players[0][:]);copy(a[q:q+STRIDE],result.players[1][:])
 a[0x475A]=result.flag;a[0xF5C9]=result.counters[0];a[0xF5FF]=result.counters[1];s.model.random=result.random
 code:=u32(0x20FC)
 switch i16(read_u16(a,0x475F)) {
 case 1:code=0x2104
 case 12:code=0x2107
 case 19,33:code=0x2101
 case 21:code=0x2103
 case 34:code=0x2105
 case 41:code=0x2102
 case 42:code=0x20FE
 case 43:code=0x20FF
 case 44:code=0x2100
 case 45:code=0x20FD
 case 46:code=0x2106
 }
 message:=loop_commentary_apply(s,table,p,{code,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),u32(a[q+0x2E]),u32(a[q+0x27]),0,1})
 if !message.ok||message.boundary!=0{return message}
 if result.flag>=2&&result.flag<=5{return {ok=true,subject=p,boundary=0x006BB3DC}}
 trial,ok:=r.bounded(&s.model.random,table,7,s.model.precision);if !ok{return {subject=p}}
 secondary:=i32(i8(a[0x475E]))>trial+2
 x,y:=a[0x475B],a[0x475C];side:=a[p+0x27]
 penalty:=result.flag!=7&&g.position_box_target(side,i8(x),i8(y))
 a[0x8EB2]=result.flag==7?7:6
 if penalty{a[0x8EB2]=5;put_u32(a,0x478A,token);put_u16(a,q+0x35,read_u16(a,q+0x35)-500)}
 a[0x8EA7],a[0x8EA8]=x,y;a[0x8EAE]=u8(side==0);put_u32(a,0xF582,0)
 if penalty {
  message=loop_commentary_apply(s,table,p,{0x1F7A,FIXTURE_BASE,255,u32(a[q+0x27]),255,255,0,1})
  if !message.ok||message.boundary!=0{return message}
 }
 if secondary{return {ok=true,subject=p,boundary=0x006BB4D8}}
 if !penalty {
  message=loop_commentary_apply(s,table,p,{0x1F79,FIXTURE_BASE,255,u32(a[q+0x27]),255,255,0,1})
  if !message.ok||message.boundary!=0{return message}
 }
 // The original jump table sends these commands directly to006BB772.
 command:=i16(read_u16(a,0x475F))
 if command>=37&&command<=97&&g.action_post_special(i8(command)){clear_commentary_slot(a);return {ok=true,subject=p}}
 protest,known:=r.bounded(&s.model.random,table,9,s.model.precision);if !known{return {subject=p}}
 if protest==0{return {ok=true,subject=p,boundary=0x006BB5E6}}
 scaled:=loop_foul_scale_team(s,table,p,p,result.float_bits);if !scaled.ok||scaled.boundary!=0{return scaled}
 clear_commentary_slot(a)
 return {ok=true,subject=p}
}
