package geometry
import n "../numeric"
Choice_Action_Select_Input :: struct {selector,state:i8,cross:bool,target_x,target_y:i8,distance,field_d9,field_e9:u32,quality,four,context_score,adjustment,secondary,first,second:i32,precision:n.Precision}
Choice_Action_Select_Result :: struct {proposed:bool,action:u8,score:i32}
choice_action_select :: proc(input:Choice_Action_Select_Input)->(out:Choice_Action_Select_Result,ok:bool) {
 p:=input.precision;if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return {},false}
 distance,valid:=n.angle_fixed(input.distance);if !valid {return {},false}
 d:=f64(transmute(f32)input.distance);score:=input.quality;action:=input.selector
 wrapped_add :: proc(a,b:i32)->i32 {return transmute(i32)(transmute(u32)a+transmute(u32)b)}
 limit:i128
 if action==30 || action==90 || action==55 || action<0 && input.state!=4 {
  v,limit_ok:=n.choice_action_limit(input.field_d9,true,p);if !limit_ok {return {},false};limit=v
 }
 long_range:=d>=4 && (distance<<46)<=limit
 if action>=0 {
  out.proposed=true;out.action=u8(action)
  switch action {
  case 6,8:if d>=1 && d<=5 {score=wrapped_add(score,input.first)}else{score= -100000}
  case 7:if d>=1 && d<=5 {score=wrapped_add(score,input.second)}else{score= -100000}
  case 11:if d<=2 {score=wrapped_add(score,input.context_score)}else{score= -100000}
  case 30,90:if long_range {score=wrapped_add(score,input.four)}else{score= -100000}
  case 31:if d>=1.5 && d<=3 {score=wrapped_add(score,input.secondary)}else{score= -100000}
  case 52:
   v:=input.context_score;if d>=3 && d<=5.5 && input.target_x>=2 && input.target_x<=6 && (input.target_y<3 || input.target_y>8) {v=input.adjustment};score=wrapped_add(score,v)
  case 54:
   v,limit_ok:=n.choice_action_limit(input.field_e9,false,p);if !limit_ok {return {},false};if (distance<<46)>v {score= -100000}
  case 55:score=wrapped_add(score,long_range?input.four:input.context_score)
  case 60:if d>=3 && d<=4 {score=wrapped_add(score,input.adjustment)}else{score= -100000}
  case 61:if d>2 {score= -100000}
  }
  out.score=score;return out,true
 }
 if input.state==4 {
  if d<=2 {return {proposed=true,action=61,score=score},true};return out,true
 }
 best:i32= -100000
 if long_range {action=30;best=input.four}
 if input.cross && d>=1 && d<=5 {
  if input.first>best {best=input.first;action=8}
  if input.second>best {best=input.second;action=7}
 }
 if d<=2 && input.context_score>best && input.state<3 {best=input.context_score;action=11}
 if d>=3 && d<=4 && input.adjustment>best {best=input.adjustment;action=60}
 if d>=1.5 && d<=3 && input.secondary>best {best=input.secondary;action=31}
 if action>=0 {out={proposed=true,action=u8(action),score=wrapped_add(best,score)}}
 return out,true
}
