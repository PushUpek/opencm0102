package numeric

// 0070E2DB..0070E2F4: signed /3, then low-word classification. The
// outstanding RNG argument makes [esp+18] the scaled initial roll.
shot_intercept_margin :: proc(score:i16,attempt,scaled:i32)->i16 {
 return i16(u16(u32(attempt)-u32(i32(score)/3)-u32(scaled)))
}
