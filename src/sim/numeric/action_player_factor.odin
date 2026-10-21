package numeric

// 007165B0. The pointer argument is tested for non-null identity only.
// field1a2 accepts zero or finite magnitude 2^-32..32768; record_ff is signed.
action_player_factor :: proc(field1a2:u32,record_ff:i8,argument_nonnull,argument_matches:bool,p:Precision)->(i32,bool){
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 x,ok:=sb_f32(field1a2);if !ok {return 0,false}
 x=sb_mul(x,sb_f64(0x3f847ae147ae147b),p) // original binary64 0.01
 x=sb_add(x,sb_f64(0x3fe8000000000000),p) // 0.75
 if argument_nonnull && argument_matches {
  x=sb_mul(x,sb_int(i32(record_ff)+5),p)
  x=sb_mul(x,sb_f64(0x4004000000000000),p) // 2.5
 }else{
  x=sb_mul(x,sb_int(i32(record_ff)),p)
  x=sb_add(x,sb_f64(0x4014000000000000),p) // 5
  x=sb_mul(x,sb_f64(0x3fe0000000000000),p) // 0.5
 }
 return sb_ftol(x),true
}
