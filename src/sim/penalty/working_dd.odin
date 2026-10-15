package penalty
working_dd_attribute :: proc(common:i16,skill:i8,modifier:f32,p:Precision)->(value:f32,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 if !rc_float_valid(modifier) {return 0,false}
 n:=rf_i(2*int(skill)+int(common))
 scaled:=rf_round(rf_mul(rf_32(modifier),rf_64(0.67),p),.Bits_53)
 n=rf_sub(n,scaled,p)
 n=rf_mul(n,rf_64(0.1),p)
 value=rf_store(n);if n.n<0 {value=0};return value,true
}
