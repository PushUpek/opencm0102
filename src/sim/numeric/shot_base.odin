package numeric

// Exact load + separate PC rounds for the two shot-base floating expressions.
shot_attribute_bound :: proc(raw:u32,p:Precision)->(value:i32,ok:bool) {
 a,valid:=angle_fixed(raw);if !valid {return 0,false}
 scale:=i128(1)<<64
 v:=round_dyadic(a*667,p);v=round_dyadic(v-10000*scale,p)
 return i32(v/scale),true
}
shot_special_bound :: proc(raw:u32,state:i8,p:Precision)->(value:i32,ok:bool) {
 a,valid:=angle_fixed(raw);if !valid {return 0,false}
 scale:=i128(1)<<64
 v:=round_dyadic(a*15/2,p);v=round_dyadic(200*scale-v,p);v=round_dyadic(v*i128(3-i32(state)),p)
 return i32(v/scale),true
}
shot_quality_short :: proc(raw:u32)->(value:i16,ok:bool) {
 a,valid:=angle_fixed(raw);if !valid {return 0,false}
 return i16(i32(a/(i128(1)<<64))),true
}
