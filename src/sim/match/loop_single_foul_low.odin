package match
import r "../random"

// 006E9630: flag=1, special=0. The reached outfield severity <= 2
// rejects both disciplinary thresholds but still consumes both draws.
loop_single_foul_low :: proc(s:^Match_State,table:[]i32,p:int,severity:i8)->Loop_Off_Ball {
 a:=s.fixture.arena[:];side:=a[p+0x27]
 if side>1||read_u32(a,0xF5B2)==0{return {subject=p}}
 a[0xF5C9+int(side)*0x36]+=1;a[p+0x14]+=1
 if a[0x8EB3]==0 {
  if role_query(a,0,p)&1!=0{return {ok=true,subject=p,boundary=0x006E9781}}
  if severity>2{return {ok=true,subject=p,boundary=0x006E96A3}}
  _,ok:=r.bounded(&s.model.random,table,15,s.model.precision);if !ok{return {subject=p}}
  _,ok=r.bounded(&s.model.random,table,5,s.model.precision);if !ok{return {subject=p}}
  put_u16(a,p+0x35,read_u16(a,p+0x35)-25)
 }
 return {ok=true,subject=p}
}
