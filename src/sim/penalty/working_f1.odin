package penalty
// 006EDA08..006EDB27; the ability>=125 branch preserves D1 frame local28.
working_f1_attribute :: proc(common,ability:i16,skill43,skill3a,age:i8,modifier:f32,first,second:u16,forward,high:bool,p:Precision)->(value:f32,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 if !rc_float_valid(modifier) {return 0,false}
 factor:f64=1;if age>39 {factor=0.8} else if age>37 {factor=0.9}
 local:=rf_store(rf_mul(rf_i(int(skill3a)),rf_64(factor),p))
 if skill43<=10 {local=f32(skill43)}
 else if ability<125 {
  factor=0.85;if ability<80 {factor=0.75}
  local=rf_store(rf_add(rf_mul(rf_i(int(skill43)-10),rf_64(factor),p),rf_i(10),p))
 }
 n:=rf_32(local)
 if forward && (first|second)&0x78!=0 {n=rf_mul(n,rf_64(0.925),p)}
 n=rf_add(n,n,p);n=rf_add(n,rf_i(int(common)),p)
 scaled:=rf_round(rf_mul(rf_32(modifier),rf_64(0.67),p),.Bits_53)
 n=rf_mul(rf_sub(n,scaled,p),rf_64(0.1),p)
 value=rf_store(n);if n.n<0 {value=0}
 if !(value>=0 && value<=65536) {return 0,false}
 if !high || value<=17 {return value,true}
 delta:=rf_round(rf_sub(rf_32(value),rf_i(17),p),.Bits_53)
 logarithm:=wh_log_12(delta);exponent:=wp_nearest(logarithm)
 fraction:=rf_sub(logarithm,rf_i(exponent),p)
 n=rf_add(wp_expm1_2(fraction),rf_i(1),p);n.e+=exponent
 return rf_store(rf_add(n,rf_i(17),p)),true
}
