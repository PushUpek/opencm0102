package match
import n "../numeric"
import r "../random"

// 00716630: the original 4/3/2 ladder for each valid opposing record.
// Success remains a boundary before its side-wide or country-dependent effects.
loop_pre_event_trials :: proc(s:^Match_State,table:[]i32,p,cell,side,count:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];raw:=read_u32(a,p+0x1A2)
 if raw<0x3F800000||raw>0x42C80000{return {ok=true,subject=p,boundary=0x006D1210}}
 energy,ok:=n.action_direction_load(raw);if !ok{return {subject=p}}
 square:=n.sb_ftol(n.sb_mul(energy,energy,s.model.precision));if square<=0{return {subject=p}}
 for j in 0..<count {
  token:=read_u32(a,cell+side*44+j*4);if token==0{continue}
  q,valid:=loop_record(a,token,STRIDE);if !valid{return {subject=p}}
  if read_u32(q,0x69)==0||read_u32(q,0x6D)==0{continue}
  for code in ([3]u8{4,3,2}) {
   numerator:=code==4?i32(4000000):code==3?i32(2000000):i32(400000)
   value,good:=n.sb_div(n.sb_int(numerator),n.sb_int(square),s.model.precision);if !good{return {subject=p}}
   draw,valid_draw:=r.bounded(&s.model.random,table,n.sb_ftol(value),s.model.precision);if !valid_draw{return {subject=p}}
   target:=read_u32(a,p+0x1A6)==token?i32(8):i32(1)
   if draw<target{
    s.loop_pre_event_opponent=token;s.loop_pre_event_attempt=code
    return {ok=true,subject=p,boundary=code==4?0x007166D5:code==3?0x0071677C:0x0071691F}
   }
  }
 }
 return {ok=true,subject=p}
}
