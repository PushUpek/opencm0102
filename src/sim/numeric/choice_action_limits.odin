package numeric
// Original PC operations in the D9/E9 action thresholds. Use a 2^-110
// grid so the exact binary64 1/6 or 0.1 product never needs host FP.
choice_action_limit :: proc(field:u32,long_range:bool,p:Precision)->(raw:i128,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 value,valid:=angle_fixed(field);if !valid {return 0,false};value>>=9 // exact f32 on 2^-55
 scale:=i128(1)<<110
 if long_range {
  value=round_dyadic((i128(21)<<55)-value,p)
  value=round_dyadic(value*6004799503160661,p)
  return round_dyadic(5*scale-value,p),true
 }
 value=round_dyadic(value*3602879701896397,p)
 return round_dyadic(value+scale,p),true
}
