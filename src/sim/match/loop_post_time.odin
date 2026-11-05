package match
import n "../numeric"
import r "../random"

// 006BA6B2 /006BA6F3: both paths leave the player queue after these draws.
loop_post_time :: proc(s:^Match_State,table:[]i32,p:int,after_action:bool)->Loop_Off_Ball {
 a:=s.fixture.arena[:];first,ok:=r.bounded(&s.model.random,table,10,s.model.precision);if !ok{return {subject=p}}
 value:=i32(i8(first));put_u16(a,0x8ED0,u16(i32(i16(read_u16(a,0x8ED0)))+value))
 bound:=n.sb_ftol(n.sb_mul(n.sb_int(value),n.sb_f64(0x3FE999999999999A),s.model.precision))
 second,valid:=r.bounded(&s.model.random,table,bound,s.model.precision);if !valid{return {subject=p}}
 a[0x8EB7]+=u8(second)
 if after_action&&a[0x8EB5]!=0{return {ok=true,subject=p,boundary=0x006D0B60}}
 return {ok=true,subject=p}
}
