package penalty
import "core:math/bits"
// Original 0x0096D6D0 is widened binary32(2.2), not binary64(2.2).
wb_log22 :: proc(delta:Refresh_Dyadic)->Refresh_Dyadic {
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
 result=wp_mul(result,wp_fixed(rf_64(transmute(f64)u64(0x40019999a0000000))))
 // FYL2X/F2XM1 model: retain a 64-bit significand before ordinary x87 ops.
 return rf_round({result,-96},.Bits_64)
}

wb_power12_wide :: proc(value:f32,p:Precision)->f32 {
 delta:=rf_round(rf_sub(rf_32(value),rf_i(16),p),.Bits_53)
 // With value<=2^32, delta has <=28 significant bits; the Q96 numerator fits i128.
 logarithm:=wh_log_12(delta);exponent:=wp_nearest(logarithm)
 fraction:=rf_sub(logarithm,rf_i(exponent),p)
 n:=rf_add(wp_expm1_2(fraction),rf_i(1),p);n.e+=exponent
 return rf_store(rf_add(n,rf_i(16),p))
}
// 0x006ED026..0x006ED086: pow(base,binary64(0x40019999A0000000))*0.05+1,
// binary32 store, then optional 16+pow(value-16,binary64(1.2)).
working_b5_curve :: proc(base:f32,high:bool,p:Precision)->(value:f32,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 if !(base>=0 && base<=65536) {return 0,false}
 // Below 2^-16 the positive contribution is <2^-39: final binary32 is 1
 // for all supported precision modes, even when intermediate p=53/64 retains it.
 if base<=0.0000152587890625 {return 1,true}
 logarithm:=wb_log22(rf_32(base));exponent:=wp_nearest(logarithm)
 fraction:=rf_sub(logarithm,rf_i(exponent),p)
 n:=rf_add(wp_expm1_2(fraction),rf_i(1),p);n.e+=exponent
 n=rf_mul(n,rf_64(0.05),p);n=rf_add(n,rf_i(1),p)
 value=rf_store(n)
 if high && value>16 {value=wb_power12_wide(value,p)}
 return value,true
}
working_b5_attribute :: proc(common:i16,skill:i8,modifier:f32,high:bool,
 p:Precision)->(value:f32,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 if !rc_float_valid(modifier) {return 0,false}
 scaled:=rf_round(rf_mul(rf_32(modifier),rf_64(0.5),p),.Bits_53)
 n:=rf_add(rf_i(2*int(skill)),rf_i(int(common)),p)
 n=rf_mul(rf_sub(n,scaled,p),rf_64(0.1),p)
 base:=rf_store(n);if n.n<0 {base=0}
 return working_b5_curve(base,high,p)
}
