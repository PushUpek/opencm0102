package numeric
import "core:math/bits"

// Bounded binary arithmetic for shot corrections. Each operation rounds at PC;
// literals retain their original binary32/binary64 significands until consumed.
Shot_Binary :: struct {mantissa:u64,exponent:int,negative:bool}
sb_normal :: proc(m_input:u128,e_input:int,negative:bool,p:Precision)->Shot_Binary {
 m:=m_input;e:=e_input
 if m==0 {return {}}
 shift:=max(0,128-int(bits.leading_zeros(m))-int(p))
 if shift>0 {q:=m>>uint(shift);rem:=m&((u128(1)<<uint(shift))-1);half:=u128(1)<<uint(shift-1);if rem>half || (rem==half && q&1!=0) {q+=1};m=q;e+=shift}
 if m>u128(0xffffffffffffffff) {m>>=1;e+=1}
 return {u64(m),e,negative}
}
sb_int :: proc(v:i32)->Shot_Binary {if v<0 {return {u64(-i64(v)),0,true}};return {u64(v),0,false}}
sb_f32 :: proc(v:u32)->(Shot_Binary,bool) {
 a:=v&0x7fffffff;if a==0 {return {},true};if a<0x2f800000 || a>0x47000000 {return {},false}
 return {u64(a&0x7fffff|0x800000),int(a>>23)-150,v>>31!=0},true
}
sb_f64 :: proc(v:u64)->Shot_Binary {if v&0x7fffffffffffffff==0 {return {}};return {v&0xfffffffffffff|0x10000000000000,int(v>>52&2047)-1075,v>>63!=0}}
sb_scaled :: proc(v:Shot_Binary,exponent:int)->i128 {
 shift:=v.exponent-exponent;m:=u128(v.mantissa)
 if shift>=0 {m<<=uint(shift)}else{r:= -shift;if r>=128 {m=u128(m!=0)}else{lost:=m&((u128(1)<<uint(r))-1);m>>=uint(r);if lost!=0 {m|=1}}}
 value:=i128(m);if v.negative {value= -value};return value
}
sb_add :: proc(a,b:Shot_Binary,p:Precision)->Shot_Binary {
 if a.mantissa==0 {return sb_normal(u128(b.mantissa),b.exponent,b.negative,p)};if b.mantissa==0 {return sb_normal(u128(a.mantissa),a.exponent,a.negative,p)}
 top:=max(a.exponent+64-int(bits.leading_zeros(a.mantissa)),b.exponent+64-int(bits.leading_zeros(b.mantissa)))
 e:=top-int(p)-4;v:=sb_scaled(a,e)+sb_scaled(b,e);negative:=v<0;if negative {v= -v};return sb_normal(u128(v),e,negative,p)
}
sb_sub :: proc(a,b:Shot_Binary,p:Precision)->Shot_Binary {v:=b;v.negative= !v.negative;return sb_add(a,v,p)}
sb_mul :: proc(a,b:Shot_Binary,p:Precision)->Shot_Binary {return sb_normal(u128(a.mantissa)*u128(b.mantissa),a.exponent+b.exponent,a.negative!=b.negative,p)}
sb_div :: proc(a,b:Shot_Binary,p:Precision)->(Shot_Binary,bool) {
 if b.mantissa==0 {return {},false};if a.mantissa==0 {return {},true}
 top:=int(bits.leading_zeros(b.mantissa))-int(bits.leading_zeros(a.mantissa))
 if top>=0 {if u128(a.mantissa)<u128(b.mantissa)<<uint(top) {top-=1}}else{if u128(a.mantissa)<<uint(-top)<u128(b.mantissa) {top-=1}}
 shift:=int(p)-1-top;numerator:=u128(a.mantissa);denominator:=u128(b.mantissa)
 if shift>=0 {numerator<<=uint(shift)}else{denominator<<=uint(-shift)}
 q:=numerator/denominator;rem:=numerator%denominator;if rem*2>denominator || (rem*2==denominator && q&1!=0) {q+=1}
 return sb_normal(q,a.exponent-b.exponent-shift,a.negative!=b.negative,p),true
}
sb_compare :: proc(a,b:Shot_Binary)->int {
 if a.mantissa==0 && b.mantissa==0 {return 0}
 if a.negative!=b.negative {return a.negative?-1:1}
 top_a:=a.exponent+64-int(bits.leading_zeros(a.mantissa));top_b:=b.exponent+64-int(bits.leading_zeros(b.mantissa));sign:=a.negative?-1:1
 if a.mantissa==0 {return -sign};if b.mantissa==0 {return sign}
 if top_a!=top_b {return top_a<top_b?-sign:sign}
 e:=min(a.exponent,b.exponent);av:=u128(a.mantissa)<<uint(a.exponent-e);bv:=u128(b.mantissa)<<uint(b.exponent-e)
 if av==bv {return 0};return av<bv?-sign:sign
}
sb_ftol :: proc(v:Shot_Binary)->i32 {
 m:=u128(v.mantissa);if v.exponent>=0 {if v.exponent>=64 {return -2147483648};m<<=uint(v.exponent)}else{if v.exponent<= -128 {m=0}else{m>>=uint(-v.exponent)}}
 limit:=u128(2147483647);if v.negative {limit+=1};if m>limit {return -2147483648};if v.negative {return i32(-i64(m))};return i32(m)
}
sb_power :: proc(base:Shot_Binary,exponent:int,p:Precision)->Shot_Binary {
 // Integer exponents used by this caller: independently multiply the base.
 result:=sb_int(1);for _ in 0..<exponent {result=sb_mul(result,base,p)};return result
}
