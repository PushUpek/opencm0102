package geometry
import n "../numeric"
Choice_Near_Input :: struct {state:Role_State,counts:[2][108]i8,match_side,candidate:u8,source_y,target_y,source106,source10b:i8,tactic:u16,distance:u32,quality:i32,precision:n.Precision}
Choice_Near_Result :: struct {quality:i32,mask,queries,results:u8,raw:[4]i128,bonus:[4]i32,branch:u8}
choice_near_adjust :: proc(input:Choice_Near_Input)->(out:Choice_Near_Result,ok:bool) {
 if input.match_side>1 || input.candidate>=40 || input.precision!=.Bits_24 && input.precision!=.Bits_53 && input.precision!=.Bits_64 {return {},false}
 out.quality=input.quality;side:=input.match_side;sy,ty:=input.source_y,input.target_y;c:=input.state.players[input.candidate]
 if c.side<0 || c.side>1 {return {},false}
 d:=f64(transmute(f32)input.distance)
 linear:=(side==0 && sy>=ty || side==1 && sy<=ty) && d<3.1 && (side==0 && ty<=8 || side==1 && ty>=3) && (input.source106!=0 || input.source10b!=0)
 if linear {
  own:=position_own_end(u8(c.side),c.y);index:=own?0:1
  raw,value,valid:=n.choice_near_linear(input.distance,own,input.precision);if !valid {return {},false}
  out.mask|=u8(1)<<uint(index);out.raw[index]=raw;out.bonus[index]=value;out.branch=1
  delta:=i32(sy)-i32(ty);if side==1 {delta= -delta}
  penalty:=(delta+1)*i32(i16(value));out.quality=transmute(i32)(transmute(u32)out.quality-transmute(u32)penalty)
 }else if d<2 && position_half(u8(c.side),c.y) {
  out.branch=2;out.quality=transmute(i32)(transmute(u32)out.quality-1500)
 }else if input.tactic!=1 {
  out.branch=3;attribute:=i32(input.source10b)+10
  raw,value,valid:=n.choice_near_weighted_square(input.distance,attribute,input.precision);if !valid {return {},false}
  out.mask|=4;out.raw[2]=raw;out.bonus[2]=value;out.quality=transmute(i32)(transmute(u32)out.quality+transmute(u32)value)
  forward:=Forward_Input{state=input.state,counts=input.counts,subject_index=input.candidate}
  target_end:=side==1 && ty<3 || side==0 && ty>8
  bonus:i32
  if target_end || !position_half(u8(c.side),c.y) {
   a,a_ok:=forward_neighbor(forward);if !a_ok {return {},false};out.queries|=1;if a {out.results|=1}
   if a {if target_end {bonus=attribute*20}else{bonus=i32(input.source10b)*8+80}
   }else{
    b,b_ok:=forward_roster_clear(forward);if !b_ok {return {},false};out.queries|=2;if b {out.results|=2;bonus=attribute*(target_end?50:20)}
   }
  }
  out.quality=transmute(i32)(transmute(u32)out.quality+transmute(u32)bonus)
  if side==0 && ty>sy || side==1 && ty<sy {
   out.mask|=8;out.raw[3]=raw;out.bonus[3]=value;out.quality=transmute(i32)(transmute(u32)out.quality+transmute(u32)value)
  }
 }
 busy:=i8(c.busy)
 if busy>1 {penalty:=(i32(input.source10b)+4)*i32(busy)*i32(busy)*(-50)
  out.quality=transmute(i32)(transmute(u32)out.quality+transmute(u32)penalty)
 }
 return out,true
}
