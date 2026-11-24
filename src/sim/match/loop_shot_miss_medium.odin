package match
import r "../random"

// Results 5/6/7, clear trajectory, after 00705D52. The pending keeper
// response is absent on these result branches at 0070658A..007065A0.
loop_shot_miss_medium :: proc(s:^Match_State,table:[]i32,p:int,shot:Loop_Shot_Contest,previous_control:i16,high_pressure:bool,value:u8=5)->Loop_Off_Ball {
 a:=s.fixture.arena[:];action:=s.loop_dispatch_frame[0x88]
 if action==51{return {ok=true,subject=p,boundary=0x00706C5D}}
 if high_pressure {
  message:=loop_commentary_apply(s,table,p,{0x201E,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1})
  if !message.ok||message.boundary!=0{return message}
  if previous_control< -135&&action!=58{return {ok=true,subject=p,boundary=0x00705DB6}}
 }else{
  if read_i32(a,0x4782)>1680 {
   if previous_control< -135&&action!=58{
    if read_u32(a,0xFF324)<119||s.loop_checkpoint!=0{return {ok=true,subject=p,boundary=0x00706060}}
    pressure:=loop_shot_miss_pressure_notice(s,table,p,shot);if !pressure.ok||pressure.boundary!=0{return pressure}
   }
   message:=loop_commentary_apply(s,table,p,{0x201F,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1})
   if !message.ok||message.boundary!=0{return message}
  }else{
  field:=i16(read_u16(a,p+0x39))
  if field>250||action==58{return {ok=true,subject=p,boundary=0x00706499}}
  if read_u32(a,0xFF324)>=157&&shot.keeper_retry&&shot.keeper_out==0&&shot.keeper!=0&&role_query(a,0,shot.keeper)==1&&value!=5&&value!=6&&value!=7 {
   notice:=loop_commentary_apply(s,table,p,{0x20D5,FIXTURE_BASE,u32(a[shot.keeper+0x2E]),u32(a[shot.keeper+0x27]),255,255,0,1})
   if !notice.ok||notice.boundary!=0{return notice}
   if previous_control< -135&&action!=58{return {ok=true,subject=p,boundary=0x007065E2}}
   a[0x8EA8]=a[p+0x27]==0?u8(12):u8(255)
   follow:=loop_follow_ball(s,table,p,i8(a[p+0x27]));if !follow.ok||follow.boundary!=0{return follow}
   return loop_dispatch_finish(s,p)
  }
  if previous_control< -135{
   if read_u32(a,0xFF324)<113||s.loop_checkpoint==0x00706750{return {ok=true,subject=p,boundary=0x00706750}}
   // 00706750: the caller pressure count controls the optional notice.
   count:=i32(i8(shot.caller_flag))
   draw,valid:=r.bounded(&s.model.random,table,count*count+4,s.model.precision);if !valid{return {subject=p}}
   if draw!=0 {
    if count==1{
    if s.loop_checkpoint==0x00706A32{return {ok=true,subject=p,boundary=0x00706A32}}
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
    }else{
    if count==2{return {ok=true,subject=p,boundary=0x00706796}}
    message:=loop_commentary_apply(s,table,p,{0x2132,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1})
    if !message.ok||message.boundary!=0{return message}
    }
   }
  }
  }
 }
 a[0x8EA8]=a[p+0x27]==0?u8(12):u8(255)
 follow:=loop_follow_ball(s,table,p,i8(a[p+0x27]));if !follow.ok||follow.boundary!=0{return follow}
 return loop_dispatch_finish(s,p)
}
