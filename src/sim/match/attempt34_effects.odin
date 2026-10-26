package match

// 00716630 — effects of a successful attempt 3 or 4.
//
// attempt 4: commentary 0x20E3, state 0x31, side factor 2.25.
// attempt 3: bound = 1000 - (record_byte_1A + 0x77 != 8 ? 700 : 0)
//            draw = rng(bound)
//            draw < 10  -> 0x2108, 0x61, side factor 2.5
//            else rng(10): 0..3 -> 0x20E4, 0x32; 4..8 -> 0x20E1, 0x30;
//                          9 -> 0x20E5, 0x2F; side factor 2.0
// both: energy = (4.0 - i8[club+0x5D]*0.16) * f32[player+0x1A2],
//       floor (25 - attr)*2.0, cap 100.0.
// 006BB950 (side-wide adjust) is reported, not executed.

Attempt_Effects :: struct {
	ok: bool,
	commentary: u16,
	state: u16,
	energy: f32,
	side_factor: f32,
	boundary: u32,
}

ATTEMPT_SIDE_ADJUST :: 0x006BB950

@(private)
attempt_energy :: proc(arena: []u8, player_at: int) -> (f32, bool) {
	club_pointer := read_u32(arena, player_at+0x6D)
	if club_pointer < FIXTURE_BASE {return 0, false}
	club := int(club_pointer-FIXTURE_BASE)
	if club+0x5E > len(arena) {return 0, false}
	attribute := f64(i8(arena[club+0x5D]))
	energy := transmute(f32)read_u32(arena, player_at+0x1A2)
	value := (4.0-attribute*0.16)*f64(energy)
	floor := (0x19-attribute)*2.0
	if value <= floor {value = floor}
	if value > 100.0 {value = 100.0}
	put_u32(arena, player_at+0x1A2, transmute(u32)f32(value))
	return f32(value), true
}

attempt4_effects :: proc(arena: []u8, player_at: int) -> (out: Attempt_Effects) {
	energy, energy_ok := attempt_energy(arena, player_at)
	if !energy_ok {return {}}
	out.ok = true
	out.commentary = 0x20E3
	out.state = 0x0031
	out.side_factor = 2.25
	out.energy = energy
	out.boundary = ATTEMPT_SIDE_ADJUST
	return out
}

attempt3_effects :: proc(arena: []u8, player_at: int, record_byte_1a: i8, rng: proc "contextless" (int) -> int) -> (out: Attempt_Effects) {
	bound := 1000
	if i32(record_byte_1a)+0x77 != 8 {bound = 300}
	draw := rng(bound)
	if draw < 10 {
		out.commentary = 0x2108
		out.state = 0x0061
		out.side_factor = 2.5
	} else {
		second := rng(10)
		switch {
		case second <= 3:
			out.commentary = 0x20E4
			out.state = 0x0032
		case second <= 8:
			out.commentary = 0x20E1
			out.state = 0x0030
		case:
			out.commentary = 0x20E5
			out.state = 0x002F
		}
		out.side_factor = 2.0
	}
	energy, energy_ok := attempt_energy(arena, player_at)
	if !energy_ok {return {}}
	out.ok = true
	out.energy = energy
	out.boundary = ATTEMPT_SIDE_ADJUST
	return out
}
