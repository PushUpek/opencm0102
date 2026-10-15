package penalty
// Numerical body of 0x006EBD70 after verified record lookup and date helper.
Refresh_Source_Input :: struct {
 link_adjustment:i8,
 player_0d,club_80:i16,
 has_link:bool,
 link_44:i8,
 packed_4f:u8,
 modern_club:bool,
 staff_22:u8,
 date_difference:i32,
 player_2f:i8,
}
refresh_source :: proc(x:Refresh_Source_Input,p:Precision)->(value:i8,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 rep:=rf_mul(rf_i(int(x.player_0d)-int(x.club_80)),rf_64(transmute(f64)u64(0x3f60624dd2f1a9fc)),p)
 rep=rf_add(rep,rf_64(1.5),p)
 rep=rf_round(rep,.Bits_53) // FSTP double, even when x87 precision is 64.
 if rf_sub(rep,rf_i(-4),p).n<0 {rep=rf_i(-4)}
 if rf_sub(rep,rf_i(4),p).n>0 {rep=rf_i(4)}
 term:Refresh_Dyadic
 if x.has_link {
  term=rf_mul(rf_i(int(x.link_44)),rf_64(transmute(f64)u64(0x3f8b4e81b4e81b4f)),p)
  term=rf_add(term,rf_64(0.5),p);term=rf_round(term,.Bits_53)
  delta:=0.0
  switch x.packed_4f>>4 {
  case 0,5:delta = -10
  case 1:delta=2.5
  case 2:delta=2
  case 4:delta = -3
  case 6:delta = -15
  case 7:delta = -20
  case 8:delta = -50
  }
  term=rf_round(rf_add(term,rf_64(delta),p),.Bits_53)
 }
 age:=rf_i(int(x.date_difference))
 if x.modern_club {age=rf_mul(rf_i(int(x.staff_22)),rf_i(75),p)}
 factor:=rf_i(1)
 if rf_sub(age,rf_i(1000),p).n>0 {
  factor=rf_sub(age,rf_i(1000),p)
  factor=rf_mul(factor,rf_64(transmute(f64)u64(0x3f20624dd2f1a9fc)),p)
  factor=rf_add(factor,rf_i(1),p)
 }
 n:=rf_mul(rf_i(int(x.player_2f)),factor,p)
 square:=rf_mul(rf_i(int(x.link_adjustment)),rf_i(int(x.link_adjustment)),p)
 square=rf_add(square,rf_i(5),p)
 square=rf_mul(square,rf_64(0.1),p)
 n=rf_sub(n,square,p);n=rf_add(n,rep,p);n=rf_add(n,term,p);n=rf_add(n,rf_64(0.5),p)
 return transmute(i8)u8((int(rc_low_word(n)))&255),true
}
