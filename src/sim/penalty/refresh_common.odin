package penalty

rc_float_valid :: proc(v:f32)->bool {
 return v>=-65536 && v<=65536 && (v==0 || abs(v)>=0.00000000023283064365386962890625)
}
rc_low_word :: proc(v:Refresh_Dyadic)->i16 {
 n:=v.n
 if v.e>=0 {n<<=uint(v.e)} else {n/=i128(1)<<uint(-v.e)}
 return transmute(i16)u16(n&65535)
}
// Initial writes at 0x006EC647..0x006EC699 / 0x006EC78C.
// Classification by staff ID is represented explicitly by modern_record.
refresh_common_initial :: proc(player_05:i16,earlier,context_value:f32,modern_record:bool,
 database_byte:u8,field_100:i8,p:Precision)->(result:i16,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 if !rc_float_valid(earlier)||!rc_float_valid(context_value) {return 0,false}
 n:=rf_mul(rf_32(earlier),rf_64(1.75),p)
 n=rf_add(rf_i(int(player_05)),n,p)
 n=rf_sub(n,rf_32(context_value),p)
 if !modern_record {
  n=rf_sub(n,rf_i(int(database_byte)),p)
  n=rf_add(n,rf_i(int(field_100)/2),p)
 }
 return rc_low_word(n),true
}
// 0x006EC890..0x006EC8C3.
refresh_common_adjust :: proc(common:i16,field_17,field_118:i8,p:Precision)->(result:i16,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 n:=rf_mul(rf_i((int(field_17)-10)*int(field_118)),rf_64(transmute(f64)u64(0x3fa1111111111111)),p)
 n=rf_add(n,rf_i(int(common)),p)
 return rc_low_word(n),true
}
// 0x006EC9C6..0x006ECA83. These are ordered stores, not one clamp.
refresh_common_finish :: proc(common,player_05,player_07:i16,has_match:bool,first_mask:u16,
 modern_record:bool,p:Precision)->(result:i16,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 v:=common
 special:=has_match && first_mask==1
 if special {
  floor:=rc_low_word(rf_mul(rf_i(int(player_05)),rf_64(0.75),p))
  if v<floor {v=floor}
  if !modern_record && v<8 {v=8}
 }
 cap:=player_07
 if special {cap=transmute(i16)u16((int(cap)+10)&65535)}
 if v>cap {v=cap}
 n:=rf_mul(rf_i(int(v)),rf_64(0.5),p)
 n=rf_add(n,rf_i(80),p)
 return rc_low_word(n),true
}
