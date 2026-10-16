package numeric
import "core:math/bits"

// Multiply by the exact binary64 operand 1.7, round at x87 PC, divide by a
// positive integer, round again at PC, then truncate toward zero (__ftol).
// Bounded domain covers 006BCBD0: |value|<=4096, divisor 1..128.
truncated_pressure_ratio :: proc(value:i32,divisor:u32,precision:Precision)->(i32,bool) {
 if value< -4096 || value>4096 || divisor<1 || divisor>128 {return 0,false}
 if precision!=.Bits_24 && precision!=.Bits_53 && precision!=.Bits_64 {return 0,false}
 product:=round_dyadic(i128(value)*7656119366529843,precision)
 negative:=product<0;if negative {product= -product}
 numerator:=u128(product)<<12 // Units of 2^-64; exact, not host floating point.
 denominator:=u128(divisor)
 // Below 0.5 no rounding at these precisions can reach an integer boundary.
 if numerator<(denominator<<63) {return 0,true}
 exponent:=int(bits.leading_zeros(denominator))-int(bits.leading_zeros(numerator))
 if numerator<(denominator<<uint(exponent)) {exponent-=1}
 shift:=max(0,exponent+1-int(precision))
 scaled_denominator:=denominator<<uint(shift)
 q:=numerator/scaled_denominator;remainder:=numerator%scaled_denominator
 if remainder*2>scaled_denominator || (remainder*2==scaled_denominator && q&1!=0) {q+=1}
 result:=i32((q<<uint(shift))>>64)
 if negative {result= -result}
 return result,true
}
