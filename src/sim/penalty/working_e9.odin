package penalty
working_e9_attribute :: proc(common:i16,skill:i8,modifier:f32,p:Precision)->(value:f32,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 if !rc_float_valid(modifier) {return 0,false}
 n:=rf_i(2*int(skill)+int(common))
 
 n=rf_mul(n,rf_64(0.1),p)
 value=rf_store(n);if n.n<0 {value=0};return value,true
}
