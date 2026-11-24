package match
import r "../random"

// 006F7E34..006F8086, flag2: command notice and booking announcement.
loop_receive_secondary_notice :: proc(s:^Match_State,table:[]i32,p,q:int,secondary:u32,command_notice:bool=true)->Loop_Off_Ball {
 a:=s.fixture.arena[:];selected:=s.loop_receive_selected
 pc:=s.model.precision
 if command_notice&&(selected[2]==44||selected[2]==47)&&s.loop_receive_direction_values[2]!=0{
  code:=selected[2]==47?u32(0x21DA):u32(0x21D9)
  message:=loop_commentary_apply(s,table,p,{code,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),u32(a[q+0x2E]),u32(a[q+0x27]),0,1})
  if !message.ok||message.boundary!=0{return message}
 }
 first,ok:=r.bounded(&s.model.random,table,4,pc);if !ok{return {subject=p}}
 if first==0{
  trial,trial_ok:=r.bounded(&s.model.random,table,i32(i8(s.loop_receive_direction_values[1])),pc);if !trial_ok{return {subject=p}}
  limit,limit_ok:=r.bounded(&s.model.random,table,20,pc);if !limit_ok{return {subject=p}}
  if trial>limit{
   fixture,found:=loop_record(a,read_u32(a,0x4792),0x24);if !found{return {subject=p}}
   opponent,club_ok:=loop_record(a,read_u32(fixture,a[q+0x27]==0?0x20:0x1C),0x57);if !club_ok{return {subject=p}}
   if nation:=read_u32(opponent,0x53);nation!=0{
    country,country_ok:=loop_record(a,nation,0x78);if !country_ok{return {subject=p}}
    if country[0x77]==8{
     message:=loop_commentary_apply(s,table,p,{0x20F5,FIXTURE_BASE,0,0,255,255,0,1})
     if !message.ok||message.boundary!=0{return message}
    }
   }
  }
  // 006F1A5B is also the target when trial <= limit.
  message:=loop_commentary_apply(s,table,p,{0x2109,FIXTURE_BASE,u32(a[q+0x2E]),u32(a[q+0x27]),255,255,0,1})
  if !message.ok||message.boundary!=0{return message}
 }
 message:=loop_commentary_apply(s,table,p,{secondary,FIXTURE_BASE,u32(a[q+0x2E]),u32(a[q+0x27]),255,255,0,1})
 if !message.ok||message.boundary!=0{return message}
 return {ok=true,subject=p}
}
