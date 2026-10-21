package numeric
// Exact signed f32 on a 2^-24 grid. All intermediate route distances stay
// on this grid; reject other fractions rather than silently truncating them.
choice_distance_fixed :: proc(raw:u32)->(value:i128,ok:bool) {
 bits:=raw&0x7fffffff;if bits==0 {return 0,true}
 if bits>0x4c800000 {return 0,false}
 mantissa:=i128((bits&0x7fffff)|0x800000);shift:=int(bits>>23)-126
 if shift>=0 {if shift>70 {return 0,false};value=mantissa<<uint(shift)}else{
  if shift< -24 || mantissa&((i128(1)<<uint(-shift))-1)!=0 {return 0,false};value=mantissa>>uint(-shift)
 }
 if raw>>31!=0 {value= -value};return value,true
}
choice_distance_square :: proc(raw:u32,factor:i32,p:Precision)->(extended:i128,value:i32,ok:bool) {
 d,valid:=choice_distance_fixed(raw);if !valid {return 0,0,false}
 v:=round_dyadic(round_dyadic(d*d,p)*i128(factor),p)
 return v<<16,i32(v/NEIGHBOR_SCALE),true
}
choice_distance_square_plus_one :: proc(raw:u32,p:Precision)->(result:u32,ok:bool) {
 d,valid:=choice_distance_fixed(raw);if !valid {return 0,false}
 v:=round_dyadic(round_dyadic(d*d,p)+NEIGHBOR_SCALE,p)
 return neighbor_f32_bits(v),true
}
choice_distance_subtract :: proc(raw:u32,offset:i32,half:bool,p:Precision)->(result:u32,negative,ok:bool) {
 d,valid:=choice_distance_fixed(raw);if !valid {return 0,false,false}
 v:=i128(offset)*NEIGHBOR_SCALE;if half {v=round_dyadic(v-NEIGHBOR_SCALE/2,p)}
 v=round_dyadic((d<<24)-v,p)
 return neighbor_f32_bits(v),v<0,true
}
choice_distance_boost :: proc(raw:u32,three_halves:bool,p:Precision)->(result:u32,ok:bool) {
 d,valid:=choice_distance_fixed(raw);if !valid {return 0,false}
 v:=d<<24
 if three_halves {v=round_dyadic(v*3/2,p)}else{v=round_dyadic(v*2,p)}
 return neighbor_f32_bits(round_dyadic(v+NEIGHBOR_SCALE,p)),true
}
