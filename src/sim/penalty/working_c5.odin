package penalty
// 0x006ED427..0x006ED529: extended clamp, opponent mask, threshold 18.
working_c5_attribute :: proc(common:i16,skill:i8,modifier:f32,first,second:u16,opponent,high:bool,p:Precision)->(value:f32,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 if !rc_float_valid(modifier) {return 0,false}
 scaled:=rf_round(rf_mul(rf_32(modifier),rf_64(0.35),p),.Bits_53)
 n:=rf_mul(rf_sub(rf_i(2*int(skill)+int(common)),scaled,p),rf_64(0.1),p)
 value=rf_store(n);if n.n<0 {value=0}
 if opponent && first&0x880!=0 && second&0x880!=0 && (first|second)&0x60!=0 {value=rf_store(rf_mul(rf_32(value),rf_64(1.0125),p))}
 if !(value>=0 && value<=65536) {return 0,false}
 if !high || value<=18 {return value,true}
 delta:=rf_round(rf_sub(rf_32(value),rf_i(18),p),.Bits_53)
 logarithm:=wp_log_125(delta)
 exponent:=wp_nearest(logarithm)
 fraction:=rf_sub(logarithm,rf_i(exponent),p)
 n=rf_add(wp_expm1_2(fraction),rf_i(1),p);n.e+=exponent
 return rf_store(rf_add(n,rf_i(18),p)),true
}
