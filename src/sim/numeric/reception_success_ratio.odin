package numeric

// 006F9328..006F9357 / 006F93F8..006F9427: unsigned byte counters,
// x87 division at PC and one final binary32 store, zero for no attempts.
reception_success_ratio :: proc(successes,attempts:u8,precision:Precision)->(u32,bool) {
 if precision!=.Bits_24&&precision!=.Bits_53&&precision!=.Bits_64{return 0,false}
 if attempts==0{return 0,true}
 value,valid:=sb_div(sb_int(i32(successes)),sb_int(i32(attempts)),precision)
 if !valid{return 0,false}
 return action_risk_store(value)
}
