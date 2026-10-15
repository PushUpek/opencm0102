package penalty
// Selected player's local +0x24/+0x28, alongside the already verified +0x18.
refresh_source_locals :: proc(source:i8,player_05:i16,player_39,player_44,age,staff_59,staff_5b:i8,
 date_difference:i32,first_mask:u16,p:Precision)->(local18,local24,local28:f32,ok:bool) {
 _,local18,_,ok=refresh_earlier(source,age,staff_59,staff_5b,date_difference,100,p)
 if !ok {return 0,0,0,false}
 blend:=rf_mul(rf_i(int(player_05)+2*int(player_39)),rf_64(0.1),p)
 if blend.n<0 {blend=rf_i(0)} else if rf_sub(blend,rf_i(20),p).n>0 {blend=rf_i(20)}
 blend=rf_round(blend,.Bits_53)
 n:=rf_mul(rf_i(int(source)),blend,p)
 n=rf_mul(n,rf_64(transmute(f64)u64(0x3f747ae147ae147b)),p)
 local28=rf_store(n)
 // Preserve the sign of zero in a zero blend multiplied by negative source.
 if local28==0 && source<0 {local28=transmute(f32)u32(0x80000000)}
 if first_mask==1 {
  n=rf_mul(rf_i(int(source)-20),rf_64(0.5),p)
 } else {
  n=rf_mul(rf_i(int(source)*int(player_44)),rf_64(0.05),p)
  n=rf_sub(n,rf_i(15),p);n=rf_mul(n,rf_64(0.5),p)
 }
 local24=rf_store(n)
 factor:u32=0
 if age<18 {factor=0x3f400000}
 else if age<21 {factor=0x3f59999a}
 else if age<24 {factor=0x3f666666}
 if factor!=0 {
  local24=re_product_store(local24,rf_32(transmute(f32)factor),p)
  local28=re_product_store(local28,rf_32(transmute(f32)factor),p)
 }
 return local18,local24,local28,true
}
