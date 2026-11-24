package match
import g "../geometry"
import n "../numeric"
import r "../random"

// AL=0 (clear trajectory), 00703A83 through the result-classification prefix.
// The dispatcher path reaches this with argument 4 equal to one.
loop_shot_outcome_prefix :: proc(s:^Match_State,table:[]i32,p:int,shot:Loop_Shot_Contest,y,end:int,previous_control:i16=0)->Loop_Off_Ball {
 a:=s.fixture.arena[:];pc:=s.model.precision
 if a[0x8EB2]!=0{return {ok=true,subject=p,boundary=0x00704B02}}
 if read_u32(a,0xF582)==FIXTURE_BASE+u32(p){put_u32(a,0xF582,0)}
 action:=s.loop_dispatch_frame[0x88]
 if action==0x33{return {ok=true,subject=p,boundary=0x00703B25}}
 value,bound,needs_draw:=n.shot_result_choice(shot.score,240,shot.style,0)
 if needs_draw {
  draw,ok:=r.bounded(&s.model.random,table,bound,pc);if !ok{return {subject=p}}
  value,_,_=n.shot_result_choice(shot.score,240,shot.style,draw)
 }
 // The original adds -150 for a non-penalty shot, then the on-target bonus.
 // 00703C02 ->00703D82 skips this statistics block for argument4=2.
 if read_u32(a,0xFF324)<149||shot.pending_event==1 {
 a[p+0xA]+=1;put_u16(a,p+0x35,read_u16(a,p+0x35)-150)
 if value==1||value==14||value==15 {
  a[p+0xB]+=1
  // 00703CA8/CC4 mask DL/AL alone: -1 becomes -180, then +400 = 220.
  put_u16(a,p+0x35,read_u16(a,p+0x35)+n.shot_target_bonus(u8(value),action))
 }else{
  delta:=i16(read_u16(a,p+0x39))-shot.score
  penalty:=clamp(i32(i16(u16(delta)+240)),0,200)
  put_u16(a,p+0x35,read_u16(a,p+0x35)-u16(penalty))
  staff,known:=loop_record(a,read_u32(a,p+0x69),0x5B);if !known{return {subject=p}}
  draw,ok:=r.bounded(&s.model.random,table,i32(i8(staff[0x5A])),pc);if !ok{return {subject=p}}
  if draw==0{
   if read_u32(a,0xFF324)<117||s.loop_checkpoint!=0{return {ok=true,subject=p,boundary=0x00703D3B}}
   // Signed multiply-high sequence at00703D3B truncates -penalty/50.
   changed,known_change:=loop_attribute17(s,table,p,i8(-penalty/50));if !known_change{return {subject=p}}
   if changed&&!loop_refresh_player(s,table,p,false){return {subject=p}}
  }
 }
 }
 a[0x8EA7],a[0x8EA8]=4,u8(end)
 distance,known:=g.pitch_distance(i8(a[p+0x102]),i8(y),4,i8(end));if !known{return {subject=p}}
 binary,valid:=n.sb_f32(transmute(u32)distance);if !valid{return {subject=p}}
 scaled:=n.sb_add(n.sb_mul(binary,n.sb_int(9),pc),n.sb_f64(0x4004000000000000),pc)
 distance_class:=i32(i8(n.sb_ftol(scaled)))/5*5
 draw,ok:=r.bounded(&s.model.random,table,15,pc);if !ok{return {subject=p}}
 if distance_class>25+draw{
  reactions:=loop_shot_long_reactions(s,table,p);if !reactions.ok||reactions.boundary!=0{return reactions}
 }
 if s.loop_checkpoint==0x00703ECA{return {ok=true,subject=p,boundary=0x00703ECA}}
 return loop_shot_outcome_commentary(s,table,p,shot,value,previous_control)
}
