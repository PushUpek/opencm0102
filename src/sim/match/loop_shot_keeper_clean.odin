package match
import n "../numeric"
import r "../random"

// 007092D0/007097A9: clean save with ratio <= 51, dispatcher argument 4
// equal to one and the low or absent keeper flag. Penalty/header and the
// higher keeper flag remain explicit boundaries.
loop_shot_keeper_clean :: proc(s:^Match_State,table:[]i32,p:int,shot:Loop_Shot_Contest,previous_control:i16)->Loop_Off_Ball {
 a:=s.fixture.arena[:];q:=shot.keeper;action:=s.loop_dispatch_frame[0x88]
 if q==0||(shot.keeper_rating>375&&!shot.keeper_retry&&read_u32(a,0xFF324)<135)||action==0x33||action==0x1A{return {ok=true,subject=p,boundary=0x007092D0}}
 // 007092D0: the branch above 51 keeps the ball with the keeper and runs the
 // 00717470 explanation chain; that chain is not modelled yet, so the boundary
 // is the modelling gap, not a capture-capability limit.
 raw,valid:=n.shot_keeper_ratio(shot.score,shot.keeper_rating,read_u32(a,p+0x19E)!=0,a[1],s.model.precision)
 if !valid{return {subject=p}}
 ratio,known:=n.action_direction_load(raw);if !known{return {subject=p}}
 if n.sb_compare(ratio,n.sb_int(51))>0{
  if shot.keeper_rating>375&&!shot.keeper_retry{return {ok=true,subject=p,boundary=0x0070939F}}
  return loop_shot_clean_high(s,table,p,q,n.shot_keeper_flags(shot.keeper_rating,shot.keeper_retry)[0])
 }
 busy,ok:=r.bounded(&s.model.random,table,3,s.model.precision);if !ok{return {subject=p}}
 a[q+0x2B]+=u8(busy)
 put_u16(a,q+0x35,read_u16(a,q+0x35)+200)
 flags:=n.shot_keeper_flags(shot.keeper_rating,shot.keeper_retry)
 code:=flags[1]?u32(0x2112):flags[0]?u32(0x2110):u32(0x1FE5)
 message:=loop_commentary_apply(s,table,p,{code,FIXTURE_BASE,u32(a[q+0x2E]),u32(a[q+0x27]),255,255,0,1})
 if !message.ok||message.boundary!=0{return message}
 player:[446]u8;copy(player[:],a[p:p+STRIDE])
 if flags[1]{
  keeper_player:[446]u8;copy(keeper_player[:],a[q:q+STRIDE])
  for candidate in ([6]i16{0x219F,0x21A0,0x21B0,0x21B3,0x21B4,0x21B5}){
   present,step:=loop_shot_actor_value(s,table,q,keeper_player,candidate);if !step.ok||step.boundary!=0{return step}
   if present{
    notice:=loop_commentary_apply(s,table,p,{u32(candidate),FIXTURE_BASE,u32(a[q+0x2E]),u32(a[q+0x27]),255,255,0,1});if !notice.ok||notice.boundary!=0{return notice}
    break
   }
  }
 }else if !flags[0] {
 for code in ([4]i16{0x219E,0x21B1,0x21B2,0x21B7}){
  value,step:=loop_shot_actor_value(s,table,p,player,code);if !step.ok||step.boundary!=0{return step}
  if value{
   notice:=loop_commentary_apply(s,table,p,{u32(code),FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1})
   if !notice.ok||notice.boundary!=0{return notice}
   break
  }
 }
 }
 actor:=loop_shot_save_actor(s,table,p);if !actor.ok||actor.boundary!=0{return actor}
 if read_i32(a,0x4782)>1680{
  if read_u32(a,0xFF324)<157||s.loop_checkpoint==0x0070A54B{return {ok=true,subject=p,boundary=0x0070A54B}}
  notice:=loop_commentary_apply(s,table,p,{0x2020,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1})
  if !notice.ok||notice.boundary!=0{return notice}
  if shot.caller_flag==5||shot.caller_flag==6{return {ok=true,subject=p,boundary=0x00704A57}}
  if !set_carrier(a,q){return {subject=p}}
  return loop_dispatch_finish(s,p)
 }
 if int(i16(read_u16(a,p+0x39)))>(300+int(flags[0])*200+int(flags[1])*400)||action==0x3A{return {ok=true,subject=p,boundary=0x0070A042}}
 if previous_control< -135{return {ok=true,subject=p,boundary=0x00709BE3}}
 if !set_carrier(a,q){return {subject=p}}
 return loop_dispatch_finish(s,p)
}
