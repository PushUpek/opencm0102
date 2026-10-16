package penalty
// Remaining opening stores, in original execution order, after the first six.
DERIVED_OPENING_OFFSETS :: [12]int{0x18c,0x190,0x18e,0x126,0x128,0x12a,0x12c,0x196,0x12e,0x130,0x132,0x134}
Derived_Opening_Extra :: [12]i16
// 006EFA25..006EFC1B. Signed component conversions precede integer averages.
derived_opening_extra :: proc(values:[34]f32,p:Precision)->(r:Derived_Opening_Extra,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return {},false}
 for off in ([7]int{0xa9,0x85,0x79,0x99,0x8d,0xc5,0xe5}) {
  b:=(transmute(u32)values[(off-0x71)/4])&0x7fffffff
  if b!=0 && (b<0x2f800000 || b>0x4b800000) {return {},false}
 }
 r[0]=dh_linear(values[(0xa9-0x71)/4],p)
 r[1]=i16((int(dh_square(rf_32(values[(0x85-0x71)/4]),p))+int(dh_square(rf_32(values[(0x79-0x71)/4]),p)))/2)
 r[2]=i16((int(do_double_linear(values[(0x99-0x71)/4],p))+300)/5)
 crossing:=dh_linear(values[(0x8d-0x71)/4],p)
 r[3]=crossing;r[4]=crossing;r[5]=crossing
 c5:=values[(0xc5-0x71)/4];e5:=values[(0xe5-0x71)/4]
 r[6]=i16((int(dh_linear(c5,p))+200)/2);r[7]=r[6]
 r[8]=dh_square(rf_32(c5),p)
 r[9]=i16((int(do_double_linear(c5,p))+200)/3)
 r[10]=dh_square(rf_32(e5),p);r[11]=dh_linear(e5,p)
 return r,true
}
do_double_linear :: proc(value:f32,p:Precision)->i16 {
 n:=rf_add(rf_32(value),rf_32(value),p)
 n=rf_mul(n,rf_i(10),p);n=rf_add(n,rf_64(0.5),p)
 return rc_low_word(n)
}
derive_opening_extra :: proc(old:Derived_Opening_Extra,penalty:i16,p:Precision)->(r:Derived_Opening_Extra,ok:bool) {
 offsets:=DERIVED_OPENING_OFFSETS;categories:=DERIVED_CATEGORIES
 for &value,i in r {valid:bool;value,valid=transform_derived(categories[(offsets[i]-0x11a)/2],old[i],penalty,p);if !valid {return {},false}}
 return r,true
}
