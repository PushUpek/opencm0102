package match
import r "../random"

//00706060..0070647E: pressure attribution before the ordinary201F notice.
loop_shot_miss_pressure_notice :: proc(s:^Match_State,table:[]i32,p:int,shot:Loop_Shot_Contest)->Loop_Off_Ball {
 a:=s.fixture.arena[:];count:=i32(i8(shot.caller_flag))
 draw,valid:=r.bounded(&s.model.random,table,count*count+4,s.model.precision);if !valid{return {subject=p}}
 if draw==0{return {ok=true,subject=p}}
 if count==2 {
  pair,known:=r.bounded(&s.model.random,table,2,s.model.precision);if !known{return {subject=p}}
  if pair!=0{return {ok=true,subject=p,boundary=0x007060B4}}
 }
 if count!=1{
  return loop_commentary_apply(s,table,p,{0x2132,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1})
 }
 if s.loop_pressure.appended_count<1{return {subject=p}}
 player:=s.loop_pressure.payloads[0]
 message:=loop_commentary_apply(s,table,p,{0x2154,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),u32(player[0x2E]),u32(a[p+0x27]==0),0,1})
 if !message.ok||message.boundary!=0{return message}
 codes:=[6]i16{0x219F,0x21A0,0x21B0,0x21B3,0x21B4,0x21B5}
 for code in codes {
  found,step:=loop_shot_actor_value(s,table,p,player,code);if !step.ok||step.boundary!=0{return step}
  if found {
   return loop_commentary_apply(s,table,p,{u32(u16(code)),FIXTURE_BASE,u32(player[0x2E]),u32(a[p+0x27]==0),255,255,0,1})
  }
 }
 return {ok=true,subject=p}
}
