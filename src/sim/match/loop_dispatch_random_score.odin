package match
import g "../geometry"
import n "../numeric"
import r "../random"

// 00712559..007126EE, including the goal-box branch at 007127C3.
loop_dispatch_random_score :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball{
 a:=s.fixture.arena[:];f:=s.loop_dispatch_frame[:];side:=a[p+0x27];if side>1{return {subject=p}}
 x,y:=i8(a[p+0x102]),i8(a[p+0x103]);pc:=s.model.precision
 distance,ok:=n.sb_f32(read_u32(f,0x18));if !ok{return {subject=p}}
 skill:=i32(i8(a[p+0x109]));own_box:=g.position_box_target(u8(side==0),x,y)
 if x>=2&&x<=6&&!own_box&&a[0x8EA9]!=4{
  corridor:=i32(i8(f[0x27]))+1;put_u32(f,0x20,transmute(u32)corridor)
  value:=n.sb_mul(n.sb_int(corridor),n.sb_add(distance,n.sb_int(1),pc),pc)
  for j in 0..<3{value=n.sb_mul(value,distance,pc)}
  value=n.sb_mul(value,n.sb_int(200),pc)
  noise,valid:=r.bounded(&s.model.random,table,n.sb_ftol(value),pc);if !valid{return {subject=p}}
  // The outstanding RNG argument shifts [ESP+14] to entry frame+10.
  if role_query(a,0,p)&0x40!=0{put_u32(f,0x10,read_u32(f,0x10)+transmute(u32)(skill*500-noise))
  }else{put_u32(f,0x10,read_u32(f,0x10)+transmute(u32)(skill*325-noise))}
 }else if own_box{
  put_u32(f,0x20,transmute(u32)skill)
  a99,valid:=n.sb_f32(read_u32(a,p+0x99));aE1,valid_e1:=n.sb_f32(read_u32(a,p+0xE1));if !valid||!valid_e1{return {subject=p}}
  left:=n.sb_sub(n.sb_add(n.sb_int(skill),a99,pc),aE1,pc)
  right:=n.sb_sub(n.sb_int(20),n.sb_mul(distance,n.sb_int(4),pc),pc)
  put_u32(f,0x10,read_u32(f,0x10)+transmute(u32)n.sb_ftol(n.sb_mul(right,left,pc)))
 }else if !g.position_half(side,y){
  put_u32(f,0x20,transmute(u32)(skill*75))
  value:=n.sb_sub(n.sb_mul(distance,n.sb_int(300),pc),n.sb_int(skill*75),pc)
  put_u32(f,0x10,read_u32(f,0x10)-transmute(u32)n.sb_ftol(value))
 }
 return {ok=true,subject=p}
}
