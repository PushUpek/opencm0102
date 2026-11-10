package numeric

// 00706CBA..00706D2C: the registers are signed, widened word values.
// Both division and the conditional +2 have separate binary32 stores.
shot_keeper_ratio :: proc(score,keeper:i16,match_present:bool,mode:u8,precision:Precision)->(u32,bool) {
 if precision!=.Bits_24&&precision!=.Bits_53&&precision!=.Bits_64{return 0,false}
 total:=i32(score)+i32(keeper)
 if total==0{return 0,true}
 value,ok:=sb_div(sb_int(100*i32(score)),sb_int(total),precision);if !ok{return 0,false}
 raw,valid:=action_risk_store(value);if !valid{return 0,false}
 if score==0&&total<0{raw=0x80000000}
 value,ok=action_direction_load(raw);if !ok{return 0,false}
 if match_present&&(mode==2||mode==8)&&sb_compare(value,sb_int(68))<=0 {
  return action_risk_store(sb_add(value,sb_int(2),precision))
 }
 return raw,true
}

// 0070241B..0070243F: mutually exclusive flags, suppressed by output14.
shot_keeper_flags :: proc(rating:i16,blocked:bool)->[2]bool {
 if blocked{return {}}
 if rating>375{return {false,true}}
 return {rating>260,false}
}
