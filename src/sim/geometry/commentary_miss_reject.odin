package geometry

// Shared no-query, no-RNG rejection of 219E / 21B1 / 21B2 in 00717470.
// The caller does not observe the helper's date scratch. If false, the real
// staff/date/story inputs are still required; this does not assume an empty registry.
commentary_miss_reject :: proc(player:[446]u8,clock:i16)->bool {
 elapsed:=i32(clock)/11-i32(i8(player[0x1F]))
 threshold:=min(elapsed*33+4000,6500)
 eligible:=player[0xC]==0&&player[0x10]==0&&i8(player[0x17])<9&&player[3]<3
 return !eligible||i32(choice_i16(player,0x35))>threshold
}
