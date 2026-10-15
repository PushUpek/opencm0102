package penalty
import "core:math/bits"
// Q96 counterpart of FYL2X for the binary64 exponent 1.2 (not exact 6/5).
// wp_mul's 48-bit limbs also fit these operands (<32*Q96 and <2*Q96).
wh_log_12 :: proc(delta:Refresh_Dyadic)->Refresh_Dyadic {
 length:=128-int(bits.leading_zeros(u128(delta.n)))
 unit:=i128(1)<<uint(length-1)
 exponent:=length-1+delta.e
 numerator:=(delta.n-unit)<<96
 denominator:=delta.n+unit
 z:=numerator/denominator
 remainder:=numerator%denominator
 if remainder*2>denominator || (remainder*2==denominator && z&1!=0) {z+=1}
 z2:=wp_mul(z,z);term,sum:=z,z
 for k in 1..<64 {
  term=wp_mul(term,z2)
  add:=wp_div_int(term,2*k+1)
  sum+=add
  if add==0 {break}
 }
 log_fraction:=wp_mul(sum*2,wp_inv_ln2)
 result:=i128(exponent)*wp_q+log_fraction
 result=wp_mul(result,wp_fixed(rf_64(1.2)))
 // FYL2X/F2XM1 model: retain a 64-bit significand before ordinary x87 ops.
 return rf_round({result,-96},.Bits_64)
}

working_power_12 :: proc(value,threshold:f32,high:bool,p:Precision)->(result:f32,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 if threshold!=16 && threshold!=18 {return 0,false}
 if !(value>=0 && value<=65536) {return 0,false}
 if !high || value<=threshold {return value,true}
 delta:=rf_round(rf_sub(rf_32(value),rf_32(threshold),p),.Bits_53)
 logarithm:=wh_log_12(delta)
 exponent:=wp_nearest(logarithm)
 fraction:=rf_sub(logarithm,rf_i(exponent),p)
 n:=rf_add(wp_expm1_2(fraction),rf_i(1),p);n.e+=exponent
 return rf_store(rf_add(n,rf_32(threshold),p)),true
}
// 0x006ECF3F..0x006ECFAD. Original local3C was the rounded binary64 modifier*0.6.
working_heading_attribute :: proc(common:i16,skill:i8,modifier:f32,high:bool,
 p:Precision)->(value:f32,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 if !rc_float_valid(modifier) {return 0,false}
 scaled:=rf_round(rf_mul(rf_32(modifier),rf_64(0.6),p),.Bits_53)
 n:=rf_add(rf_i(2*int(skill)),rf_i(int(common)),p)
 n=rf_mul(rf_sub(n,scaled,p),rf_64(0.1),p)
 value=rf_store(n);if n.n<0 {value=0}
 return working_power_12(value,18,high,p)
}
