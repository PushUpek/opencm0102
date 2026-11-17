package penalty

//006E1CF0 numerical body. The source-style base is followed by signed16
// truncations between the age, staff59 and staff5B multipliers.
captain_score :: proc(x:Refresh_Source_Input,staff18,staff59,staff5b:i8,p:Precision)->(i16,bool){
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
 value:=rc_low_word(n)
 multiplier:=1.0
 if staff18<18{multiplier=0.5}else if staff18<21{multiplier=0.75}else if staff18<24{multiplier=0.9}else if staff18>25{multiplier=1.05}
 if multiplier!=1{value=rc_low_word(rf_mul(rf_i(int(value)),rf_64(multiplier),p))}
 if rf_sub(age,rf_i((50-int(staff59))*10),p).n<0{value=rc_low_word(rf_mul(rf_i(int(value)),rf_64(0.9),p))}
 if staff5b<10{
  factor:=rf_add(rf_mul(rf_i(int(staff5b)),rf_64(0.01),p),rf_64(0.9),p)
  value=rc_low_word(rf_mul(rf_i(int(value)),factor,p))
 }
 return value,true
}
