package match
import n "../numeric"

loop_dispatch_final_margin :: proc(s:^Match_State,p:int)->Loop_Off_Ball{
 a:=s.fixture.arena[:];f:=s.loop_dispatch_frame[:];pc:=s.model.precision
 distance,ok:=n.sb_f32(read_u32(f,0x18));if !ok{return {subject=p}}
 if n.sb_compare(distance,n.sb_int(5))<0{
  sum:=i32(i16(read_u16(f,0x70)));cube:=transmute(i32)(transmute(u32)sum*transmute(u32)sum*transmute(u32)sum)
  put_u32(f,0x20,transmute(u32)cube)
  value,valid:=n.sb_div(n.sb_int(cube),n.sb_sub(n.sb_int(10),distance,pc),pc);if !valid{return {subject=p}}
  put_u32(f,0x10,read_u32(f,0x10)-transmute(u32)n.sb_ftol(value))
 }
 if a[0x8EA9]==3{put_u32(f,0x10,read_u32(f,0x10)-2000)}
 attr,valid:=n.sb_f32(read_u32(a,p+0x9D));target,target_ok:=n.sb_f32(read_u32(f,0x90));if !valid||!target_ok{return {subject=p}}
 value:=n.sb_sub(n.sb_int(400),n.sb_mul(attr,n.sb_int(15),pc),pc)
 value=n.sb_mul(n.sb_mul(value,target,pc),target,pc)
 delta:=(i32(i8(f[0x43]))-i32(i8(f[0x2F])))*100
 put_u32(f,0x44,read_u32(f,0x44)+transmute(u32)delta)
 put_u32(f,0x14,read_u32(f,0x14)+transmute(u32)(delta-n.sb_ftol(value)))
 return {ok=true,subject=p}
}
