package penalty
import "core:math/bits"

// Deterministic Q96 transcendental approximation for the bounded positive pow
// path. No host log/pow. The final binary32 result is differentially validated;
// these are not claims of bit-identical 80-bit x87 transcendental intermediates.
wp_q :: i128(1)<<96
wp_ln2 :: i128(54916777467707473351141471128)
wp_inv_ln2 :: i128(114302077158074026402637675937)

// Exact signed product reduced to Q96 using 48-bit limbs. In this module the
// operands have magnitude <2*Q96, so all partial products fit u128.
wp_mul :: proc(a,b:i128)->i128 {
 mask:= (u128(1)<<48)-1
 x,y:=u128(abs(a)),u128(abs(b))
 x0,x1:=x&mask,x>>48;y0,y1:=y&mask,y>>48
 low:=x0*y0;cross:=x0*y1+x1*y0
 bottom:=low+((cross&mask)<<48)
 top:=x1*y1+(cross>>48)+(bottom>>96)
 remainder:=bottom&((u128(1)<<96)-1)
 half:=u128(1)<<95
 if remainder>half || (remainder==half && top&1!=0) {top+=1}
 result:=i128(top)
 if (a<0)!=(b<0) {result = -result}
 return result
}
wp_div_int :: proc(a:i128,b:int)->i128 {
 q,r:=abs(a)/i128(b),abs(a)%i128(b)
 if r*2>i128(b) || (r*2==i128(b) && q&1!=0) {q+=1}
 if a<0 {q = -q}
 return q
}
wp_fixed :: proc(a:Refresh_Dyadic)->i128 {
 shift:=a.e+96
 if shift>=0 {return a.n<<uint(shift)}
 return wp_div_int(a.n,int(1)<<uint(-shift))
}
// Positive delta has at most 24 significant bits: a float32 >=16 minus 16.
wp_log_125 :: proc(delta:Refresh_Dyadic)->Refresh_Dyadic {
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
 result=wp_div_int(result*5,4)
 // FYL2X/F2XM1 model: retain a 64-bit significand before ordinary x87 ops.
 return rf_round({result,-96},.Bits_64)
}
wp_nearest :: proc(a:Refresh_Dyadic)->int {
 if a.e>=0 {return int(a.n<<uint(a.e))}
 divisor:=i128(1)<<uint(-a.e)
 q,r:=abs(a.n)/divisor,abs(a.n)%divisor
 if r*2>divisor || (r*2==divisor && q&1!=0) {q+=1}
 if a.n<0 {q = -q}
 return int(q)
}
wp_expm1_2 :: proc(a:Refresh_Dyadic)->Refresh_Dyadic {
 x:=wp_mul(wp_fixed(a),wp_ln2)
 term,sum:=x,x
 for k in 2..<64 {
  term=wp_div_int(wp_mul(term,x),k)
  sum+=term
  if term==0 {break}
 }
 return rf_round({sum,-96},.Bits_64)
}
// 0x006ECCB6..0x006ECCEF. Nearest-even, masked exceptions, CRT mode 0;
// bounded float32 input in [0,65536]. Negative zero is preserved on passthrough.
working_8d_power :: proc(value:f32,high:bool,p:Precision)->(result:f32,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 if !(value>=0 && value<=65536) {return 0,false}
 if !high || value<=16 {return value,true}
 delta:=rf_round(rf_sub(rf_32(value),rf_i(16),p),.Bits_53)
 logarithm:=wp_log_125(delta)
 exponent:=wp_nearest(logarithm)
 fraction:=rf_sub(logarithm,rf_i(exponent),p)
 n:=rf_add(wp_expm1_2(fraction),rf_i(1),p)
 n.e+=exponent
 return rf_store(rf_add(n,rf_i(16),p)),true
}
