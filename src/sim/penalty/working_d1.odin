package penalty
working_d1_attribute :: proc(common:i16,skill,age:i8,modifier:f32,p:Precision)->(value:f32,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 if !rc_float_valid(modifier) {return 0,false}
 factor:f64=1;if age>39 {factor=0.8} else if age>37 {factor=0.9}
 local:=rf_store(rf_mul(rf_i(int(skill)),rf_64(factor),p))
 n:=rf_add(rf_32(local),rf_32(local),p);n=rf_add(n,rf_i(int(common)),p)
 n=rf_mul(rf_sub(n,rf_32(modifier),p),rf_64(0.1),p)
 value=rf_store(n);if n.n<0 {value=0};return value,true
}
