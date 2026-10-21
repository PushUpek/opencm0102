package geometry
import n "../numeric"
Choice_Route_Input :: struct {state:Role_State,match_side,candidate:u8,source_x,source_y,target_x,target_y,lane:i8,source_attack,target_attack:bool,candidate_flags:u64,distance:u32,quality,context_four,adjustment,secondary:i32,precision:n.Precision}
Choice_Route_Result :: struct {distance:u32,quality,context_four,adjustment,secondary:i32,mask:u8,raw:[4]i128,bonus:[4]i32,spatial_branch,ahead_count:u8,context_penalty:bool}
choice_route_adjust :: proc(input:Choice_Route_Input)->(out:Choice_Route_Result,ok:bool) {
 if input.match_side>1 || input.candidate>=40 || input.precision!=.Bits_24 && input.precision!=.Bits_53 && input.precision!=.Bits_64 {return {},false}
 out.distance=input.distance;out.quality=input.quality;out.context_four=input.context_four;out.adjustment=input.adjustment;out.secondary=input.secondary
 side:=input.match_side;sx,sy,tx,ty:=input.source_x,input.source_y,input.target_x,input.target_y
 candidate:=input.state.players[input.candidate];half:=position_half(u8(candidate.side),candidate.y)
 if input.source_attack && !input.target_attack {
  out.spatial_branch=1;out.distance=0;out.quality=transmute(i32)(transmute(u32)out.quality-4000)
 }else if !input.source_attack && input.target_attack {
  d,valid:=n.choice_distance_square_plus_one(out.distance,input.precision);if !valid {return {},false};out.distance=d;out.spatial_branch=2
 }else{
  source_end:=side==1 && sy<3 || side==0 && sy>8
  target_end:=side==1 && ty<3 || side==0 && ty>8
  // 006C7CB9/7CC7 jump to the opposite-flank checks when the source
  // is outside its end zone; they do not fall through to the left target.
  left:=sx>2 && (input.source_attack || source_end && sx>=6) && target_end && tx<2
  right:=sx<6 && (input.source_attack || source_end && sx<=2) && target_end && tx>6
  if left || right {out.spatial_branch=3;out.distance=0;out.quality=transmute(i32)(transmute(u32)out.quality-2000)}
 }
 if (side==0 && sy>=ty || side==1 && sy<=ty) && half {
  out.context_penalty=true;out.context_four=transmute(i32)(transmute(u32)out.context_four-5000);out.adjustment=transmute(i32)(transmute(u32)out.adjustment-3000);out.secondary=transmute(i32)(transmute(u32)out.secondary-3000)
 }
 backward:=side==0 && sy>ty || side==1 && sy<ty
 if backward {
  delta:=i32(sy)-i32(ty);index:=0;if side==1 {delta= -delta;index=1}
  d,negative,valid:=n.choice_distance_subtract(out.distance,delta,true,input.precision);if !valid {return {},false};out.distance=d
  if negative {
   raw,value,score_ok:=n.choice_distance_square(out.distance,-500,input.precision);if !score_ok {return {},false}
   out.mask|=u8(1)<<uint(index);out.raw[index]=raw;out.bonus[index]=value;out.distance=0;out.quality=transmute(i32)(transmute(u32)out.quality+transmute(u32)value)
  }
 }else{
  for i in int(side)*20..<int(side)*20+20 {p:=input.state.players[i];if p.slot>=0 && (side==1 && p.y<ty || side==0 && p.y>ty) {out.ahead_count+=1}}
  if out.ahead_count==0 || (tx<2 || tx>6) && !half && input.candidate_flags&(u64(1)<<34)!=0 {
   d,valid:=n.choice_distance_boost(out.distance,out.ahead_count!=0,input.precision);if !valid {return {},false};out.distance=d
  }
 }
 if input.lane>=0 {
  d,negative,valid:=n.choice_distance_subtract(out.distance,i32(input.lane),false,input.precision);if !valid {return {},false};out.distance=d
  if negative {
   raw,value,score_ok:=n.choice_distance_square(out.distance,-200,input.precision);if !score_ok {return {},false}
   out.mask|=4;out.raw[2]=raw;out.bonus[2]=value;out.distance=0;out.quality=transmute(i32)(transmute(u32)out.quality+transmute(u32)value)
  }
 }
 raw,value,valid:=n.choice_distance_square(out.distance,100,input.precision);if !valid {return {},false}
 out.mask|=8;out.raw[3]=raw;out.bonus[3]=value;out.quality=transmute(i32)(transmute(u32)out.quality+transmute(u32)value)
 return out,true
}
