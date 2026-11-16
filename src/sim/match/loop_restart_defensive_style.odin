package match
import g "../geometry"

//006C5E25..006C5FB5, style3. Formation comparisons do not affect this arm.
loop_restart_defensive_style :: proc(s:^Match_State,table:[]i32,side:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];option,passing:=u32(0x8000),u32(0x1000)
 if manager:=read_u32(a,0x9051+side*0xD0);manager!=0 {
  coach,valid:=loop_record(a,manager,0x14);if !valid{return {}}
  if i8(coach[0xE])>16{option=0x20000}
  threshold:=i8(a[0x1AD+side])>0?13:10
  if int(i8(coach[0x13]))>=threshold{passing=0x800}
 }
 loop_restart_tactical_options(a,side,option,passing)
 clock:=i16(read_u16(a,0x8ED0));code:=u32(0)
 if clock<=1{code=0x2136
 }else if (s.loop_restart_previous[side]==1||s.loop_restart_previous[side]==2)&&s.loop_restart_flags[side] {
  meta,valid:=loop_record(a,read_u32(a,0x4792),0x50);if !valid{return {}}
  score:=g.score_context({side=u8(side),mode=0,home=a[0xF5BD],away=a[0xF5F3],previous_home=meta[0x4B],previous_away=meta[0x4C],fixture_type=i16(read_u16(meta,0x30)),flags=read_u16(meta,0x38),period=i16(read_u16(a,0x8ED4))})
  code=i8(score.returned)>0?0x213B:0x213D
 }
 if code!=0 {
  message:=loop_commentary_apply(s,table,0,{code,FIXTURE_BASE,255,u32(side),255,255,0,1})
  if !message.ok||message.boundary!=0{return message}
  if clock>1{put_u16(a,0x1D2+side*2,read_u16(a,0x8ED0))}
 }
 loop_restart_neutral_runs(a,side)
 return {ok=true}
}
