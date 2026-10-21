package geometry
import n "../numeric"
import r "../random"
Choice_Lane_Input :: struct {candidate_side:u8,candidate_y:i8,line_af,line_b0:u8,opponent_tactic:u32,subject106:u8,candidate107,subject10b,selector:i8,quality:i32,target_x,target_y:u8,source_x,source_y:i8,match_side:u8,random:r.State,precision:n.Precision}
Choice_Lane_Result :: struct {lane:i8,quality:i32,attack_box,own_box:bool,distance_bits:u32,random:r.State,draws:r.Draw_Trace}
// Complete 006C740D..006C75DD. Lane arithmetic wraps at each byte operation.
choice_lane_adjust :: proc(input:Choice_Lane_Input,table:[]i32)->(out:Choice_Lane_Result,ok:bool) {
 if input.candidate_side>1 || input.match_side>1 || input.target_x>8 || input.target_y>11 || !r.valid(input.random,table,input.precision) {return {},false}
 out.random=input.random;out.quality=input.quality
 lane:u8
 if input.candidate_side==1 {lane=input.line_b0-u8(input.candidate_y)}else{lane=u8(input.candidate_y)-input.line_af}
 lane+=1
 if i8(lane)> -2 && input.opponent_tactic&0x400!=0 && input.subject106!=0 {
  value,valid:=r.bounded_traced(&out.random,table,50,input.precision,&out.draws,0x6c7474);if !valid {return {},false}
  if i32(input.candidate107)<value {lane+=1}
 }
 if input.selector==54 {lane=252
 }else if i8(lane)>=0 {
  lane=u8(u32(lane)*u32(lane)+1);factor:=i32(i8(lane))
  value,valid:=r.bounded_traced(&out.random,table,factor*10+10,input.precision,&out.draws,0x6c74b8);if !valid {return {},false}
  if i32(input.candidate107)<value {
   penalty:=transmute(u32)(i32(input.subject10b)*400+500)*transmute(u32)factor*transmute(u32)factor
   out.quality=transmute(i32)(transmute(u32)out.quality-penalty)
  }
 }
 out.lane=i8(lane)
 out.attack_box=position_box_target(u8(input.match_side==0),i8(input.target_x),i8(input.target_y))
 out.own_box=position_box_target(u8(input.match_side==1),i8(input.target_x),i8(input.target_y))
 dx:=abs(int(input.source_x)-int(input.target_x));dy:=abs(int(input.source_y)-int(input.target_y))
 out.distance_bits=0x447a0000;if dx<=8 && dy<=11 {distances:=DISTANCE_BITS;out.distance_bits=distances[dy*9+dx]}
 return out,true
}
