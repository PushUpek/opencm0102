package numeric

// 007008CF..00700919: +28 is overwritten while the RNG argument is on stack.
// The unrelated variance at +2C remains the initial player attribute.
shot_keeper_rating_boost :: proc(ability:i16,draw:i32,precision:Precision)->(i32,i32) {
 bound:=sb_ftol(sb_mul(sb_int(i32(ability)),sb_f64(0x3FE6666666666666),precision))
 rating:=sb_ftol(sb_add(sb_int(draw),sb_mul(sb_int(i32(ability)),sb_f64(0x3FD3333333333333),precision),precision))
 return rating,bound
}

// 00700AB4..00700B88, shared by the two keeper-response branches.
shot_keeper_rating_finish :: proc(rating,variance:i16,precision:Precision)->i16 {
 scaled:=sb_mul(sb_int(i32(rating)),sb_f64(0x3FE2492492492492),precision)
 return i16(sb_ftol(sb_add(sb_add(scaled,sb_int(i32(variance)/6),precision),sb_int(20),precision)))
}
