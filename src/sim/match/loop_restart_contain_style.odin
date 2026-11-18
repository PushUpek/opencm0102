package match
import g "../geometry"

//006C6114..006C6258, style4. No formation comparison in this arm.
loop_restart_contain_style :: proc(s:^Match_State,table:[]i32,side:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];option,passing:=u32(0x8000),u32(0x800)
 if manager:=read_u32(a,0x9051+side*0xD0);manager!=0 {
  coach,valid:=loop_record(a,manager,0x14);if !valid{return {}}
  if i8(coach[0xE])>18{option=0x20000}

 }
 loop_restart_tactical_options(a,side,option,passing)
 tactics:=0x91E2+side*0x18E3
 put_u32(a,tactics+0x584,(read_u32(a,tactics+0x584)&~u32(0x6000))|0x4000)
 clock:=i16(read_u16(a,0x8ED0));code:=u32(0)
 if clock<=1{code=0x2135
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
