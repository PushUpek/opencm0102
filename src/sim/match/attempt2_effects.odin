package match

// 00716630 — effects of a successful attempt 2 on one candidate.
//
//   draw = rng(2)
//   if draw == 0:
//       if u16[match+0x198] == 0x5F: commentary 0x20E2, state 0x60
//       else:                        commentary 0x210B, state 0x5F
//   else:                            commentary 0x20E2, state 0x60
//   energy = (3.1 - i8[club+0x5D]*0.1) * f32[player+0x1A2]
//   floor (25 - i8[club+0x5D])*2.0, cap 100.0
//
// The original also calls 006BB950(match, side, 1.15), which adjusts the whole
// side and is not executed here (reported as side_adjust=true).

Attempt2_Effects :: struct {
	ok: bool,
	commentary: u16,
	state: u16,
	energy: f32,
	side_adjust: bool,
	boundary: u32,
}

ATTEMPT2_SIDE_ADJUST :: 0x006BB950

attempt2_effects :: proc(arena: []u8, match_at: int, player_at: int, rng: proc "contextless" (int) -> int) -> (out: Attempt2_Effects) {
	if match_at < 0 || match_at+0x199 > len(arena) || player_at+0x1A3 > len(arena) {return {}}
	club_pointer := read_u32(arena, player_at+0x6D)
	if club_pointer < FIXTURE_BASE {return {}}
	club := int(club_pointer-FIXTURE_BASE)
	if club+0x5E > len(arena) {return {}}
	out.ok = true
	draw := rng(2)
	if draw == 0 && read_u16(arena, match_at+0x198) != 0x005F {
		out.commentary = 0x210B
		out.state = 0x005F
	} else {
		out.commentary = 0x20E2
		out.state = 0x0060
	}
	attribute := f64(i8(arena[club+0x5D]))
	energy := transmute(f32)read_u32(arena, player_at+0x1A2)
	value := (3.1-attribute*0.1)*f64(energy)
	floor := (0x19-attribute)*2.0
	if value <= floor {value = floor}
	if value > 100.0 {value = 100.0}
	out.energy = f32(value)
	put_u32(arena, player_at+0x1A2, u32(transmute(u32)out.energy))
	out.side_adjust = true
	out.boundary = ATTEMPT2_SIDE_ADJUST
	return out
}
