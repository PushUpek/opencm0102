package numeric
// 006C794E..006C7961: FADD original binary64 0.1, then multiply
// by the signed integer -1000*source.106. No intermediate f64 store.
choice_tactic_one_score :: proc(distance:u32,attribute:i8,p:Precision)->(raw:i128,value:i32,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,0,false}
 d,valid:=angle_fixed(distance);if !valid {return 0,0,false}
 v:=round_dyadic(d+1844674407370955264,p)
 raw=round_dyadic(v*i128(-1000*i32(attribute)),p)
 return raw,i32(raw/(i128(1)<<64)),true
}
