package match
import g "../geometry"
import n "../numeric"
import r "../random"

// 006C9F51: nonzero first direction, ordinary apply instead of the
// pending-phase reversal. Second-yellow/send-off and penalty paths stop
// before their separate bookkeeping. The shared discipline model is reused.
loop_unclaimed_first_foul :: proc(s:^Match_State,table:[]i32,first,second:[6]u32,direction:g.Action_Direction_Complete_Result,x,y:i8)->Loop_Off_Ball {
 a:=s.fixture.arena[:];pc:=s.model.precision;p,q:=int(first[0]-FIXTURE_BASE),int(second[0]-FIXTURE_BASE)
 distance,known:=g.pitch_distance(i8(a[p+0x102]),i8(a[p+0x103]),4,a[p+0x27]==0?i8(11):i8(0));if !known{return {subject=p}}
 value,valid:=n.sb_f32(transmute(u32)distance);if !valid{return {subject=p}}
 bound:=n.sb_ftol(n.sb_add(n.sb_mul(value,n.sb_int(10),pc),n.sb_int(2),pc))
 trial,drawn:=r.bounded(&s.model.random,table,bound,pc);if !drawn{return {subject=p}}
 if trial==0&&first[3]==0{return {ok=true,subject=p,boundary=0x006C9F7A}}
 input:=g.Action_Direction_Apply_Input{tokens={first[0],second[0]},flag=direction.value,
  kind=direction.outputs[0],score=i8(direction.outputs[1]),special=u8(first[3]),extra=0,
  match_present=read_u32(a,0xF5B2)!=0,match_mode=a[0x8EB3],clock=i16(read_u16(a,0x8ED0)),
  counters={a[0xF5C9],a[0xF5FF]},random=s.model.random,precision=pc}
 copy(input.players[0][:],a[p:p+STRIDE]);copy(input.players[1][:],a[q:q+STRIDE])
 applied,ok:=g.action_direction_apply(input,table);if !ok{return {subject=p}}
 copy(a[p:p+STRIDE],applied.players[0][:]);copy(a[q:q+STRIDE],applied.players[1][:]);s.model.random=applied.random
 a[0xF5C9]=applied.counters[0];a[0xF5FF]=applied.counters[1]
 if applied.flag==0{return {ok=true,subject=p,boundary=0x006C9FE6}}
 code:=u32(0x1FE9);command:=u8(first[2])
 switch command{
 case 1:code=0x1FF1
 case 12:code=0x1FF4
 case 19,33:code=0x1FEE
 case 21:code=0x1FF0
 case 34:code=0x1FF2
 case 41:code=0x1FEF
 case 42:code=0x1FEB
 case 43:code=0x1FEC
 case 44:code=0x1FED
 case 45:code=0x1FEA
 case 46:code=0x1FF3
 }
 message:=loop_commentary_apply(s,table,p,{code,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),u32(a[q+0x2E]),u32(a[q+0x27]),0,1})
 if !message.ok||message.boundary!=0{return message}
 secondary:=u32(0xFFFFFFFF)
 switch applied.flag{
 case 2:secondary=0x1FF9
 case 3:secondary=0x1FF7
 case 4:secondary=0x1FF8
 case 5:secondary=0x1FF6
 case 6:secondary=0x1FF5
 case:
  draw,good:=r.bounded(&s.model.random,table,7,pc);if !good{return {subject=p}}
  // 006CA333 still has the RNG argument on the stack: +24 is score.
  if i32(i8(direction.outputs[1]))>draw+2{secondary=0x210A}
 }
 if applied.flag!=7&&g.position_box_target(a[p+0x27],i8(a[p+0x102]),i8(a[p+0x103])){return {ok=true,subject=p,boundary=0x006CA37E}}
 a[0x8EB2]=applied.flag==7?7:6;a[0x8EA7]=u8(x);a[0x8EA8]=u8(y);a[0x8EAE]=u8(a[p+0x27]==0);put_u32(a,0xF582,0)
 if secondary!=0xFFFFFFFF{
  draw,good:=r.bounded(&s.model.random,table,4,pc);if !good{return {subject=p}}
  if draw==0{
   check,known_check:=r.bounded(&s.model.random,table,i32(i8(direction.outputs[1])),pc);if !known_check{return {subject=p}}
   limit,known_limit:=r.bounded(&s.model.random,table,20,pc);if !known_limit{return {subject=p}}
   if check>limit{
    notice:=loop_commentary_apply(s,table,p,{0x20F5,FIXTURE_BASE,0,0,255,255,0,1});if !notice.ok||notice.boundary!=0{return notice}
   }
   notice:=loop_commentary_apply(s,table,p,{0x2109,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1});if !notice.ok||notice.boundary!=0{return notice}
  }
  notice:=loop_commentary_apply(s,table,p,{secondary,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1});if !notice.ok||notice.boundary!=0{return notice}
  if applied.flag>=3&&applied.flag<=6{return {ok=true,subject=p,boundary=0x006CA519}}
 }
 restart:=loop_commentary_apply(s,table,p,{0x1F79,FIXTURE_BASE,255,u32(a[q+0x27]),255,255,0,1});if !restart.ok||restart.boundary!=0{return restart}
 if g.action_post_special(i8(command)){return {ok=true,subject=p}}
 draw,good:=r.bounded(&s.model.random,table,9,pc);if !good{return {subject=p}}
 if draw==0{
  notice:=loop_commentary_apply(s,table,p,{0x20DF,FIXTURE_BASE,255,u32(a[q+0x27]==0),255,255,0,1});if !notice.ok||notice.boundary!=0{return notice}
  more,known_more:=r.bounded(&s.model.random,table,3,pc);if !known_more{return {subject=p}}
  if more==0{notice=loop_commentary_apply(s,table,p,{0x20E0,FIXTURE_BASE,255,u32(a[q+0x27]==0),255,255,0,1});if !notice.ok||notice.boundary!=0{return notice}}
 }
 return loop_foul_scale_team(s,table,q,p,applied.float_bits)
}
