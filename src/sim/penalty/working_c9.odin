package penalty
// 0x006ED52A..0x006ED56B. Clamp uses the extended result after FST.
working_c9_attribute :: proc(common:i16,skill:i8,modifier:f32,p:Precision)->(value:f32,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 if !rc_float_valid(modifier) {return 0,false}
 scaled:=rf_round(rf_mul(rf_32(modifier),rf_64(0.5),p),.Bits_53)
 n:=rf_mul(rf_sub(rf_i(2*int(skill)+int(common)),scaled,p),rf_64(0.1),p)
 value=rf_store(n);if n.n<0 {value=0}
 return value,true
}
