package numeric

// Original 006F2893..006F28EF. The comparisons retain the unrounded x87
// product across the intermediate f32 store; only the final store is returned.
carrier_advantage_reserve :: proc(raw:u32,staff5d:i8,precision:Precision)->(u32,bool){
 if precision!=.Bits_24&&precision!=.Bits_53&&precision!=.Bits_64{return 0,false}
 magnitude:=raw&0x7FFFFFFF
 if magnitude>=0x7F800000||(magnitude!=0&&magnitude<0x00800000){return 0,false}
 reserve:=Shot_Binary{negative=raw>>31!=0}
 if magnitude!=0{reserve.mantissa=u64(magnitude&0x7FFFFF|0x800000);reserve.exponent=int(magnitude>>23)-150}
 scale,valid:=sb_f32(0x3F866666);if !valid{return 0,false}
 value:=sb_mul(reserve,scale,precision)
 if value.mantissa==0{value.negative=reserve.negative}
 floor:=sb_int(2*(25-i32(staff5d)))
 if sb_compare(value,floor)<=0{value=floor}
 if sb_compare(value,sb_int(100))>0{value=sb_int(100)}
 return action_risk_store(value)
}
