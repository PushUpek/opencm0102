package match
import n "../numeric"

// No interception: 006FFE37..006FFFD4 schedules the ball's arrival.
loop_action_pending :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];args:=s.loop_action_args;tx,ty:=i8(args[5]),i8(args[6]);pc:=s.model.precision
 if tx==4&&(ty== -1||ty==12){
  if read_u32(a,0xFF324)<125{return {ok=true,subject=p,boundary=0x006FFE37}}
  side:=a[p+0x27]
  own_end:=!(side==0&&ty==12||side==1&&ty== -1)
  if own_end&&read_u32(a,0xFF324)<130{return {ok=true,subject=p,boundary=0x0070C040}}
  result:=loop_goal_line_keeper(s,table,p,own_end);if !result.ok||result.boundary!=0{return result}
  if a[0x8EB2]!=0{s.loop_action_accepted=false;return loop_accept_parent(s,table,p)}
 }
 byte:=i32(i8(a[0x8EAA]));s.loop_accept_values[7]=transmute(u32)byte
 denominator:=n.sb_add(n.sb_int(byte),n.sb_f64(0x3FC999999999999A),pc)
 if n.sb_compare(denominator,n.sb_int(1))<0{denominator=n.sb_int(1)}
 distance,valid:=n.sb_f32(s.loop_accept_values[1]);if !valid{return {subject=p}}
 time,ok:=n.sb_div(n.sb_add(distance,distance,pc),denominator,pc);if !ok{return {subject=p}}
 a[0x1C5]=u8(n.sb_ftol(n.sb_add(time,n.sb_f64(0x3FE0000000000000),pc)))
 a[0x1C6]=u8(tx);a[0x1C7]=u8(ty);a[0x1C8]=a[p+0x102];a[0x1C9]=a[p+0x103]
 put_u32(a,0x477E,args[4]);a[0x8EA7]=u8(tx);a[0x8EA8]=u8(ty);s.loop_action_flags=u8(ty)
 if tx<0||tx>=9||ty<0||ty>=12{
  followed:=loop_follow_ball(s,table,p,i8(a[p+0x27]));if !followed.ok||followed.boundary!=0{return followed}
 }
 if loop_action_checkpoint(s,0x006FFFD4){return {ok=true,subject=p,boundary=0x006FFFD4}}
 s.loop_action_accepted=a[0x8EB2]==0
 if loop_action_checkpoint(s,0x006FA28C){return {ok=true,subject=p,boundary=0x006FA28C}}
 return loop_accept_parent(s,table,p)
}
