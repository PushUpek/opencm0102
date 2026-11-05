package numeric
// Original006C8D8F..006C8DE5 for kinds15/16/103. The caller supplies
// base3/5/10 selected by source role/candidate flags; this is no winner model.
action_target_gate_parameters :: proc(factor,distance:u32,base:i32,a,b:i8,p:Precision)->(threshold:u32,bound:i32,ok:bool){
 if p!=.Bits_24&&p!=.Bits_53&&p!=.Bits_64 {return 0,0,false}
 if base!=3&&base!=5&&base!=10&&base!=20 {return 0,0,false}
 // This validated domain uses positive normal factors >=f32(.05), and
 // nonnegative finite normal distances or zero.
 if factor<0x3d4ccccd||factor>=0x7f800000||distance>=0x7f800000||(distance!=0&&distance<0x00800000) {return 0,0,false}
 threshold,ok=action_risk_store(sb_sub(sb_int(i32(a)+i32(b)),action_target_reload(distance),p));if !ok {return 0,0,false}
 quotient,valid:=sb_div(sb_int(base),action_target_reload(factor),p);if !valid {return 0,0,false}
 return threshold,sb_ftol(quotient),true
}
action_target_gate_accepts :: proc(threshold:u32,result:i32)->bool{return sb_compare(sb_int(result),action_target_reload(threshold))<0}
