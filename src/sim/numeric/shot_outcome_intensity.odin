package numeric

// 00703FF7..007040A9. The caller adds the returned signed adjustment to +4786.
shot_outcome_intensity :: proc(score,keeper_rating,player39:i16,keeper_flag:bool,action:u8,precision:Precision)->(i32,bool) {
 if precision!=.Bits_24&&precision!=.Bits_53&&precision!=.Bits_64{return 0,false}
 margin:=i32(keeper_rating)-100*i32(keeper_flag)-i32(player39)+i32(score)-100
 coefficient:=u32(0x3F800000)
 switch action {
 case 5:coefficient=0x40B00000
 case 23,28:coefficient=0x3FC00000
 case 24:coefficient=0x40200000
 case 25:coefficient=0x3FE00000
 case 26,57:coefficient=0x40100000
 case 27:coefficient=0x40000000
 case 53:coefficient=0x40400000
 case 58:coefficient=0x3F000000
 }
 factor,known:=sb_f32(coefficient);if !known{return 0,false}
 value:=sb_int(margin)
 if margin<0 {
  divided,valid:=sb_div(value,factor,precision);if !valid{return 0,false}
  return sb_ftol(divided),true
 }
 return sb_ftol(sb_mul(value,factor,precision)),true
}
