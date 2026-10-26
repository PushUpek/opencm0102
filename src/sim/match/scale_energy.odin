package match

// 00716450 — energy scale with the club floor and the 100 cap.
//
//   energy = energy * factor
//   floor = (25 - i8[club+0x5D]) * 2.0
//   if energy <= floor: energy = floor
//   if energy > 100.0: energy = 100.0

scale_energy :: proc(arena: []u8, player_at: int, factor: f32) -> bool {
	if player_at < 0 || player_at+0x1A3 > len(arena) {return false}
	club_pointer := read_u32(arena, player_at+0x6D)
	if club_pointer < FIXTURE_BASE {return false}
	club := int(club_pointer-FIXTURE_BASE)
	if club+0x5E > len(arena) {return false}
	energy := transmute(f32)read_u32(arena, player_at+0x1A2)
	energy = f32(f64(energy)*f64(factor))
	floor := f32(f64(i32(0x19)-i32(i8(arena[club+0x5D])))*2.0)
	if energy <= floor {energy = floor}
	if energy > 100.0 {energy = 100.0}
	put_u32(arena, player_at+0x1A2, transmute(u32)energy)
	return true
}
