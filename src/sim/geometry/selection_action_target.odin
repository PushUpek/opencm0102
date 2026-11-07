package geometry

import r "../random"

Selection_Action_Target_Input :: struct {
 x,y,ball_x,ball_y:i8,
 side:u8,angle:i16,
 phase,variant,field10b:u8,
 match_mode:i8,
 random:r.State,precision:r.Precision,
}
Selection_Action_Target_Result :: struct {x,y:i8,command:u8,random:r.State,draws:r.Draw_Trace}

// 006FA490 through the argument preparation at 006FAB59. This stage chooses
// the command and target; acceptance and its side effects belong to the caller.
selection_action_target :: proc(i:Selection_Action_Target_Input,table:[]i32)->(out:Selection_Action_Target_Result,ok:bool) {
 if i.side>1||i.x<0||i.x>8||i.y<0||i.y>11||i.ball_x<0||i.ball_x>8||i.ball_y<0||i.ball_y>11||!r.valid(i.random,table,i.precision){return {},false}
 out.random=i.random;out.x=i.ball_x;out.y=i.ball_y
 draw :: proc(out:^Selection_Action_Target_Result,table:[]i32,bound:i32,site:u32,pc:r.Precision)->(i32,bool) {
  return r.bounded_traced(&out.random,table,bound,pc,&out.draws,site)
 }
 left,right,up,down:bool
 if i.angle<50||i.angle>310 {if i.side==0{up=true}else if i.angle>310{left=true}else{right=true}}
 if i.angle>40&&i.angle<140{right=true}
 if i.angle>130&&i.angle<230{if i.side==1{down=true}else if i.angle>180{left=true}else{right=true}}
 if !left&&i.angle>220&&i.angle<320{left=true}
 distance,known:=pitch_distance(i.x,i.y,4,i.side==0?i8(11):i8(0));if !known{return {},false}
 wide:=distance<5&&(i.x<2||i.x>6)&&i.phase!=4
 if wide {
  out.command=94
  vertical,good:=draw(&out,table,2,i.side==0?u32(0x6FA5A3):u32(0x6FA5B5),i.precision);if !good{return {},false}
  horizontal,valid:=draw(&out,table,3,0x6FA5C3,i.precision);if !valid{return {},false}
  out.x=i8(horizontal+3);out.y=i.side==0?i8(11-vertical):i8(vertical)
 } else {
  attacking:=i.side==0&&i.y>=6||i.side==1&&i.y<6
  short:=i.phase==4
  out.command=short?(attacking?u8(92):u8(91)):(attacking?u8(93):(i.match_mode== -1?u8(62):u8(9)))
  vertical_bound:=short?i32(2):(attacking?i32(4):i32(5))
  vertical_step:=short?(attacking?i32(1):i32(2)):(attacking?i32(2):i32(4))
  horizontal_bound:=short?i32(2):(attacking?i32(4):i32(5))
  horizontal_step:=short?(attacking?i32(1):i32(2)):(attacking?i32(2):i32(3))
  if up||down {
   site:=short?(attacking?(down?u32(0x6FA61F):u32(0x6FA643)):(down?u32(0x6FA819):u32(0x6FA83E))):(attacking?(down?u32(0x6FA705):u32(0x6FA72A)):(down?u32(0x6FA929):u32(0x6FA948)))
   value,good:=draw(&out,table,vertical_bound,site,i.precision);if !good{return {},false}
   out.y=i8(i32(out.y)+(down?-value-vertical_step:value+vertical_step))
  }else{
   site1:=short?(attacking?u32(0x6FA663):u32(0x6FA85E)):(attacking?u32(0x6FA74A):u32(0x6FA95C))
   site2:=short?(attacking?u32(0x6FA66C):u32(0x6FA867)):(attacking?u32(0x6FA753):u32(0x6FA965))
   first,good:=draw(&out,table,short?i32(2):i32(3),site1,i.precision);if !good{return {},false}
   second,valid:=draw(&out,table,short?i32(2):i32(3),site2,i.precision);if !valid{return {},false}
   out.y=i8(i32(out.y)-first+second)
  }
  if left||right {
   site:=short?(attacking?(left?u32(0x6FA690):u32(0x6FA6BF)):(left?u32(0x6FA88B):u32(0x6FA8BB))):(attacking?(left?u32(0x6FA777):u32(0x6FA7A0)):(left?u32(0x6FA989):u32(0x6FA9B2)))
   value,good:=draw(&out,table,horizontal_bound,site,i.precision);if !good{return {},false}
   out.x=i8(i32(out.x)+(left?-value-horizontal_step:value+horizontal_step))
  }else{
   site1:=short?u32(0x6FA8E5):(attacking?u32(0x6FA7C3):u32(0x6FA9D5))
   site2:=short?u32(0x6FA8EE):(attacking?u32(0x6FA7CC):u32(0x6FA9DE))
   first,good:=draw(&out,table,short?i32(2):i32(3),site1,i.precision);if !good{return {},false}
   second,valid:=draw(&out,table,short?i32(2):i32(3),site2,i.precision);if !valid{return {},false}
   out.x=i8(i32(out.x)-first+second)
  }
  if !short{
   if i.side==0&&!up{out.y+=2}else if i.side==1&&!down{out.y-=2}
  }
 }
 if i.phase==255{return out,true}
 midpoint:=i.variant!=0
 if !midpoint {
  midpoint=true
  if i.field10b==0{value,good:=draw(&out,table,3,0x6FAA34,i.precision);if !good{return {},false};midpoint=value!=0}
  if i.side==0&&i.y<2||i.side==1&&i.y>9{midpoint=false}
 }
 if midpoint {
  anchor_x:=i32(1)
  if !left{if right{anchor_x=7}else{value,good:=draw(&out,table,2,i.side==0?u32(0x6FAA86):u32(0x6FAACD),i.precision);if !good{return {},false};anchor_x=value==0?7:1}}
  step:=i.phase==4?i32(3):i32(5)
  anchor_y:=i.side==0?min(i32(10),i32(i.y)+step):max(i32(1),i32(i.y)-step)
  out.x=i8((i32(out.x)+anchor_x)/2);out.y=i8((i32(out.y)+anchor_y)/2)
 }
 return out,true
}
