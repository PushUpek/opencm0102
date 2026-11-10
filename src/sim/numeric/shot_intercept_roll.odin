package numeric

// 0070E062..0070E0A3: callback distance is a binary32 table value.
// Keep the distance+1 sum at x87 precision until the division and ftol.
shot_intercept_roll :: proc(roll:i32,distance:u32,precision:Precision)->(i32,bool) {
 if precision!=.Bits_24&&precision!=.Bits_53&&precision!=.Bits_64{return 0,false}
 value,known:=sb_f32(distance);if !known{return 0,false}
 divisor:=sb_add(value,sb_int(1),precision)
 if sb_compare(divisor,sb_int(0))<=0{return roll,true}
 quotient,valid:=sb_div(sb_int(i32(i16(roll))),divisor,precision)
 if !valid{return 0,false}
 return sb_ftol(quotient),true
}
