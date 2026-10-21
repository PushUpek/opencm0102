package numeric
choice_near_linear :: proc(distance:u32,own_end:bool,p:Precision)->(raw:i128,score:i32,ok:bool) {
 d,valid:=choice_distance_fixed(distance);if !valid {return 0,0,false}
 factor,constant:i128=250,1000;if own_end {factor=375;constant=1500}
 v:=round_dyadic((d<<40)*factor,p)
 raw=round_dyadic((constant<<64)-v,p);return raw,i32(raw/(i128(1)<<64)),true
}
// FILD attribute, FMUL distance, FMUL distance. Preserve this order.
choice_near_weighted_square :: proc(distance:u32,attribute:i32,p:Precision)->(raw:i128,score:i32,ok:bool) {
 d,valid:=choice_distance_fixed(distance);if !valid || attribute< -118 || attribute>137 {return 0,0,false}
 v:=round_dyadic(d*i128(attribute),p);v=round_dyadic(v*d,p)
 return v<<16,i32(v/NEIGHBOR_SCALE),true
}
