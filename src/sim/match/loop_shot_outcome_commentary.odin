package match
import g "../geometry"
import n "../numeric"
import r "../random"

// Clear trajectory and the supported first keeper response: both 00700420
// output flags are zero. 006CE310 writes caller-local score/fixture outputs
// only; none is consumed before the explicit boundaries below.
loop_shot_outcome_commentary :: proc(s:^Match_State,table:[]i32,p:int,shot_in:Loop_Shot_Contest,value:u8,previous_control:i16)->Loop_Off_Ball {
 a:=s.fixture.arena[:];action:=s.loop_dispatch_frame[0x88];shot:=shot_in
 if read_u32(a,0xFF324)>=157&&shot.keeper_out!=0 {
  if shot.caller_flag==1&&shot.keeper!=0&&role_query(a,0,shot.keeper)==1 {
   put_u16(a,shot.keeper+0x35,read_u16(a,shot.keeper+0x35)-800)
   staff,known:=loop_record(a,read_u32(a,shot.keeper+0x69),0x5B);if !known{return {subject=p}}
   d1,ok1:=r.bounded(&s.model.random,table,i32(i8(staff[0x5A]))*20+10,s.model.precision);if !ok1{return {subject=p}}
   if d1==0 {
    d2,ok2:=r.bounded(&s.model.random,table,3,s.model.precision);if !ok2{return {subject=p}}
    _,changed_ok:=loop_attribute17(s,table,shot.keeper,i8(-d2));if !changed_ok{return {subject=p}}
   }
   if !loop_refresh_player(s,table,shot.keeper,false){return {subject=p}}
  }
  side:=a[p+0x27]
  if shot.keeper!=0&&((side==0&&i8(a[p+0x102])>i8(a[shot.keeper+0x102]))||(side==1&&i8(a[p+0x102])<i8(a[shot.keeper+0x102]))) {
   bonus,ok_b:=r.bounded(&s.model.random,table,400,s.model.precision);if !ok_b{return {subject=p}}
   shot.score+=i16(bonus+190)
  } else {
   shot.score+=190
  }
 }
 rating:=shot.keeper_rating
 if read_u32(a,0xF5AE)==FIXTURE_BASE+u32(shot.keeper){rating=0}
 if action==57{a[p+0x2B]+=2}
 retry_flag:=read_u32(a,0xFF324)>=157&&shot.keeper_retry
 adjustment,valid:=n.shot_outcome_intensity(shot.score,rating,i16(read_u16(a,p+0x39)),retry_flag,action,s.model.precision)
 if !valid{return {subject=p}}
 high_pressure:=read_i32(a,0x4786)>=1680
 put_u32(a,0x4786,read_u32(a,0x4786)+u32(adjustment))
 if value==1||value==14||value==15{
  if read_u32(a,0xFF324)<111||s.loop_checkpoint==0x00706CBA{return {ok=true,subject=p,boundary=0x00706CBA}}
  return loop_shot_keeper_outcome(s,table,p,shot,previous_control,value)
 }
 if value<2||value>13{return {ok=true,subject=p,boundary=0x00704A34}}
 // 007044F8 jump table. Later cases first perform keeper/error RNG logic.
 if value>=8&&!((read_u32(a,0xFF324)>=114||read_u32(a,0xFF324)>=113&&value>=12)){branches:=[6]u32{0x007046E6,0x00704772,0x007047FE,0x0070488A,0x00704916,0x007049A2};return {ok=true,subject=p,boundary=branches[value-8]}}
 if value==3||value==4 {
  if read_u32(a,0xFF324)<113||s.loop_checkpoint==0x00704588||s.loop_checkpoint==0x007045C4{return {ok=true,subject=p,boundary=value==3?u32(0x00704588):u32(0x007045C4)}}
  return loop_shot_miss_close(s,table,p,shot,value,previous_control,high_pressure)
 }
 if value>=8&&value<=13 {
  if action==51||action==58{return {ok=true,subject=p,boundary=0x00704916}}
  if !retry_flag {
   draw,ok:=r.bounded(&s.model.random,table,50,s.model.precision);if !ok{return {subject=p}}
   if draw==0{branches:=[6]u32{0x00704706,0x00704792,0x0070481E,0x007048AA,0x00704936,0x007049C2};return {ok=true,subject=p,boundary=branches[value-8]}}
  }
 }
 code:=value==2?u32(0x1FBF):0x1FC3+u32(value)-5
 message:=loop_commentary_apply(s,table,p,{code,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1})
 if !message.ok||message.boundary!=0{return message}
 if value==12||value==13{return loop_shot_miss_scatter(s,table,p,shot)}
 if value==2 {
  player:[446]u8;copy(player[:],a[p:p+STRIDE])
  if !g.commentary_miss_reject(player,i16(read_u16(a,0x8ED0))){return {ok=true,subject=p,boundary=0x00717470}}
 }
 if s.loop_checkpoint==0x00704B0F{return {ok=true,subject=p,boundary=0x00704B0F}}
 if value!=2{
  if read_u32(a,0xFF324)<111||s.loop_checkpoint==0x00705D52{return {ok=true,subject=p,boundary=0x00705D52}}
  return loop_shot_miss_medium(s,table,p,shot,previous_control,high_pressure,value)
 }
 return loop_shot_miss_low(s,table,p,shot,previous_control,high_pressure)
}

// 00704B27..00704C5D, clear trajectory with no keeper-error notice.
loop_shot_miss_scatter :: proc(s:^Match_State,table:[]i32,p:int,shot:Loop_Shot_Contest)->Loop_Off_Ball {
 a:=s.fixture.arena[:];side:=a[p+0x27];end:=side==0?i8(11):i8(0)
 if (shot.keeper_rating>375&&!shot.keeper_retry){return {ok=true,subject=p,boundary=0x00704B27}}
 distance,valid:=g.pitch_distance(i8(a[p+0x102]),i8(a[p+0x103]),4,end);if !valid{return {subject=p}}
 raw,known:=n.sb_f32(transmute(u32)distance);if !known{return {subject=p}}
 class:=i32(i8(n.sb_ftol(n.sb_add(n.sb_mul(raw,n.sb_int(9),s.model.precision),n.sb_f64(0x4004000000000000),s.model.precision))))/5*5
 if class>=25&&i16(read_u16(a,p+0x39))<50 {
  if read_u32(a,0xFF324)<145||s.loop_checkpoint==0x00704B53{return {ok=true,subject=p,boundary=0x00704B53}}
  // 00703E19..3E20 replaces stack+64 with the distance class before
  // 00704B61..4B80 passes it as the notice's final argument.
  message:=loop_commentary_apply(s,table,p,{0x1F9E,FIXTURE_BASE,u32(a[p+0x2E]),u32(side),255,255,u32(i32(shot.distance_class)),1})
  if !message.ok||message.boundary!=0{return message}
 }
 source:=Match_Random_Source{state=&s.model.random,table=table,precision=s.model.precision}
 placed,ok:=action_result(a,{x=a[0x8EA7],y=a[0x8EA8],spread=2,target=i8(side),flag5=1,flag6=1,keeper= -1},s.model.angles[:],nil,&source,203)
 if !ok{return {subject=p}};if placed.boundary==ACTION_RESULT_FOLLOW{follow:=loop_follow_ball(s,table,p,placed.last_side);if !follow.ok||follow.boundary!=0{return follow}}else if placed.boundary!=0{return {ok=true,subject=p,boundary=placed.boundary}}
 if shot.keeper!=0&&role_query(a,0,shot.keeper)==1{
  draw,draw_ok:=r.bounded(&s.model.random,table,3,s.model.precision);if !draw_ok{return {subject=p}}
  a[shot.keeper+0x2B]+=u8(draw)
 }
 a[0x1CD]=1
 return loop_dispatch_finish(s,p)
}
