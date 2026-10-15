package penalty
Working_F5_Context :: struct {special_competition:bool,player11,player13,player14,player15:i8}
working_f5_attribute :: proc(skill44,age,field100,staff5b:i8,modifier,local24:f32,p:Precision)->(value:f32,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 if !rc_float_valid(modifier) || !(local24>=-65536 && local24<=65536) {return 0,false}
 // Bound the exponent gap in the exact i128 dyadic arithmetic.
 if local24!=0 && abs(local24)<transmute(f32)u32(0x1f800000) {return 0,false}
 denominator:=10+int(staff5b)/2
 // Original has a separate divide-by-zero/NaN path outside this finite contract.
 if denominator==0 {return 0,false}
 n:=rf_i(int(skill44));if age>=36 {n=rf_mul(n,rf_64(0.75),p)}
 n=rf_add(rf_i(int(field100)),n,p)
 n=rf_sub(n,rf_div(rf_32(modifier),rf_i(denominator),p),p)
 n=rf_add(n,rf_mul(rf_32(local24),rf_64(0.5),p),p)
 return rf_store(n),true
}
// Two original shared correction blocks, 006EE00D..006EE1C9.
// F5 itself is overwritten at 006EE231; its earlier country multiplier has no
// surviving effect on this endpoint's F5 result.
working_before_f5_corrections :: proc(values:[34]f32,x:Working_F5_Context,first:u16,player0f,player12:i8,p:Precision)->[34]f32 {
 r:=values
 if first!=1 && x.special_competition {
  for offset in ([2]int{0x9d,0xf1}) {i:=(offset-0x71)/4;r[i]=re_product_store(r[i],rf_32(transmute(f32)u32(0x3f6ccccd)),p)}
  i:=(0xb9-0x71)/4;r[i]=re_product_store(r[i],rf_32(transmute(f32)u32(0x3f666666)),p)
 }
 if first!=1 && player0f==20 && x.player11<10 && player12<10 && x.player13<15 && x.player14<10 && x.player15<10 {
  i:=(0x9d-0x71)/4;r[i]=re_product_store(r[i],rf_32(transmute(f32)u32(0x3d4ccccd)),p)
  for offset in ([4]int{0xf1,0x95,0x91,0x7d}) {i:=(offset-0x71)/4;r[i]=re_product_store(r[i],rf_32(0.25),p)}
  i=(0xad-0x71)/4;r[i]=re_product_store(r[i],rf_32(transmute(f32)u32(0x3f59999a)),p)
  for offset in ([3]int{0xa9,0xdd,0xb9}) {i:=(offset-0x71)/4;r[i]=re_product_store(r[i],rf_32(0.75),p)}
  for offset in ([2]int{0xcd,0xc5}) {i:=(offset-0x71)/4;r[i]=re_product_store(r[i],rf_32(0.5),p)}
 }
 return r
}
