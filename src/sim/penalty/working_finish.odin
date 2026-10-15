package penalty
import "core:math/bits"

// A 64-bit x87 significand squared can require all 128 unsigned bits.
// Reduce before converting back to signed i128; avoid signed-product overflow.
ws_square :: proc(a:Refresh_Dyadic,p:Precision)->Refresh_Dyadic {
 n:=u128(abs(a.n));product:=n*n
 shift:=max(0,128-int(bits.leading_zeros(product))-int(p))
 q:=product>>uint(shift)
 if shift>0 {
  remainder:=product&((u128(1)<<uint(shift))-1)
  half:=u128(1)<<uint(shift-1)
  if remainder>half || (remainder==half && q&1!=0) {q+=1}
 }
 return rf_normalize({i128(q),a.e*2+shift})
}

// 0x00544410, including the original truncation helper 0x00945640.
working_staff_score :: proc(field_04:i16,field_21:i8,p:Precision)->(score:i8,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 n:=rf_mul(rf_i(int(field_04)+2*int(field_21)),rf_64(0.05),p)
 n=rf_add(n,rf_i(10),p)
 square:=ws_square(n,p)
 square=rf_mul(square,rf_64(0.1),p)
 n=rf_add(square,n,p)
 n=rf_mul(n,rf_64(transmute(f64)u64(0x3fd5555555555555)),p)
 n=rf_add(n,rf_64(0.5),p)
 if rf_sub(n,rf_i(1),p).n<=0 {n=rf_i(1)}
 else if rf_sub(n,rf_i(20),p).n>=0 {n=rf_i(20)}
 return i8(rc_low_word(n)),true
}

// 0x006ECB0C..0x006ECBC9. Human-control resolver result is supplied;
// the resolver call and club traversal at 0x006ECADD..0x006ECB0B remain external.
// first_mask is the resolved first position mask, zero when no match/invalid slot.
working_finish :: proc(base:f32,human_controlled,has_manager:bool,
 manager_04:i16,manager_21:i8,first_mask:u16,p:Precision)->(value:f32,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 if !rc_float_valid(base) {return 0,false}
 n:Refresh_Dyadic
 if !human_controlled && has_manager {
  score,valid:=working_staff_score(manager_04,manager_21,p)
  if !valid {return 0,false}
  n=rf_mul(rf_i(int(score)-13),rf_64(0.1),p)
  n=rf_add(n,rf_32(base),p)
 } else {
  n=rf_add(rf_32(base),rf_64(0.225),p)
 }
 value=rf_store(n)
 if value<0 {value=0}
 if first_mask&0x20!=0 && first_mask&0x0c!=0 {
  value=rf_store(rf_mul(rf_32(value),rf_64(0.95),p))
 }
 n=rf_mul(rf_32(value),rf_64(0.5),p)
 n=rf_add(n,rf_i(5),p)
 return rf_store(n),true
}
