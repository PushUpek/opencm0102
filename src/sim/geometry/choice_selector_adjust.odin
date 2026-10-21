package geometry
import n "../numeric"
Choice_Selector_Input :: struct {selector:i8,candidate:Role_Player,lane:Choice_Lane_Result,count:u8,field_ad,field9d,field99,field8d:u32,quality:i32,precision:n.Precision}
Choice_Selector_Result :: struct {score:n.Choice_Selector_Score,quality:i32}
choice_selector_adjust :: proc(input:Choice_Selector_Input)->(out:Choice_Selector_Result,ok:bool) {
 goal_bits:u32
 if (input.selector==52 || input.selector==55) && input.lane.attack_box {
  bits,valid:=goal_distance_bits(u8(input.candidate.side),input.candidate.x,input.candidate.y);if !valid {return {},false};goal_bits=bits
 }
 score,valid:=n.choice_selector_score(input.selector,input.lane.attack_box,input.lane.distance_bits,goal_bits,input.count,input.field_ad,input.field9d,input.field99,input.field8d,input.precision);if !valid {return {},false}
 out.score=score;out.quality=transmute(i32)(transmute(u32)input.quality+transmute(u32)score.bonus)
 return out,true
}
