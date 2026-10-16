package penalty
Auxiliary_Bytes :: [10]u8 // +10E..+117, ordered by destination offset.
auxiliary_bytes :: proc(values:[34]f32,penalty:i16,field17:i8,p:Precision)->(r:Auxiliary_Bytes,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return {},false}
 for off in ([11]int{0xc1,0xcd,0xb9,0xb5,0x9d,0xf1,0x7d,0xf5,0x79,0x91,0xed}) {value:=values[(off-0x71)/4];b:=(transmute(u32)value)&0x7fffffff;if b!=0 && (b<0x2f800000 || b>0x4f800000) {return {},false}}
 third:=rf_i(int(penalty)/3)
 for index in 0..<10 {
  n:Refresh_Dyadic
  switch index {
  case 0:n=rf_add(rf_32(values[(0xc1-0x71)/4]),rf_i(4),p)
  case 1:n=rf_add(rf_32(values[(0x91-0x71)/4]),rf_i(2),p)
  case 2:n=rf_add(third,rf_32(values[(0xcd-0x71)/4]),p);n=rf_add(n,rf_i(4),p)
  case 3:n=rf_mul(rf_32(values[(0xb9-0x71)/4]),rf_64(0.9),p);n=rf_add(third,n,p);n=rf_add(n,rf_i(5),p)
  case 4:n=rf_add(third,rf_32(values[(0xb5-0x71)/4]),p);n=rf_add(n,rf_i(4),p)
  case 5:
   n=rf_add(rf_i(int(field17)),rf_32(values[(0x9d-0x71)/4]),p);n=rf_sub(n,rf_i(10),p)
   n=rf_round(n,.Bits_53) // CRT pow arguments are stored as binary64.
   n=rf_mul(n,n,.Bits_53);n=rf_mul(n,rf_64(0.05),p)
  case 6:n=rf_mul(rf_32(values[(0xf1-0x71)/4]),rf_64(0.8),p);n=rf_add(third,n,p);n=rf_add(n,rf_i(5),p)
  case 7:n=rf_add(third,rf_32(values[(0x7d-0x71)/4]),p);n=rf_add(n,rf_i(5),p)
  case 8:n=rf_add(rf_32(values[(0xf5-0x71)/4]),rf_i(2),p)
  case 9:n=rf_add(rf_32(values[(0x79-0x71)/4]),rf_i(5),p)
  }
  if rf_sub(n,rf_i(2),.Bits_64).n<=0 {n=rf_i(2)}
  r[index]=u8((transmute(u16)rc_low_word(n))&255)
 }
 return r,true
}
