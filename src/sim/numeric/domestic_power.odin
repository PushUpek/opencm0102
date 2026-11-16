package numeric
import "core:math/bits"

// Positive finite binary64 input to the original CRT exponent 1.5 path.
// Q96 log/exp stages share the existing direction-power arithmetic.
domestic_log15 :: proc(input:u64,p:Precision)->(Shot_Binary,bool) {
 if input<0x3F847AE147AE147B||input>0x4090000000000000||p!=.Bits_53{return {},false}
 base:=sb_f64(input);top:=63-int(bits.leading_zeros(base.mantissa));unit:=u128(1)<<uint(top)
 numerator:=u128(base.mantissa)-unit;denominator:=u128(base.mantissa)+unit
 fraction:=u128(0);remainder:=numerator
 for _ in 0..<96{
  remainder<<=1;fraction<<=1
  if remainder>=denominator{remainder-=denominator;fraction|=1}
 }
 if remainder*2>denominator||remainder*2==denominator&&fraction&1!=0{fraction+=1}
 z:=i128(fraction);z2:=ap_mul(z,z);term,sum:=z,z
 for k in 1..<64{term=ap_mul(term,z2);add:=ap_div_int(term,2*k+1);sum+=add;if add==0{break}}
 logarithm:=i128(base.exponent+top)*ap_q+ap_mul(sum*2,ap_inv_ln2)
 return ap_round(ap_div_int(logarithm*3,2)),true
}
domestic_power_15 :: proc(input:u64,p:Precision)->(Shot_Binary,bool) {
 log15,ok:=domestic_log15(input,p);if !ok{return {},false};exponent:=ap_nearest(log15)
 residue:=domestic_power_residue(log15,p)
 expm1:=ap_expm1(residue)
 result:=sb_add(expm1,sb_int(1),p);result.exponent+=int(exponent)
 return result,true
}
domestic_power_residue :: proc(log15:Shot_Binary,p:Precision)->Shot_Binary {
 integer:=sb_int(ap_nearest(log15));e:=min(log15.exponent,integer.exponent)
 difference:=sb_scaled(log15,e)-sb_scaled(integer,e)
 return sb_normal(u128(abs(difference)),e,difference<0,p)
}
