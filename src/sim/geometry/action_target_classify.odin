package geometry
import n "../numeric"
import r "../random"
Action_Target_Classify_Input :: struct {
 candidate:[446]u8,
 base_score:i32,
 context_action,side,first_command,second_command,fallback_command:u8,
 bonus_command:i8,flag,match_state:u8,
 staff5c:i8,role:u16,distance_bits:u32,
 random:r.State,precision:r.Precision,
}
Action_Target_Classify_Result :: struct {
 score:i32,command:u8,skipped:bool,
 box_calls,role_calls:u32,
 random:r.State,draws:r.Draw_Trace,
}
// Actual006C9613..006C978D or rejection006C986B. role is resolved717410.
action_target_classify :: proc(i:Action_Target_Classify_Input,table:[]i32)->(out:Action_Target_Classify_Result,ok:bool){
 out.random=i.random;out.score=i.base_score;out.command=i.second_command
 if !r.valid(i.random,table,i.precision){return out,false}
 x,y:=i8(i.candidate[0x102]),i8(i.candidate[0x103])
 box:=i32(x>=2&&x<=6&&((i.side==1&&y>=10&&y<=11)||(i.side!=1&&y>=0&&y<=1)))
 if i.context_action==21 {
  out.box_calls+=1
  roll,valid:=r.bounded_traced(&out.random,table,250+1500*box+200*i32(i.staff5c),i.precision,&out.draws,0x6c9651);if !valid{return out,false}
  if roll==0 {out.command=37;return out,true}
 }
 out.score=i32(i16(u16(i.base_score)));out.box_calls+=1
 skill:=i32(i8(i.candidate[0x106]));field24:=i32(i8(i.candidate[0x24]));flag:=i32(i8(i.flag))
 bound:=20+25*(14*box*skill+(skill+5)*field24+20*skill*flag)
 roll,valid:=r.bounded_traced(&out.random,table,bound,i.precision,&out.draws,0x6c96bc);if !valid{return out,false}
 if out.score>roll {out.command=i.first_command;return out,true}
 if i.bonus_command> -1 {
  out.box_calls+=1
  bound=500*(box*(skill+10)+10)+80*(i32(i.staff5c)+100)*skill*flag
  second,second_ok:=r.bounded_traced(&out.random,table,bound,i.precision,&out.draws,0x6c9729);if !second_ok{return out,false}
  if out.score*out.score>second {out.command=u8(i.bonus_command);return out,true}
 }
 if i.flag!=0 {
  out.role_calls=1
  if i.role!=1 {
   distance,distance_ok:=n.sb_f32(i.distance_bits);if !distance_ok{return out,false}
   if n.sb_compare(distance,n.sb_int(2))>=0&&i.match_state!=4&&skill!=0 {out.skipped=true;return out,true}
  }
 }
 out.command=i.fallback_command;return out,true
}
