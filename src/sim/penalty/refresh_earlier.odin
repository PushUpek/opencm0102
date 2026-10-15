package penalty
// Numerical generator of local +0x18: 0x006EC0C7..0x006EC0F6,
// 0x006EC244..0x006EC349 and 0x006EC3B7..0x006EC3EF.
// Source player selection remains an explicit external dependency.
re_product_store :: proc(left:f32,right:Refresh_Dyadic,p:Precision)->f32 {
 value:=rf_store(rf_mul(rf_32(left),right,p))
 negative:=(transmute(u32)left>>31!=0)!=(right.n<0)
 if value==0 && negative {value=transmute(f32)u32(0x80000000)}
 return value
}
refresh_earlier :: proc(source,staff_age,staff_59,staff_5b:i8,date_difference:i32,
 team_field_1ce:i16,p:Precision)->(initial,adjusted,value:f32,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,0,0,false}
 n:=rf_mul(rf_i(int(source)-15),rf_64(transmute(f64)u64(0x3fe364d9364d9365)),p)
 initial=rf_store(n);adjusted=initial
 factor_bits:u32=0
 if staff_age<18 {factor_bits=0x3f000000}
 else if staff_age<21 {factor_bits=0x3f400000}
 else if staff_age<24 {factor_bits=0x3f666666}
 else if staff_age>30 && staff_age<36 {factor_bits=0x3f866666}
 if factor_bits!=0 {adjusted=re_product_store(adjusted,rf_32(transmute(f32)factor_bits),p)}
 if int(date_difference)<(50-int(staff_59))*10 {
  adjusted=re_product_store(adjusted,rf_32(transmute(f32)u32(0x3f666666)),p)
 }
 if staff_5b<10 {
  f:=rf_mul(rf_i(int(staff_5b)),rf_32(transmute(f32)u32(0x3c23d70a)),p)
  f=rf_add(f,rf_32(transmute(f32)u32(0x3f666666)),p)
  adjusted=re_product_store(adjusted,f,p)
 }
 scale:=rf_mul(rf_i(int(team_field_1ce)-100),rf_64(transmute(f64)u64(0x3f80624dd2f1a9fc)),p)
 scale=rf_add(scale,rf_i(1),p)
 value=re_product_store(adjusted,scale,p)
 return initial,adjusted,value,true
}
