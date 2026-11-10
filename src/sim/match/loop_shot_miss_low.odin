package match
import r "../random"

// Result 2, clear trajectory, keeper flags zero. Preserve the native guards
// before the low-score pressure-list commentary at 007056D8.
loop_shot_miss_low :: proc(s:^Match_State,table:[]i32,p:int,shot:Loop_Shot_Contest,previous_control:i16,high_pressure:bool)->Loop_Off_Ball {
 a:=s.fixture.arena[:];action:=s.loop_dispatch_frame[0x88]
 if high_pressure{return {ok=true,subject=p,boundary=0x00704C6D}}
 if read_i32(a,0x4782)>1680{return {ok=true,subject=p,boundary=0x00704D17}}
 if i16(read_u16(a,p+0x39))>250{return {ok=true,subject=p,boundary=0x0070540E}}
 if previous_control< -135&&action!=58 {
  count:=i32(i8(shot.caller_flag))
  draw,valid:=r.bounded(&s.model.random,table,count*count+4,s.model.precision);if !valid{return {subject=p}}
  if draw!=0 {
   if count==2{return {ok=true,subject=p,boundary=0x0070573F}}
   if count!=1{
    message:=loop_commentary_apply(s,table,p,{0x2132,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1})
    if !message.ok||message.boundary!=0{return message}
   }else{
    if s.loop_pressure.appended_count<1{return {subject=p}}
    player:=s.loop_pressure.payloads[0]
    message:=loop_commentary_apply(s,table,p,{0x2154,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),u32(player[0x2E]),u32(a[p+0x27]==0),0,1})
    if !message.ok||message.boundary!=0{return message}
    codes:=[6]i16{0x219F,0x21A0,0x21B0,0x21B3,0x21B4,0x21B5}
    for code in codes {
     value,step:=loop_shot_actor_value(s,table,p,player,code)
     if !step.ok||step.boundary!=0{return step}
     if value{
      event:=loop_commentary_apply(s,table,p,{u32(u16(code)),FIXTURE_BASE,u32(player[0x2E]),u32(a[p+0x27]==0),255,255,0,1})
      if !event.ok||event.boundary!=0{return event}
      break
     }
    }
   }
  }
 }
 player:[446]u8;copy(player[:],a[p:p+STRIDE])
 codes:=[2]i16{0x21A1,0x21A2}
 for code in codes {
  value,step:=loop_shot_actor_value(s,table,p,player,code)
  if !step.ok||step.boundary!=0{return step}
  if value{
   message:=loop_commentary_apply(s,table,p,{u32(u16(code)),FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1})
   if !message.ok||message.boundary!=0{return message}
  }
 }
 a[0x8EA8]=a[p+0x27]==0?u8(12):u8(255)
 follow:=loop_follow_ball(s,table,p,i8(a[p+0x27]));if !follow.ok||follow.boundary!=0{return follow}
 return loop_dispatch_finish(s,p)
}
