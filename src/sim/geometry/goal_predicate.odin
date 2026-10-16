package geometry
import n "../numeric"

Goal_Input :: struct {state:Role_State,subject_index:u8,blocked_count:i8,current_angle,target_angle:i16,precision:n.Precision}
Goal_Result :: struct {value:u8,threshold_called:bool,threshold_bits:u32}
goal_distance_bits :: proc(side:u8,x,y:i8)->(bits:u32,ok:bool) {
 if x<0 || x>8 || y<0 || y>11 || side>1 {return 0,false}
 target_y:i8=0;if side==0 {target_y=11}
 value,valid:=pitch_distance(x,y,4,target_y);return transmute(u32)value,valid
}
goal_facing :: proc(side:u8,x,y:i8,current,target:i16)->(value:bool,ok:bool) {
 if x<0 || x>8 || y<0 || y>11 || side>1 {return false,false}
 target_y:i8=0;if side==0 {target_y=11}
 if y==target_y && x>=3 && x<=5 {return true,true}
 return angle_passes(current,target,75),true
}
// Complete 006CB780 in the pitch/tactical-identity domain. Returns AL=0/1/2.
goal_predicate :: proc(input:Goal_Input)->(out:Goal_Result,ok:bool) {
 if input.subject_index>=40 || (input.precision!=.Bits_24 && input.precision!=.Bits_53 && input.precision!=.Bits_64) {return {},false}
 state:=input.state;subject:=state.players[input.subject_index]
 if subject.side<0 || subject.side>1 || subject.x<0 || subject.x>8 || subject.y<0 || subject.y>11 {return {},false}
 if position_half(u8(subject.side),subject.y) || input.blocked_count!=0 {return out,true}
 bits,valid:=goal_distance_bits(u8(subject.side),subject.x,subject.y);if !valid {return {},false}
 // Original: FADD exact double 0.5 then FSTP f32; optionally FADD 1.0 and
 // FSTP f32. In this table domain each exact sum needs <53 bits, so PC53/64
 // round only at the store; PC24 produces the same nearest-even f32 value.
 threshold:=transmute(f32)bits+f32(0.5)
 facing,facing_ok:=goal_facing(u8(subject.side),subject.x,subject.y,input.current_angle,input.target_angle);if !facing_ok {return {},false}
 if !facing {threshold+=f32(1)}
 out.threshold_called=true;out.threshold_bits=transmute(u32)threshold
 target_y:i8=0;if subject.side==0 {target_y=11}
 for phase in 0..<2 {
  side:=1-int(subject.side);if phase==1 {side=int(subject.side)}
  for k in side*20..<side*20+20 {
   p:=state.players[k];if p.slot<0 {continue}
   word:u16
   if p.has_match>1 {return {},false}
   if p.has_match!=0 && p.slot<11 {
    if p.side<0 || p.side>1 {return {},false}
    word=role_word(&state,p,p.slot)
   }
   if word==1 {continue}
   distance,distance_ok:=pitch_distance(p.x,p.y,4,target_y);if !distance_ok {return {},false}
   if phase==0 && distance<=threshold {return out,true}
   if phase==1 && distance<threshold {out.value=2;return out,true}
  }
 }
 out.value=1;return out,true
}
