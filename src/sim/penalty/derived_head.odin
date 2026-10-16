package penalty
Derived_Head :: [6]i16
// 006EF840..006EFA24. Every component is truncated/stored to signed 16 bits
// before sign extension, accumulation and signed integer averaging.
derived_head :: proc(values:[34]f32,goalkeeper_seed:i8,p:Precision)->(r:Derived_Head,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return {},false}
 for off in ([10]int{0xa5,0xcd,0xad,0x91,0x7d,0xa9,0x81,0xe5,0x9d,0x79}) {value:=values[(off-0x71)/4];b:=(transmute(u32)value)&0x7fffffff;if b!=0 && (b<0x2f800000 || b>0x4b800000) {return {},false}}
 sum:=int(dh_square(rf_i(int(goalkeeper_seed)),p))
 for off in ([5]int{0xa5,0xcd,0xad,0x91,0x7d}) {sum+=int(dh_linear(values[(off-0x71)/4],p))}
 r[0]=transmute(i16)u16((sum/6)&65535);r[1]=r[0]
 r[2]=dh_linear(values[(0xa9-0x71)/4],p);r[3]=r[2]
 r[4]=i16((int(dh_linear(values[(0x81-0x71)/4],p))+int(r[2]))/2)
 sum=100
 for off in ([4]int{0x79,0x9d,0xe5,0x81}) {sum+=int(dh_square(rf_32(values[(off-0x71)/4]),p))}
 r[5]=i16(sum/5)
 return r,true
}
dh_linear :: proc(value:f32,p:Precision)->i16 {
 return rc_low_word(rf_add(rf_mul(rf_32(value),rf_i(10),p),rf_64(0.5),p))
}
dh_square :: proc(value:Refresh_Dyadic,p:Precision)->i16 {
 n:=rf_mul(value,value,p);n=rf_add(n,rf_i(1),p);n=rf_mul(n,rf_64(0.5),p)
 return rc_low_word(n)
}
// First six entries of the original table; the remaining 57 are not supplied.
derive_head :: proc(old:Derived_Head,penalty:i16,p:Precision)->(r:Derived_Head,ok:bool) {
 categories:=DERIVED_CATEGORIES
 for &value,i in r {valid:bool;value,valid=transform_derived(categories[i],old[i],penalty,p);if !valid {return {},false}}
 return r,true
}
