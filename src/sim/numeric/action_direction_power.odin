package numeric
import "core:math/bits"

// Q96 log/exp approximation, rounded to64 bits at x87 transcendental stages.
// Ordinary arithmetic retains the caller PC, matching the CRT sequence.
ap_q :: i128(1)<<96
ap_ln2 :: i128(54916777467707473351141471128)
ap_inv_ln2 :: i128(114302077158074026402637675937)

// Exact signed product reduced to Q96 using 48-bit limbs. In this module the
// operands have magnitude <2*Q96, so all partial products fit u128.
ap_mul :: proc(a,b:i128)->i128 {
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
ap_div_int :: proc(a:i128,b:int)->i128 {
 q,r:=abs(a)/i128(b),abs(a)%i128(b)
 if r*2>i128(b) || (r*2==i128(b) && q&1!=0) {q+=1}
 if a<0 {q = -q}
 return q
}

ap_fixed :: proc(v:Shot_Binary)->i128 {
 m:=i128(v.mantissa);shift:=v.exponent+96
 if shift>=0{m<<=uint(shift)}else{m=ap_div_int(m,int(1)<<uint(-shift))}
 return v.negative?-m:m
}
ap_round :: proc(v:i128)->Shot_Binary {return sb_normal(u128(abs(v)),-96,v<0,.Bits_64)}
ap_log15 :: proc(n:u8)->Shot_Binary {
 exponent:=7-int(bits.leading_zeros(n));unit:=i128(1)<<uint(exponent)
 numerator:=(i128(n)-unit)<<96;denominator:=i128(n)+unit
 z:=numerator/denominator;rem:=numerator%denominator
 if rem*2>denominator||(rem*2==denominator&&z&1!=0){z+=1}
 z2:=ap_mul(z,z);term,sum:=z,z
 for k in 1..<64{term=ap_mul(term,z2);add:=ap_div_int(term,2*k+1);sum+=add;if add==0{break}}
 logarithm:=i128(exponent)*ap_q+ap_mul(sum*2,ap_inv_ln2)
 return ap_round(ap_div_int(logarithm*3,2))
}
ap_expm1 :: proc(v:Shot_Binary)->Shot_Binary {
 x:=ap_mul(ap_fixed(v),ap_ln2);term,sum:=x,x
 for k in 2..<64{term=ap_div_int(ap_mul(term,x),k);sum+=term;if term==0{break}}
 return ap_round(sum)
}
ap_nearest :: proc(v:Shot_Binary)->i32 {
 if v.exponent>=0{return sb_ftol(v)}
 divisor:=u128(1)<<uint(-v.exponent);q:=u128(v.mantissa)/divisor;rem:=u128(v.mantissa)%divisor
 if rem*2>divisor||(rem*2==divisor&&q&1!=0){q+=1}
 return v.negative?-i32(q):i32(q)
}
action_direction_power :: proc(staff:i8,in_box,same_target:bool,p:Precision)->(i32,bool){
 if staff<0||p!=.Bits_24&&p!=.Bits_53&&p!=.Bits_64{return 0,false}
 if staff==0{return 0,true}
 logarithm:=ap_log15(u8(staff));exponent:=ap_nearest(logarithm)
 fraction:=sb_sub(logarithm,sb_int(exponent),p)
 value:=sb_add(ap_expm1(fraction),sb_int(1),p);value.exponent+=int(exponent)
 factor:=in_box?5:20;divisor:=same_target?3:1
 value=sb_mul(value,sb_int(i32(factor)),p);result,ok:=sb_div(value,sb_int(i32(divisor)),p);if !ok{return 0,false}
 return sb_ftol(result),true
}
