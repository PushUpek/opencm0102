package match
import r "../random"

//006F7EA1..7F5B/00702ACF..2B89, a computed penalty-area foul.
loop_penalty_area :: proc(s:^Match_State,table:[]i32,p,q:int,secondary:u32)->Loop_Off_Ball{
 a:=s.fixture.arena[:]
 if secondary==0xFFFFFFFF{
  draw,ok:=r.bounded(&s.model.random,table,4,s.model.precision);if !ok{return {subject=p}}
  if draw==0||draw==1{
   code:=draw==0?u32(0x20E9):u32(0x20EC)
   notice:=loop_commentary_apply(s,table,p,{code,FIXTURE_BASE,255,u32(a[p+0x27]),255,255,0,1});if !notice.ok||notice.boundary!=0{return notice}
  }
 }
 a[0x8EB2]=5;put_u32(a,0x478A,FIXTURE_BASE+u32(p));put_u16(a,q+0x35,read_u16(a,q+0x35)-500)
 staff,known:=loop_record(a,read_u32(a,q+0x69),0x5B);if !known{return {subject=p}}
 draw,ok:=r.bounded(&s.model.random,table,i32(i8(staff[0x5A])),s.model.precision);if !ok{return {subject=p}}
 if draw==0{
  delta,valid:=r.bounded(&s.model.random,table,10,s.model.precision);if !valid{return {subject=p}}
  changed,valid2:=loop_attribute17(s,table,q,i8(-delta));if !valid2{return {subject=p}}
  if changed&&!loop_refresh_player(s,table,q,false){return {subject=p}}
 }
 return {ok=true,subject=p}
}
