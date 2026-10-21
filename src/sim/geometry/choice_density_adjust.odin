package geometry
import n "../numeric"
Choice_Density_Input :: struct {state:Role_State,match_side,target_x,target_y:u8,lane:Choice_Lane_Result,precision:n.Precision}
Choice_Density_Result :: struct {count:u8,quality:i32,power_called:bool,power_bonus:i32}
// 006C75DD..006C76C6. Exact word 1 is excluded; odd words such as 3 are not.
choice_density_adjust :: proc(input:Choice_Density_Input)->(out:Choice_Density_Result,ok:bool) {
 if input.match_side>1 || input.target_x>8 || input.target_y>11 || input.precision!=.Bits_24 && input.precision!=.Bits_53 && input.precision!=.Bits_64 {return {},false}
 state:=input.state;other:=1-int(input.match_side)
 for i in other*20..<other*20+20 {
  p:=state.players[i];if p.slot<0 {continue}
  word:u16;if p.has_match>1 {return {},false}
  if p.has_match!=0 && p.slot<11 {if p.side<0 || p.side>1 {return {},false};word=role_word(&state,p,p.slot)}
  if word==1 {continue}
  d,valid:=pitch_distance(p.x,p.y,i8(input.target_x),i8(input.target_y));if !valid {return {},false}
  if d==0 {out.count+=3}else if d<=1.5 {out.count+=1}
 }
 out.quality=transmute(i32)(transmute(u32)input.lane.quality+transmute(u32)((5-i32(out.count))*400))
 if input.lane.attack_box && out.count<3 && input.lane.lane<1 {
  bonus,valid:=n.choice_power_bonus(out.count,input.precision);if !valid {return {},false}
  out.power_called=true;out.power_bonus=bonus;out.quality=transmute(i32)(transmute(u32)out.quality+transmute(u32)bonus)
 }
 return out,true
}
